# Checklist de rendu

## Rapport PDF

- [ ] Introduction et contexte M1Tech Solutions
- [ ] Analyse du besoin et incidents recents
- [ ] Schema reseau insere
- [ ] Schema logique insere
- [ ] Cartographie des flux inseree
- [ ] Plan d'adressage explique
- [ ] Technologies justifiees
- [ ] Mesures de securisation justifiees
- [ ] Supervision Uptime Kuma documentee
- [ ] 3 evenements de securite documentes
- [ ] Analyse d'incident complete
- [ ] Perspectives d'evolution
- [ ] Conclusion

## Captures obligatoires

- [ ] Version de la machine Linux
- [ ] Adresse IP de la machine
- [ ] Docker installe
- [ ] Liste des conteneurs actifs
- [ ] Ports exposes
- [ ] Page web Nginx
- [ ] Dashboard Uptime Kuma
- [ ] Panne detectee par Uptime Kuma
- [ ] Retour a l'etat UP
- [ ] Dashboard Wazuh
- [ ] Alertes ou evenements Wazuh

## Annexes ZIP

- [ ] `README.md`
- [ ] `docker-compose.yml`
- [ ] `.env.example`
- [ ] `commandes.txt`
- [ ] dossier `schemas/`
- [ ] dossier `scripts/`
- [ ] dossier `captures/` complete
- [ ] dossier `logs/` complete
- [ ] rapport PDF final

## Commandes de validation

```bash
docker compose config
docker compose up -d
docker ps
curl -I http://localhost:8080
curl -I http://localhost:3001
curl -k -I https://localhost:5601
./scripts/generate-security-events.sh
```

