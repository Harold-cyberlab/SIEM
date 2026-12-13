<#
  Installe Sysmon avec la configuration communautaire SwiftOnSecurity.
  Lancé par GPO (script de démarrage) ou à la main en administrateur.
#>
$dossier = "C:\Outils\Sysmon"
New-Item -ItemType Directory -Force -Path $dossier | Out-Null

if (Get-Service -Name Sysmon64 -ErrorAction SilentlyContinue) {
    Write-Host "[=] Sysmon déjà installé, mise à jour de la configuration"
    & "$dossier\Sysmon64.exe" -c "$dossier\sysmonconfig.xml"
    exit
}

Invoke-WebRequest "https://download.sysinternals.com/files/Sysmon.zip" -OutFile "$dossier\Sysmon.zip"
Expand-Archive "$dossier\Sysmon.zip" -DestinationPath $dossier -Force
Invoke-WebRequest "https://raw.githubusercontent.com/SwiftOnSecurity/sysmon-config/master/sysmonconfig-export.xml" -OutFile "$dossier\sysmonconfig.xml"

& "$dossier\Sysmon64.exe" -accepteula -i "$dossier\sysmonconfig.xml"
Write-Host "[+] Sysmon installé"
