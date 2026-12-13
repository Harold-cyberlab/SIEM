# Installation de Wazuh

## Serveur (WAZUH01 - Ubuntu 22.04)

Installation tout-en-un (manager, indexer, dashboard) avec le script officiel :

```bash
curl -sO https://packages.wazuh.com/4.x/wazuh-install.sh
sudo bash ./wazuh-install.sh -a
```

Le script affiche à la fin le mot de passe du compte `admin` du dashboard : le noter tout de suite et le changer à la première connexion.

Dashboard : `https://10.10.20.20` (accessible uniquement depuis le VLAN ADMIN).

## Agents Windows

Depuis le dashboard : **Agents > Deploy new agent**, choisir Windows, renseigner l'IP du manager et le groupe. Le dashboard génère la commande PowerShell à lancer en administrateur sur chaque machine.

Groupes d'agents utilisés :

| Groupe | Machines |
|---|---|
| `serveurs-ad` | DC01 |
| `postes-windows` | PC-ADM01, PC01, PC02 |

Ensuite, ajouter le bloc de [`config/ossec-agent-windows.conf`](config/ossec-agent-windows.conf) (ou mieux : le mettre dans la configuration centralisée du groupe, **Management > Groups > agent.conf**).

## Règles personnalisées

```bash
sudo cp rules/local_rules.xml /var/ossec/etc/rules/local_rules.xml
sudo /var/ossec/bin/wazuh-logtest      # tester avant de redémarrer
sudo systemctl restart wazuh-manager
```

## Tester une règle FortiGate avec wazuh-logtest

Coller cette ligne dans `wazuh-logtest` :

```
date=2026-12-10 time=09:15:02 devname="FGT-LAB" devid="FGVM01TM00000000" logid="0000000013" type="traffic" subtype="forward" level="notice" vd="root" srcip=10.10.99.50 srcport=51544 srcintf="port5" dstip=10.10.20.10 dstport=3389 dstintf="port3" action="deny" policyid=0 service="RDP" proto=6
```

Résultat attendu : décodage par le décodeur FortiGate de Wazuh, puis la règle `100130`. Répéter avec 20 ports différents pour déclencher `100131`.

## Vérifications

```bash
sudo /var/ossec/bin/agent_control -l          # liste des agents connectés
sudo tail -f /var/ossec/logs/alerts/alerts.log
sudo tcpdump -i any udp port 514              # les logs du FortiGate arrivent-ils ?
```
