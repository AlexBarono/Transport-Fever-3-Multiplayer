# Annahme der Fehlerberichte

Ein Cloudflare Worker nimmt die Berichte des Launchers an und legt sie unter `reports/<Datum>/<Sitzung>/<Rolle>-<Zeit>-<Kennung>/` im privaten Repository `Killercatreal/TF3MP-Logs` ab. Beide Spieler einer Runde landen im selben Sitzungsordner.

## Einmalig einrichten

1. Kostenloses Konto bei Cloudflare anlegen.
2. Auf GitHub einen **Fine-grained token** erstellen: nur Repository `TF3MP-Logs`, nur Berechtigung **Contents: Read and write**. Ablaufdatum notieren; danach muss er erneuert werden.
3. In diesem Ordner:

```powershell
npx wrangler login
```

```powershell
npx wrangler secret put GITHUB_TOKEN
```

```powershell
npx wrangler deploy
```

4. Die ausgegebene Adresse mit `/v1/report` am Ende in `tools/log-report.ps1` bei `$script:LogReportUrl` eintragen. Solange dort nichts steht, fragt und sendet der Launcher nicht.

Der Token gehört nie in das Repository, das Paket oder den Launcher.

## Grenzen

Die Adresse ist öffentlich: Jeder, der sie kennt, kann gültig aufgebaute Berichte einsenden. Begrenzt sind Größe (3 MB), Dateinamen und die Zahl je Minute. Missbrauch kann das Log-Repository füllen, aber nichts anderes erreichen.
