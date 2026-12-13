# Processus de gestion des incidents de sécurité

## Rôles

| Niveau | Rôle | Responsabilités |
|---|---|---|
| N1 | Analyste SOC | Surveille le dashboard, qualifie les alertes, ouvre les tickets, applique les playbooks |
| N2 | Analyste confirmé / admin système | Investigation approfondie, actions de confinement sur l'AD et le FortiGate |
| N3 | Responsable sécurité (RSSI) | Décisions à fort impact, communication avec la direction, déclaration CNIL/ANSSI si besoin |

## Cycle de vie

```mermaid
flowchart LR
    A[Alerte Wazuh] --> B{Faux positif ?}
    B -- Oui --> C[Clôture + ajustement règle<br>via gestion des changements]
    B -- Non --> D[Ouverture du ticket]
    D --> E[Catégorisation<br>et priorisation]
    E --> F[Diagnostic N1<br>playbook]
    F --> G{Résolu en N1 ?}
    G -- Non --> H[Escalade N2 / N3]
    G -- Oui --> I[Résolution]
    H --> I
    I --> J[Clôture<br>validation N2]
    J --> K{P1 ou P2 ?}
    K -- Oui --> L[Revue post-incident<br>gestion des problèmes]
    K -- Non --> M[Fin]
```

## Étapes

1. **Détection** : l'alerte arrive dans Wazuh (et par mail à partir du niveau 12).
2. **Qualification** : le N1 vérifie en moins de 15 minutes s'il s'agit d'un vrai positif (activité connue ? test planifié ? compte de service ?). Un test d'intrusion planifié a forcément un ticket de changement associé.
3. **Enregistrement** : ouverture d'un ticket avec le [modèle](modele-ticket.md). Un incident non tracé n'existe pas.
4. **Catégorisation** : type d'incident (accès non autorisé, malware, reconnaissance, élévation de privilèges, perte de traces).
5. **Priorisation** : impact × urgence avec la [matrice](matrice-priorite-sla.md).
6. **Diagnostic et confinement** : application du [playbook](playbooks/) correspondant.
7. **Escalade** : fonctionnelle (vers N2/N3 si le N1 n'a pas les droits ou les compétences) ou hiérarchique (P1 : le RSSI est prévenu immédiatement).
8. **Résolution** : éradication, remise en service, vérification qu'il n'y a plus d'alerte.
9. **Clôture** : le N2 valide le ticket, la cause est renseignée.
10. **Revue post-incident** : obligatoire pour P1 et P2, avec le [modèle](modele-revue-post-incident.md). Si la cause est structurelle (mot de passe faible, port ouvert…), un **problème** est ouvert.

## Catégories d'incidents

| Catégorie | Exemples de règles |
|---|---|
| Reconnaissance | 100131 (scan de ports) |
| Accès non autorisé | 100101, 100102, 100104, 100132 |
| Élévation de privilèges | 100111 |
| Exécution malveillante | 100120, 100121 |
| Vol d'identifiants | 100122 |
| Effacement de traces | 100112 |
