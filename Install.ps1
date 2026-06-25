#Requires -RunAsAdministrator
<#
.SYNOPSIS
    Installiert den automatischen G-HUB-Neustart nach dem Ruhezustand.

.DESCRIPTION
    - Kopiert GHUB-Neustart.bat und GHUB-Neustart-still.vbs nach C:\ProgramData\GHUBNeustart\
    - Legt eine Desktop-Verknuepfung an (manueller Neustart per Doppelklick)
    - Richtet eine geplante Aufgabe ein, die G HUB nach jedem Aufwachen aus dem
      Ruhezustand automatisch und ohne UAC-Abfrage neu startet

.NOTES
    Als Administrator ausfuehren:
    Rechtsklick auf Install.ps1 -> "Als Administrator ausfuehren"
    oder: Start-Process powershell -Verb RunAs -Args "-File .\Install.ps1"
#>

$ErrorActionPreference = 'Stop'
$InstallDir = 'C:\ProgramData\GHUBNeustart'
$TaskName   = 'G HUB Neustart nach Ruhezustand'
$ScriptDir  = Split-Path -Parent $MyInvocation.MyCommand.Path
$DesktopLnk = "$env:PUBLIC\Desktop\G HUB Neustart.lnk"

Write-Host ''
Write-Host '=================================================' -ForegroundColor Cyan
Write-Host '  G HUB Neustart - Installation' -ForegroundColor Cyan
Write-Host '=================================================' -ForegroundColor Cyan
Write-Host ''

# --- 1. Zielordner anlegen ---
Write-Host '[1/4] Erstelle Installationsordner...' -ForegroundColor Yellow
New-Item -ItemType Directory -Force -Path $InstallDir | Out-Null
Copy-Item "$ScriptDir\GHUB-Neustart.bat"       "$InstallDir\GHUB-Neustart.bat"       -Force
Copy-Item "$ScriptDir\GHUB-Neustart-still.vbs" "$InstallDir\GHUB-Neustart-still.vbs" -Force
Write-Host "    -> $InstallDir" -ForegroundColor Gray

# --- 2. Desktop-Verknuepfung fuer alle Benutzer ---
Write-Host '[2/4] Erstelle Desktop-Verknuepfung...' -ForegroundColor Yellow
$ws  = New-Object -ComObject WScript.Shell
$lnk = $ws.CreateShortcut($DesktopLnk)
$lnk.TargetPath       = "$InstallDir\GHUB-Neustart.bat"
$lnk.WorkingDirectory = $InstallDir
$lnk.IconLocation     = 'C:\Program Files\LGHUB\lghub.exe,0'
$lnk.Description      = 'G HUB nach Ruhezustand manuell neu starten'
$lnk.Save()
Write-Host "    -> $DesktopLnk" -ForegroundColor Gray

# --- 3. Geplante Aufgabe registrieren ---
Write-Host '[3/4] Richtet geplante Aufgabe ein...' -ForegroundColor Yellow

$CurrentUser = "$env:USERDOMAIN\$env:USERNAME"
$XmlPath     = Join-Path $env:TEMP 'ghub-task.xml'

$TaskXml = @"
<?xml version="1.0" encoding="UTF-16"?>
<Task version="1.2" xmlns="http://schemas.microsoft.com/windows/2004/02/mit/task">
  <RegistrationInfo>
    <Description>Startet G HUB automatisch neu, sobald der PC aus dem Ruhezustand aufwacht.</Description>
  </RegistrationInfo>
  <Triggers>
    <EventTrigger>
      <Enabled>true</Enabled>
      <Subscription>&lt;QueryList&gt;&lt;Query Id="0" Path="System"&gt;&lt;Select Path="System"&gt;*[System[Provider[@Name='Microsoft-Windows-Power-Troubleshooter'] and (EventID=1)]]&lt;/Select&gt;&lt;/Query&gt;&lt;/QueryList&gt;</Subscription>
    </EventTrigger>
  </Triggers>
  <Principals>
    <Principal id="Author">
      <UserId>$CurrentUser</UserId>
      <LogonType>InteractiveToken</LogonType>
      <RunLevel>HighestAvailable</RunLevel>
    </Principal>
  </Principals>
  <Settings>
    <MultipleInstancesPolicy>IgnoreNew</MultipleInstancesPolicy>
    <DisallowStartIfOnBatteries>false</DisallowStartIfOnBatteries>
    <StopIfGoingOnBatteries>false</StopIfGoingOnBatteries>
    <AllowHardTerminate>true</AllowHardTerminate>
    <StartWhenAvailable>true</StartWhenAvailable>
    <Enabled>true</Enabled>
    <ExecutionTimeLimit>PT5M</ExecutionTimeLimit>
  </Settings>
  <Actions Context="Author">
    <Exec>
      <Command>wscript.exe</Command>
      <Arguments>"$InstallDir\GHUB-Neustart-still.vbs"</Arguments>
    </Exec>
  </Actions>
</Task>
"@

$TaskXml | Out-File -FilePath $XmlPath -Encoding Unicode
schtasks /delete /tn "$TaskName" /f *> $null
$out  = schtasks /create /tn "$TaskName" /xml "$XmlPath" /f 2>&1
$code = $LASTEXITCODE
if ($code -ne 0) {
    Write-Host "FEHLER beim Anlegen der Aufgabe: $out" -ForegroundColor Red
    exit 1
}
Write-Host "    -> Aufgabe: $TaskName" -ForegroundColor Gray
Write-Host "    -> Benutzer: $CurrentUser" -ForegroundColor Gray

# --- 4. Fertig ---
Write-Host '[4/4] Abgeschlossen.' -ForegroundColor Yellow
Write-Host ''
Write-Host '=================================================' -ForegroundColor Green
Write-Host '  Installation erfolgreich!' -ForegroundColor Green
Write-Host '' -ForegroundColor Green
Write-Host '  G HUB startet ab sofort automatisch nach dem' -ForegroundColor Green
Write-Host '  Aufwachen aus dem Ruhezustand neu.' -ForegroundColor Green
Write-Host '' -ForegroundColor Green
Write-Host '  Manuell: Desktop-Verknuepfung "G HUB Neustart"' -ForegroundColor Green
Write-Host '=================================================' -ForegroundColor Green
Write-Host ''

Read-Host 'Druecke Enter zum Beenden'
