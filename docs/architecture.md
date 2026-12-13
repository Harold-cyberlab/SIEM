# Architecture du lab

## Contexte

L'entreprise simulée est une PME de transport, **Transports Lemaire**, avec une soixantaine de salariés répartis entre la direction, la comptabilité, l'exploitation et un petit service informatique.
Le SI tient sur un domaine Active Directory, quelques postes Windows et un accès Internet protégé par un FortiGate.

Le but du lab : mettre en place une supervision de sécurité centralisée avec Wazuh, la tester avec des attaques réelles, et organiser le traitement des alertes comme le ferait un petit SOC.

## Machines virtuelles

| VM | Système | Rôle | VLAN | IP |
|---|---|---|---|---|
| FGT-LAB | FortiGate VM | Pare-feu, routage inter-VLAN, NAT | tous | .254 dans chaque VLAN |
| DC01 | Windows Server 2022 | Contrôleur de domaine, DNS, DHCP | 20 | 10.10.20.10 |
| WAZUH01 | Ubuntu Server 22.04 | Wazuh manager + indexer + dashboard | 20 | 10.10.20.20 |
| PC-ADM01 | Windows 11 | Poste d'administration | 10 | 10.10.10.11 |
| PC01 | Windows 10 | Poste utilisateur (comptabilité) | 30 | DHCP |
| PC02 | Windows 10 | Poste utilisateur (exploitation) | 30 | DHCP |
| KALI | Kali Linux | Machine d'attaque (simule un poste compromis) | 99 | 10.10.99.50 |

Ressources conseillées pour WAZUH01 : 4 vCPU, 8 Go de RAM, 50 Go de disque. En dessous, l'indexer devient très lent.

## Segmentation (VLAN)

| VLAN | Nom | Réseau | Passerelle | Contenu |
|---|---|---|---|---|
| 10 | ADMIN | 10.10.10.0/24 | 10.10.10.254 | Postes d'administration |
| 20 | SERVEURS | 10.10.20.0/24 | 10.10.20.254 | DC01, WAZUH01 |
| 30 | UTILISATEURS | 10.10.30.0/24 | 10.10.30.254 | Postes des salariés |
| 99 | LAB-RED | 10.10.99.0/24 | 10.10.99.254 | Kali (tests d'intrusion uniquement) |

Sous VMware, chaque VLAN est représenté par un **LAN Segment** dédié, et le FortiGate a une carte réseau par segment (port2 à port5, port1 étant le WAN en NAT).
Pour une version avec un vrai switch et des sous-interfaces 802.1Q, voir [`reseau/switch-cisco.txt`](../reseau/switch-cisco.txt).

## Schéma

```mermaid
flowchart TB
    INTERNET((Internet)) --- WAN[port1 - WAN]
    WAN --- FGT{{FortiGate FGT-LAB}}
    FGT --- V10[VLAN 10 ADMIN<br>PC-ADM01]
    FGT --- V20[VLAN 20 SERVEURS<br>DC01 - WAZUH01]
    FGT --- V30[VLAN 30 UTILISATEURS<br>PC01 - PC02]
    FGT --- V99[VLAN 99 LAB-RED<br>Kali]
    V10 -. agent Wazuh .-> W[(WAZUH01)]
    V30 -. agent Wazuh .-> W
    V20 -. agent Wazuh .-> W
    FGT -. syslog UDP 514 .-> W
```

## Matrice des flux

Tout ce qui n'est pas listé est bloqué et journalisé (politique implicite deny avec log).

| Source | Destination | Services | Justification |
|---|---|---|---|
| UTILISATEURS | DC01 | DNS, Kerberos, LDAP, SMB, RPC, NTP | Authentification et GPO |
| UTILISATEURS | Internet | HTTP, HTTPS, DNS | Navigation (NAT) |
| ADMIN | SERVEURS | RDP, SSH, HTTPS, SMB | Administration |
| ADMIN | UTILISATEURS | RDP, SMB | Support des postes |
| Tous les VLAN internes | WAZUH01 | TCP 1514, 1515 | Remontée et enrôlement des agents |
| ADMIN | WAZUH01 | HTTPS 443 | Accès au dashboard Wazuh |
| FGT-LAB | WAZUH01 | UDP 514 | Logs du pare-feu |
| LAB-RED | UTILISATEURS, SERVEURS | Tous | **Activée seulement pendant les simulations** |

Le dashboard Wazuh n'est accessible que depuis le VLAN ADMIN : un utilisateur standard n'a aucune raison de le voir.

## Sources de logs

| Source | Méthode | Ce qui remonte |
|---|---|---|
| DC01 | Agent Wazuh | Journal Sécurité (audit avancé via GPO), Sysmon, PowerShell 4104 |
| Postes Windows | Agent Wazuh | Journal Sécurité, Sysmon, PowerShell, Defender |
| WAZUH01 | Local | auth.log, syslog |
| FortiGate | Syslog | Trafic (accept/deny), événements système, VPN, connexions admin |

Point important : tous les équipements se synchronisent sur DC01 en NTP. Sans heure commune, impossible de corréler un événement FortiGate avec un événement Windows.
