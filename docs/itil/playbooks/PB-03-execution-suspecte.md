# PB-03 - Exécution suspecte sur un poste (PowerShell, macro, LSASS)

**Règles** : 100120, 100121, 100122 · **ATT&CK** : T1059.001, T1566.001, T1003.001 · **Priorité de départ** : P2 (P1 pour LSASS)

## 1. Qualifier
- [ ] Récupérer la ligne de commande complète (`commandLine`) et le processus parent
- [ ] Décoder le contenu base64 si PowerShell encodé (CyberChef, en dehors du poste touché)
- [ ] L'utilisateur a-t-il ouvert une pièce jointe ou un document récemment ?
- [ ] Hash du fichier exécuté (Sysmon) à vérifier sur VirusTotal

## 2. Contenir
- [ ] Isoler le poste du réseau (garder la VM allumée pour l'analyse mémoire)
- [ ] Si accès LSASS : considérer **tous les comptes connectés sur ce poste** comme compromis → réinitialisation des mots de passe, appliquer PB-02 pour les comptes admin

## 3. Investiguer et éradiquer
- [ ] Rechercher les mêmes indicateurs (hash, commande, IP contactée) sur les autres agents dans Wazuh
- [ ] Analyse antivirus complète ; en cas de doute, réinstallation du poste
- [ ] Bloquer sur le FortiGate les IP et domaines contactés

## 4. Clôturer
- [ ] Revue post-incident si P1
- [ ] Sensibilisation de l'utilisateur si l'origine est un mail de phishing
