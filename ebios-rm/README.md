# Analyse de risques EBIOS Risk Manager — Transports Lemaire

Analyse de risques menée selon la méthode **EBIOS Risk Manager** (ANSSI), appliquée à la PME fictive **Transports Lemaire** (≈60 salariés), déjà utilisée comme support du projet SIEM de ce dépôt.

L'intérêt de ce projet : relier la **gouvernance du risque** (EBIOS RM) à la **détection technique** (règles Wazuh du SIEM). Les scénarios opérationnels de l'Atelier 4 correspondent directement aux règles de détection écrites dans [`../wazuh/rules/local_rules.xml`](../wazuh/rules/local_rules.xml).

La méthode se déroule en 5 ateliers :
1. Cadrage et socle de sécurité
2. Sources de risque
3. Scénarios stratégiques
4. Scénarios opérationnels
5. Traitement du risque

---

## Atelier 1 — Cadrage et socle de sécurité

### Périmètre
- **Métier** : exploitation et planification du transport, relation client, RH/paie, comptabilité/facturation.
- **Technique** : domaine Active Directory `corp.lemaire.lan`, postes Windows, application d'exploitation (gestion de flotte), ERP/comptabilité, messagerie, pare-feu FortiGate, supervision Wazuh, sauvegardes.

### Valeurs métier
| Réf | Valeur métier | Besoin de sécurité principal |
|---|---|---|
| V1 | Service d'exploitation / planification des transports | Disponibilité |
| V2 | Données clients et contrats | Confidentialité, Intégrité (RGPD) |
| V3 | Données RH et paie | Confidentialité (RGPD) |
| V4 | Comptabilité et facturation | Intégrité, Disponibilité |
| V5 | Annuaire AD, messagerie et accès | Disponibilité, Intégrité (support de tout le SI) |

### Biens supports
DC01 (AD/DNS/DHCP), application d'exploitation, ERP/compta, postes de travail, FortiGate, serveur Wazuh, messagerie, serveur de fichiers, système de sauvegarde.

### Événements redoutés (ER) et gravité
Échelle de gravité : G1 Négligeable · G2 Significative · G3 Grave · G4 Critique.

| Réf | Événement redouté | Valeur impactée | Gravité |
|---|---|---|---|
| ER1 | Indisponibilité prolongée du système d'exploitation transport | V1 | G4 |
| ER2 | Fuite de données clients et contrats | V2 | G3 |
| ER3 | Chiffrement / destruction des données (ransomware) | V1, V4, V5 | G4 |
| ER4 | Compromission d'un compte à privilèges / prise de contrôle de l'AD | V5 | G4 |
| ER5 | Fuite de données RH et paie | V3 | G3 |

### Socle de sécurité et écarts
Référentiels retenus : **Guide d'hygiène informatique de l'ANSSI** (42 mesures) et **ISO/IEC 27001:2022** (Annexe A).

Principaux écarts constatés au démarrage :
- authentification sans MFA sur les accès distants ;
- comptes d'administration non séparés des comptes bureautiques ;
- journalisation et supervision partielles (traitées par le projet SIEM) ;
- sauvegardes non testées et non isolées ;
- sensibilisation des utilisateurs au phishing insuffisante.

---

## Atelier 2 — Sources de risque (SR) et objectifs visés (OV)

| Réf | Source de risque | Objectif visé | Pertinence | Retenu |
|---|---|---|---|---|
| SR1 | Cybercriminel organisé | Gain financier (ransomware, extorsion) | Élevée | ✅ |
| SR2 | Cybercriminel / courtier en données | Revente de données clients et RH | Élevée | ✅ |
| SR3 | Concurrent | Espionnage économique (tarifs, contrats) | Moyenne | ✅ |
| SR4 | Employé malveillant | Vengeance, sabotage | Moyenne | ⚠️ secondaire |
| SR5 | Hacktiviste | Déstabilisation / image | Faible | ❌ |

**Couples SR/OV prioritaires retenus** : SR1 (ransomware), SR2 (vol de données), SR3 (espionnage).

---

## Atelier 3 — Scénarios stratégiques

### Cartographie des parties prenantes de l'écosystème
Évaluation du niveau de menace selon dépendance, pénétration, maturité cyber et confiance.

| Partie prenante | Dépendance | Maturité cyber | Niveau de menace |
|---|---|---|---|
| Prestataire d'infogérance IT | Forte | Moyenne | Élevé |
| Éditeur du logiciel d'exploitation | Forte | Inconnue | Moyen à élevé |
| Transporteurs sous-traitants (accès portail) | Moyenne | Faible | Moyen |
| Banque | Moyenne | Forte | Faible |

