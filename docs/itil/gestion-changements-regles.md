# Habilitation des changements

Deux types de changements concernent le SOC :
- l'ajout ou la modification d'une **règle de détection** ou d'une réponse active ;
- l'activation de la politique FortiGate **SIMULATION-LabRed** pour une campagne de tests.

Une règle mal écrite peut noyer le SOC sous les faux positifs, ou pire, bloquer un serveur avec la réponse active. Elle passe donc par un circuit de validation.

## Types de changements (ITIL)

| Type | Définition | Exemple | Validation |
|---|---|---|---|
| Standard | Pré-approuvé, risque faible, procédure connue | Ajout d'une IP dans la liste blanche | Aucune, simple traçabilité |
| Normal | Évalué au cas par cas | Nouvelle règle, campagne de simulation | Responsable SOC (N2) |
| Urgent | Nécessaire pour répondre à un incident en cours | Règle de blocage pendant une attaque | RSSI, régularisation après coup |

## Demande de changement (RFC)

```
N° RFC           : CHG-AAAA-NNN
Demandeur        :
Type             : Standard / Normal / Urgent
Objet            : (ex : nouvelle règle 1001xx - détection de ...)
Justification    : (incident, faux positifs, nouvelle menace)
Risque           : (faux positifs attendus, impact de la réponse active)
Tests réalisés   : wazuh-logtest avec événements réels : OK / KO
Plan de retour arrière : (restaurer local_rules.xml.bak + restart du manager)
Fenêtre          : date et heure
Validé par       :            le :
Bilan après 7 jours : (nombre d'alertes, faux positifs)
```

## Procédure pour une règle

1. Sauvegarder : `cp local_rules.xml local_rules.xml.bak`
2. Écrire la règle et la tester avec `wazuh-logtest` sur des événements réels exportés
3. Faire valider la RFC
4. Déployer et redémarrer le manager, vérifier `/var/ossec/logs/ossec.log`
5. Suivre la règle pendant 7 jours et ajuster le seuil si besoin
6. Versionner la règle dans ce dépôt Git (le message de commit cite le n° de RFC)
