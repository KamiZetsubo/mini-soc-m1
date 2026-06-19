# Mini SOC M1Tech Solutions

Projet de hackathon M1 Infrastructures Reseaux & Cybersecurite : deploiement d'un mini SOC open source pour une PME.

## Services deployes

| Service | Role | URL / Port |
| --- | --- | --- |
| Nginx | Site web institutionnel | http://SERVEUR:8080 |
| MariaDB | Base de donnees metier | port interne 3306 |
| Uptime Kuma | Supervision disponibilite | http://SERVEUR:3001 |
| Wazuh Manager | Collecte et correlation securite | 1514, 1515, 55000 |
| Wazuh Indexer | Stockage des evenements | 9200 interne |
| Wazuh Dashboard | Interface SOC | https://SERVEUR:5601 |

## Prerequis

- Debian 12 ou Ubuntu Server 24.04
- Docker et Docker Compose
- 4 Go RAM minimum, 8 Go recommandes pour Wazuh
- Ports ouverts : 22, 8080, 3001, 5601

## Demarrage rapide

```bash
cd mini-soc-m1
cp .env.example .env
docker compose up -d
docker ps
```

Avant le rendu, executer aussi :

```bash
docker compose config
```

Cette commande valide la syntaxe Compose sur la machine Linux de deploiement.

Acces par defaut :

- Nginx : `http://IP_SERVEUR:8080`
- Uptime Kuma : `http://IP_SERVEUR:3001`
- Wazuh Dashboard : `https://IP_SERVEUR:5601`

Les identifiants Wazuh par defaut sont a changer dans `.env` avant rendu.

Note : la stack Wazuh consomme plus de ressources que les autres services. Si le dashboard ne demarre pas du premier coup, verifier la memoire disponible, les logs des trois conteneurs Wazuh et la valeur Linux `vm.max_map_count`.

```bash
sudo sysctl -w vm.max_map_count=262144
docker compose logs wazuh.indexer wazuh.manager wazuh.dashboard
```

## Tests attendus

1. Verifier que les conteneurs sont actifs :

```bash
docker ps
```

2. Tester le site web :

```bash
curl -I http://localhost:8080
curl http://localhost:8080/doesnotexist
```

3. Simuler une panne pour Uptime Kuma :

```bash
docker stop m1tech-nginx
docker start m1tech-nginx
```

4. Generer des evenements de securite :

```bash
ssh mauvaisuser@127.0.0.1
nmap -sV -Pn 127.0.0.1
curl http://localhost:8080/admin-test
```

## Contenu des annexes

- `docker-compose.yml` : stack de conteneurs
- `nginx/` : site web et configuration Nginx
- `scripts/` : installation, securisation et tests
- `schemas/` : schemas Mermaid exportables en PNG/PDF
- `rapport/rapport-mini-soc.md` : trame complete du rapport
- `commandes.txt` : journal des commandes principales
- `captures/` et `logs/` : dossiers a completer avec les preuves reelles
