# v73 (0.72.1) – Haltestellen ohne Grundstücksdaten

**25. Dezember 2026 · TF3-Build 40464 · Windows**

## Befund

Zwei Abstürze unter v71 und v72 endeten beim Übernehmen einer doppelseitigen Straßenhaltestelle. Beide Speicherabbilder zeigen denselben ungültigen Speicherzugriff im Spiel. Für den betroffenen Straßenabschnitt aus v72 fehlte im Testspielstand ein Grundstückseintrag. Die zuvor erfolgreiche Vergleichsstraße hatte einen Eintrag.

## Änderung

[build.prepare_stop_parcels](../mods/mp_probe/content/mp_probe/build.lua) prüft zuerst, ob der Spielbefehl eine Vorschau bereitstellt. Fehlt sie, prüft das Spiel den unveränderten Bauauftrag selbst. Bei zugänglicher Vorschau liest die Mod die Zuordnung über `getSegment2ParcelData()`. Für eine Straße ohne Eintrag entfällt die direkte Abfrage über `getParcelData`. Lua kann einen nativen Speicherzugriffsfehler nicht mit `pcall` abfangen.

## Testergebnis

| Prüfung | Ergebnis |
| --- | --- |
| [Auftrag aus v72](../tests/fixtures/street-stop-v72.b5) auf einer Spielstandkopie mit lokalem Testpartner | Das Spiel bestätigte den Bau und beide Knotenkonfigurationen. Der Absturz blieb aus. |
| Vergleichsstraße mit Grundstückseintrag | Auch dieser Bau wurde bestätigt. |
| [Auftrag aus v71](../tests/fixtures/street-stop-v71.b5) | Automatisch geprüft. Im Spiel fehlte der passende Straßenabschnitt, daher konnte der Auftrag dort nicht ausgeführt werden. |
| [Haltestellentests](../tests/run_street_stop.lua) | 15 Tests pro Laufzeit bestanden. Alle 20 Lua-Suiten liefen unter Lua 5.4 und 5.2 fehlerfrei durch. |
| [GitHub-Release](https://github.com/AlexBarono/Transport-Fever-3-Multiplayer/actions/runs/51689737845) | Automatisierte Prüfungen und Veröffentlichung erfolgreich. Das Update von v72 auf v73 wurde lokal installiert und geprüft. |

Der Spieltest verwendete ein echtes Spiel mit einem simulierten Netzwerkpartner auf demselben PC. Die [Roadmap](roadmap.md) führt die Prüfungen mit zwei unabhängigen Spielen und belegten Grundstücken gesondert auf.