### Chemins d'attaque stratégiques
| Réf | Scénario stratégique | ER visé |
|---|---|---|
| SS1 | Cybercriminel → hameçonnage d'un salarié → déploiement d'un ransomware | ER3 |
| SS2 | Cybercriminel → compromission du prestataire d'infogérance → accès privilégié à l'AD | ER4 |
| SS3 | Cybercriminel → service exposé mal configuré → exfiltration de données clients | ER2 |

### Mesures de sécurité de l'écosystème
- clauses de sécurité et droit d'audit dans les contrats prestataires ;
- comptes nominatifs et accès à durée limitée pour l'infogérance ;
- cloisonnement des accès des sous-traitants (portail isolé).

---

## Atelier 4 — Scénarios opérationnels (techniques)

Les modes opératoires sont décrits avec **MITRE ATT&CK**. Les techniques marquées 🛡️ sont **détectées par les règles Wazuh** du projet SIEM.

### SO1 — Ransomware via hameçonnage (découle de SS1 → ER3)
1. Hameçonnage → ouverture d'une pièce jointe → macro Office lançant un interpréteur 🛡️ (T1566.001, T1204.002)
2. Exécution de PowerShell encodé 🛡️ (T1059.001)
3. Téléchargement de la charge via certutil 🛡️ (T1105)
4. Reconnaissance : `whoami`, `net group` 🛡️ (T1033, T1069.002)
5. Vol d'identifiants : accès à LSASS 🛡️ (T1003.001)
6. Persistance par tâche planifiée 🛡️ (T1053.005)
7. Chiffrement des données (T1486) et effacement des journaux 🛡️ (T1070.001)

**Vraisemblance : V3 (forte)** — vecteur très courant, écart de sensibilisation.

### SO2 — Compromission de l'AD via le prestataire (découle de SS2 → ER4)
1. Accès distant via un compte prestataire compromis
2. Brute force RDP / SSH 🛡️ (T1110.001)
3. Connexion réussie → compte compromis 🛡️ (T1078)
4. Ajout au groupe « Admins du domaine » 🛡️ (T1098)

**Vraisemblance : V2 (significative)** — dépend de la maturité du prestataire.

### SO3 — Exfiltration de données clients (découle de SS3 → ER2)
1. Scan des services exposés 🛡️ (T1046)
2. Exploitation d'une vulnérabilité / mauvaise configuration
3. Accès puis exfiltration des données

**Vraisemblance : V2 (significative)**.

---

## Atelier 5 — Traitement du risque

### Évaluation (gravité × vraisemblance)
| Scénario | ER | Gravité | Vraisemblance | Niveau de risque |
|---|---|---|---|---|
| SO1 Ransomware | ER3 | G4 | V3 | 🔴 Critique |
| SO2 Compromission AD | ER4 | G4 | V2 | 🟠 Élevé |
| SO3 Exfiltration données | ER2 | G3 | V2 | 🟠 Élevé |

### Plan de traitement (mesures)
| Risque | Mesures de réduction | Lien projet SIEM |
|---|---|---|
| SO1 | MFA, filtrage mail anti-phishing, sensibilisation, EDR, sauvegardes isolées et testées, **détection PowerShell/LSASS/effacement de journaux** | Règles 100112, 100120-100122 |
| SO2 | Comptes prestataires nominatifs et temporaires, MFA, comptes admin séparés, **détection brute force et élévation de privilèges** | Règles 100101, 100104, 100111, 100141 |
| SO3 | Réduction de la surface exposée, revue des configurations, cloisonnement, **détection des scans** | Règle 100131 |

Stratégie de traitement : **réduction** pour les trois scénarios (aucun n'est accepté en l'état).

### Risques résiduels
Après mesures, les risques sont ramenés à un niveau **maîtrisé mais non nul** (ex. un ransomware reste possible via une technique nouvelle). Ces risques résiduels sont **acceptés et suivis** par la direction, et réévalués chaque année.

### Plan d'amélioration continue de la sécurité (PACS)
- test de restauration des sauvegardes (trimestriel) ;
- campagne de phishing simulée et formation (semestriel) ;
- revue des comptes à privilèges et des accès prestataires (trimestriel) ;
- réévaluation EBIOS RM annuelle et enrichissement des règles de détection.

---

## Ce que montre ce projet
- Maîtrise de la méthode **EBIOS Risk Manager** (ANSSI), les 5 ateliers.
- Capacité à relier **gouvernance du risque** et **détection technique** (ATT&CK, règles SIEM).
- Connaissance des référentiels (**ISO 27001**, guide d'hygiène ANSSI) et de la logique de traitement du risque.
