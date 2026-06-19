# Rapport de projet - Deploiement et exploitation d'un mini SOC pour une PME

**Formation :** M1 Infrastructures Reseaux & Cybersecurite  
**Projet :** Hackathon Mini SOC  
**Entreprise etudiee :** M1Tech Solutions  
**Auteur :** Kevin  
**Date :** Juin 2026

## Sommaire

1. Introduction  
2. Analyse du besoin  
3. Architecture proposee  
4. Deploiement de l'infrastructure  
5. Description des services  
6. Securisation  
7. Supervision et test de panne  
8. Detection d'evenements de securite  
9. Analyse d'incident  
10. Perspectives d'evolution  
11. Bonus  
12. Conclusion

## 1. Introduction

M1Tech Solutions est une PME francaise de 80 collaborateurs specialisee dans le developpement de solutions logicielles pour le secteur industriel. L'entreprise souhaite renforcer sa posture de cybersecurite en mettant en place une premiere plateforme de supervision et de detection des incidents.

Avant ce projet, les journaux etaient principalement consultes localement sur chaque serveur. Cette organisation rendait les investigations plus lentes et compliquait la detection rapide d'une panne ou d'un comportement suspect.

L'objectif du projet est donc de deployer un mini SOC open source, adapte a une PME, permettant de superviser les services, centraliser des traces techniques, detecter certains evenements de securite et documenter les actions realisees.

## 2. Analyse du besoin

Les besoins principaux identifies sont :

- superviser la disponibilite des services critiques ;
- detecter les pannes rapidement ;
- centraliser les journaux utiles a l'investigation ;
- detecter des evenements de securite simples ;
- reduire la surface d'exposition ;
- fournir une documentation reproductible.

Les outils retenus sont les suivants :

| Besoin | Solution retenue |
| --- | --- |
| Service web de demonstration | Nginx |
| Base de donnees metier | MariaDB |
| Supervision de disponibilite | Uptime Kuma |
| Detection et analyse securite | Wazuh |
| Reproductibilite | Docker Compose |
| Securisation de l'hote | UFW, SSH durci, permissions controlees |

Ces choix repondent aux contraintes du sujet : solutions open source, technologies courantes en entreprise, environnement Linux et deploiement documente.

## 3. Architecture proposee

L'infrastructure est deployee sur une machine Linux unique. L'adresse IP de la machine est :

```text
192.168.0.244
```

Deux ensembles de services sont utilises :

- le projet `mini-soc-m1`, qui contient Nginx, MariaDB et Uptime Kuma ;
- la stack officielle `wazuh-docker/single-node`, utilisee pour Wazuh Manager, Wazuh Indexer et Wazuh Dashboard.

### Plan d'adressage simplifie

| Element | Adresse / Port |
| --- | --- |
| Serveur Linux | 192.168.0.244 |
| Nginx | http://192.168.0.244:8080 |
| Uptime Kuma | http://192.168.0.244:3001 |
| MariaDB | port 3306 interne Docker |
| Wazuh Dashboard officiel | https://192.168.0.244 |
| Wazuh Manager | ports 1514, 1515, 55000 |
| Wazuh Indexer | port 9200 interne |

### Flux principaux

| Source | Destination | Flux | Objectif |
| --- | --- | --- | --- |
| Utilisateur | Nginx | HTTP 8080 | Acces au site web |
| Administrateur | Uptime Kuma | HTTP 3001 | Supervision |
| Administrateur | Wazuh Dashboard | HTTPS 443 | Analyse securite |
| Uptime Kuma | Nginx `/health` | HTTP | Verification disponibilite |
| Wazuh Dashboard | Wazuh Manager / Indexer | Flux internes Docker | Consultation des alertes |
| Wazuh Manager | Wazuh Indexer | Flux internes Docker | Indexation des evenements |

Les schemas suivants ont ete realises avec Draw.io afin d'illustrer l'architecture reseau, l'architecture logique et la cartographie des flux.

![ip a](image-2.png)
![schema reseau](image-32.png)
![schema logique](image-33.png)
![cartographie des flux](image-34.png)

## 4. Deploiement de l'infrastructure

### 4.1 Preparation de la machine Linux

La machine Linux sert d'hote Docker. Elle est mise a jour et les outils de base sont installes.

Commandes principales :

```bash
sudo apt update
sudo apt upgrade -y
sudo apt install -y curl git ufw nmap
ip a
cat /etc/os-release
whoami
```

