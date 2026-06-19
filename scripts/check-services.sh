#!/usr/bin/env bash
set -euo pipefail

echo "=== Conteneurs Docker actifs ==="
docker ps

echo
echo "=== Ports exposes ==="
ss -tulpn

echo
echo "=== Pare-feu UFW ==="
sudo ufw status verbose

echo
echo "=== Fail2Ban SSH ==="
if command -v fail2ban-client >/dev/null 2>&1; then
  sudo fail2ban-client status || true
  sudo fail2ban-client status sshd || true
else
  echo "Fail2Ban n'est pas installe."
fi

echo
echo "=== Tests HTTP/HTTPS ==="
curl -I http://localhost:8080 || true
curl -I http://localhost:3001 || true
curl -k -I https://localhost || true

echo
echo "Verification terminee."

