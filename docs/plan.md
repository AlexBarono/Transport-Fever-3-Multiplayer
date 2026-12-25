# Projektplan und Aufbau

**v75 (0.74.0) · Bridge v18 · 25. Dezember 2026**

Das erste Ziel ist eine verlässliche Sitzung für zwei Windows-PCs mit einer gemeinsamen Firma. Wer spielen möchte, findet die [Anleitung und Funktionsübersicht](../README.md) im Hauptverzeichnis. Die [Roadmap](roadmap.md) enthält die offenen Aufgaben mit Prüfkriterien. Der [Forschungsplan von v31](plan-v31.md) erklärt die frühen Entwurfsentscheidungen.

## So läuft eine Sitzung ab

```mermaid
flowchart LR
  subgraph H["PC 1 · Gastgeber"]
    LH["Launcher"] -->|Start| GH["TF3 mit Lua-Mod"]
    GH <-->|Aktionen und Ergebnisse| BH["Bridge"]
  end
  subgraph M["PC 2 · Mitspieler"]
    LM["Launcher"] -->|Start| GM["TF3 mit Lua-Mod"]
    GM <-->|Aktionen und Ergebnisse| BM["Bridge"]
  end
  LH -->|Spielstand| LM
  BH <-->|VPN oder Internet über die Launcher| BM
```

1. **Verbinden.** Beide Launcher prüfen Spielversion, Multiplayer-Paket und zusätzliche Mods. Der Mitspieler empfängt den Spielstand des Gastgebers. Die Übertragung prüft die Datei vor dem Start.
2. **Laden.** Die Launcher richten die Lua-Mod und die native Bridge ein und starten TF3 über Steam. Beide Spiele laden denselben Stand. Die Launcher bleiben geöffnet.
3. **Aktionen übertragen.** Die Mod beobachtet zum Beispiel einen Straßenbau. Die Bridge überträgt den Auftrag, und der andere PC sucht die entsprechenden Straßenknoten in seiner eigenen Welt. Lokale Objektkennungen können sich unterscheiden.
4. **Ergebnis prüfen.** Ein empfangener Auftrag kann beim Bauen scheitern. Die Mod wertet die Rückmeldung des Spiels aus. Bereits lokal ausgeführte Bauten dürfen nicht doppelt entstehen. Bestimmte Fahrzeugbefehle lassen sich vor der Ausführung zurückhalten und zeitlich koordinieren.
5. **Abweichungen behandeln.** Beide Simulationen laufen eigenständig. Der Weltvergleich meldet Unterschiede. Nur der Gastgeber stößt bei Bedarf den Neuabgleich mit einem frischen Spielstand an.

## Wo ändere ich was?

Die Lua-Dateien liegen unter [mods/mp_probe/content/mp_probe](../mods/mp_probe/content/mp_probe/). Die Tabelle nennt für jeden Bereich einen Einstieg und einen passenden Test.

