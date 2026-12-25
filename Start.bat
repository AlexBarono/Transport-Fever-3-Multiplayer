@echo off
rem Startet die Oberflaeche zum Einrichten des Multiplayer-Tests (Doppelklick).
rem PowerShell startet ohne Fenster. "conhost --headless" ist noetig, weil Windows Terminal -WindowStyle Hidden ignoriert. Fehler zeigt der Launcher selbst an.
start "" "%SystemRoot%\System32\conhost.exe" --headless powershell -NoProfile -ExecutionPolicy Bypass -STA -WindowStyle Hidden -File "%~dp0launcher\launcher.ps1"
