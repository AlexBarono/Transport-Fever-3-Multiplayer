@echo off
rem Wiederholt die gesicherte Bauaufnahme, ohne die Aktionen neu aufnehmen zu muessen.
rem PowerShell startet ohne Fenster. "conhost --headless" ist noetig, weil Windows Terminal -WindowStyle Hidden ignoriert. Fehler zeigt der Launcher selbst an.
start "" "%SystemRoot%\System32\conhost.exe" --headless powershell -NoProfile -ExecutionPolicy Bypass -STA -WindowStyle Hidden -File "%~dp0launcher\launcher.ps1" -ReplayLog "%~dp0tests\fixtures\run29-replay.log"
