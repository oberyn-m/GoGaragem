#!/usr/bin/env bash
# Confere quem pode mudar o perfil de um usuário, usando o site rodando em $SITE.
set -euo pipefail
SITE=${SITE:-http://localhost:8000}
DB=(mysql -h127.0.0.1 -uroot -proot -N estacionamento)
SENHA="teste-$RANDOM$RANDOM"
HASH=$(SENHA="$SENHA" php -r 'echo password_hash(getenv("SENHA"), PASSWORD_BCRYPT);')
TMP=$(mktemp -d)

"${DB[@]}" 2>/dev/null <<SQL
INSERT INTO users (id, ip_address, username, password, email, created_on, active, first_name, last_name) VALUES
  (1, '', 'chefe', '$HASH', 'admin@teste.local', 1, 1, 'Admin', 'Teste'),
  (2, '', 'balcao', '$HASH', 'atendente@teste.local', 1, 1, 'Balcao', 'Teste');
INSERT INTO users_groups (user_id, group_id) VALUES (1, 1), (2, 2);
SQL

perfil() { "${DB[@]}" -e 'SELECT group_id FROM users_groups WHERE user_id = 2' 2>/dev/null; }
entrar() { curl -s -o "$TMP/saida" -w '%{redirect_url}' -c "$TMP/$1" -b "$TMP/$1" -d "email=$1@teste.local" --data-urlencode "password=$SENHA" "$SITE/login/auth"; }
editar() { # quem, perfil, nome
  curl -s -o "$TMP/saida" -w '%{http_code}' -b "$TMP/$1" -c "$TMP/$1" "$SITE/usuarios/core/2" \
    -d "first_name=$3&last_name=Teste&username=balcao&email=atendente@teste.local&usuario_id=2&perfil=$2&active=1&password=&confirmacao="
}
confere() { # descrição, esperado, obtido
  if [ "$2" = "$3" ]; then echo "ok: $1"; else echo "FALHOU: $1 (esperado $2, obtido $3)"; sed 's/<[^>]*>//g' "$TMP/saida" | grep -v '^\s*$' | head -60; exit 1; fi
}

confere 'tela de login abre' 200 "$(curl -s -o /dev/null -w '%{http_code}' "$SITE/login")"
confere 'atendente entra' "$SITE/" "$(entrar atendente)"
confere 'administrador entra' "$SITE/" "$(entrar admin)"
confere 'edição do atendente é aceita' 303 "$(editar atendente 1 Balcao1)"
confere 'atendente edita o próprio nome' Balcao1 "$("${DB[@]}" -e 'SELECT first_name FROM users WHERE id = 2' 2>/dev/null)"
confere 'atendente não vira administrador' 2 "$(perfil)"
confere 'edição do administrador é aceita' 303 "$(editar admin 1 Balcao2)"
confere 'administrador muda o perfil de outro usuário' 1 "$(perfil)"
