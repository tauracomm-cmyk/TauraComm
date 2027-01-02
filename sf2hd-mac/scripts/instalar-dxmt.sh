#!/bin/bash
# instalar-dxmt.sh
# Coloca o DXMT v0.81 dentro do Wine CrossOver 24 (wine-cx24/wswine.bundle).
# Uso: bash scripts/instalar-dxmt.sh /caminho/dxmt-v0.81.tar.gz
# Confere o SHA256 do pacote oficial. Faz backup dos arquivos do Wine que substituir.
set -u

BASE="${SF2HD_BASE:-$HOME/Games/SF2HD}"
WDIR="$BASE/wine-cx24/wswine.bundle"
PKG="${1:-}"
SHA_OK="476e59eccd974c3dc74510ea8a9d8d923684414ff1a67c3c76d919cc05eccbe3"

if [ -z "$PKG" ] || [ ! -f "$PKG" ]; then
  echo "Uso: bash scripts/instalar-dxmt.sh /caminho/dxmt-v0.81.tar.gz"
  echo "Download oficial: https://github.com/3Shain/dxmt/releases/download/v0.81/dxmt-v0.81.tar.gz"
  exit 2
fi
if [ ! -d "$WDIR" ]; then
  echo "ERRO: Wine CrossOver 24 nao encontrado em $WDIR"
  exit 2
fi

SHA="$(shasum -a 256 "$PKG" | awk '{print $1}')"
if [ "$SHA" != "$SHA_OK" ]; then
  echo "ERRO: SHA256 diferente do DXMT v0.81 oficial."
  echo "  esperado: $SHA_OK"
  echo "  obtido:   $SHA"
  exit 1
fi
echo "SHA256 do DXMT v0.81 confere."

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
tar -xzf "$PKG" -C "$TMP"

WIN_SRC="$TMP/v0.81/x86_64-windows"
UNIX_SRC="$TMP/v0.81/x86_64-unix"

# Descobre onde o Wine guarda as DLLs e os .so.
WIN_DST="$(find "$WDIR" -type d -path '*x86_64-windows' 2>/dev/null | head -1)"
UNIX_DST="$(find "$WDIR" -type d -path '*x86_64-unix' 2>/dev/null | head -1)"
if [ -z "$WIN_DST" ] || [ -z "$UNIX_DST" ]; then
  echo "ERRO: nao achei as pastas x86_64-windows / x86_64-unix dentro de $WDIR"
  find "$WDIR" -maxdepth 4 -type d | head -40
  exit 1
fi
echo "DLLs do Wine em: $WIN_DST"
echo "Libs unix do Wine em: $UNIX_DST"

BKD="$BASE/backup-dxmt-$(date +%Y%m%d-%H%M%S)"
copiar() {
  src="$1"; dst="$2"
  nome="$(basename "$src")"
  if [ -f "$dst/$nome" ] && cmp -s "$src" "$dst/$nome"; then
    echo "ja instalado: $nome"
    return 0
  fi
  if [ -e "$dst/$nome" ]; then
    mkdir -p "$BKD"
    cp -p "$dst/$nome" "$BKD/$nome"
  fi
  cp -p "$src" "$dst/$nome"
  echo "copiado: $nome"
}

for f in d3d11.dll dxgi.dll d3d10core.dll winemetal.dll; do
  [ -f "$WIN_SRC/$f" ] && copiar "$WIN_SRC/$f" "$WIN_DST"
done
[ -f "$UNIX_SRC/winemetal.so" ] && copiar "$UNIX_SRC/winemetal.so" "$UNIX_DST"

[ -d "$BKD" ] && echo "Arquivos originais do Wine guardados em: $BKD"
echo "OK: DXMT v0.81 instalado."
