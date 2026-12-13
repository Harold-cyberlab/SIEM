# Revue post-incident

Obligatoire pour les incidents P1 et P2, dans les 5 jours ouvrés suivant la clôture.
L'objectif n'est pas de chercher un coupable mais de comprendre ce qui s'est passé et d'éviter que ça recommence.

```
Incident         : INC-AAAA-NNNN        Priorité : P1 / P2
Date de la revue :                      Participants :

1. Chronologie
   HH:MM  premier événement (même s'il n'a pas déclenché d'alerte)
   HH:MM  alerte Wazuh
   HH:MM  prise en charge
   HH:MM  confinement
   HH:MM  résolution

2. Indicateurs
   Délai de détection (MTTD)        :
   Délai de prise en charge (MTTA)  :
   Délai de résolution (MTTR)       :
   SLA respecté                     : Oui / Non

3. Cause racine (méthode des 5 pourquoi)
   Pourquoi 1 :
   Pourquoi 2 :
   Pourquoi 3 :
   ...

4. Ce qui a bien fonctionné

5. Ce qui n'a pas fonctionné

6. Actions
   | Action | Responsable | Échéance | Statut |
   |--------|-------------|----------|--------|
   |        |             |          |        |

Problème ouvert : Oui (PRB-AAAA-NNN) / Non
```
