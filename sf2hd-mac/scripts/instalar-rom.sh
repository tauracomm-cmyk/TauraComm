#!/bin/bash
# instalar-rom.sh
# Confere a ROM que a pessoa indicou e copia para os lugares certos, sempre com o nome sf2ce.zip.
# Uso: bash scripts/instalar-rom.sh "/caminho/para/o/arquivo/da/pessoa.zip"
# Nunca baixa ROM. So usa o arquivo que a pessoa indicou.
set -u

AQUI="$(cd "$(dirname "$0")" && pwd)"
BASE="${SF2HD_BASE:-$HOME/Games/SF2HD}"
GAME="$BASE/SF2HD"
FC="${FIGHTCADE_DIR:-/Applications/FightCade2.app/Contents/MacOS}"
ARQ="${1:-}"

if [ -z "$ARQ" ]; then
  echo "Uso: bash scripts/instalar-rom.sh \"/caminho/do/sf2ce.zip da pessoa\""
  exit 2
fi

bash "$AQUI/verificar-rom.sh" "$ARQ"
st=$?
if [ "$st" -ne 0 ]; then
  echo "A ROM nao foi instalada."
  exit "$st"
fi

[ -d "$GAME" ] || { echo "ERRO: pasta do jogo nao encontrada: $GAME"; exit 2; }

mkdir -p "$GAME/roms"
if cmp -s "$ARQ" "$GAME/roms/sf2ce.zip"; then
  echo "ja instalada: $GAME/roms/sf2ce.zip"
else
  [ -f "$GAME/roms/sf2ce.zip" ] && cp -p "$GAME/roms/sf2ce.zip" "$GAME/roms/sf2ce.zip.anterior"
  cp -p "$ARQ" "$GAME/roms/sf2ce.zip"
  echo "copiada: $GAME/roms/sf2ce.zip"
fi

if [ -d "$FC/emulator/fbneo" ]; then
  mkdir -p "$FC/emulator/fbneo/ROMs"
  if cmp -s "$ARQ" "$FC/emulator/fbneo/ROMs/sf2ce.zip"; then
    echo "ja instalada: $FC/emulator/fbneo/ROMs/sf2ce.zip"
  else
    cp -p "$ARQ" "$FC/emulator/fbneo/ROMs/sf2ce.zip"
    echo "copiada: $FC/emulator/fbneo/ROMs/sf2ce.zip"
  fi
else
  echo "Fightcade ainda nao instalado; a copia para o Fightcade sera feita por integrar-fightcade.sh."
fi
echo "OK: ROM instalada."
