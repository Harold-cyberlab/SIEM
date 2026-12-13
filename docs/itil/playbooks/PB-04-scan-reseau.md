# PB-04 - Reconnaissance réseau (scan de ports)

**Règle** : 100131 · **ATT&CK** : T1046 · **Priorité de départ** : P3

## 1. Qualifier
- [ ] IP source : interne ou externe ? Quel VLAN ?
- [ ] Scan planifié (outil d'inventaire, test d'intrusion avec RFC) ?
- [ ] Ports et machines ciblés (`dstport`, `dstip`) : recherche ciblée (RDP, SMB) ou balayage large ?

## 2. Agir
- [ ] Source externe et bloquée par le FortiGate : simple suivi, clôture en P4 si aucune suite
- [ ] Source interne non prévue : **passer en P2**, une machine interne qui scanne est souvent déjà compromise → identifier et isoler le poste
- [ ] Vérifier dans les minutes qui suivent s'il y a des tentatives de connexion (PB-01)

## 3. Clôturer
- [ ] Noter dans le ticket les ports visés : ils montrent ce que l'attaquant cherchait
