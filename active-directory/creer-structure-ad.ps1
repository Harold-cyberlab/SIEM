<#
  Crée la structure AD du lab Transports Lemaire : OU, groupes et utilisateurs.
  A lancer sur DC01 (PowerShell administrateur, module ActiveDirectory).

  Usage : .\creer-structure-ad.ps1 -Csv .\utilisateurs.csv
#>
param(
    [string]$Csv = ".\utilisateurs.csv",
    [string]$Domaine = "DC=corp,DC=lemaire,DC=lan"
)

Import-Module ActiveDirectory

$racine = "OU=Lemaire,$Domaine"
$services = "Direction", "Comptabilite", "Exploitation", "Informatique"

# OU principale, OU par service, OU pour les comptes d'admin et les postes
if (-not (Get-ADOrganizationalUnit -Filter "Name -eq 'Lemaire'" -ErrorAction SilentlyContinue)) {
    New-ADOrganizationalUnit -Name "Lemaire" -Path $Domaine -ProtectedFromAccidentalDeletion $true
}
foreach ($ou in $services + "Comptes-Admin", "Postes", "Groupes") {
    if (-not (Get-ADOrganizationalUnit -Filter "Name -eq '$ou'" -SearchBase $racine -ErrorAction SilentlyContinue)) {
        New-ADOrganizationalUnit -Name $ou -Path $racine
        Write-Host "[+] OU $ou"
    }
}

# Un groupe global par service
foreach ($s in $services) {
    $g = "GG_$s"
    if (-not (Get-ADGroup -Filter "Name -eq '$g'" -ErrorAction SilentlyContinue)) {
        New-ADGroup -Name $g -GroupScope Global -Path "OU=Groupes,$racine"
        Write-Host "[+] Groupe $g"
    }
}

function New-MotDePasse {
    $c = 'ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnpqrstuvwxyz23456789!?@#'
    -join (1..16 | ForEach-Object { $c[(Get-Random -Maximum $c.Length)] })
}

# Utilisateurs depuis le CSV (prenom;nom;service)
Import-Csv $Csv -Delimiter ';' | ForEach-Object {
    $login = ($_.prenom.Substring(0,1) + "." + $_.nom).ToLower()
    if (Get-ADUser -Filter "SamAccountName -eq '$login'" -ErrorAction SilentlyContinue) {
        Write-Host "[=] $login existe déjà"; return
    }
    $mdp = New-MotDePasse
    New-ADUser -Name "$($_.prenom) $($_.nom)" -GivenName $_.prenom -Surname $_.nom `
        -SamAccountName $login -UserPrincipalName "$login@corp.lemaire.lan" `
        -Path "OU=$($_.service),$racine" -Department $_.service `
        -AccountPassword (ConvertTo-SecureString $mdp -AsPlainText -Force) `
        -ChangePasswordAtLogon $true -Enabled $true
    Add-ADGroupMember -Identity "GG_$($_.service)" -Members $login
    Write-Host "[+] $login ($($_.service)) - mot de passe initial : $mdp"
}

# Comptes d'administration séparés (convention : préfixe adm-)
# Les admins n'utilisent jamais leur compte personnel pour administrer.
Write-Host "`n[i] Pensez à créer les comptes adm-<login> dans OU=Comptes-Admin"
