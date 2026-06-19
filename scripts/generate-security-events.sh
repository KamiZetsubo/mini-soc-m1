#!/usr/bin/env bash
set -euo pipefail

echo "[1/3] Generation de 404 Nginx"
curl -s -o /dev/null -w "%{http_code}\n" http://localhost:8080/admin-test || true
curl -s -o /dev/null -w "%{http_code}\n" http://localhost:8080/doesnotexist || true

echo "[2/3] Scan Nmap local si nmap est installe"
if command -v nmap >/dev/null 2>&1; then
  nmap -sV -Pn 127.0.0.1 || true
else
  echo "nmap absent: installer avec sudo apt install nmap"
fi

echo "[3/3] Tentative SSH invalide"
ssh -o PreferredAuthentications=password -o PubkeyAuthentication=no -o StrictHostKeyChecking=no mauvaisuser@127.0.0.1 true || true

echo "Verifier ensuite /var/log/auth.log, les logs Nginx et le dashboard Wazuh."