| Aufgabe | Code | Prüfung |
| --- | --- | --- |
| Fenster und Bedienung | [launcher.ps1](../launcher/launcher.ps1) steuert den Ablauf, [view.ps1](../launcher/view.ps1) baut das Fenster auf | [Layout und Skalierung](../tests/run_launcher_view.ps1) |
| Freunde und Einladungen | [friends.ps1](../tools/friends.ps1), [internet.ps1](../tools/internet.ps1) | [Freunde](../tests/run_friends.ps1), [Internetstart](../tests/run_internet_launcher.ps1) |
| Sitzung und Spielstand | [lobby.ps1](../tools/lobby.ps1), [session.ps1](../tools/session.ps1), [save-transfer.ps1](../tools/save-transfer.ps1) | [Kompatibilität](../tests/run_session.ps1), [Übertragung](../tests/run_save_transfer.ps1) |
| Spielstart und Neuabgleich | [game-start.ps1](../tools/game-start.ps1), [game-autoload.lua](../tools/game-autoload.lua), [resync.ps1](../tools/resync.ps1) | [Spielstart](../tests/run_game_start.ps1) |
| Kommunikation mit TF3 | [bridge.c](../native/alut_proxy/bridge.c), [net.c](../native/alut_proxy/net.c), [transport.lua](../mods/mp_probe/content/mp_probe/transport.lua) | [Netzwerk](../tests/run_net.py), [Übergabe](../tests/run_handover.lua) |
| Bauauftrag nachspielen | [main.script.lua](../mods/mp_probe/content/mp_probe/main.script.lua), [world.lua](../mods/mp_probe/content/mp_probe/world.lua), [build.lua](../mods/mp_probe/content/mp_probe/build.lua) | [Straßenbau](../tests/run_build_regression.lua), [Haltestellen](../tests/run_street_stop.lua) |
| Linien und Fahrzeuge | [actions.lua](../mods/mp_probe/content/mp_probe/actions.lua), [line_identity.lua](../mods/mp_probe/content/mp_probe/line_identity.lua) | [Linien](../tests/run_line_identity.lua), [Fahrzeugabläufe](../tests/run_vehicle_session.lua) |
| Tempo und Reihenfolge | [sync.lua](../mods/mp_probe/content/mp_probe/sync.lua), [hold.lua](../mods/mp_probe/content/mp_probe/hold.lua), [timeline.lua](../mods/mp_probe/content/mp_probe/timeline.lua) | [Tempo](../tests/run_sync.lua), [Reihenfolge](../tests/run_timeline.lua) |
| Konto und Weltvergleich | [economy.lua](../mods/mp_probe/content/mp_probe/economy.lua), [fingerprint.lua](../mods/mp_probe/content/mp_probe/fingerprint.lua) | [Kosten](../tests/run_vehicle_finance.lua), [Weltvergleich](../tests/run_fingerprint.lua) |
| Pakete und Updates | [package.ps1](../tools/package.ps1), [update.ps1](../tools/update.ps1), [GitHub-Workflow](../.github/workflows/release.yml) | [Paketwechsel](../tests/run_update.ps1) |

## Erster Beitrag am Beispiel einer Haltestelle

Der [Fehler aus v72](v73-haltestellen.md) eignet sich zum Einstieg. Die [Aufzeichnung](../tests/fixtures/street-stop-v72.b5) enthält einen Bauauftrag. Der [Test](../tests/run_street_stop.lua) prüft, dass die Mod für eine Straße ohne Grundstückseintrag keine unsichere Einzelabfrage ausführt. Die zuständige Funktion heißt `build.prepare_stop_parcels`.

Öffne PowerShell im Projektstamm. Für diese Tests genügt Python mit Lupa.

```powershell
python -m pip install lupa==2.8
python tests/run_lua_suites.py --one 54 tests/run_street_stop.lua
python tests/run_lua_suites.py
```

Der letzte Befehl prüft alle Lua-Suiten mit Lua 5.4 und 5.2. Für Änderungen am Launcher oder an der Bridge stehen die [Windows- und C++-Befehle](../README.md#entwickeln-und-prüfen) bereit.

## Bis zur stabilen Alpha

| Schritt | Woran wir den Fortschritt erkennen |
| --- | --- |
| Aktuelles Paket auf zwei PCs prüfen | Beide Rollen führen die gleiche Testfolge aus. Ein Protokoll dokumentiert die Ergebnisse und Abweichungen. |
| Fehler reproduzierbar machen | Die Diagnose ordnet beide Seiten derselben Sitzung zu. Für wiederholbare Fehler gibt es kleine Testfälle ohne private Daten. |
| Bau, Geld und Verbindung absichern | Die offenen Fälle der [Roadmap](roadmap.md) sind im Spiel geprüft. Für längere Sitzungen liegen Messwerte vor. |

Bei einem Fehlerbericht helfen Paketversion, TF3-Build, Rolle, Verbindungsart, Uhrzeit, Schritte und das Ergebnis auf beiden PCs. Bitte Einladungen, Schlüssel, IP-Adressen und persönliche Pfade vor dem Hochladen entfernen.
