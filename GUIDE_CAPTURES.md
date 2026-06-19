# Guide des captures a prendre

Ce fichier sert de pense-bete pendant le TP. Prends les captures au moment indique, puis range-les dans `captures/` avec des noms clairs.

## 1. Avant Docker

Commandes :

```bash
ip a
cat /etc/os-release
whoami
```

Captures :

- `01-ip-serveur.png` : IP `192.168.0.244` visible.
- `02-version-linux.png` : version Debian/Ubuntu.
- `03-utilisateur-non-root.png` : utilisateur `kevin`.

## 2. Installation Docker

Commandes :

```bash
chmod +x scripts/*.sh
./scripts/install-docker.sh
docker --version
docker compose version
groups
```

Captures :

- `04-install-docker.png` : fin du script.
- `05-docker-version.png` : versions Docker et Compose.
- `06-groupe-docker.png` : utilisateur dans le groupe Docker.

## 3. Deploiement des conteneurs

Commandes :

```bash
cp .env.example .env
docker compose config
docker compose up -d
docker ps
ss -tulpn
```

Captures :

- `07-compose-config.png` : validation sans erreur.
- `08-docker-ps.png` : conteneurs actifs.
- `09-ports-exposes.png` : ports 8080, 3001, 5601 visibles.

## 4. Services web

URLs :

```text
http://192.168.0.244:8080
http://192.168.0.244:3001
https://192.168.0.244:5601
```

Captures :

- `10-nginx-site.png` : page M1Tech Solutions.
- `11-uptime-kuma-dashboard.png` : dashboard Uptime Kuma.
- `12-wazuh-dashboard.png` : dashboard Wazuh.

## 5. Securisation

Commandes :

```bash
./scripts/harden-linux.sh
sudo ufw status verbose
sudo grep -E "PermitRootLogin|PasswordAuthentication|X11Forwarding" /etc/ssh/sshd_config
```

Captures :

- `13-ufw-status.png` : pare-feu actif.
- `14-ssh-hardening.png` : options SSH durcies.

## 6. Supervision et panne

Commandes :

```bash
docker stop m1tech-nginx
docker start m1tech-nginx
```

Captures :

- `15-kuma-up.png` : Nginx en UP.
- `16-docker-stop-nginx.png` : commande d'arret.
- `17-kuma-down.png` : alerte DOWN.
- `18-kuma-recovery.png` : retour UP.

## 7. Evenements de securite

Commandes :

```bash
./scripts/generate-security-events.sh
curl http://localhost:8080/admin-test
nmap -sV -Pn 127.0.0.1
ssh mauvaisuser@127.0.0.1
sudo tail -n 50 /var/log/auth.log
docker logs m1tech-nginx --tail=50
```

Captures :

- `19-curl-404.png` : page inexistante.
- `20-nginx-logs-404.png` : logs Nginx.
- `21-nmap-scan.png` : sortie Nmap.
- `22-ssh-invalid.png` : tentative SSH invalide.
- `23-auth-log.png` : trace dans `auth.log`.
- `24-wazuh-events.png` : evenements ou alertes Wazuh.

## 8. Analyse d'incident

Captures :

- `25-chronologie-incident.png` : notes ou tableau chronologique.
- `26-ports-verification.png` : sortie `ss -tulpn`.
- `27-wazuh-incident-detail.png` : detail d'un evenement dans Wazuh.

