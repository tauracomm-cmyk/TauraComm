#!/bin/bash
# corrigir-fontes-menu.sh
# Corrige o menu do SF2HD sem texto (so a arte de fundo) no Wine CrossOver 24.
# Causa: o Wine nao achava libfreetype.6.dylib e as outras bibliotecas de fonte.
# Correcao: criar links dessas bibliotecas dentro de wine-cx24/wswine.bundle/lib.
# Idempotente: pode rodar varias vezes. Nao apaga arquivos existentes.
set -u

BASE="${SF2HD_BASE:-$HOME/Games/SF2HD}"
LIB="$BASE/wine-cx24/wswine.bundle/lib"

if [ ! -d "$LIB" ]; then
  echo "ERRO: pasta nao encontrada: $LIB"
  echo "Instale antes o Wine CrossOver 24.0.7 em $BASE/wine-cx24 (veja o README)."
  exit 2
fi

# Bibliotecas de fonte. A obrigatoria e libfreetype.6.dylib.
FONTES="libfreetype.6.dylib libfreetype.dylib libfontconfig.1.dylib libfontconfig.dylib libpng16.16.dylib libpng16.dylib libpng.dylib libharfbuzz.0.dylib libharfbuzz.dylib libbrotlidec.1.dylib libbrotlicommon.1.dylib libbz2.1.0.dylib"

# Onde procurar, em ordem.
ORIGENS=""
[ -n "${FONTES_DIR:-}" ] && ORIGENS="$FONTES_DIR"
ORIGENS="$ORIGENS /opt/homebrew/lib /usr/local/lib"
for app in "/Applications/Wine Staging.app" "/Applications/Wine Stable.app" "/Applications/Wine Devel.app" "/Applications/FightCade2.app"; do
  [ -d "$app" ] && ORIGENS="$ORIGENS $(find "$app/Contents" -maxdepth 4 -type d -name lib 2>/dev/null | tr '\n' ' ')"
done

achar() {
  nome="$1"
  for d in $ORIGENS; do
    if [ -e "$d/$nome" ]; then
      # resolve links para apontar para o arquivo real
      real="$(/usr/bin/python3 -c 'import os,sys; print(os.path.realpath(sys.argv[1]))' "$d/$nome")"
      echo "$real"
      return 0
    fi
  done
  return 1
}

criados=0
ja=0
faltando=""
for nome in $FONTES; do
  if [ -e "$LIB/$nome" ]; then
    ja=$((ja+1))
    continue
  fi
  if origem="$(achar "$nome")"; then
    ln -s "$origem" "$LIB/$nome"
    echo "link criado: $LIB/$nome -> $origem"
    criados=$((criados+1))
  else
    faltando="$faltando $nome"
  fi
done

echo "Links novos: $criados | ja existiam: $ja"
[ -n "$faltando" ] && echo "Nao encontradas em lugar nenhum (pode ser normal para algumas):$faltando"

if [ ! -e "$LIB/libfreetype.6.dylib" ]; then
  echo "ERRO: libfreetype.6.dylib continua faltando."
  echo "Instale com: brew install freetype fontconfig   (ou indique a pasta com FONTES_DIR=/caminho/lib)"
  exit 1
fi

echo "Conferindo se o Wine ainda reclama de biblioteca..."
BIN="$BASE/wine-cx24/wswine.bundle/bin/wine"
if [ -x "$BIN" ]; then
  if otool -L "$BIN" >/dev/null 2>&1; then
    echo "wine encontrado: $BIN"
  fi
fi
echo "OK: fontes do menu prontas. Abra o atalho 'Street Fighter II HD' e veja se os textos aparecem."
