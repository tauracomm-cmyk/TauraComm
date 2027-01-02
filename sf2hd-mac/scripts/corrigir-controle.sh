#!/bin/bash
# corrigir-controle.sh
# Corrige controle/joystick que nao responde ou se comporta errado no Wine.
# Correcao usada em 31/12/2026: chave do registro do Wine
#   HKCU\Software\Wine\Drivers\winebus  "Enable SDL"=dword:00000000
# Faz backup do user.reg antes de mexer. Idempotente.
set -u

BASE="${SF2HD_BASE:-$HOME/Games/SF2HD}"
PREFIX="$BASE/prefix-cx24"
WINE="$BASE/wine-cx24/wswine.bundle/bin/wine"
REG="$PREFIX/user.reg"

if [ ! -f "$REG" ]; then
  echo "ERRO: prefixo ainda nao existe ($REG). Abra o jogo uma vez antes."
  exit 2
fi

if grep -A6 '^\[Software\\\\Wine\\\\Drivers\\\\winebus\]' "$REG" | grep -qi '"Enable SDL"=dword:00000000'; then
  echo "OK: \"Enable SDL\"=0 ja esta aplicado. Nada a fazer."
  exit 0
fi

BK="$PREFIX/user.reg.backup-$(date +%Y%m%d-%H%M%S)"
cp -p "$REG" "$BK"
echo "Backup criado: $BK"

if [ ! -x "$WINE" ]; then
  echo "ERRO: wine nao encontrado em $WINE. O backup foi feito; nada foi alterado."
  exit 2
fi

WINEPREFIX="$PREFIX" WINEDEBUG=-all "$WINE" reg add 'HKCU\Software\Wine\Drivers\winebus' /v 'Enable SDL' /t REG_DWORD /d 0 /f
status=$?
# o wineserver grava o user.reg ao encerrar
WINEPREFIX="$PREFIX" "$BASE/wine-cx24/wswine.bundle/bin/wineserver" -w 2>/dev/null || true

if grep -A6 '^\[Software\\\\Wine\\\\Drivers\\\\winebus\]' "$REG" | grep -qi '"Enable SDL"=dword:00000000'; then
  echo "OK: \"Enable SDL\"=0 aplicado. Feche e abra o jogo para valer."
  exit 0
fi
echo "ERRO: a chave nao apareceu no user.reg (codigo do wine: $status). Para voltar: cp \"$BK\" \"$REG\""
exit 1
