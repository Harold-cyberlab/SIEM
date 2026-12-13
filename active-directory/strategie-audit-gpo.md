# Stratégie d'audit (GPO)

Sans audit correctement configuré, Wazuh ne voit presque rien : par défaut, Windows journalise très peu d'événements utiles.

Deux GPO sont liées :
- **GPO-Audit-Serveurs** sur l'OU *Domain Controllers* ;
- **GPO-Audit-Postes** sur l'OU *Lemaire/Postes*.

Chemin : *Configuration ordinateur > Stratégies > Paramètres Windows > Paramètres de sécurité > Configuration avancée de la stratégie d'audit*.

| Catégorie | Sous-catégorie | Réglage | Événements utiles |
|---|---|---|---|
| Connexion de compte | Validation des informations d'identification | Succès, Échec | 4776 |
| Connexion de compte | Service d'authentification Kerberos | Succès, Échec | 4768, 4771 |
| Gestion des comptes | Gestion des comptes d'utilisateur | Succès, Échec | 4720, 4722, 4725, 4740 |
| Gestion des comptes | Gestion des groupes de sécurité | Succès | 4728, 4732, 4756 |
| Ouverture/Fermeture de session | Ouvrir la session | Succès, Échec | 4624, 4625 |
| Ouverture/Fermeture de session | Ouverture de session spéciale | Succès | 4672 |
| Suivi détaillé | Création du processus | Succès | 4688 |
| Accès DS | Modification du service d'annuaire | Succès | 5136 (DC uniquement) |
| Changement de stratégie | Modification de la stratégie d'audit | Succès | 4719 |
| Système | Autres événements système | Succès, Échec | 1102 |

Paramètres complémentaires :
- **Inclure la ligne de commande dans les événements 4688** : *Modèles d'administration > Système > Audit de création de processus* ;
- **Journalisation des blocs de scripts PowerShell** (4104) : *Modèles d'administration > Composants Windows > Windows PowerShell* ;
- **Taille du journal Sécurité** portée à 512 Mo, sinon les événements tournent trop vite sur le DC ;
- **Sysmon** déployé par script de démarrage ([`installer-sysmon.ps1`](installer-sysmon.ps1)).

Vérifier l'application sur une machine :

```powershell
gpupdate /force
auditpol /get /category:*
```
