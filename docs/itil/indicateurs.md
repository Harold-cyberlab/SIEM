# Indicateurs du SOC

Suivis à la fin de chaque campagne de tests (et chaque mois dans un vrai SOC).

| Indicateur | Calcul | Objectif lab |
|---|---|---|
| MTTD (délai moyen de détection) | heure alerte - heure du début de l'attaque | < 5 min |
| MTTA (délai moyen de prise en charge) | heure prise en charge - heure alerte | dans le SLA de la priorité |
| MTTR (délai moyen de résolution) | heure résolution - heure alerte | dans le SLA de la priorité |
| Taux de détection | scénarios détectés / scénarios lancés | 100 % |
| Taux de faux positifs | alertes clôturées "faux positif" / alertes traitées | < 20 % |
| Respect des SLA | tickets dans les délais / tickets total | > 90 % |
| Volume d'alertes par niveau | export Wazuh | suivre l'évolution |

## Résultats de la campagne de tests

À compléter avec le tableau de [`simulations/scenarios.md`](../../simulations/scenarios.md).

| Indicateur | Valeur |
|---|---|
| Scénarios lancés | |
| Scénarios détectés | |
| MTTD | |
| Faux positifs relevés | |
| Règles ajustées après la campagne | |
