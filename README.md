# G HUB Fix — Automatischer Neustart nach dem Ruhezustand

Logitech G HUB startet nach dem Aufwachen aus dem Windows-Ruhezustand oft nicht mehr korrekt. Dieses Tool richtet eine geplante Aufgabe ein, die G HUB automatisch und ohne UAC-Abfrage neu startet, sobald der PC aufwacht.

## Was es macht

1. Beendet alle G-HUB-Prozesse sauber
2. Startet den `LGHUBUpdaterService`-Dienst neu
3. Startet `lghub_agent.exe` und wartet, bis Port 9010 lauscht
4. Öffnet erst dann die G-HUB-Oberfläche (`lghub.exe`) — vermeidet WebSocket-Fehler beim Start

## Installation

**Rechtsklick auf `Install.ps1` → "Als Administrator ausführen"**

Der Installer:
- Kopiert die Scripts nach `C:\ProgramData\GHUBNeustart\`
- Legt eine Desktop-Verknüpfung an (für manuellen Einsatz)
- Registriert eine geplante Aufgabe, die bei jedem Aufwachen aus dem Ruhezustand auslöst

## Manuell starten

Doppelklick auf die Desktop-Verknüpfung **"G HUB Neustart"** → UAC mit „Ja" bestätigen.

## Deinstallation

**Rechtsklick auf `Uninstall.ps1` → "Als Administrator ausführen"**

Entfernt die Aufgabe, den Installationsordner und die Desktop-Verknüpfung vollständig.

## Voraussetzungen

- Windows 10/11
- Logitech G HUB installiert in `C:\Program Files\LGHUB\`
- PowerShell 5.1 oder neuer

## Dateien

| Datei | Zweck |
|---|---|
| `Install.ps1` | Installer — einmalig als Admin ausführen |
| `Uninstall.ps1` | Deinstallation |
| `GHUB-Neustart.bat` | Neustart-Script (wird nach ProgramData kopiert) |
| `GHUB-Neustart-still.vbs` | Startet die .bat unsichtbar (für die Aufgabe) |
