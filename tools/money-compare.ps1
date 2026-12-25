# Vergleicht die Geld-Zeilen beider PCs und zeigt, ab wann der Kontostand auseinanderlaeuft.
# Aufruf: tools\money-compare.ps1 <stdout des Gastgebers> <stdout des Mitspielers>
param([Parameter(Mandatory)][string]$HostLog, [Parameter(Mandatory)][string]$ClientLog, [int]$Context = 8)
$ErrorActionPreference = 'Stop'

function Read-MoneyChanges([string]$Path) {
    $changes = @{}
    foreach ($line in Get-Content -LiteralPath $Path -Encoding UTF8) {
        if ($line -match 'money: role=\w+ gt=(\d+) bal=(-?\d+) d=\S+ loan=(-?\d+) ') {
            # Nach einem Neuladen zaehlt der spaetere Lauf.
            $changes[[int64]$matches[1]] = @{ Balance = [int64]$matches[2]; Loan = [int64]$matches[3]; Line = $line.Substring($line.IndexOf('money:')) }
        }
    }
    return $changes
}

$a = Read-MoneyChanges $HostLog; $b = Read-MoneyChanges $ClientLog
if (-not $a.Count -or -not $b.Count) { throw "Keine Geld-Zeilen: Gastgeber $($a.Count), Mitspieler $($b.Count)." }
$times = @(@($a.Keys) + @($b.Keys) | Sort-Object -Unique)
# Stand beider Spiele zu jeder Spielzeit; verglichen wird erst, wenn beide einen kennen.
$own = $null; $peer = $null; $first = $null; $index = 0
foreach ($gt in $times) {
    if ($a.ContainsKey($gt)) { $own = $a[$gt] }
    if ($b.ContainsKey($gt)) { $peer = $b[$gt] }
    $differs = $own -and $peer -and ($own.Balance -ne $peer.Balance -or $own.Loan -ne $peer.Loan)
    # Die letzte Differenz-Strecke zaehlt: eine spaetere Korrektur setzt den Anfang zurueck.
    if (-not $differs) { $first = $null } elseif ($null -eq $first) { $first = $index }
    $index++
}
if ($null -eq $first) { "Am Ende gleich: Kontostand und Kredit stimmen ueberein."; return }
"Auseinander seit gt=$($times[$first])."
foreach ($gt in @($times | Select-Object -Skip ([Math]::Max(0, $first - $Context)) -First (2 * $Context + 1))) {
    "--- gt=$gt"
    "  Gastgeber:  $(if ($a.ContainsKey($gt)) { $a[$gt].Line } else { '(keine Aenderung)' })"
    "  Mitspieler: $(if ($b.ContainsKey($gt)) { $b[$gt].Line } else { '(keine Aenderung)' })"
}
