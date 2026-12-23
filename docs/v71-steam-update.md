# v71 – Steam-Update und lokaler Spieltest

Am 23. Dezember 2026 wurde Probe v71 mit Bridge v16 unter Windows gegen TF3-Build 40464 (Steam-Build 27439096) geprüft. Beide Spieler müssen den gleichen Spiel- und Paketstand verwenden und nach dem Update den Spielstand erneut teilen.

## Reparatur im Launcher

Der Launcher erkennt die unterschiedlichen DLL-Prüfsummen der bisherigen Windows-Pakete und merkt sich die Prüfsumme der jeweils installierten Bridge. Beim Wechsel der Bridge bleibt das signierte Spieloriginal erhalten. Der Launcher prüft beim Start im Hintergrund auf GitHub-Releases. Erst ein Klick startet die Installation. Die verschlüsselte Freundesliste unter `%LOCALAPPDATA%\TF3MP\Friends\friends.dat` bleibt beim Ordnerwechsel erhalten und gehört zum jeweiligen Windows-Konto.

Steam hatte die Originaldateien `alut.dll` und `base/_content.json` erneuert. Alte Sicherungen und lose Menüdateien der Mod waren erhalten geblieben. Beim Einrichten prüft der Launcher die Signaturen der Audio-DLLs und übernimmt die aktuelle Originaldatei als Sicherung. Bei der Entfernung bleibt ein bereits von Steam wiederhergestelltes Original erhalten.

Bei geändertem Ressourcenindex prüft der Launcher die bisherigen Moddateien, den Menüeintrag und die Einfügestelle im aktuellen Archiv. Er bereitet die Dateien separat vor und ersetzt den Index zuletzt. Das Archiv bleibt unverändert. Unbekannte DLLs, fremde Menüänderungen und nicht unterstützte Menüstrukturen stoppen die jeweilige Einrichtung. Der automatische Start fordert keine zweite Bestätigung auf der Fortschrittsseite mehr an.

Mit Kopien der echten Dezember-Dateien und der alten Installation wurden Einrichtung, Wiederholung und Entfernung geprüft. Das neue Original und der neue Index waren danach bytegleich mit den Steam-Dateien.

## Messungen

Eine echte TF3-Instanz lief als Client. Ein separater lokaler Hostprozess nutzte die native Test-DLL mit dem Netzwerk- und Bridge-Code sowie die Lua-Module der Mod. Er sendete Befehle über UDP an das Spiel. Zwei gleichzeitige TF3-Prozesse auf diesem Steam-Profil würden dieselbe `stdout.txt` für die Bridge verwenden. Der Host simulierte keine zweite Wirtschaft.

Der Client übernahm Pause, 1×, 2×, 4×, 1× und Pause. Die Spieluhr blieb nach der letzten Pause stehen. Die Messfenster von je zehn Sekunden ergaben 0,98×, 1,83× und 2,40×. Bei erneuter 1×-Auswahl wurden über 10,2 Sekunden 1,00× gemessen.

Für den Zugtest wurde derselbe kopierte Spielstand zweimal neu geladen. Im ersten Durchlauf protokollierte eine temporäre Diagnose im Client die Konfiguration eines vorhandenen Zuges. Im zweiten Durchlauf kam die unveränderte Paketmod zum Einsatz. Der Host sendete in beiden Läufen dieselben drei Fahrzeugaktionen direkt über die geordnete Bridge. Alle sechs Ausführungen erhielten eine OK-Bestätigung. TF3 buchte folgende Beträge.

| Aktion | Lauf 1 | Lauf 2 |
| --- | ---: | ---: |
| LNER Class A4 mit sieben Wagen kaufen | −11.860.686 | −11.860.686 |
| Gleiche Modelle erneuern | −7.066 | −6.922 |
| Bestehende Teile behalten und einen Wagen ergänzen | −562.536 | −562.536 |
| Kontostand nach dem Umbau | 102.644.205 | 102.644.349 |

Beim Erneuern lagen die zuletzt gemeldeten Spielzeiten bei 54.117.400 und 54.117.200 ms. Die Ursache der Differenz von 144 bleibt zu prüfen. Für den nächsten Gegentest Kaufalter, Restwert und Buchungen bei identischer Spielzeit vergleichen. Der Lauf prüfte den Empfang und die nativen Buchungen. Die Erfassung durch einen zweiten Spieler, zwei unabhängige Konten, Menüpausen und der einstündige Dauerlauf bleiben offen.

## Automatische Prüfungen

Die Tests in `tests/run_game_start.ps1` decken auch aktualisierte Originale, wiederholte Installation, Schutz fremder Dateien und Entfernung ab. 31 Startprüfungen, 71 Launcher- und Protokollprüfungen, fünf native Startanforderungen, der native Zwei-Prozess-Test und je 20 Lua-Suiten unter Lua 5.2 und 5.4 bestanden. Der Update-Test vergleicht den verschlüsselten Datenbestand und die lesbaren Freundeseinträge nach dem Versionswechsel.
