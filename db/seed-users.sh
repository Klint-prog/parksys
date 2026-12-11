#!/bin/sh
# Cria os usuários iniciais com senhas vindas do ambiente.
# Roda apenas na primeira inicialização do volume (docker-entrypoint-initdb.d).
set -eu

if [ -z "${SEED_ADMIN_PASSWORD:-}" ] || [ -z "${SEED_OPERATOR_PASSWORD:-}" ] || [ -z "${SEED_VIEWER_PASSWORD:-}" ]; then
  echo "FATAL: defina SEED_ADMIN_PASSWORD, SEED_OPERATOR_PASSWORD e SEED_VIEWER_PASSWORD." >&2
  exit 1
fi

psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" \
  -v admin_password="$SEED_ADMIN_PASSWORD" \
  -v operator_password="$SEED_OPERATOR_PASSWORD" \
  -v viewer_password="$SEED_VIEWER_PASSWORD" <<'SQL'
INSERT INTO users (name, email, password_hash, role) VALUES
  ('Administrador', 'admin@parkingsystem.com', crypt(:'admin_password', gen_salt('bf')), 'admin'),
  ('Operador João', 'joao@parkingsystem.com', crypt(:'operator_password', gen_salt('bf')), 'operator'),
  ('Viewer Ana', 'ana@parkingsystem.com', crypt(:'viewer_password', gen_salt('bf')), 'viewer')
ON CONFLICT (email) DO NOTHING;
SQL
