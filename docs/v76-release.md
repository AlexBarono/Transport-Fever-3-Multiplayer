**Neu in v76 (0.75.0)**

- **Nachbau-Kontrolle für Straßen und Gleise:** Nach jedem nachgebauten Bau prüft die Mod, ob jedes neue Stück genau einmal da und das ersetzte alte weg ist.
- **Bei einer Abweichung** meldet der Launcher eine fehlgeschlagene Aktion mit Position. Die Sitzung läuft weiter. Im Spielprotokoll steht `replay check MISMATCH`.
- Bauten mit Gebäuden (Depots, Bahnhöfe) werden nicht geprüft.

- **Start ohne Konsolenfenster:** `Start.bat` startet PowerShell über `conhost --headless`, weil Windows Terminal das Fenster sonst offen ließ.

Die Kontrolle behebt die Abweichung nicht, sie zeigt, wo sie entsteht.

**Beide PCs brauchen v76.** Spiel und Sitzung beenden und im Launcher nach Updates suchen. Danach den Spielstand erneut teilen.

Automatisch getestet. Ein Spieltest auf zwei PCs steht noch aus.
