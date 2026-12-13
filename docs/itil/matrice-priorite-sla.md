# Matrice de priorité et SLA

## Impact × urgence

**Impact** : étendue des dégâts possibles.
- **Élevé** : contrôleur de domaine, compte à privilèges, plusieurs machines touchées
- **Moyen** : un poste ou un compte utilisateur standard
- **Faible** : aucune compromission constatée (tentative bloquée, reconnaissance)

**Urgence** : vitesse à laquelle la situation peut empirer.
- **Élevée** : attaque en cours ou compromission confirmée
- **Moyenne** : activité suspecte qui peut évoluer
- **Faible** : événement isolé, déjà bloqué

| | Urgence élevée | Urgence moyenne | Urgence faible |
|---|---|---|---|
| **Impact élevé** | **P1** | **P2** | **P3** |
| **Impact moyen** | **P2** | **P3** | **P4** |
| **Impact faible** | **P3** | **P4** | **P4** |

## Délais (SLA définis pour le lab)

| Priorité | Prise en charge | Résolution ou contournement | Escalade | Exemple |
|---|---|---|---|---|
| P1 - Critique | 15 min | 4 h | RSSI prévenu immédiatement | Connexion réussie après brute force sur un compte admin |
| P2 - Haute | 30 min | 8 h | N2 si non résolu en 2 h | Brute force en cours sur un poste |
| P3 - Moyenne | 4 h | 2 jours ouvrés | N2 si besoin | Scan de ports bloqué par le FortiGate |
| P4 - Basse | 1 jour ouvré | 5 jours ouvrés | - | Compte verrouillé isolé |

## Correspondance avec les niveaux Wazuh

Le niveau Wazuh sert de **point de départ**, la priorité finale est fixée par l'analyste selon le contexte (machine touchée, compte concerné).

| Niveau Wazuh | Priorité proposée |
|---|---|
| 13 à 15 | P1 |
| 11 à 12 | P1 ou P2 |
| 8 à 10 | P2 ou P3 |
| 5 à 7 | P3 ou P4 |
| 0 à 4 | Pas de ticket (consultation dans le dashboard) |
