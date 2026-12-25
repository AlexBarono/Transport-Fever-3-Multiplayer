# Automatische Fehlerberichte nach einer Runde. Gesendet wird nur mit Zustimmung und nur, wenn hier
# die Adresse der Annahmestelle steht (server/log-intake/README.md).
$script:LogReportUrl = 'https://tf3mp-logs.transportfever.workers.dev/v1/report'
$script:logReportRun = $null
$script:logReportUpload = $null
$script:logReportChecked = [datetime]::MinValue

function Get-LogReportRoot { Join-Path $env:LOCALAPPDATA 'TF3MP\Reports' }

# $null = noch nicht gefragt.
function Get-LogReportConsent {
    try { return [bool](Get-Content -LiteralPath (Join-Path (Get-LogReportRoot) 'consent.json') -Raw -ErrorAction Stop | ConvertFrom-Json).consent }
    catch { return $null }
}

function Set-LogReportConsent([bool]$Consent) {
    $root = Get-LogReportRoot
    [void][IO.Directory]::CreateDirectory($root)
    [IO.File]::WriteAllText((Join-Path $root 'consent.json'), (@{ consent = $Consent } | ConvertTo-Json))
    if (-not $Consent) { Get-ChildItem -LiteralPath $root -Filter 'report-*.json' -File | Remove-Item -Force }
}

# Entfernt, was Personen oder den Zugang erkennbar macht. Spielstandnamen und frei eingegebener
# Spieltext lassen sich nicht zuverlaessig erkennen.
function ConvertTo-RedactedLog([string]$Text, [string[]]$Secrets = @()) {
    $Text = $Text -replace '(?i)tf3mp-internet://[^\s"''<>]+', '[invitation]'
    foreach ($secret in $Secrets) {
        if ($secret -and $secret.Length -ge 3) { $Text = [regex]::Replace($Text, [regex]::Escape($secret), '[private]', 'IgnoreCase') }
    }
    $Text = $Text -replace '(?i)([A-Z]:[\\/]+Users[\\/]+)[^\\/"''\r\n:*?<>|]+', '${1}[user]'
    $Text = $Text -replace '(?i)(userdata[\\/]+)\d+', '${1}[id]'
    $Text = $Text -replace '(?<!\d)7656119\d{10}(?!\d)', '[steamid]'
    $Text = $Text -replace '[\w.+-]+@[\w-]+(\.[\w-]+)+', '[email]'
    $Text = $Text -replace '(?<![\d.])(?!127\.0\.0\.1(?!\d))((25[0-5]|2[0-4]\d|1?\d?\d)\.){3}(25[0-5]|2[0-4]\d|1?\d?\d)(?![\d.])', '[ip]'
    return [regex]::Replace($Text, '(?<![\w:])[0-9A-Fa-f]{0,4}(:[0-9A-Fa-f]{0,4}){2,7}(%\w+)?(?![\w:])', [Text.RegularExpressions.MatchEvaluator]{
        param($m)
        $address = $null
        $value = ($m.Value -split '%')[0]
        if ($value -ne '::1' -and $value -ne '::' -and [Net.IPAddress]::TryParse($value, [ref]$address) -and $address.AddressFamily -eq 'InterNetworkV6') { return '[ip]' }
        return $m.Value
    })
}

function Read-LogReportTail([string]$Path, [int]$Bytes = 300000) {
    $stream = [IO.File]::Open($Path, [IO.FileMode]::Open, [IO.FileAccess]::Read, [IO.FileShare]'ReadWrite,Delete')
    try {
        $skipped = $stream.Length -gt $Bytes
        if ($skipped) { [void]$stream.Seek(-$Bytes, [IO.SeekOrigin]::End) }
        $reader = New-Object IO.StreamReader($stream, [Text.Encoding]::UTF8)
        $text = $reader.ReadToEnd()
    } finally { $stream.Dispose() }
    # Die erste, angeschnittene Zeile faellt weg: ein halber Pfad entginge dem Schwaerzen.
    if ($skipped) { $text = if ($text.IndexOf("`n") -ge 0) { $text.Substring($text.IndexOf("`n") + 1) } else { '' } }
    return $text
}

