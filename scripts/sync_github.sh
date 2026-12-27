#!/usr/bin/env bash
set -Eeuo pipefail

ROOT="$(git rev-parse --show-toplevel 2>/dev/null)" || {
  echo "ERRO: execute este script dentro do repositório IA JRA PROJECT." >&2
  exit 1
}
cd "$ROOT"

BRANCH="$(git branch --show-current)"
if [[ -z "$BRANCH" ]]; then
  echo "ERRO: HEAD destacado. Troque para uma branch antes de sincronizar." >&2
  exit 1
fi
if [[ "$BRANCH" == "main" && "${JRA_ALLOW_MAIN:-0}" != "1" ]]; then
  echo "BLOQUEADO: sincronização direta na main desativada."
  echo "Use uma branch de desenvolvimento ou defina JRA_ALLOW_MAIN=1 conscientemente."
  exit 2
fi

REMOTE="$(git remote get-url origin)"
if [[ "$REMOTE" != *"github.com"* ]]; then
  echo "ERRO: o remote origin não parece apontar para GitHub." >&2
  exit 1
fi

MESSAGE="${1:-chore: sincroniza atualização do IA JRA PROJECT}"
git add -A

if git diff --cached --quiet; then
  echo "Nada para sincronizar."
  exit 0
fi

# Bloqueia arquivos sensíveis mesmo que tenham sido adicionados com git add -f.
if git diff --cached --name-only | grep -Eiq '(^|/)(\.env([^/]*)?|id_rsa|id_ed25519|credentials\.json|secrets?\.json)$|\.(pem|key|p12|pfx|jks|keystore)$'; then
  echo "BLOQUEADO: arquivo sensível detectado entre os arquivos preparados." >&2
  git diff --cached --name-only
  exit 3
fi

if git diff --cached --no-ext-diff | grep -Eiq 'gh[pousr]_[A-Za-z0-9_]{20,}|AIza[0-9A-Za-z_-]{30,}|-----BEGIN (RSA |EC |OPENSSH )?PRIVATE KEY-----'; then
  echo "BLOQUEADO: possível credencial ou chave privada detectada no conteúdo." >&2
  exit 3
fi

git diff --cached --check
git commit -m "$MESSAGE"
git push -u origin "$BRANCH"

echo
echo "Sincronização concluída: $BRANCH"
echo "Remote: $REMOTE"
