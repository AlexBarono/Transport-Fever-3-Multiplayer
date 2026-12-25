# Einstellungen "Automatisch starten" und "Desync-Schutz".
# Desync-Schutz: Bei einem schweren Fehler speichert jedes Spiel seinen Stand als 'TF3MP-Desync'
# (DLL: alut_proxy.desync), der Launcher legt eine Kopie mit Zeitstempel an und beendet danach TF3.
# Ohne fertigen Spielstand bleibt TF3 offen. Ohne Fenster, damit tests\run_desync_guard.ps1 es prüft.
if (-not (Get-Command Write-ProxyRequest -ErrorAction SilentlyContinue)) { . (Join-Path $PSScriptRoot 'resync.ps1') }

$DesyncSaveName = 'TF3MP-Desync'
# Der gemeinsame Zeitplan darf kurz stehen; erst danach gilt die Sitzung als blockiert.
$DesyncClockSeconds = 30

function Get-LauncherSettingsPath { return (Join-Path $env:LOCALAPPDATA 'TF3MP\settings.json') }

# Schalter im Tab "Einstellungen" mit ihrer Voreinstellung. Fehlerberichte stehen in tools\log-report.ps1.
# Wahr/Falsch-Schalter, dazu Fenstergröße (Auto, Kompakt, Standard, Gross) und der gemerkte Spielordner.
$LauncherOptionDefaults = @{ AutoStart = $false; Minimize = $false; Sound = $true; DesyncGuard = $false; TrimDesyncSaves = $false; CheckUpdates = $true
    ConfirmClose = $true; CleanLogs = $false; RememberWindow = $true; StartMaximized = $false; WindowSize = 'Auto'; GameDir = '' }
$DesyncKeepSaves = 5

function Get-LauncherOptions([string]$Path = (Get-LauncherSettingsPath)) {
    $options = $LauncherOptionDefaults.Clone()
    try {
        if (Test-Path -LiteralPath $Path -PathType Leaf) {
            $stored = [IO.File]::ReadAllText($Path) | ConvertFrom-Json
            foreach ($name in @($LauncherOptionDefaults.Keys)) {
                if ($null -eq $stored.$name) { continue }
                $options[$name] = if ($LauncherOptionDefaults[$name] -is [bool]) { [bool]$stored.$name } else { [string]$stored.$name }
            }
        }
    } catch {}
    return $options
}

# Schreibt die genannten Werte; alle anderen bleiben, wie sie gespeichert sind.
function Set-LauncherOptions($Options, [string]$Path = (Get-LauncherSettingsPath)) {
    [void][IO.Directory]::CreateDirectory((Split-Path -Parent $Path))
    $stored = Get-LauncherOptions $Path
    foreach ($name in @($LauncherOptionDefaults.Keys)) {
        if (-not $Options.ContainsKey($name)) { continue }
        $stored[$name] = if ($LauncherOptionDefaults[$name] -is [bool]) { [bool]$Options[$name] } else { [string]$Options[$name] }
    }
    [IO.File]::WriteAllText($Path, ($stored | ConvertTo-Json -Compress))
}

# Löscht nur die Kopien mit Zeitstempel; die neuesten $Keep bleiben. Gibt die Zahl der gelöschten zurück.
function Remove-OldDesyncSaves([string]$SaveDir, [int]$Keep = $DesyncKeepSaves) {
    $copies = @(Get-ChildItem -LiteralPath $SaveDir -Filter "$DesyncSaveName-*.sav" -File -ErrorAction SilentlyContinue |
        Where-Object { $_.Name -match ('^' + [regex]::Escape($DesyncSaveName) + '-\d{8}-\d{6}\.sav$') } | Sort-Object Name -Descending)
    $removed = 0
    foreach ($copy in @($copies | Select-Object -Skip $Keep)) {
        try { Remove-Item -LiteralPath $copy.FullName -Force -ErrorAction Stop; $removed++ } catch {}
    }
    return $removed
}

function New-DesyncMemory { return @{ Pid = ''; Done = $false; ClockSinceUtc = [datetime]::MinValue } }

# Der Grund für den Rauswurf oder $null. Nur schwere Fehler: eine abgelehnte Aktion, eine blockierte
# Sitzung oder abweichende Kredite. Andere Weltabweichungen laufen weiter.
function Get-DesyncReason($Values, $Memory, [datetime]$NowUtc) {
    if (-not $Values -or $Values.mode -notin 'host', 'client' -or $Values.prepared -ne '1' -or -not $Values.pid) { return $null }
    if ($Values.pid -ne $Memory.Pid) { $Memory.Pid = $Values.pid; $Memory.Done = $false; $Memory.ClockSinceUtc = [datetime]::MinValue }
    if ($Memory.Done -or $Values.resync -eq 'armed') { return $null }
    if ([string]$Values.error -match $LiveResyncErrors) { return [string]$Values.error }
    $fields = @()
    if ($Values.world -eq 'diff') { $fields = @([string]$Values.world_fields -split '[,\s]+') }
    if ($fields -contains 'loan') { return 'die Kredite weichen ab' }
    if ($fields -notcontains 'clock') { $Memory.ClockSinceUtc = [datetime]::MinValue; return $null }
    if ($Memory.ClockSinceUtc -eq [datetime]::MinValue) { $Memory.ClockSinceUtc = $NowUtc }
    if (($NowUtc - $Memory.ClockSinceUtc).TotalSeconds -ge $DesyncClockSeconds) { return 'der gemeinsame Zeitplan ist stehen geblieben' }
    return $null
}

# Speichert, sichert die Kopie und beendet TF3. Gibt den Pfad der Kopie zurück; wirft, wenn nicht
# gespeichert wurde (dann läuft TF3 weiter).
function Invoke-DesyncExit([string]$GameDir, [string]$SaveDir, $report, [int]$TimeoutSeconds = 90, [double]$QuietSeconds = 2) {
    $since = [DateTime]::UtcNow.AddSeconds(-1)
    $request = Write-ProxyRequest $GameDir 'alut_proxy.desync' 'save'
    $path = Join-Path $SaveDir "$DesyncSaveName.sav"
    $deadline = [DateTime]::UtcNow.AddSeconds($TimeoutSeconds)
    while (-not ((Test-Path -LiteralPath $path -PathType Leaf) -and (Get-Item -LiteralPath $path).LastWriteTimeUtc -ge $since)) {
        if ([DateTime]::UtcNow -gt $deadline) {
            Remove-Item -LiteralPath $request -Force -ErrorAction SilentlyContinue
            throw 'TF3 hat den Stand nicht gespeichert. Das Spiel bleibt offen; bitte selbst speichern.'
        }
        [void](& $report 'Desync: das Spiel speichert ...' 0 0)
        Start-Sleep -Milliseconds 200
    }
    $quiet = { param($text, $done, $total) [void](& $report 'Desync: warte auf den fertigen Spielstand ...' 0 0); return $false }
    $file = Wait-SaveWritten (Get-Item -LiteralPath $path) $quiet -quietSeconds $QuietSeconds
    $copy = Join-Path $SaveDir ("$DesyncSaveName-" + (Get-Date).ToString('yyyyMMdd-HHmmss') + '.sav')
    Copy-Item -LiteralPath $file.FullName -Destination $copy
    $closing = { param($text, $done, $total) [void](& $report 'Desync: TF3 wird beendet ...' 0 0); return $false }
    [void](Stop-GameForResync $closing)
    return $copy
}
