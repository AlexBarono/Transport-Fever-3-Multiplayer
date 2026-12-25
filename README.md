# Transport Fever 3 Multiplayer

Zwei Spieler führen auf zwei Windows-PCs **eine gemeinsame Firma**. Der Gastgeber teilt einen Spielstand. Beide PCs simulieren die Karte lokal und tauschen Spielaktionen aus. Die Mod ist experimentell. Die Spielwelten können voneinander abweichen.

Aktueller Stand: **Probe v79 / DLL v18** · **Version 0.78.0** · [Windows-Paket auf GitHub](https://github.com/AlexBarono/Transport-Fever-3-Multiplayer/releases/tag/v79)

| Ich möchte … | Hier anfangen |
| --- | --- |
| Zum ersten Mal spielen | Auf beiden PCs dieselbe Release-ZIP entpacken und `Start.bat` öffnen. Dann [über Internet](#ohne-vpn-starten-v79) oder [über VPN/LAN](#starten-über-euer-gemeinsames-vpn) verbinden. |
| Die Mod aktualisieren | Spiel und Sitzung beenden. Im Launcher **Auf Updates prüfen** und **v79 installieren** wählen. |
| Am Code mitarbeiten | [Projektplan mit Architektur, Quelldateien und Tests](docs/plan.md) · [Entwicklungsumgebung](#entwickeln-und-prüfen) |
| Einen Fehler untersuchen | [Offene Aufgaben und Testfälle](docs/roadmap.md) · [Dokumentationsindex](docs/README.md) |

## Was schon funktioniert

| Bereich | Implementiert | Grenze |
| --- | --- | --- |
| Gemeinsamer Start | Einladungen, lokale Freundeliste, Spielstandübertragung, Versionsprüfung und automatisches Laden über Steam | Für direktes Internet muss der Gastgeber erreichbar sein. Ab v74 werden Spielstände im Internetmodus per TLS übertragen. |
| Bauen | Straßen, Gleise, Brücken, Tunnel, Haltestellen, Bahnhöfe, Depots und Abriss | Unterschiedliche Straßenverläufe oder belegte Flächen können den Nachbau verhindern. |
| Betrieb | Linien bearbeiten, Fahrzeuge kaufen, erneuern und zuweisen | Fehlende Haltestellen können abhängige Linien oder Zuweisungen blockieren. |
| Spielzeit und Firma | Pause, 1×, 2×, 4×, Menüpausen, Firmenname, Kredite, Subventionen und Geldabgleich | Das tatsächliche Tempo hängt von beiden PCs ab. Kontostände können zeitweise abweichen. |
| Diagnose und Wartung | Weltvergleich, manueller Neuabgleich durch den Gastgeber, Testlabor und Updates per GitHub oder ZIP | Ein vollständiger gemeinsamer Diagnoseexport fehlt noch. |

**Nächster Test** – Eine Stunde auf zwei unabhängigen PCs spielen und dabei Haltestellen, Zugkosten und Tempo auf beiden Seiten vergleichen. [Zur Roadmap](docs/roadmap.md)

## Neu in v79 (0.78.0)

Nach dem Laden bleibt das Spiel pausiert, bis beide PCs fertig sind. Die Weltprüfung vergleicht wieder Fahrzeuge, Fracht und Linien, und Updates bleiben im selben Ordner.

**Von v78 wechseln** – Auf beiden PCs das Spiel und die Sitzung beenden, im Launcher **Auf Updates prüfen** und **v79 installieren** wählen. Danach den Spielstand erneut teilen.

[Alle Änderungen](docs/v79-release.md)

## Neu in v78 (0.77.0)

Der schnellere PC wartet auf den anderen, damit Kredite und Käufe zur gleichen Spielzeit passieren. Neue Einstellungen regeln, wohin bei einem Desync gespeichert wird und was passiert, wenn der Mitspieler weg ist.

**Von v77 wechseln** – Auf beiden PCs das Spiel und die Sitzung beenden, im Launcher **Auf Updates prüfen** und **v78 installieren** wählen. Danach den Spielstand erneut teilen.

[Alle Änderungen](docs/v78-release.md)

## Neu in v74 (0.73.0)

Spielstände und Lobby-Befehle laufen im Internetmodus per TLS. Fremde UDP-Pakete können die Sitzung des Gastgebers nicht mehr belegen oder sperren. Mit Zustimmung sendet der Launcher Fehlerberichte.

**Von v73 wechseln** – Auf beiden PCs das Spiel und die Sitzung beenden, im Launcher **Auf Updates prüfen** und **v74 installieren** wählen. Danach den Spielstand erneut teilen.

[Alle Änderungen](docs/v74-release.md)

## Neu in v77 (0.76.0)

Haltestellen ganz am Ende eines Straßenstücks kommen jetzt beim Mitspieler an, und das Testlabor protokolliert wie eine echte Runde.

**Von v76 wechseln** – Auf beiden PCs das Spiel und die Sitzung beenden, im Launcher **Auf Updates prüfen** und **v77 installieren** wählen. Danach den Spielstand erneut teilen.

[Alle Änderungen](docs/v77-release.md)

## Neu in v76 (0.75.0)

Die Mod kontrolliert nachgebaute Straßen und Gleise und meldet, wenn das Ergebnis abweicht.

**Von v75 wechseln** – Auf beiden PCs das Spiel und die Sitzung beenden, im Launcher **Auf Updates prüfen** und **v76 installieren** wählen. Danach den Spielstand erneut teilen.

[Alle Änderungen](docs/v76-release.md)

## Neu in v75 (0.74.0)

Ein Tab **Einstellungen**, wahlweise automatischer Spielstart und Desync-Schutz, und ein Geld-Protokoll zur Fehlersuche.

**Von v74 wechseln** – Auf beiden PCs das Spiel und die Sitzung beenden, im Launcher **Auf Updates prüfen** und **v75 installieren** wählen. Danach den Spielstand erneut teilen.

[Alle Änderungen](docs/v75-release.md)

## Autostart und Desync-Schutz (ab v75)

Die Schalter stehen im Tab **Einstellungen**. Dort gibt es außerdem: Launcher beim Spielstart minimieren, Ton bei Ereignissen, Fenstergröße und -position, Nachfrage vor dem Beenden von TF3, alte Protokolle und Desync-Stände aufräumen, Updatesuche beim Start und Fehlerberichte. Diese beiden sind anfangs aus:

- **Spiel automatisch starten:** Beim Gastgeber starten beide Spiele, sobald der Mitspieler den Spielstand hat.
- **Desync-Schutz:** Bei einer abgelehnten Aktion, abweichenden Krediten oder stehendem Zeitplan speichern beide Spiele, der Launcher legt eine Kopie `TF3MP-Desync-<Zeit>` an und beendet TF3. Andere Weltabweichungen laufen weiter. Ohne fertigen Spielstand bleibt TF3 offen.

## Fehlerberichte (ab v74)

Mit deiner Zustimmung sendet der Launcher nach einer Mehrspieler-Runde gekürzte Spiel-, Bridge-, Launcher- und Verbindungsprotokolle an ein privates Repository der Entwickler. Windows-Name, PC-Name, IP-Adressen, Steam-ID, E-Mail-Adressen und Einladungen werden vorher entfernt; Spielstandnamen und eingegebener Text können enthalten bleiben. Abschalten: **Einstellungen → Fehlerberichte senden**. [Technik und Einrichtung](server/log-intake/README.md).

## Neu in v73 (0.72.1)

Beim Übernehmen von Haltestellen konnte das Spiel abstürzen, wenn für die Straße keine Grundstücksdaten vorlagen. Die Mod überlässt die Prüfung jetzt dem Spiel, wenn der Bauauftrag keine Vorschau bietet. Im Fenstertitel und in der Seitenleiste stehen die Paketnummer und die Versionsnummer nebeneinander.

**Von v72 wechseln** – Auf beiden PCs das Spiel und die Sitzung beenden, im Launcher **Auf Updates prüfen** und **v73 installieren** wählen. Nach dem Neustart steht **v73 (0.72.1)** im Fenstertitel. Gespeicherte Freunde bleiben im selben Windows-Konto erhalten.

[Spieltest und Grenzen der Korrektur](docs/v73-haltestellen.md)

<details>
<summary>Frühere Änderungen von v63 bis v72</summary>

## Neu in v72

Der Fenstertitel zeigt die installierte Version. Auf der Schaltfläche zum Aktualisieren steht die angebotene Version. Die Prüfung ruft die aktuelle Release-Information mit einer eigenen Anfrage ab, damit eine ältere Weiterleitung nicht erneut aus dem Cache kommt.

**Von v71 auf v72 wechseln** – Spiel und gemeinsame Sitzung beenden, im Launcher **Auf Updates prüfen** und dann **Update installieren** wählen. Nach dem Neustart steht **Multiplayer v72** im Fenstertitel. Gespeicherte Freunde bleiben im selben Windows-Konto erhalten.

## Neu in v71

Der Launcher prüft beim Öffnen des Windows-Pakets im Hintergrund auf neue Versionen. Bei einem Treffer genügt **Update installieren**. Freunde und Einladungen bleiben im selben Windows-Konto erhalten. Eine Verknüpfung zu `Start.bat` funktioniert nach dem Update weiter, weil der Paketpfad gleich bleibt.

Nach einem Steam-Update das Spiel schließen und mit dem Launcher eine frische gemeinsame Sitzung vorbereiten. Beim Einrichten übernimmt der Launcher die neue signierte Original-DLL und baut die Menüergänzung aus dem aktuellen Spielarchiv neu auf. Das gemeinsame Spiel startet nach dem Laden automatisch. Bei unbekannten DLLs oder fremden Menüänderungen bricht die Einrichtung ab.

[Testergebnisse für TF3-Build 40464 und Grenzen des lokalen Tests](docs/v71-steam-update.md)

## Neu in v70

- **Zugersatz mit nativen Kaufdaten:** Neue Teile erhalten den Kaufzeitpunkt des empfangenden Spiels. Weiterverwendete Wagen behalten ihren dortigen Kaufzeitpunkt und Wartungszustand. Auch eine Erneuerung mit demselben Modell wird erkannt. TF3 führt die Geldbuchung aus; Kontostände vorher/nachher werden protokolliert.
- **4× wird als 4× an beide Spiele gesendet.** Die Mod senkt diese Vorgabe nicht mehr zusätzlich auf die geschätzten 2×/3× eines PCs. Pause, 1× und 2× bleiben ausdrücklich übertragene Einstellungen. Die tatsächliche Rechenleistung kann den Zeitfortschritt weiterhin begrenzen.
- **Auswahl bleibt bei verzögerten Rückmeldungen markiert.** Die normale Oberfläche zeigt die gemeinsame Auswahl; automatische Menü-/Aktionspausen bleiben wirksam.
- **Bauablehnungen nennen den Spielgrund:** Beispielsweise „Kollision“ bei den untersuchten Lager-/Bahnhofsumbauten. Bestehende Kollisionen und fehlende Wege erfordern weiterhin einen passenden Kartenstand.
- **20 Lua-Suiten, 658 Prüfungen je Laufzeit:** Zusätzliche Kauf-/Erneuerungsfälle, doppelte Rückmeldungen sowie native Tempoauswahl mit verzögertem Bridge-Echo und geprüftem Simulationszeitfortschritt. [Befunde und Grenzen](docs/v70-fahrzeugkosten-tempo.md).

## Neu in v69

- **Pause, 1×, 2× und 4× werden ausdrücklich übertragen.** Damit wird ein Klick auf 2× auch erkannt, wenn die Simulation bei gewählten 4× bereits auf 2× begrenzt ist. Verspätete native Rückmeldungen überschreiben eine neuere Auswahl nicht mehr.
- **3× bleibt ein interner Leistungswert.** Eine Wiederaufnahme mit diesem Wert wird als gewünschte 4× behandelt; das Spieltempo bleibt durch beide PCs begrenzt.
- **Robustere Anschlussknoten-Suche:** Ein unvollständiger Straßenindex wird bei Bedarf einmal durch lesbare Knoten ergänzt. Eindeutig bestätigte Segmentendpunkte können eine fehlgeschlagene Einzelsuche ersetzen. Ungültige Positionen legen nicht mehr die gesamte Suche lahm.
- **Mehr Tests:** 19 Lua-Suiten unter zwei Lua-Versionen, die beiden aufgezeichneten Straßenaktionen, 16.000 GUI-Schritte und 10.000 Aktionsabschlüsse sind jetzt Teil der Releaseprüfung.
- Bereits fehlende Straßen werden nicht nachträglich erraten. Für einen auseinanderlaufenden Stand einmal den gewünschten gemeinsamen Spielstand teilen oder ausdrücklich neu abgleichen. [Befunde, Prüfungen und Grenzen](docs/v69-tempo-stabilitaet.md).

## Launcher aus v68

- **Maximieren und F11** funktionieren wieder. Das Fenster ist frei vergrößerbar; kleinere Fenster lassen sich scrollen.
- **Neue Oberfläche nach Microsoft Fluent 2:** klare Navigation, mehr Abstand und lesbare Schaltflächen. Der Updateknopf wird nicht mehr überdeckt. Während der Internet-Einrichtung zeigt die Einladung einen Ladekreis mit verständlichem Status.
- **Freunde:** Namen und vollständige Einladung einmal speichern. Später unter **Freunde** den Namen anklicken oder unter **Beitreten** auswählen; die Einladung wird eingesetzt und die Verbindung startet automatisch. Über **…** am Namen lassen sich Einträge bearbeiten. Die Liste bleibt bei Updates erhalten.
- **Anleitung:** Gastgeber, Beitreten, Freunde, Updates und Fehlersuche direkt im Launcher nachlesen.
- [Bedienung, Designquellen und Tests](docs/v68-launcher-freunde.md). Bei geänderter Internetadresse des Gastgebers muss der gespeicherte Link weiterhin aktualisiert werden.

## Updates seit v66

- **Updates direkt im Launcher** funktionieren ab v66 über **Auf Updates prüfen** und **Update installieren**. Ab v71 läuft die erste Prüfung automatisch. Der Launcher lädt das GitHub-Release, prüft es und startet nach dem Paketwechsel neu.
- **Update aus ZIP** funktioniert zusätzlich ohne GitHub-Anmeldung. ZIP auswählen, prüfen lassen und **Update installieren** klicken.
- Das Update ersetzt die Dateien im vorhandenen Ordner; eigene Dateien bleiben liegen. Der vorherige Stand wird unter `%LOCALAPPDATA%\TF3MP\Updates\backup` gesichert. Die gespeicherte Interneteinladung bleibt bestehen. Zum Installieren das Spiel und die gemeinsame Sitzung vorher beenden; beide PCs aktualisieren.
- Für Online-Downloads muss das Repository öffentlich sein und ein veröffentlichtes Release mit `update.json` und dem Windows-Paket enthalten. Der mitgelieferte GitHub-Workflow erstellt diese Dateien bei einem Versionstag automatisch. [Bedienung, Veröffentlichung und Tests](docs/v66-launcher-updates.md).

## Korrekturen aus v65

- **4× bleibt ausgewählt**, wenn TF3 das tatsächliche Tempo auf beispielsweise 3× begrenzt. Die native Oberfläche hatte dann keinen passenden Knopf und zeigte keine Auswahl. Die Leistungsgrenze bleibt wirksam.
- **Dauerhafte IPv6:** Die Routerfreigabe wird mit der ausgewählten IPv6 als Absender angefordert. Damit akzeptiert der hier getestete Router auch die zuvor mit Fehler 606 abgewiesene dauerhafte Adresse. Verlängerung und Schließen sind ebenfalls geprüft.
- **Einladungen bleiben nach Launcher-Neustarts gültig**, solange öffentliche Adresse und Port gleich bleiben. Der Launcher speichert Schlüssel und Zertifikat mit Windows-Benutzerschutz und verwendet die letzte noch verfügbare Adresse wieder. Beim Umstieg von v64 einmal die neue v65-Einladung teilen. Ändert sich die Internetadresse, muss der Link weiterhin aktualisiert werden.
- **Weniger fehlgeschlagene Haltestellenaktionen:** Beim Ersetzen einer Straße werden die tatsächlichen Anschlussknoten übertragen. Versetzte Segmentendpunkte hatten im letzten Lauf zwei Baufehler und anschließend fehlende Linienhalte verursacht.
- [Protokollbefunde, Tests und verbleibende Grenzen](docs/v65-tempo-ipv6-einladung.md). Bereits auseinanderlaufende Karten einmal über den Gastgeber **Neu abgleichen**.

## Korrekturen aus v64

- **Internetverbindung automatisch öffnen:** Beim Gastgeber startet „Internet ohne VPN“ nach Auswahl der Adresse automatisch. Eine verfügbare **temporäre IPv6-Adresse** ist vorausgewählt; ohne diese wird eine dauerhafte öffentliche IPv6 verwendet.
- Der Knopf **IPv4 automatisch** entfällt. **Einladung kopieren** ist direkt erreichbar; **Erneut verbinden** wiederholt einen fehlgeschlagenen Versuch. Laufende Verbindungen behalten ihre Einladung.
- Die Korrekturen für Spieltempo, Geld und Haltestellen aus v63 sind enthalten. [Internetstart und Prüfung](docs/v64-internetstart.md).

## Korrekturen aus v63

- **Tempoänderungen werden nicht mehr vom alten TF3-Tempo überschrieben:** Die gemeinsame Mod-Steuerung übernimmt die Leistungsgrenze. TF3s zusätzliche Wiederholung eines gedrosselten 4×-Befehls wird in der normalen Spieloberfläche unterdrückt. Pause und 1×/2× können dadurch auch beim Mitspieler wirksam bleiben.
- **Tatsächliches Tempo wird gemessen:** Das Protokoll zeigt zusätzlich, wie viel Simulationszeit tatsächlich pro Sekunde vergeht. Eine angezeigte 4×-Vorgabe garantiert auf einer großen Karte weiterhin keine vierfache Rechenleistung.
- **Geldabgleich:** Unterschiedliche oder noch laufende Spieleraktionen blockieren eine Buchung aus alten Vergleichspunkten. Vor der Buchung wird erneut geprüft, ob inzwischen weitere gemeinsame Aktionen oder Geldkorrekturen erfolgt sind.
- **Haltestellen:** Ein nicht auslesbarer nativer Baubefehl verursacht keinen Lua-Fehler mehr; TF3 prüft den ursprünglichen Bau. Bereits unterschiedliche Parzellen und fehlende Haltestellen können weiterhin einen bewussten Neuabgleich erfordern.
- Beide PCs aktualisieren. [Befunde vom 20. Oktober, Grenzen und Zwei-PC-Test](docs/v63-tempo-geld.md).

</details>

[Ältere Änderungen bis v61](docs/versionsverlauf.md) · [v62 und weitere Testberichte](docs/README.md)

## Ohne VPN starten (v79)

1. Beide verwenden dasselbe v79-Windows-Paket und öffnen `Start.bat`.
2. Gastgeber: **Internet ohne VPN** öffnen. Beim ersten Start ist eine temporäre öffentliche IPv6 vorausgewählt, sofern verfügbar. Später wird die letzte noch verfügbare Adresse mit ihrem Internetport wiederhergestellt; die Verbindung öffnet automatisch. Bei Bedarf eine andere Adresse auswählen. Der öffentliche Internetport ist standardmäßig **TCP 47801**.
3. Der Launcher prüft die Windows-Regel und fordert die Routerfreigabe an. Falls Windows Administratorrechte verlangt, bestätigen. **Einladung kopieren** und nur dem Mitspieler geben. Bei gleicher öffentlicher Adresse und gleichem Port gilt sie auch nach Neustarts weiter. Routerfehler stehen im Protokoll. Bei IPv6 müssen beide Anschlüsse IPv6 unterstützen; bei IPv4 kann CGNAT/DS-Lite eine direkte Freigabe verhindern.
4. Mitspieler: **Beitreten**, die vollständige Einladung einfügen. Der Launcher verbindet sich automatisch. **Löschen** leert das Feld und beendet eine noch wartende Verbindung.
5. Erst sobald der andere Launcher verbunden ist, erscheinen beim Gastgeber Spielstandliste und **Spielstand bereitstellen**. Einen Stand auswählen und bereitstellen. Der Mitspieler empfängt und prüft ihn automatisch; alte gleichnamige Dateien bleiben als `.bak` erhalten. Ein noch laufendes TF3 wird für die neue Sitzung beendet.
6. Nach bestätigtem Empfang und Einrichtung wird **Spiel für beide starten** grün. Beide Spiele starten über Steam und laden den gemeinsamen Stand automatisch, einschließlich Aktivierung der Multiplayer-Mod. Ein bereits laufendes TF3 wird vorher geschlossen. Beide Launcher bleiben geöffnet.

Der Internetweg benötigt keinen Vermittlungsserver. Er ersetzt jedoch keine fehlende Erreichbarkeit. Steam-Relays sind hier nicht integriert. Spielaktionen, Spielstände und Lobby-Befehle laufen TLS-verschlüsselt über denselben öffentlichen TCP-Port. Beide PCs brauchen denselben Launcher-Stand. [Internettransport](docs/v49-internet.md).

## Starten über euer gemeinsames VPN

1. Dasselbe v79-Windows-Paket auf beiden PCs öffnen und das VPN verbinden.
2. Gastgeber: **VPN / LAN**, passende Adresse auswählen, **Adresse kopieren**. Der Wartekanal öffnet automatisch. Für VPN/LAN gilt weiter **TCP + UDP 47800**; eine Routerfreigabe ist dafür nicht nötig.
3. Mitspieler: **Beitreten**, Adresse einfügen (z. B. `100.80.12.4:47800`). Sobald verbunden, wählt und teilt der Gastgeber den Spielstand direkt im Hauptfenster. Beide brauchen dieselbe Paketversion und passende zusätzliche Mods.
4. Der Gastgeber klickt den grünen Knopf **Spiel für beide starten**. Beide Spiele laden den geteilten Stand automatisch. Sobald beide Karten bereit sind, gemeinsam fortsetzen und bauen.
5. **Beide Launcher bleiben offen.** Wichtige Verbindungs-, Übertragungs- und Aktionsfehler erscheinen unter **Sitzung & Protokoll**. Gelbe Weltabweichungen erzwingen keinen Neuabgleich. **Neu abgleichen** gibt es nur beim Gastgeber und lädt seinen frischen Stand bei beiden im offenen Spiel.

Für das automatische Laden wird genau eine Ressource des TF3-Hauptmenüs über die Ressourcenliste ergänzt; das große Spielarchiv bleibt unverändert. Die originale Liste wird gesichert und beim **Mod entfernen** wiederhergestellt. Nach Steam-Updates gegebenenfalls die Mod entfernen und neu einrichten. [Technik, Grenzen und Testplan](docs/v53-launcher-start.md).

**Nur Einstellungen speichern** und **Am selben Ort nachbauen** stehen im Testlabor. Der erste Knopf installiert Mod/Bridge und schreibt die Einstellungen, ohne Steam zu öffnen. Der zweite spielt eine aufgezeichnete Baufolge im Test *Gleiche Stelle* nach dem Neuladen am ursprünglichen Ort ab. Im normalen Gastgeber-/Mitspielerablauf werden diese Werkzeuge nicht benötigt.

## Paket erstellen

Das portable Windows-Paket wird aus dem Repository gebaut:

Nach einem frischen Git-Checkout zuerst die native DLL wie unter **Entwickeln und prüfen** bauen und nach `launcher/bin/alut.dll` übernehmen. Der Paketbau vergleicht beide Dateien; sie müssen übereinstimmen.

```powershell
powershell -NoProfile -File tools/package.ps1
```

Ausgabe: `release/TF3-Multiplayer-v79-Windows.zip` sowie die zugehörige `.update.json` mit Version, Größe und Prüfsumme. Die ZIP enthält außerdem eine vollständige Dateiliste mit Prüfsummen. Ein vorhandenes Paket lässt sich mit `-Force` ersetzen. Der Paketbau prüft Versionen, Moddateien und die mitgelieferte DLL; er verändert keine Spielinstallation. Die ZIP-Dateien werden lokal erzeugt und sind nicht im Git-Repository enthalten.

## Tests auf einem PC

Im **Testlabor** bleiben Allein-Test (100 m daneben), Gleiche-Stelle-Test nach Neuladen und simulierter Gastgeber verfügbar. Diese Tests ersetzen einen echten Zwei-PC-Test über Internet oder VPN nicht. Sie werden wie eine Runde zu zweit protokolliert; mit Zustimmung wird auch ein Fehlerbericht gesendet, im Log-Repo unter einer Sitzung, die mit `7e57` beginnt (1 Allein-Test, 2 Gleiche Stelle, 3 simulierter Gastgeber).

Beim simulierten Gastgeber zeigt **Details prüfen** bestätigte, offene und nicht prüfbare Testteile, einschließlich fehlender Weltmessungen. Aufgezeichnete Aktionen gelten erst nach bestätigtem Nachbau als geprüft. Frühere Protokolle bleiben beim Neustart erhalten; ein hängender Nachbau endet nach 180 Sekunden ohne Fortschritt. Siehe [Testlabor-Auswertung und Ablauf](docs/testlabor-auswertung.md).

## Entwickeln und prüfen

Offline-Tests mit Lua oder Python/lupa:

```powershell
python -m pip install lupa==2.8
python tests/run_lua_suites.py
python tools/run_lua.py tests/run_tests.lua
python tools/run_lua.py tests/run_actions.lua
python tools/run_lua.py tests/run_sync.lua
python tools/run_lua.py tests/run_transport.lua
python tools/run_lua.py tests/run_fingerprint.lua
python tests/run_fake_partner.py
powershell -NoProfile -ExecutionPolicy Bypass -File tests/run_launcher.ps1
powershell -NoProfile -ExecutionPolicy Bypass -STA -File tests/run_launcher_view.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File tests/run_friends.ps1
powershell -NoProfile -ExecutionPolicy Bypass -STA -File tests/run_friends_ui.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File tests/run_lobby.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File tests/run_game_start.ps1
python tools/run_lua.py tests/run_autoload.lua
python tests/run_launch_request.py
powershell -NoProfile -ExecutionPolicy Bypass -File tests/run_save_transfer.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File tests/run_session.ps1
```

Native DLL und Netzwerktests bauen (Visual Studio C++ x64):

```powershell
cmd /c native\alut_proxy\build.bat
Copy-Item native\alut_proxy\build\alut.dll launcher\bin\alut.dll
cmd /c tests\build_net_tests.bat
python tests/run_net.py
```

Der Launcher enthält die fertig gebaute DLL in `launcher/bin/alut.dll`; zum Einrichten ist Visual Studio nicht nötig.

`main` enthält den aktuellen gemeinsamen Stand; `probe-v2` bleibt als Arbeitszweig erhalten. Frühere Arbeitszweige sind unter Tags mit dem Präfix `archive/` gesichert. Die ursprünglichen Diagnoseprotokolle bleiben im [Protokollarchiv](logs/README.md) zugänglich.

Dieses Projekt ist nicht mit Urban Games oder Paradox Interactive verbunden.
