# Modèle de ticket d'incident

```
N° ticket        : INC-AAAA-NNNN
Ouvert le        : JJ/MM/AAAA HH:MM        par : (analyste N1)
Statut           : Nouveau / En cours / En attente / Résolu / Clos

--- Détection ---
Source           : Wazuh (règle n°      , niveau   )
Heure de l'alerte:
Machine(s)       :
Compte(s)        :
IP source        :
Technique ATT&CK :

--- Qualification ---
Vrai positif ?   : Oui / Non (justification)
Lien changement  : (n° de RFC si test planifié)
Catégorie        :
Impact           : Élevé / Moyen / Faible
Urgence          : Élevée / Moyenne / Faible
Priorité         : P1 / P2 / P3 / P4
SLA prise en charge / résolution :

--- Traitement ---
Playbook appliqué:
Actions (horodatées) :
  HH:MM -
  HH:MM -
Escalade         : Non / N2 / N3 (heure, motif)

--- Résolution ---
Cause            :
Solution         :
Résolu le        :
Clôturé le       :          validé par :
Revue post-incident nécessaire : Oui (P1/P2) / Non
Problème ouvert  : (n° si cause structurelle)
```

Dans le lab, les tickets peuvent être gérés dans **GLPI** (outil très répandu en France) ou simplement en fichiers Markdown dans un dossier `tickets/`.