**Captures :**

![ip a](image-2.png)
![lsb_release -a](image-3.png)
![whoami](image-4.png)

### 4.2 Configuration de l'adresse IP statique

Afin de conserver des URLs stables pour les services du mini SOC, l'adresse IP de la VM a ete fixee en statique sur `192.168.0.244`. La configuration reseau est realisee avec Netplan sur l'interface principale `ens33`.

Configuration appliquee :

```yaml
network:
  version: 2
  renderer: networkd
  ethernets:
    ens33:
      dhcp4: false
      addresses:
        - 192.168.0.244/24
      routes:
        - to: default
          via: 192.168.0.1
      nameservers:
        addresses:
          - 8.8.8.8
          - 1.1.1.1
```

Un ancien fichier Netplan issu de `cloud-init` a ete desactive afin d'eviter qu'une seconde adresse DHCP soit attribuee a l'interface. Apres application, la VM conserve l'adresse `192.168.0.244`, ce qui permet d'acceder de maniere stable a Nginx, Uptime Kuma et Wazuh.

Commandes de verification :

```bash
ip -4 addr show ens33
ip route show default
ping -c 3 8.8.8.8
```

### 4.3 Installation de Docker

Le script `scripts/install-docker.sh` automatise l'installation de Docker et Docker Compose. Il ajoute le depot Docker, installe Docker Engine, Docker CLI et le plugin Docker Compose, puis affiche les versions installees.

Commandes :

```bash
cd ~/mini-soc-m1
chmod +x scripts/*.sh
./scripts/install-docker.sh
```

Apres installation, l'utilisateur `kevin` est ajoute au groupe `docker` afin de pouvoir executer Docker sans utiliser `sudo` a chaque commande.

```bash
sudo usermod -aG docker kevin
sudo reboot
```

Apres redemarrage :

```bash
docker --version
docker compose version
groups
```

**Captures :**

![docker --version](image.png)
![docker compose version](image-1.png)

### 4.4 Deploiement de Nginx, MariaDB et Uptime Kuma

Le dossier `mini-soc-m1` contient le fichier `docker-compose.yml` permettant de deployer les services applicatifs et la supervision.

Services deployes :

- `m1tech-nginx` : site web de demonstration ;
- `m1tech-mariadb` : base de donnees metier ;
- `m1tech-uptime-kuma` : supervision des services.

Commandes :

```bash
cd ~/mini-soc-m1
cp .env.example .env
nano .env
docker compose config
docker compose up -d
docker ps
ss -tulpn
```

Le fichier `.env` contient les mots de passe et variables sensibles. Il ne doit pas etre depose publiquement avec de vrais secrets.

**Captures :**

![docker-compose services](image-5.png)
![configuration MariaDB](image-7.png)
![conteneurs actifs](image-35.png)
![ports exposes](image-36.png)

### 4.5 Deploiement de Wazuh avec la stack officielle

Une premiere tentative consistait a integrer Wazuh directement dans le `docker-compose.yml` du projet. Les conteneurs demarraient, mais le dashboard restait bloque sur l'initialisation de l'indexer. Les journaux indiquaient des problemes lies a TLS et a l'initialisation de securite de l'indexer.

Pour obtenir une solution propre, la stack officielle `wazuh-docker` en mode `single-node` a ete utilisee. Cette stack genere les certificats necessaires et configure correctement les communications entre Wazuh Manager, Wazuh Indexer et Wazuh Dashboard.

Commandes :

```bash
cd ~
git clone https://github.com/wazuh/wazuh-docker.git -b v4.8.2
cd ~/wazuh-docker/single-node
docker compose -f generate-indexer-certs.yml run --rm generator
docker compose up -d
```

La commande `generate-indexer-certs.yml` genere les certificats TLS utilises par les composants Wazuh. Sans cette etape, le dashboard peut rester indisponible ou afficher des erreurs de communication avec l'indexer.

Apres le deploiement, les anciens conteneurs Wazuh issus de la premiere tentative ont ete arretes et supprimes afin de conserver une infrastructure propre. La stack finale contient donc les conteneurs officiels `single-node-wazuh.dashboard-1`, `single-node-wazuh.indexer-1` et `single-node-wazuh.manager-1`.

## 5. Description des services

### 5.1 Nginx

Nginx represente le site web institutionnel de M1Tech Solutions. Le conteneur expose le port 80 en interne et le port 8080 sur la machine hote. Une page HTML simple est fournie dans `nginx/html/index.html`.

