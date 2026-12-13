# Scénarios d'attaque

Chaque scénario est lancé depuis la VM Kali (VLAN 99) ou depuis un poste du domaine, **uniquement dans le lab**.
Avant chaque campagne, la politique FortiGate `SIMULATION-LabRed` est activée via une demande de changement, puis désactivée à la fin (voir [`docs/itil/gestion-changements-regles.md`](../docs/itil/gestion-changements-regles.md)).

Pour chaque test : noter l'heure de lancement, puis l'heure de l'alerte dans Wazuh. L'écart donne le **délai de détection**, repris dans les indicateurs.

| # | Scénario | Technique ATT&CK | Règle attendue | Niveau | Priorité ITIL |
|---|---|---|---|---|---|
| S1 | Scan de ports du réseau serveurs | T1046 | 100131 | 10 | P3 |
| S2 | Brute force RDP sur PC01 | T1110.001 | 100101 + réponse active | 10 | P2 |
| S3 | Password spraying SMB sur DC01 | T1110.003 | 100102, 100105 | 10 | P2 |
| S4 | Connexion réussie après brute force | T1078 | 100104 | 13 | P1 |
| S5 | Ajout d'un compte au groupe Admins du domaine | T1098 | 100111 | 12 | P1 |
| S6 | PowerShell encodé sur PC02 | T1059.001 | 100120 | 10 | P2 |
| S7 | Accès mémoire à LSASS | T1003.001 | 100122 | 14 | P1 |
| S8 | Effacement du journal Sécurité | T1070.001 | 100112 | 12 | P1 |
| S9 | Brute force SSH sur WAZUH01 | T1110.001 | 100141 + réponse active | 10 | P2 |

---

## S1 - Scan de ports

```bash
nmap -sS -Pn -p 1-1000 10.10.20.0/24
```
Le FortiGate refuse les connexions (politique de simulation désactivée pour ce test) et envoie les refus en syslog. Wazuh corrèle les refus vers des ports différents.

## S2 - Brute force RDP

Petite liste de mots de passe préparée pour le lab (le dernier est le vrai mot de passe d'un compte de test `t.roux`) :

```bash
hydra -l t.roux -P lab-mdp.txt -t 4 rdp://10.10.30.21
```
Attendu : alerte 100101 puis blocage de l'IP de Kali par la réponse active (`netsh`) pendant 10 minutes. Vérifier sur PC01 :
```powershell
netsh advfirewall firewall show rule name=all | findstr WAZUH
```

## S3 - Password spraying

Un seul mot de passe testé sur plusieurs comptes :

```bash
netexec smb 10.10.20.10 -u utilisateurs.txt -p 'Lemaire2026!' --continue-on-success
```
Attendu : alerte 100102. Si la stratégie de verrouillage est atteinte : 100105.

## S4 - Connexion réussie après brute force

Suite de S2 avec la réponse active désactivée temporairement : la bonne combinaison est trouvée et la session RDP s'ouvre. Attendu : 100104 (niveau 13), mail envoyé au SOC.

## S5 - Ajout au groupe Admins du domaine

Sur DC01, avec un compte d'admin (simule un attaquant ayant obtenu des droits) :

```powershell
Add-ADGroupMember -Identity "Admins du domaine" -Members "n.fontaine"
```
Attendu : 100111. Ne pas oublier de retirer le compte ensuite.

## S6 - PowerShell encodé

Sur PC02, commande inoffensive (`whoami`) encodée en base64 :

```powershell
$cmd = [Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes("whoami"))
powershell.exe -NoProfile -EncodedCommand $cmd
```
Attendu : 100120 (Sysmon événement 1).

## S7 - Accès à LSASS

Test Atomic Red Team de la technique T1003.001 (Invoke-AtomicRedTeam), Defender désactivé temporairement sur la VM de test.
Attendu : 100122 (Sysmon événement 10). Réactiver Defender après le test.

## S8 - Effacement des journaux

```powershell
wevtutil cl Security
```
Attendu : 100112. L'événement 1102 est généré même si le reste du journal est effacé, et il a déjà été transmis à Wazuh : l'attaquant ne peut pas effacer ce que le SIEM a déjà reçu.

## S9 - Brute force SSH

Depuis Kali, on tente de forcer le compte `admin-lab` du serveur Ubuntu WAZUH01 avec une petite liste de mots de passe (le bon mot de passe n'est volontairement pas dedans, pour ne pas ouvrir de session pendant ce test) :

```bash
hydra -l admin-lab -P lab-mdp.txt -t 4 ssh://10.10.20.20
```

Ou avec nmap :

```bash
nmap -p 22 --script ssh-brute --script-args userdb=users.txt,passdb=lab-mdp.txt 10.10.20.20
```

Attendu : les échecs apparaissent dans `/var/log/auth.log` de WAZUH01, Wazuh les décode (groupe `sshd`), et la règle 100141 se déclenche après 8 échecs. La réponse active `firewall-drop` ajoute alors une règle iptables qui bloque l'IP de Kali pendant 10 minutes. Vérifier sur WAZUH01 :

```bash
sudo iptables -L -n | grep 10.10.99.50
sudo tail -f /var/ossec/logs/active-responses.log
```

Si on rejoue l'attaque avec le bon mot de passe dans la liste et la réponse active désactivée, la session finit par s'ouvrir : la règle 100143 se déclenche alors (niveau 13, compte probablement compromis).

---

## Tableau de résultats (à remplir après les tests)

| # | Heure lancement | Heure alerte | Délai | Détecté ? | Ticket | Remarques |
|---|---|---|---|---|---|---|
| S1 | | | | | | |
| S2 | | | | | | |
| S3 | | | | | | |
| S4 | | | | | | |
| S5 | | | | | | |
| S6 | | | | | | |
| S7 | | | | | | |
| S8 | | | | | | |
| S9 | | | | | | |
