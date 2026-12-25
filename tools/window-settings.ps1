# Fenstergröße und -position des Launchers sowie das Aufräumen alter Protokolle.
$WindowSizes = @{ Kompakt = @(980, 720); Standard = @(1160, 860); Gross = @(1400, 1000) }
$LogKeepDays = 14
$ProxyLogLimit = 5MB

function Get-WindowStatePath { return (Join-Path $env:LOCALAPPDATA 'TF3MP\window.json') }

# Hält das Fenster vollständig auf dem Arbeitsbereich (z. B. nach abgestecktem Monitor).
function Limit-WindowBounds([Drawing.Rectangle]$Bounds, [Drawing.Rectangle]$Area) {
    $width = [Math]::Min($Bounds.Width, $Area.Width); $height = [Math]::Min($Bounds.Height, $Area.Height)
    $x = [Math]::Max($Area.Left, [Math]::Min($Bounds.X, $Area.Right - $width))
    $y = [Math]::Max($Area.Top, [Math]::Min($Bounds.Y, $Area.Bottom - $height))
    return (New-Object Drawing.Rectangle($x, $y, $width, $height))
}

# 'Auto' nutzt die gemerkte Größe (falls eingeschaltet), sonst gilt die gewählte Stufe, mittig.
function Set-LauncherWindow($Form, $Options, [double]$Scale, [string]$StatePath = (Get-WindowStatePath)) {
    $state = $null
    if ($Options.RememberWindow -and (Test-Path -LiteralPath $StatePath)) {
        try { $state = [IO.File]::ReadAllText($StatePath) | ConvertFrom-Json } catch {}
    }
    $bounds = $null
    if ($WindowSizes.ContainsKey($Options.WindowSize)) {
        $size = $WindowSizes[$Options.WindowSize]
        $area = [Windows.Forms.Screen]::FromControl($Form).WorkingArea
        $w = [int]($size[0] * $Scale); $h = [int]($size[1] * $Scale)
        $bounds = New-Object Drawing.Rectangle(($area.X + [int](($area.Width - $w) / 2)), ($area.Y + [int](($area.Height - $h) / 2)), $w, $h)
    } elseif ($state -and $state.W -gt 0 -and $state.H -gt 0) {
        $bounds = New-Object Drawing.Rectangle([int]$state.X, [int]$state.Y, [int]$state.W, [int]$state.H)
    }
    if ($bounds) {
        $Form.WindowState = 'Normal'; $Form.StartPosition = 'Manual'
        $Form.Bounds = Limit-WindowBounds $bounds ([Windows.Forms.Screen]::FromRectangle($bounds).WorkingArea)
    }
    if ($Options.StartMaximized -or ($state -and $state.Max -and -not $WindowSizes.ContainsKey($Options.WindowSize))) { $Form.WindowState = 'Maximized' }
}

function Save-LauncherWindow($Form, [bool]$Maximized, [string]$StatePath = (Get-WindowStatePath)) {
    $b = if ($Form.WindowState -eq 'Normal') { $Form.Bounds } else { $Form.RestoreBounds }
    [void][IO.Directory]::CreateDirectory((Split-Path -Parent $StatePath))
    [IO.File]::WriteAllText($StatePath, (@{ X = $b.X; Y = $b.Y; W = $b.Width; H = $b.Height; Max = $Maximized } | ConvertTo-Json -Compress))
}

# Löscht eigene Messprotokolle, die älter als $LogKeepDays Tage sind, und legt ein großes
# alut_proxy.log als .old beiseite (nur wenn TF3 nicht läuft). Gibt die Zahl der Dateien zurück.
function Clear-OldLauncherLogs([string]$LogDirectory, [string]$GameDir, [bool]$GameRunning, [datetime]$NowUtc = [datetime]::UtcNow) {
    $count = 0
    foreach ($file in @(Get-ChildItem -LiteralPath $LogDirectory -File -ErrorAction SilentlyContinue)) {
        if ($file.Name -notmatch '^(internet|save-transfer)-.*\.jsonl$' -or $file.LastWriteTimeUtc -ge $NowUtc.AddDays(-$LogKeepDays)) { continue }
        try { Remove-Item -LiteralPath $file.FullName -Force -ErrorAction Stop; $count++ } catch {}
    }
    if ($GameDir -and -not $GameRunning) {
        $log = Join-Path $GameDir 'alut_proxy.log'
        if ((Test-Path -LiteralPath $log -PathType Leaf) -and (Get-Item -LiteralPath $log).Length -gt $ProxyLogLimit) {
            try { Move-Item -LiteralPath $log -Destination "$log.old" -Force -ErrorAction Stop; $count++ } catch {}
        }
    }
    return $count
}
