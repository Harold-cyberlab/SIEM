# PB-02 - Compromission ou abus de compte à privilèges

**Règles** : 100104, 100106, 100111 · **ATT&CK** : T1078, T1098 · **Priorité de départ** : P1

Escalade N3 immédiate : un compte à privilèges compromis peut donner accès à tout le domaine.

## 1. Qualifier
- [ ] Qui a fait la modification (`subjectUserName`) ? Depuis quelle machine ?
- [ ] La modification correspond-elle à une demande de changement validée ?
- [ ] Le compte concerné s'est-il connecté ailleurs dans les dernières heures ?

Requête : `data.win.eventdata.subjectUserName:<compte> OR data.win.eventdata.targetUserName:<compte>`

## 2. Contenir (N2, avec accord N3)
- [ ] Retirer le compte ajouté du groupe privilégié
- [ ] Désactiver le compte suspect : `Disable-ADAccount -Identity <compte>`
- [ ] Réinitialiser son mot de passe (deux fois s'il s'agit du compte krbtgt, après avis RSSI)
- [ ] Isoler la machine d'où vient l'action

## 3. Investiguer
- [ ] Autres modifications faites par ce compte (création de comptes 4720, GPO 5136, effacement de journaux 1102)
- [ ] Recherche de persistance sur la machine source (tâches planifiées, services, clés Run)

## 4. Clôturer
- [ ] Revue post-incident obligatoire
- [ ] Vérifier que les comptes d'admin sont bien séparés des comptes de travail
