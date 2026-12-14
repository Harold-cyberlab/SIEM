# SIEM - Supervision de sécurité d'une PME avec Wazuh

Lab de SOC monté sous VMware : une PME fictive (Transports Lemaire, ~60 salariés) avec son Active Directory, son réseau segmenté en VLAN et un FortiGate, supervisée par Wazuh.
L'idée était d'aller au-delà de « installer Wazuh » : écrire mes propres règles, les tester avec de vraies attaques, et organiser le traitement des alertes comme dans un SOC (processus ITIL, priorités, SLA, playbooks).

![Architecture](docs/schema-SIEM-switch.png)

## Ce qu'il y a dans le lab

| Brique | Détail |
|---|---|
| Virtualisation | VMware Workstation, un LAN Segment par VLAN |
| Pare-feu / routage | FortiGate VM : routage inter-VLAN, NAT, politiques par flux, logs en syslog vers Wazuh |
| Réseau | 4 VLAN : Admin (10), Serveurs (20), Utilisateurs (30), Lab-Red (99) |
| Annuaire | Windows Server 2022, domaine `corp.lemaire.lan`, OU par service, comptes admin séparés, GPO d'audit |
| Postes | 1 poste admin Windows 11, 2 postes Windows 10 avec Sysmon |
| SIEM | Wazuh 4.x tout-en-un sur Ubuntu 22.04, agents sur toutes les machines Windows |
| Attaque | Kali Linux dans un VLAN isolé, ouvert seulement pendant les tests |

Détails : [plan d'adressage, matrice des flux et sources de logs](docs/architecture.md).

## Règles de détection

16 règles de détection écrites pour le lab, plus quelques règles de base qui servent aux corrélations ([`wazuh/rules/local_rules.xml`](wazuh/rules/local_rules.xml)) :

| ID | Détection | ATT&CK | Niveau |
|---|---|---|---|
| 100101 | Brute force RDP/Windows (8 échecs en 2 min, même IP) | T1110.001 | 10 |
| 100102 | Password spraying (6 comptes différents, même IP) | T1110.003 | 10 |
| 100104 | Connexion réussie juste après un brute force | T1078 | 13 |
| 100105 | Compte AD verrouillé | T1110 | 8 |
| 100106 | Compte `adm-` connecté hors heures ouvrées | T1078.002 | 9 |
| 100110 | Création de compte AD | T1136.002 | 6 |
| 100111 | Ajout à un groupe privilégié (Admins du domaine…) | T1098 | 12 |
| 100112 | Journal de sécurité effacé | T1070.001 | 12 |
| 100120 | PowerShell avec commande encodée (Sysmon) | T1059.001 | 10 |
| 100121 | Office qui lance un interpréteur (macro) | T1566.001 | 12 |
| 100122 | Accès à la mémoire de LSASS | T1003.001 | 14 |
| 100131 | Scan de ports vu par le FortiGate | T1046 | 10 |
| 100132 | Échecs de connexion admin sur le FortiGate | T1110 | 10 |
| 100141 | Brute force SSH (8 échecs en 2 min, même IP) | T1110.001 | 10 |
| 100142 | SSH : balayage de comptes depuis une IP | T1110.003 | 10 |
| 100143 | Connexion SSH réussie après brute force | T1078 | 13 |

Réponse active : l'IP à l'origine d'un brute force est bloquée 10 minutes sur la machine visée — `netsh` sur Windows (RDP), `firewall-drop`/iptables sur Linux (SSH) — sauf le poste d'admin et le serveur Wazuh (liste blanche).

## Organisation du SOC (ITIL 4)

Une alerte n'a de valeur que si quelqu'un la traite. J'ai donc défini comment les alertes sont prises en charge :

- **Gestion des incidents** : cycle complet, de l'alerte à la clôture, avec escalade N1 / N2 / N3 → [processus](docs/itil/processus-gestion-incidents.md)
- **Priorisation** : matrice impact × urgence, P1 à P4, avec délais de prise en charge et de résolution → [matrice et SLA](docs/itil/matrice-priorite-sla.md)
- **Playbooks** : brute force, compte à privilèges, exécution suspecte, scan réseau → [playbooks](docs/itil/playbooks/)
- **Gestion des changements** : toute nouvelle règle ou campagne de tests passe par une RFC → [procédure](docs/itil/gestion-changements-regles.md)
- **Gestion des problèmes** : revue post-incident obligatoire pour P1 et P2 → [modèle](docs/itil/modele-revue-post-incident.md)
- **Amélioration continue** : MTTD, MTTR, taux de faux positifs, respect des SLA → [indicateurs](docs/itil/indicateurs.md)

## Scénarios testés

9 attaques lancées depuis Kali ou un poste du domaine : scan de ports, brute force RDP, password spraying, connexion après brute force, ajout aux Admins du domaine, PowerShell encodé, accès à LSASS, effacement des journaux, et brute force SSH sur le serveur Linux.
Commandes, règles attendues et tableau de résultats : [`simulations/scenarios.md`](simulations/scenarios.md).

## Résultats

<!--
  Décommenter au fur et à mesure que les captures sont ajoutées dans captures/
  (liste complète dans captures/A-FAIRE.md)

![Agents Wazuh](captures/06-wazuh-agents.png)
![Brute force détecté](captures/13-s2-alerte-bruteforce.png)
![Compromission](captures/15-s4-compromission.png)
![Matrice MITRE](captures/20-mitre-attack.png)
-->

*Captures et indicateurs de la campagne de tests en cours d'ajout.*

## Analyse de risques — EBIOS RM (GRC)

En complément de la détection, une analyse de risques selon la méthode **EBIOS Risk Manager** (ANSSI) a été menée sur la même entreprise. Les scénarios opérationnels qu'elle identifie (ransomware, compromission de l'AD, exfiltration) correspondent directement aux règles de détection de ce SIEM : l'analyse relie ainsi la **gouvernance du risque** à la **détection technique**.