Les permissions du dossier web ont ete verifiees pour permettre au processus Nginx de lire le contenu statique monte dans le conteneur.

```bash
cd ~/mini-soc-m1
chmod 755 nginx
chmod 755 nginx/html
chmod 644 nginx/html/index.html
docker restart m1tech-nginx
```

Les droits `755` sur les dossiers permettent a Nginx de parcourir l'arborescence. Le droit `644` sur `index.html` permet la lecture du fichier sans donner de droit d'ecriture inutile.

URL de test :

```text
http://192.168.0.244:8080
```

**Captures :**

![page web](image-10.png)
![curl -I http://localhost:8080](image-11.png)

### 5.2 MariaDB

MariaDB represente une base de donnees metier. Elle n'est pas exposee directement aux utilisateurs externes. Le fichier `mariadb/init/01-schema.sql` initialise une table `clients` avec quelques donnees de demonstration.

Les permissions du dossier d'initialisation ont ete controlees afin que le conteneur puisse lire le script SQL au demarrage.

```bash
chmod 755 mariadb
chmod 755 mariadb/init
chmod 644 mariadb/init/01-schema.sql
```

**Capture :**

![tabledb](image-12.png)

### 5.3 Uptime Kuma

Uptime Kuma est utilise pour superviser la disponibilite des services. Il permet de creer des sondes HTTP ou TCP et d'afficher l'etat des services dans un tableau de bord.

URL :

```text
http://192.168.0.244:3001
```

Sondes configurees :

| Sonde | Type | Cible |
| --- | --- | --- |
| Nginx - Site Web | HTTP(s) | http://192.168.0.244:8080/health |
| Uptime Kuma | HTTP(s) | http://192.168.0.244:3001 |
| Wazuh Dashboard | HTTP(s) | https://192.168.0.244 |

Pour la sonde Wazuh HTTPS, l'option permettant d'ignorer les erreurs de certificat SSL/TLS peut etre cochee, car le certificat est auto-signe dans l'environnement de test.

**Captures :**

![creation sonde](image-13.png)
![moniteur nginx](image-14.png)
![tableau de bord uptime kuma](image-15.png)

### 5.4 Wazuh

Wazuh constitue la brique SOC du projet. Il permet de centraliser des informations de securite, visualiser des alertes et preparer l'analyse d'incidents.

La stack officielle deployee contient :

- Wazuh Manager : reception et analyse des evenements ;
- Wazuh Indexer : stockage et indexation ;
- Wazuh Dashboard : interface web d'analyse.

URL :

```text
https://192.168.0.244
```

Apres connexion, le tableau de bord affiche les modules de securite comme Threat Hunting, Vulnerability Detection, File Integrity Monitoring, Malware Detection, MITRE ATT&CK et Docker.

Un agent Wazuh a ensuite ete installe sur la machine Linux supervisee. L'agent porte le nom `kevin-vm`, possede l'identifiant `001` et apparait avec le statut `active`. Il remonte les informations de l'hote, notamment l'adresse IP `192.168.0.244`, la version de l'agent `v4.8.2` et le systeme Ubuntu 24.04.4 LTS. Cette etape confirme que le manager Wazuh communique correctement avec l'hote supervise.

**Captures :**

![connexion](image-16.png)
![accueil](image-17.png)
![agent wazuh actif](image-25.png)

## 6. Securisation

### 6.1 Script `harden-linux.sh`

Le script `scripts/harden-linux.sh` applique les premieres mesures de durcissement de la machine Linux.

Il realise les actions suivantes :

- sauvegarde de la configuration SSH ;
- desactivation de l'acces SSH direct au compte root ;
- desactivation de l'authentification SSH par mot de passe si les cles sont en place ;
- desactivation du transfert X11 ;
- activation du pare-feu UFW ;
- autorisation uniquement des ports necessaires.

Commandes :

```bash
./scripts/harden-linux.sh
sudo ufw status verbose
```

Attention : avant de fermer la session SSH, il faut verifier que la reconnexion fonctionne, surtout si l'authentification par mot de passe est desactivee.

**Captures :**

![script](image-19.png)
![permit](image-20.png)
![status verbose](image-18.png)

### 6.2 Justification des mesures

La desactivation de l'acces root distant reduit le risque d'attaque directe sur un compte privilegie. Le pare-feu limite la surface d'exposition. Les permissions controlees sur les fichiers montes dans les conteneurs evitent de donner des droits d'ecriture inutiles.

## 7. Supervision et test de panne

La supervision est realisee avec Uptime Kuma. Une panne volontaire est generee en stoppant le conteneur Nginx.

Commandes :

```bash
docker stop m1tech-nginx
docker start m1tech-nginx
```

Uptime Kuma doit afficher le service Nginx en etat indisponible apres l'arret, puis de nouveau en ligne apres le redemarrage.

**Captures :**

![avant nginx](image-21.png)
![arret nginx](image-22.png)
![alerte Uptime Kuma](image-23.png)
![retour Nginx](image-24.png)

## 8. Detection d'evenements de securite

### 8.1 Script `generate-security-events.sh`

Le script `scripts/generate-security-events.sh` genere volontairement plusieurs evenements observables :

1. appels vers des pages inexistantes sur Nginx ;
2. scan Nmap local si l'outil est installe ;
3. tentative SSH avec un utilisateur invalide.

Commande :

```bash
./scripts/generate-security-events.sh
```

Ces actions servent a produire des traces techniques dans les journaux, afin de demontrer la capacite d'investigation du mini SOC.

### 8.2 Evenement 1 : acces a une page inexistante

```bash
curl http://localhost:8080/admin-test
curl http://localhost:8080/doesnotexist
docker logs m1tech-nginx --tail=50
```

Les requetes vers `/admin-test` et `/doesnotexist` retournent un code HTTP `404 Not Found`. Les logs Nginx confirment la trace de ces acces avec les lignes `GET /admin-test HTTP/1.1" 404` et `GET /doesnotexist HTTP/1.1" 404`. Ce type d'evenement peut indiquer une recherche de pages d'administration ou de chemins sensibles par un attaquant.

### 8.3 Evenement 2 : scan Nmap

```bash
nmap -sV -Pn 127.0.0.1
```

Le scan Nmap permet d'identifier les ports ouverts sur la machine locale. Les resultats montrent notamment SSH `22`, Wazuh en HTTPS `443`, Uptime Kuma `3001`, Nginx `8080` et Wazuh Indexer `9200`. Ce type d'activite correspond a une phase de reconnaissance : un attaquant peut utiliser ces informations pour cibler les services exposes. La detection de scans permet donc d'anticiper une tentative d'intrusion.

### 8.4 Evenement 3 : tentative SSH invalide

```bash
ssh mauvaisuser@127.0.0.1
sudo tail -n 50 /var/log/auth.log
```

Une tentative de connexion SSH a ete realisee avec l'utilisateur inexistant `mauvaisuser`. La connexion est refusee et les journaux `/var/log/auth.log` enregistrent plusieurs traces : `Invalid user mauvaisuser`, `Failed password for invalid user mauvaisuser` et `Connection closed by invalid user mauvaisuser`. Ces evenements sont importants a detecter car ils peuvent indiquer une tentative de brute force ou de reconnaissance sur le service SSH.

Apres installation de l'agent Wazuh `kevin-vm`, ces tentatives sont visibles dans le module Threat Hunting. Le tableau de bord affiche notamment `Authentication failure`, ainsi que des alertes de type `sshd: Attempt to login using a non-existent user`, `PAM: User login failed` et `syslog: User missed the password more than one time`. Ces alertes sont associees a la tactique MITRE `Credential Access`, ce qui confirme l'interet de Wazuh pour l'analyse des tentatives d'authentification suspectes.

**Captures :**

![Nginx](image-26.png)
![Nmap](image-27.png)
![SSH](image-28.png)
![auth.log](image-30.png)
![alertes Wazuh](image-31.png)

## 9. Analyse d'incident

L'incident retenu est le scan Nmap. Il correspond a une phase de reconnaissance technique.

### Chronologie

| Heure | Evenement |
| --- | --- |
| 12:35 | Lancement de `nmap -sV -Pn 127.0.0.1` |
| 12:35 | Identification des ports ouverts |
| 12:36 | Verification des services exposes avec `ss -tulpn` |
| 12:42 | Consultation des journaux et du dashboard |
| 12:59 | Verification des alertes Wazuh liees a l'authentification |

### Analyse technique

Le scan Nmap interroge les ports de la machine pour identifier les services actifs et parfois leurs versions. Ces informations peuvent etre utilisees par un attaquant pour selectionner une vulnerabilite connue. Dans le cadre du TP, le scan a permis d'identifier les services exposes : SSH, Wazuh, Uptime Kuma, Nginx et Wazuh Indexer.

### Impacts potentiels

- cartographie des services exposes ;
- identification de versions vulnerables ;
- preparation d'une attaque ciblee ;
- augmentation du bruit dans les journaux.

### Actions correctives proposees

- limiter les ports ouverts ;
- placer les interfaces d'administration derriere un VPN ;
- activer Fail2Ban ou CrowdSec ;
- utiliser HTTPS avec certificats valides ;
- ajouter des alertes sur les scans repetes ;
- documenter une procedure de reponse aux incidents.

## 10. Perspectives d'evolution

Les ameliorations possibles sont :

- ajout d'agents Wazuh sur d'autres hotes Linux ;
- VPN WireGuard pour l'administration ;
- MFA sur les interfaces critiques ;
- sauvegardes automatisees des volumes Docker ;
- PRA/PCA ;
- gestion des vulnerabilites ;
- reverse proxy HTTPS ;
- integration CrowdSec ou Fail2Ban ;
- centralisation plus complete des journaux.

## 11. Bonus

### 11.1 Bonus 1 : Fail2Ban

Fail2Ban a ete ajoute comme mesure de securite complementaire pour proteger le service SSH contre les tentatives de brute force. L'outil surveille les journaux d'authentification, notamment `/var/log/auth.log`, et peut bannir temporairement une adresse IP apres plusieurs echecs de connexion.

Cette mesure est coherente avec les tests realises dans le projet, car plusieurs tentatives SSH invalides ont ete generees avec l'utilisateur inexistant `mauvaisuser`. Fail2Ban permet donc d'automatiser une premiere reaction defensive face a ce type de comportement.

Commandes d'installation :

```bash
sudo apt update
sudo apt install -y fail2ban
sudo systemctl enable fail2ban
sudo systemctl start fail2ban
sudo systemctl status fail2ban
```

Configuration locale recommandee :

```bash
sudo nano /etc/fail2ban/jail.local
```

Contenu du fichier :

```ini
[sshd]
enabled = true
port = ssh
logpath = /var/log/auth.log
maxretry = 3
findtime = 10m
bantime = 15m
```

Application et verification :

```bash
sudo systemctl restart fail2ban
sudo fail2ban-client status
sudo fail2ban-client status sshd
```

**Captures conseillees :**

![sudo systemctl status fail2ban](image-37.png);
![sudo fail2ban-client status](image-38.png)
![sudo fail2ban-client status sshd](image-39.png)
- eventuellement une tentative SSH invalide suivie du compteur d'echecs Fail2Ban.

### 11.2 Bonus 2 : Automatisation des controles

Un script d'automatisation a ete ajoute dans le dossier `scripts/` afin de verifier rapidement l'etat general de l'infrastructure. Le script s'appelle :

```text
scripts/check-services.sh
```

Il realise les controles suivants :

- liste des conteneurs Docker actifs ;
- ports exposes sur la machine ;
- etat du pare-feu UFW ;
- etat de Fail2Ban et de la jail SSH ;
- tests HTTP/HTTPS sur Nginx, Uptime Kuma et Wazuh.

Commandes :

```bash
cd ~/mini-soc-m1
chmod +x scripts/check-services.sh
./scripts/check-services.sh
```

Ce script facilite les controles de maintenance et rend les verifications reproductibles. Il permet aussi de fournir rapidement des preuves techniques pour les annexes du projet.

**Captures conseillees :**

- execution complete de `./scripts/check-services.sh` ;
![docker](image-40.png)
![port](image-41.png)
![ufw](image-42.png)
![f2b](image-43.png)
![https](image-44.png)

## 12. Conclusion

Le projet a permis de deployer une premiere plateforme de supervision et de detection adaptee a une PME. Nginx, MariaDB et Uptime Kuma fournissent les services de demonstration et de supervision. Wazuh, deploye via sa stack officielle single-node, apporte la brique SOC avec un dashboard fonctionnel en HTTPS et un agent actif sur la machine Linux.

Cette infrastructure reste volontairement simple, mais elle est documentee, reproductible et evolutive. Les bonus Fail2Ban et automatisation renforcent la securite SSH et facilitent l'exploitation quotidienne. L'ensemble constitue une base solide pour renforcer progressivement la maturite cyber de M1Tech Solutions.
