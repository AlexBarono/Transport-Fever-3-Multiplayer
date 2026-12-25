# Desync-Schutz und Einstellungen. Kein echtes Spiel: Prozesse und DLL sind nachgebildet.
$ErrorActionPreference='Stop'
$root=Split-Path -Parent $PSScriptRoot
. (Join-Path $root 'tools\desync-guard.ps1')
$passed=0
function Check($ok,$message){if(-not $ok){throw $message}; $script:passed++}
$base=Join-Path $env:TEMP ('tf3mp-desync-test-'+[Guid]::NewGuid().ToString('N'))
$gameDir=Join-Path $base 'game'; $saveDir=Join-Path $base 'save'
foreach($dir in @($gameDir,$saveDir)){[void][IO.Directory]::CreateDirectory($dir)}
try {
    $path=Join-Path $base 'settings.json'
    $options=Get-LauncherOptions $path
    Check (-not $options.AutoStart -and -not $options.DesyncGuard) 'Settings must be off by default'
    Set-LauncherOptions @{AutoStart=$true;DesyncGuard=$false} $path
    $options=Get-LauncherOptions $path
    Check ($options.AutoStart -and -not $options.DesyncGuard) 'Settings were not stored'

    Check ($options.Sound -and $options.CheckUpdates -and -not $options.Minimize) 'Missing settings must keep their defaults'
    $trim=Join-Path $base 'trim'; [void][IO.Directory]::CreateDirectory($trim)
    foreach($n in 1..7){[IO.File]::WriteAllText((Join-Path $trim "TF3MP-Desync-20260101-00000$n.sav"),'x')}
    [IO.File]::WriteAllText((Join-Path $trim 'TF3MP-Desync-meins.sav'),'x'); [IO.File]::WriteAllText((Join-Path $trim 'Karte.sav'),'x')
    Check ((Remove-OldDesyncSaves $trim) -eq 2) 'Old desync copies not removed'
    Check (@(Get-ChildItem $trim).Count -eq 7 -and (Test-Path (Join-Path $trim 'TF3MP-Desync-meins.sav')) -and -not (Test-Path (Join-Path $trim 'TF3MP-Desync-20260101-000001.sav'))) 'Wrong saves removed'
    Set-LauncherOptions @{WindowSize='Standard';GameDir='C:\Spiele\TF3'} $path
    Set-LauncherOptions @{Sound=$false} $path
    $options=Get-LauncherOptions $path
    Check ($options.WindowSize -eq 'Standard' -and $options.GameDir -eq 'C:\Spiele\TF3' -and -not $options.Sound -and $options.AutoStart) 'A partial save lost other settings'

    Add-Type -AssemblyName System.Drawing
    . (Join-Path $root 'tools\window-settings.ps1')
    $area=New-Object Drawing.Rectangle(0,0,1920,1040)
    $r=Limit-WindowBounds (New-Object Drawing.Rectangle(3000,-200,1200,2000)) $area
    Check ($r.X -eq 720 -and $r.Y -eq 0 -and $r.Width -eq 1200 -and $r.Height -eq 1040) 'Window not kept on screen'
    $logs=Join-Path $base 'logs'; [void][IO.Directory]::CreateDirectory($logs)
    foreach($name in 'internet-old.jsonl','internet-new.jsonl','save-transfer-old.jsonl','other-old.jsonl'){
        [IO.File]::WriteAllText((Join-Path $logs $name),'x')
        if($name -match 'old'){[IO.File]::SetLastWriteTimeUtc((Join-Path $logs $name),[DateTime]::UtcNow.AddDays(-30))}
    }
    [IO.File]::WriteAllBytes((Join-Path $gameDir 'alut_proxy.log'),(New-Object byte[] (6MB)))
    Check ((Clear-OldLauncherLogs $logs $gameDir $true) -eq 2 -and (Test-Path (Join-Path $gameDir 'alut_proxy.log'))) 'Wrong logs removed, or the log of a running game moved'
    Check ((Clear-OldLauncherLogs $logs $gameDir $false) -eq 1 -and (Test-Path (Join-Path $gameDir 'alut_proxy.log.old'))) 'Large log not rotated'
    Check (@(Get-ChildItem $logs).Count -eq 2) 'Foreign or new logs removed'
    $now=[DateTime]::UtcNow
    function Values($extra){ $v=@{mode='host';prepared='1';pid='7';world='same';world_fields='';error='';resync=''}; foreach($k in $extra.Keys){$v[$k]=$extra[$k]}; return $v }
    Check ($null -eq (Get-DesyncReason (Values @{}) (New-DesyncMemory) $now)) 'Healthy session reported'
    Check ($null -eq (Get-DesyncReason (Values @{world='diff';world_fields='hcon,hedge'}) (New-DesyncMemory) $now)) 'Small world differences must not end the game'
    Check ($null -eq (Get-DesyncReason (Values @{error='peer uses old protocol; update both PCs'}) (New-DesyncMemory) $now)) 'Connection setup errors must not end the game'
    Check ($null -eq (Get-DesyncReason (Values @{mode='loopback';error='game rejected a'}) (New-DesyncMemory) $now)) 'Local tests must be ignored'
    foreach($e in 'game rejected abc','peer rejected abc','save reloaded with pending actions; restart'){
        Check ((Get-DesyncReason (Values @{error=$e}) (New-DesyncMemory) $now) -eq $e) "Missed: $e"
    }
    $loan=New-DesyncMemory
    foreach($ck in 204,204,205){ Check ($null -eq (Get-DesyncReason (Values @{world='diff';world_fields='loan';world_ck="$ck"}) $loan $now)) "A loan still on its way ended the game at check $ck" }
    Check ($null -ne (Get-DesyncReason (Values @{world='diff';world_fields='loan';world_ck='206'}) $loan $now)) 'Lasting loan difference missed'
    $loan=New-DesyncMemory
    [void](Get-DesyncReason (Values @{world='diff';world_fields='loan';world_ck='204'}) $loan $now)
    [void](Get-DesyncReason (Values @{world='same';world_ck='205'}) $loan $now)
    Check ($null -eq (Get-DesyncReason (Values @{world='diff';world_fields='loan';world_ck='206'}) $loan $now)) 'A settled loan difference must be forgotten'
    $memory=New-DesyncMemory
    $clock=Values @{world='diff';world_fields='clock'}
    Check ($null -eq (Get-DesyncReason $clock $memory $now)) 'Short clock stop reported'
    Check ($null -ne (Get-DesyncReason $clock $memory $now.AddSeconds(31))) 'Stalled clock missed'
    $memory.Done=$true
    Check ($null -eq (Get-DesyncReason (Values @{error='game rejected a'}) $memory $now)) 'Reported twice for one game'
    Check ($null -ne (Get-DesyncReason (Values @{pid='8';error='game rejected a'}) $memory $now)) 'A new game must be guarded again'

    $lost=New-PeerLostMemory
    $gone=Values @{connected='0';peer_ready='0'}
    Check (-not (Test-PeerLost $gone $lost $now)) 'A partner who never connected cannot be lost'
    [void](Test-PeerLost (Values @{connected='1';peer_ready='1'}) $lost $now)
    Check (-not (Test-PeerLost $gone $lost $now)) 'Partner reported lost at once'
    [void](Test-PeerLost (Values @{connected='1';peer_ready='0'}) $lost $now.AddSeconds(10))
    Check (-not (Test-PeerLost $gone $lost $now.AddSeconds(30))) 'A short outage counted'
    Check (Test-PeerLost $gone $lost $now.AddSeconds(51)) 'Lost partner missed'
    Check (-not (Test-PeerLost $gone $lost $now.AddSeconds(90))) 'Lost partner reported twice'

    $current=Join-Path $saveDir 'Mein Stand.sav'; $taken=Join-Path $saveDir 'genommen.sav'
    [IO.File]::WriteAllText($current,'before'); [IO.File]::WriteAllText($taken,'after')
    $backup=Copy-OverCurrentSave $taken $current
    Check ([IO.File]::ReadAllText($current) -eq 'after') 'Current save not overwritten'
    Check ([IO.File]::ReadAllText((Join-Path $saveDir "$backup.sav")) -eq 'before') 'Previous content not kept'

    $options=Join-Path $base 'settings.json'
    Set-LauncherOptions @{SaveOverCurrent=$true;PeerLost='Exit'} $options
    $read=Get-LauncherOptions $options
    Check ($read.SaveOverCurrent -and $read.PeerLost -eq 'Exit') 'New options not stored'

    $script:alive=$true
    function Get-ResyncGameProcesses($n){ if($script:alive){return @([pscustomobject]@{Id=7;HasExited=$false})}; return @() }
    function Close-ResyncGameWindow($p){ $script:alive=$false; return $true }
    $save=Join-Path $saveDir "$DesyncSaveName.sav"
    $tick={ param($text,$done,$total) if($script:writeSave -and -not (Test-Path -LiteralPath $save)){[IO.File]::WriteAllText($save,'world')}; return $false }

    # An older desync save must not count as the new one.
    [IO.File]::WriteAllText($save,'old'); [IO.File]::SetLastWriteTimeUtc($save,$now.AddHours(-1))
    $script:writeSave=$false; $failed=$false
    try { [void](Invoke-DesyncExit $gameDir $saveDir $tick -TimeoutSeconds 1 -QuietSeconds 0) } catch { $failed=$true }
    Check ($failed -and $script:alive) 'Without a new save the game must stay open'
    Check (-not (Test-Path -LiteralPath (Join-Path $gameDir 'alut_proxy.desync'))) 'Stale save request left behind'

    Remove-Item -LiteralPath $save
    $script:writeSave=$true
    $copy=Invoke-DesyncExit $gameDir $saveDir $tick -TimeoutSeconds 10 -QuietSeconds 0.2
    Check ((Test-Path -LiteralPath $copy) -and [IO.File]::ReadAllText($copy) -eq 'world') 'No timestamped copy'
    Check (-not $script:alive) 'Game was not closed'
} finally { Remove-Item -LiteralPath $base -Recurse -Force -ErrorAction SilentlyContinue }
"$passed desync guard checks passed."