# Die Sitzungs-ID ist beiden PCs gemeinsam, aber zugleich der Zugangsnachweis: nur ihr Hash geht raus.
function Get-LogReportSession([string]$GameDir) {
    $path = Join-Path $GameDir 'alut_proxy.ini'
    if (-not (Test-Path -LiteralPath $path)) { return $null }
    $ini = Get-Content -LiteralPath $path -Raw
    if ($ini -notmatch '(?m)^\s*mode\s*=\s*(host|client|loopback)\s*$') { return $null }
    $role = $matches[1].ToLowerInvariant()
    # Testlabor: gleicher Bericht wie im Spiel zu zweit, unter einer festen Testkennung (7e57 = Test).
    $test = if ($ini -match '(?m)^\s*test\s*=\s*(samespot|fakehost)\s*$') { $matches[1].ToLowerInvariant() } elseif ($role -eq 'loopback') { 'loopback' }
    if ($test) {
        $number = @{ loopback = 1; samespot = 2; fakehost = 3 }[$test]
        return @{ Role = $(if ($role -eq 'client') { 'client' } else { 'host' }); Id = ''; Session = ('7e57{0:x12}' -f $number) }
    }
    if ($ini -match '(?m)^\s*test\s*=\s*\S') { return $null }
    if ($ini -notmatch '(?m)^\s*id\s*=\s*([0-9a-fA-F]{32,64})\s*$') { return $null }
    $id = $matches[1]
    $sha = [Security.Cryptography.SHA256]::Create()
    try { $hash = [BitConverter]::ToString($sha.ComputeHash([Text.Encoding]::ASCII.GetBytes($id.ToLowerInvariant()))).Replace('-', '').ToLowerInvariant() }
    finally { $sha.Dispose() }
    return @{ Role = $role; Id = $id; Session = $hash.Substring(0, 16) }
}

# Alle Zeilen rund ums Geld, hoechstens die letzten $Max Zeichen.
function Get-LogReportMoneyLines([string]$Path, [int]$Max = 600000) {
    $lines = New-Object Collections.Generic.List[string]
    $stream = [IO.File]::Open($Path, 'Open', 'Read', [IO.FileShare]'ReadWrite, Delete')
    try {
        $reader = New-Object IO.StreamReader($stream)
        while ($null -ne ($line = $reader.ReadLine())) {
            if ($line -match 'money|loan|balance=|subvention') { $lines.Add($line) }
        }
    } finally { $stream.Dispose() }
    if (-not $lines.Count) { return '' }
    $text = $lines -join "`n"
    if ($text.Length -gt $Max) { $text = $text.Substring($text.Length - $Max) }
    return "=== Geld-Zeilen der Sitzung ===`n$text`n=== Ende Geld-Zeilen ===`n"
}

# Legt den Bericht als Datei ab; gesendet wird danach und bei Fehlschlag beim naechsten Start erneut.
function Save-LogReport([string]$GameDir, [string]$SteamRoot, $Session, [datetime]$Since, [string]$LauncherVersion) {
    $sources = Get-InternetProtocolSources $GameDir $SteamRoot $Since
    $secrets = @($Session.Id, $env:USERNAME, $env:COMPUTERNAME)
    $files = @{}
    foreach ($kind in @($sources.Keys)) {
        $path = [string]$sources[$kind]
        if (-not $path -or -not (Test-Path -LiteralPath $path -PathType Leaf)) { continue }
        if ((Get-Item -LiteralPath $path).LastWriteTimeUtc -lt $Since) { continue }
        try {
            $text = Read-LogReportTail $path
            # Die Geld-Zeilen der ganzen Sitzung kommen mit, auch wenn sie aus dem Protokollende herausgefallen sind.
            if ($kind -eq 'stdout') { $text = (Get-LogReportMoneyLines $path) + $text }
            $files["$kind.log"] = ConvertTo-RedactedLog $text $secrets
        } catch {}
    }
    if (-not $files.Count) { return $null }
    $errors = [bool](@($files.Values) -match 'action issue|session blocked|net result \S+ FAIL|net skipped|rejected')
    $report = @{ format = 1; session = $Session.Session; role = $Session.Role; launcher = $LauncherVersion; errors = $errors; files = $files }
    $root = Get-LogReportRoot
    [void][IO.Directory]::CreateDirectory($root)
    $target = Join-Path $root ('report-{0:yyyyMMdd-HHmmss}-{1}.json' -f [datetime]::UtcNow, $Session.Role)
    [IO.File]::WriteAllText($target, ($report | ConvertTo-Json -Depth 4 -Compress), (New-Object Text.UTF8Encoding($false)))
    @(Get-ChildItem -LiteralPath $root -Filter 'report-*.json' -File | Sort-Object Name -Descending | Select-Object -Skip 5) | Remove-Item -Force
    return $target
}

