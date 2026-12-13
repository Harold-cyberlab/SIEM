# PB-01 - Brute force / password spraying (Windows et SSH)

**Règles** : 100101, 100102, 100105 (Windows/RDP) · 100141, 100142, 100143 (SSH) · **ATT&CK** : T1110 · **Priorité de départ** : P2

## 1. Qualifier (N1, 15 min max)
- [ ] L'IP source est-elle interne ou externe ? Quel VLAN ?
- [ ] Un test d'intrusion est-il planifié (RFC ouverte) ?
- [ ] Comptes visés : utilisateurs standards ou comptes `adm-` ?
- [ ] Y a-t-il une connexion réussie depuis la même IP (règle 100104) ? → si oui, passer en **P1** et appliquer aussi PB-02.

Requête Wazuh utile : `rule.groups:brute_force AND data.win.eventdata.ipAddress:<IP>`

## 2. Contenir
- [ ] Vérifier que la réponse active a bien bloqué l'IP (règle pare-feu WAZUH sur la machine Windows, ou règle iptables sur le serveur Linux : `sudo iptables -L -n | grep <IP>`)
- [ ] Si l'IP est interne : identifier la machine (bail DHCP sur DC01) et l'isoler (politique FortiGate ou débranchement réseau virtuel)
- [ ] Si l'attaque touche plusieurs machines : bloquer l'IP sur le FortiGate (N2)

## 3. Éradiquer et rétablir
- [ ] Déverrouiller les comptes légitimes verrouillés après vérification avec l'utilisateur
- [ ] Forcer le changement de mot de passe des comptes visés si doute
- [ ] Si la source est un poste interne : analyse antivirus complète, recherche de persistance

## 4. Clôturer
- [ ] Ticket complété (comptes visés, nombre de tentatives, durée)
- [ ] Si mot de passe faible trouvé : ouvrir un problème (politique de mots de passe)
