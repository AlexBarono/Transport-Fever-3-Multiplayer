# Roadmap für Transport Fever 3 Multiplayer

**25. Dezember 2026 · v74 (0.73.0) · Bridge v17**

[Funktionsübersicht](../README.md#was-schon-funktioniert) · [Projektaufbau und Quellcode](plan.md) · [Testberichte](README.md)

## Aktueller Stand

Ziel ist eine stabile Alpha für zwei Windows-PCs mit einer gemeinsamen Firma. Das [Windows-Paket](https://github.com/AlexBarono/Transport-Fever-3-Multiplayer/releases/tag/v73) ist veröffentlicht. Der wichtigste offene Nachweis ist eine längere Sitzung mit zwei unabhängigen Spielwelten.

| Bereich | Bereits geprüft | Noch zu klären |
| --- | --- | --- |
| [Haltestellen](v73-haltestellen.md) | Das Spiel bestätigte im lokalen Test sowohl den Bauauftrag aus dem v72-Absturz als auch einen Vergleichsauftrag. | Beide Baurichtungen, belegte Grundstücke und anschließende Linienänderungen auf zwei PCs. |
| [Updates](v66-launcher-updates.md) und [Freunde](v68-launcher-freunde.md) | Der v72-Updater fand und installierte v73. Alle 112 Dateien im Paketverzeichnis wurden gegen die Prüfsummenliste geprüft. Tests decken gespeicherte Einladungen ab. | Nach dem Update über einen gespeicherten Freund auf dem zweiten PC beitreten. |
| [Spielstart nach Steam-Updates](v71-steam-update.md) | Automatisches Laden und Wiederherstellung der Einrichtung wurden mit TF3-Build 40464 lokal geprüft. | Start und Neuabgleich auf beiden PCs zusammen prüfen. |
| [Zugkosten und Tempo](v70-fahrzeugkosten-tempo.md) | Automatische Tests und lokale Spieltests decken Zugersatz und Tempoanforderungen ab. | Tatsächlichen Zeitfortschritt und beide Konten über eine längere Sitzung vergleichen. |
| [Protokolle](v60-mitspieler-protokolle.md) | Der Gastgeber kann über Internet Protokolle des Mitspielers empfangen. | Alle Daten beider Rollen einer Sitzung gemeinsam exportieren. |

## Nächste Schritte in Reihenfolge

### 1. v73 auf zwei PCs gegenprüfen

- [x] [v73 lokal prüfen](v73-haltestellen.md) und das veröffentlichte Paket über den v72-Updater installieren.
- [ ] Auf beiden PCs v73 (0.72.1) und den TF3-Build festhalten. Über Internet mit temporärer IPv6 verbinden, einen frischen Gastgeberstand teilen und gemeinsam laden.
- [ ] Abwechselnd Pause, 1×, 2× und 4× wählen. Bei einer auf 2× begrenzten 4×-Vorgabe ausdrücklich 2× anklicken. Auch schnelle Wechsel sowie überlappende Menü- und Aktionspausen prüfen.
- [ ] In beiden Richtungen Straßen verlängern, doppelseitige Haltestellen bauen und eine Linie erstellen. Auf beiden Karten Haltestellen, Linienverlauf und Fahrzeugzuweisung vergleichen.
- [ ] Einen Zug kaufen, durch dasselbe Modell ersetzen, Wagen ergänzen und weiterverwenden. Vor und nach jeder Aktion die beiden Konten und Bestätigungen vergleichen.
- [ ] Mindestens 60 Minuten spielen. Tatsächlichen Zeitfortschritt, Fahrzeugbewegungen und Warteschlangen mit den Protokollen abgleichen.
- [ ] Vom Gastgeber aus neu abgleichen. Prüfen, dass ausstehende Aktionen nach dem Laden nicht erneut ausgeführt werden.
- [ ] Dauerhafte IPv6 von außen prüfen. Beide Launcher neu starten und über eine gespeicherte Einladung aus der Freundeliste wieder verbinden.

**Abschlusskriterium** ist ein Bericht mit den Protokollen beider Rollen. Er nennt Zeitpunkte, Aktionen und Ergebnisse. Nach der Übernahme einer Tempowahl darf keine ältere Vorgabe zurückkehren. Die gemeldete Leistungsgrenze gehört zum Vergleich.

### 2. Protokolle vollständig pro Sitzung sammeln

- [ ] Einen gemeinsamen Sitzungsordner für Gastgeber und Mitspieler anlegen, mit eindeutig getrennten Unterordnern für beide PCs.
- [ ] Eigene Spiel-, Bridge-, Launcher-, Status-, Internet- und Übertragungsprotokolle zusammen mit den bereits empfangenen Mitspielerprotokollen sichern.
- [ ] Paket-/Spielversion, Sitzungskennung, Zeitangaben und Hinweise auf fehlende oder gekürzte Dateien ergänzen; Einladungen und Zugangsschlüssel aussparen.
- [ ] Den Ordner im Launcher direkt öffnen und ein Diagnosepaket exportieren können.
- [ ] Festlegen, wie lange Sitzungen aufbewahrt werden und wie Größenbegrenzung und Protokollrotation sichtbar bleiben. VPN/LAN soll zumindest eine vollständige örtliche Ablage erhalten; die automatische Übernahme der Gegenseite ist dort gesondert umzusetzen.

**Erledigt, wenn:** Ein Diagnosepaket die Daten beider PCs aus derselben Internetsitzung enthält, ohne dass Dateien manuell in Steam-Verzeichnissen gesucht werden müssen. Fehlende Daten sind ausdrücklich gekennzeichnet.

### 3. Haltestellen und abhängige Linien zuverlässig nachbauen

- [x] Lippstadt-Aufnahme korrigieren: behaltene Anschlussknoten vor versetzten Segmentendpunkten verwenden; entfernte Knoten und native Ersatzpositionen weiter unterstützen. Regressionstests bestehen in v65.
- [ ] Lippstadt-Haltestelle und anschließende Linienänderung mit v73 in beiden Baurichtungen im echten Spiel bestätigen.
- [ ] Den Fall „Bus Lychen“ mit Haltestelle nahe einer Kreuzung erneut prüfen.
- [ ] Bei tatsächlich fehlenden Straßenknoten die Entwicklung der Stadtstraßen auf beiden PCs erfassen. Eine sichere Reparatur muss übereinstimmende Nachbarsegmente und native Aufteilungen belegen; die Suchentfernung nur zu vergrößern reicht nicht.
- [x] Die direkte Einzelabfrage bei fehlenden Grundstücksdaten entfernen und den aufgezeichneten v72-Bauauftrag im Spiel wiederholen. [Befund und Tests](v73-haltestellen.md).
- [ ] Den älteren Fall aus v71 mit einem passenden Straßenverlauf im Spiel wiederholen. Der aktuelle Teststand enthält den benötigten Abschnitt nicht mehr in dieser Form.
- [ ] Freie und besetzte Parzellen, beide Straßenseiten und Straßenumbauten unterscheiden; keine unkontrollierten Abrisse als Ersatzlösung verwenden.
- [ ] Abhängige Linien- und Fahrzeugaktionen bei fehlgeschlagenen Voraussetzungen gezielt zurückstellen oder verständlich ablehnen, statt eine Folge unklarer Zuordnungsfehler zu erzeugen.

**Erledigt, wenn:** Gültige Haltestellen und zugehörige Linien in beiden Baurichtungen funktionieren. Echte Konflikte werden auf beiden PCs nachvollziehbar gemeldet; es gibt weder Lua-Abstürze noch fälschliche Erfolgsbestätigungen.

### 4. Geldführung an gemeinsame Aktionen binden

- [ ] Käufe, Verkäufe, Baukosten, Kredite und Subventionen nach abgeschlossenen gemeinsamen Aktionen überprüfen.
- [ ] Den Abgleich bei versetzten Spieluhren und verspäteten Antworten absichern. Die v63-Sperre gegen ungeeignete Vergleichspunkte bleibt erhalten.
- [ ] Einen verlässlichen Abgleich nach gemeinsamen Aktionen ausarbeiten, damit dauerhaft unterschiedliche Messpunkte den Geldabgleich nicht unbegrenzt verhindern.
- [ ] Sofortige Aktionskosten von laufenden Simulationseinnahmen und nativen Kreditplänen unterscheiden. Bestätigungen müssen Doppelbuchungen ausschließen.

**Erledigt, wenn:** Nach derselben bestätigten Aktionsfolge der Geldabgleich nachvollziehbar zum Gastgeberkonto führt. Alte Vergleichspunkte dürfen Käufe weder zurückerstatten noch erneut abbuchen. Laufende wirtschaftliche Abweichungen bleiben getrennt messbar.

### 5. Große Karten, Weltvergleich und Dauerbetrieb prüfen

- [ ] Zeitkosten von Aktionsscans, Zustandskopien und Weltprüfungen messen; erst anhand dieser Messungen optimieren.
- [ ] Unlesbare Weltfelder und ausgeschöpfte Erfassungsbudgets untersuchen. Ein unvollständiger Vergleich darf nicht als Übereinstimmung gelten.
- [ ] Einen echten Dauerlauf von mindestens 60 Minuten mit Bauen, Fahrzeugen, hohen Tempowünschen und normalen Pausen protokollieren. Das ist ein Testziel, keine Zeitabschätzung für die Umsetzung.
- [ ] Warteschlangen, Speicherverbrauch, Protokollgröße, tatsächliches Spieltempo und Häufigkeit notwendiger Neuabgleiche auswerten.

**Erledigt, wenn:** Ein reproduzierbarer Bericht zu Belastung und Grenzen vorliegt und keine unerklärten dauerhaft wachsenden Warteschlangen bestehen. Verbleibende Leistungsgrenzen werden mit Messwerten beschrieben.

### 6. Verbindung und Wiederverbindung für den Alltag absichern

- [x] Updates im Launcher mit GitHub-Release und örtlichem ZIP-Import implementieren; Hintergrundjobs, Prüfsummen, Sicherung und Rücknahme automatisch prüfen (v66).
- [x] Erstes öffentliches Release bereitstellen und Download aus dem Launcher ohne GitHub-Anmeldung bestätigen (v66, alle 106 Dateien geprüft). [Ablauf](v66-launcher-updates.md).
- [x] Schlüssel und Zertifikat geschützt speichern; identischen Einladungslink nach Neustart eines eigenen Launcherprozesses per TLS prüfen (v65).
- [x] Routerfreigabe für temporäre und dauerhafte IPv6 mit passendem Absender, Verlängerung und Löschung am tatsächlichen Router prüfen (v65).
- [ ] Kurze Internetunterbrechungen, verlorene Diagnosedaten und Abbrüche der Spielstandübertragung im echten Zwei-PC-Lauf prüfen.
- [x] Noch verfügbare gespeicherte IPv6 und Internetport wiederherstellen; weggefallene gespeicherte Adressen sichtbar melden (v65).
- [ ] Einen beständigen Namen oder Vermittlungsdienst für Links bei geändertem Anbieterpräfix bzw. weggefallener temporärer IPv6 ausarbeiten. Wörtliche IP-Links können diese Adresswechsel bisher nicht überstehen.
- [ ] Wechsel zwischen Gastgeber, Beitreten und VPN/LAN sowie Schließen und Neustarten des Launchers prüfen.
- [ ] Verständliche Statusmeldungen und einen eindeutigen Weg zum erneuten Verbinden sicherstellen, ohne wiederholte automatische Einrichtungsversuche nach einem Fehler.

**Erledigt, wenn:** Nach einer Unterbrechung entweder eine bestätigte Wiederaufnahme oder eine klare Aufforderung zum erneuten Verbinden erfolgt. Spielaktionen dürfen dabei nicht doppelt ausgeführt werden.

## Danach: stabile Zwei-Spieler-Alpha

- [ ] Die oben bestätigten Ergebnisse und verbleibenden Grenzen in einer aktuellen Testmatrix festhalten.
- [ ] Ein aus dem geprüften Quellstand gebautes Paket auf beiden PCs verwenden; Installation, Aktualisierung und Entfernen erneut prüfen.
- [ ] Eine Alpha erst dann als stabil kennzeichnen, wenn die echten Zwei-PC-Nachweise vorliegen. Automatische Tests allein reichen dafür nicht aus.

## Spätere Erweiterungen

Mehr als zwei Spieler, getrennte Firmen, Chat, weitere Betriebssysteme und breitere Kompatibilität mit zusätzlichen Mods sind mögliche Ausbaustufen. Sie sind noch nicht begonnen oder terminlich zugesagt. Voraussetzung sind eine verlässliche Zwei-PC-Basis und eine gesonderte Prüfung der jeweiligen Architektur.

## Pflege der Roadmap

Nach jedem echten Testlauf werden Befund, verwendete Version und Protokollablage verlinkt. Ein Punkt wird erst abgehakt, wenn sein beschriebenes Ergebnis belegt ist. Neue Fehler bei Tempo, Geld oder Bauaktionen haben Vorrang vor zusätzlichen Funktionen.

Der [ursprüngliche Forschungsplan](plan-v31.md) bleibt als historische Dokumentation erhalten. Diese Datei ist die aktuelle Entwicklungsroadmap.
