# Organisation du SOC selon ITIL 4

Détecter ne suffit pas : une alerte qui n'est traitée par personne ne sert à rien.
Cette partie décrit comment les alertes Wazuh sont prises en charge, avec les pratiques ITIL 4 adaptées à un petit SOC (un analyste N1, un N2, et le responsable sécurité en N3).

| Pratique ITIL | Application dans le lab | Document |
|---|---|---|
| Gestion des incidents | Cycle de traitement d'une alerte, de la détection à la clôture | [processus-gestion-incidents.md](processus-gestion-incidents.md) |
| Gestion des niveaux de service | Matrice de priorité et délais (SLA) | [matrice-priorite-sla.md](matrice-priorite-sla.md) |
| Base de connaissances | Playbooks de réponse par type d'alerte | [playbooks/](playbooks/) |
| Gestion des problèmes | Revue post-incident, recherche de cause racine | [modele-revue-post-incident.md](modele-revue-post-incident.md) |
| Habilitation des changements | Validation des nouvelles règles et des tests d'intrusion | [gestion-changements-regles.md](gestion-changements-regles.md) |
| Amélioration continue | Indicateurs suivis chaque mois | [indicateurs.md](indicateurs.md) |

Modèle de ticket : [modele-ticket.md](modele-ticket.md).