Les 5 ateliers (cadrage, sources de risque, scénarios stratégiques, scénarios opérationnels, traitement) et le registre des risques : [`ebios-rm/`](ebios-rm/).

## Arborescence

```
docs/
  architecture.md            plan d'adressage, flux, sources de logs
  itil/                      processus, SLA, playbooks, changements, indicateurs
wazuh/
  installation.md            installation serveur et agents, tests wazuh-logtest
  rules/local_rules.xml      règles personnalisées
  config/                    extraits ossec.conf (manager et agents Windows)
reseau/
  fortigate.conf             interfaces, politiques, syslog
  switch-cisco.txt           variante avec switch et trunk 802.1Q
active-directory/
  creer-structure-ad.ps1     OU, groupes et utilisateurs depuis un CSV
  installer-sysmon.ps1       déploiement de Sysmon
  strategie-audit-gpo.md     paramètres d'audit appliqués par GPO
simulations/scenarios.md     attaques, règles attendues, résultats
captures/                    captures d'écran du lab
ebios-rm/                    analyse de risques EBIOS RM + registre des risques
```

## Limites et suites possibles

- Un seul analyste en pratique : les niveaux N1/N2/N3 sont simulés.
- Pas encore de SOAR : l'ouverture du ticket est manuelle. Prochaine étape : intégration Wazuh → GLPI (ou TheHive) pour créer les tickets automatiquement.
- Ajouter l'intégration VirusTotal de Wazuh et la détection de vulnérabilités sur les postes.
- Tester des attaques AD plus avancées (Kerberoasting, DCSync) et écrire les règles associées.

## Compétences mobilisées

Wazuh (règles, décodeurs, réponse active), journaux Windows et Sysmon, Active Directory et GPO, FortiGate, segmentation réseau, MITRE ATT&CK, ITIL 4 (incidents, changements, problèmes, niveaux de service), PowerShell.