# Ohne Warten: beginnt hoechstens einen Versand und wertet ihn bei einem spaeteren Aufruf aus.
function Step-LogReportUpload {
    $job = $script:logReportUpload
    if ($job) {
        if (-not $job.Task.IsCompleted) { return }
        $status = if ($job.Task.Status -eq 'RanToCompletion') { [int]$job.Task.Result.StatusCode } else { 0 }
        $script:logReportUpload = $null
        $job.Client.Dispose()
        if ($status -eq 201) {
            Remove-Item -LiteralPath $job.Path -Force
            Write-LauncherLog 'Fehlerbericht wurde gesendet.'
        } else {
            # Ungueltige Berichte nicht endlos wiederholen; alles andere beim naechsten Start.
            if ($status -in 400, 413) { Remove-Item -LiteralPath $job.Path -Force }
            $script:logReportFailed = $true
            Write-LauncherLog "Fehlerbericht konnte nicht gesendet werden (Status $status)."
            return
        }
    }
    if ($script:logReportFailed -or -not $script:LogReportUrl -or (Get-LogReportConsent) -ne $true) { return }
    $root = Get-LogReportRoot
    $next = Get-ChildItem -LiteralPath $root -Filter 'report-*.json' -File -ErrorAction SilentlyContinue | Sort-Object Name | Select-Object -First 1
    if (-not $next) { return }
    if ($script:LogReportUrl -notmatch '^(https://|http://127\.0\.0\.1:)') { return }
    Add-Type -AssemblyName System.Net.Http
    [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
    $client = New-Object Net.Http.HttpClient
    $client.Timeout = [TimeSpan]::FromSeconds(30)
    $content = New-Object Net.Http.StringContent([IO.File]::ReadAllText($next.FullName), [Text.Encoding]::UTF8, 'application/json')
    $script:logReportUpload = @{ Client = $client; Task = $client.PostAsync($script:LogReportUrl, $content); Path = $next.FullName }
}

# Vom Zeitgeber des Launchers: merkt sich eine laufende Runde und berichtet nach dem Spielende.
function Update-LogReport([string]$GameDir, [string]$SteamRoot, [string]$LauncherVersion, [bool]$GameRunning) {
    if (-not $script:LogReportUrl) { return }
    if (([datetime]::UtcNow - $script:logReportChecked).TotalSeconds -lt 3) { return }
    $script:logReportChecked = [datetime]::UtcNow
    try {
        if ($GameRunning) {
            $session = Get-LogReportSession $GameDir
            if ($session) {
                if (-not $script:logReportRun) {
                    $start = [datetime]::UtcNow
                    $process = Get-Process -Name 'TransportFever3' -ErrorAction SilentlyContinue | Select-Object -First 1
                    if ($process) { try { $start = $process.StartTime.ToUniversalTime() } catch {} }
                    $script:logReportRun = @{ Since = $start.AddMinutes(-1) }
                }
                $script:logReportRun.Session = $session
                $script:logReportRun.GameDir = $GameDir
            }
        } elseif ($script:logReportRun) {
            $run = $script:logReportRun
            $script:logReportRun = $null
            $script:logReportFailed = $false
            if ((Get-LogReportConsent) -eq $true) {
                [void](Save-LogReport $run.GameDir $SteamRoot $run.Session $run.Since $LauncherVersion)
            }
        }
        Step-LogReportUpload
    } catch {
        # Ein Bericht darf Spiel und Launcher nie stoeren.
        Write-LauncherLog "Fehlerbericht: $($_.Exception.GetType().Name)"
    }
}
