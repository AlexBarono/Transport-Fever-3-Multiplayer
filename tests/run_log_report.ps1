# Redaction, consent and upload of error reports against a local fixture. No GitHub, no game.
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
. (Join-Path $root 'tools\same-spot.ps1')
. (Join-Path $root 'tools\internet-diagnostics.ps1')
. (Join-Path $root 'tools\log-report.ps1')
$passed = 0
function Check($ok, $message) { if (-not $ok) { throw $message }; $script:passed++ }
$messages = New-Object 'Collections.Generic.List[string]'
function Write-LauncherLog([string]$text) { $messages.Add($text) }

$id = 'abcdef0123456789abcdef0123456789'
$dirty = @(
    'C:\Users\Max Mustermann\AppData\x.log', 'C:/Users/KILLER~1/AppData', 'userdata\123456789\3493540',
    'steam 76561198000000001', 'mail max@example.org', 'peer 100.80.12.4:47800', 'v6 [2001:db8::17]:47801 and fe80::1%12',
    'tf3mp-internet://[2001:db8::1]:47801/aaaa/bbbb', "id=$id", 'PC DESKTOP-MAX', 'local 127.0.0.1',
    'time 10:00:00 kept', 'net result 12-3.4 FAIL') -join "`n"
$clean = ConvertTo-RedactedLog $dirty @($id, 'DESKTOP-MAX')
foreach ($secret in 'Max Mustermann', 'KILLER~1', '123456789', '76561198000000001', 'max@example.org', '100.80.12.4', '2001:db8', 'fe80::1', 'tf3mp-internet', $id, 'DESKTOP-MAX') {
    Check (-not $clean.Contains($secret)) "Not redacted: $secret"
}
foreach ($kept in '127.0.0.1', '10:00:00', 'net result 12-3.4 FAIL', '47800', 'AppData') { Check $clean.Contains($kept) "Lost diagnostic text: $kept" }

$fixture = Join-Path ([IO.Path]::GetFullPath($env:TEMP)) ('tf3mp-report-' + [guid]::NewGuid().ToString('N'))
$originalLocal = $env:LOCALAPPDATA
$listener = $null
try {
    $env:LOCALAPPDATA = Join-Path $fixture 'local'
    $game = Join-Path $fixture 'game'; $steam = Join-Path $fixture 'steam'
    [void][IO.Directory]::CreateDirectory($game); [void][IO.Directory]::CreateDirectory($steam)
    [IO.File]::WriteAllText((Join-Path $game 'alut_proxy.ini'), "[net]`r`nmode=client`r`nhost=100.80.12.4`r`n[session]`r`nid=$id`r`n")
    [IO.File]::WriteAllText((Join-Path $game 'alut_proxy.log'), ("x" * 400000) + "`npeer 100.80.12.4`nnet result 1 FAIL`n")

    $session = Get-LogReportSession $game
    Check ($session.Role -eq 'client' -and $session.Session -match '^[0-9a-f]{16}$' -and -not $id.Contains($session.Session)) 'Session grouping'
    $testGame = Join-Path $env:TEMP ('tf3mp-testlab-' + [Guid]::NewGuid().ToString('N'))
    [void][IO.Directory]::CreateDirectory($testGame)
    foreach ($case in @(@('loopback', '', 'host', '7e57000000000001'), @('host', 'samespot', 'host', '7e57000000000002'), @('client', 'fakehost', 'client', '7e57000000000003'))) {
        [IO.File]::WriteAllText((Join-Path $testGame 'alut_proxy.ini'), "[net]`r`nmode=$($case[0])`r`n$(if ($case[1]) { "test=$($case[1])`r`n" })")
        $lab = Get-LogReportSession $testGame
        Check ($lab.Role -eq $case[2] -and $lab.Session -eq $case[3]) "Test lab report session $($case[0]) $($case[1])"
    }
    Remove-Item -LiteralPath $testGame -Recurse -Force
    [IO.File]::WriteAllText((Join-Path $game 'test.ini'), '')
    $moneyLog = Join-Path $env:TEMP ('tf3mp-money-' + [Guid]::NewGuid().ToString('N') + '.txt')
    [IO.File]::WriteAllText($moneyLog, "a`nmoney: role=host gt=200 bal=5 d=1`nunrelated`n")
    $money = Get-LogReportMoneyLines $moneyLog
    Check ($money -match 'gt=200' -and $money -notmatch 'unrelated') 'Money lines not extracted'
    Remove-Item -LiteralPath $moneyLog
    $path = Save-LogReport $game $steam $session ([datetime]::UtcNow.AddMinutes(-5)) '0.72.1'
    $report = Get-Content -LiteralPath $path -Raw | ConvertFrom-Json
    Check ($report.errors -eq $true -and $report.role -eq 'client' -and $report.files.'bridge.log'.Contains('[ip]')) 'Report content'
    Check (-not (Get-Content -LiteralPath $path -Raw).Contains($id) -and $report.files.'bridge.log'.Length -lt 1000) 'Secret or cut first line left in the report'
    Check ($null -eq (Save-LogReport $game $steam $session ([datetime]::UtcNow.AddMinutes(5)) '0.72.1')) 'Logs from before the game were collected'

    Check ($null -eq (Get-LogReportConsent)) 'Consent must start unanswered'
    $probe = New-Object Net.Sockets.TcpListener([Net.IPAddress]::Loopback, 0); $probe.Start(); $port = $probe.LocalEndpoint.Port; $probe.Stop()
    $listener = New-Object Net.HttpListener; $listener.Prefixes.Add("http://127.0.0.1:$port/"); $listener.Start()
    $script:LogReportUrl = "http://127.0.0.1:$port/v1/report"
    Step-LogReportUpload
    Check ($null -eq $script:logReportUpload) 'Sent without consent'
    Set-LogReportConsent $true
    foreach ($status in 502, 201) {
        $pending = $listener.GetContextAsync()
        $script:logReportFailed = $false
        Step-LogReportUpload
        Check ($pending.Wait(10000)) 'No request arrived'
        $context = $pending.Result
        $body = (New-Object IO.StreamReader($context.Request.InputStream, [Text.Encoding]::UTF8)).ReadToEnd() | ConvertFrom-Json
        Check ($body.session -eq $session.Session -and $body.format -eq 1) 'Wrong request body'
        $context.Response.StatusCode = $status; $context.Response.Close()
        Check ($script:logReportUpload.Task.Wait(10000)) 'Upload did not finish'
        Step-LogReportUpload
        Check ((Test-Path -LiteralPath $path) -eq ($status -ne 201)) "Pending report after status $status"
    }
    [void](Save-LogReport $game $steam $session ([datetime]::UtcNow.AddMinutes(-5)) '0.72.1')
    Set-LogReportConsent $false
    Check (-not @(Get-ChildItem -LiteralPath (Get-LogReportRoot) -Filter 'report-*.json').Count) 'Withdrawing consent keeps pending reports'
} finally {
    if ($listener) { $listener.Close() }
    $env:LOCALAPPDATA = $originalLocal
    if (Test-Path -LiteralPath $fixture) { Remove-Item -LiteralPath $fixture -Recurse -Force }
}
Write-Output "$passed error report checks passed."
