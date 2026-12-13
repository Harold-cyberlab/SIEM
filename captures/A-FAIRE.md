# Captures à réaliser

Prendre les captures **sur ton propre lab**, juste après chaque scénario de [`simulations/scenarios.md`](../simulations/scenarios.md).
Nommer les fichiers comme indiqué : il suffit ensuite de décommenter les lignes correspondantes dans la section « Résultats » du README.
Supprimer ce fichier une fois toutes les captures ajoutées.

Conseils : plein écran sur la zone utile, filtre de temps réglé sur les 15 dernières minutes, masquer les onglets perso du navigateur.

## Infrastructure

| Fichier | Quoi montrer | Où |
|---|---|---|
| `01-vmware-machines.png` | Les 7 VM allumées | VMware, vue bibliothèque |
| `02-fortigate-interfaces.png` | Les interfaces port1 à port5 avec leurs alias | FortiGate > Network > Interfaces |
| `03-fortigate-politiques.png` | La liste des politiques (avec SIMULATION-LabRed désactivée) | Policy & Objects > Firewall Policy |
| `04-ad-utilisateurs-ou.png` | L'arborescence OU Lemaire avec les utilisateurs | Utilisateurs et ordinateurs Active Directory |
| `05-gpo-audit.png` | La GPO d'audit ouverte sur les sous-catégories | Gestion des stratégies de groupe |
| `06-wazuh-agents.png` | Les 4 agents en vert (Active) | Wazuh > Agents |

## Détections

| Fichier | Scénario | Quoi montrer | Où |
|---|---|---|---|
| `10-s1-scan-nmap.png` | S1 | Terminal Kali avec la commande nmap | Kali |
| `11-s1-alerte-scan.png` | S1 | Alerte 100131 avec srcip 10.10.99.50 | Threat Hunting, filtre `rule.id:100131` |
| `12-s2-hydra.png` | S2 | Terminal hydra | Kali |
| `13-s2-alerte-bruteforce.png` | S2 | Alerte 100101 dépliée (champs ipAddress, targetUserName) | Threat Hunting, `rule.id:100101` |
| `14-s2-reponse-active.png` | S2 | Règle de pare-feu WAZUH créée sur PC01 | PowerShell sur PC01 |
| `15-s4-compromission.png` | S4 | Alerte 100104 niveau 13 | Threat Hunting |
| `16-s5-admins-domaine.png` | S5 | Alerte 100111 avec memberName | Threat Hunting |
| `17-s6-powershell.png` | S6 | Alerte 100120 avec la commandLine | Threat Hunting |
| `18-s7-lsass.png` | S7 | Alerte 100122 | Threat Hunting |
| `19-s8-journal-efface.png` | S8 | Alerte 100112 | Threat Hunting |
| `19b-s9-ssh-hydra.png` | S9 | Terminal hydra ssh:// | Kali |
| `19c-s9-alerte-ssh.png` | S9 | Alerte 100141 + blocage iptables | Threat Hunting + terminal WAZUH01 |
| `20-mitre-attack.png` | Tous | La matrice ATT&CK avec les techniques détectées | Wazuh > MITRE ATT&CK |
| `21-dashboard-global.png` | Tous | Vue d'ensemble des alertes sur la période des tests | Wazuh > Overview |

## Organisation (ITIL)

| Fichier | Quoi montrer |
|---|---|
| `30-ticket-incident.png` | Un ticket rempli pour S4 ou S5 (GLPI si installé, sinon le modèle Markdown rempli) |
| `31-mail-alerte.png` | Le mail reçu pour une alerte niveau ≥ 12 |
