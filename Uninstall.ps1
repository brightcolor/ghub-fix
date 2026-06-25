#Requires -RunAsAdministrator
<#
.SYNOPSIS
    Entfernt den automatischen G-HUB-Neustart vollstaendig.
#>

$ErrorActionPreference = 'SilentlyContinue'
$InstallDir = 'C:\ProgramData\GHUBNeustart'
$TaskName   = 'G HUB Neustart nach Ruhezustand'
$DesktopLnk = "$env:PUBLIC\Desktop\G HUB Neustart.lnk"

Write-Host ''
Write-Host '=================================================' -ForegroundColor Cyan
Write-Host '  G HUB Neustart - Deinstallation' -ForegroundColor Cyan
Write-Host '=================================================' -ForegroundColor Cyan
Write-Host ''

Write-Host '[1/3] Entferne geplante Aufgabe...' -ForegroundColor Yellow
schtasks /delete /tn "$TaskName" /f *> $null
Write-Host "    -> $TaskName entfernt" -ForegroundColor Gray

Write-Host '[2/3] Entferne Installationsordner...' -ForegroundColor Yellow
Remove-Item -Recurse -Force $InstallDir
Write-Host "    -> $InstallDir entfernt" -ForegroundColor Gray

Write-Host '[3/3] Entferne Desktop-Verknuepfung...' -ForegroundColor Yellow
Remove-Item -Force $DesktopLnk
Write-Host "    -> Verknuepfung entfernt" -ForegroundColor Gray

Write-Host ''
Write-Host '=================================================' -ForegroundColor Green
Write-Host '  Deinstallation abgeschlossen.' -ForegroundColor Green
Write-Host '=================================================' -ForegroundColor Green
Write-Host ''

Read-Host 'Druecke Enter zum Beenden'
