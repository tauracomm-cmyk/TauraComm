#!/bin/bash
# verificar-instalacao.sh
# Confere a instalacao inteira e mostra OK / FALTA / AVISO para cada item.
# Nao altera nada e nao abre nem fecha programas.
set -u

BASE="${SF2HD_BASE:-$HOME/Games/SF2HD}"
GAME="$BASE/SF2HD"
WDIR="$BASE/wine-cx24/wswine.bundle"
PREFIX="$BASE/prefix-cx24"
FC="${FIGHTCADE_DIR:-/Applications/FightCade2.app/Contents/MacOS}"
falhas=0

ok()    { echo "OK     $*"; }
falta() { echo "FALTA  $*"; falhas=$((falhas+1)); }
aviso() { echo "AVISO  $*"; }

echo "== Sistema"
[ "$(uname -s)" = "Darwin" ] && ok "macOS" || falta "nao e macOS"
[ "$(uname -m)" = "arm64" ] && ok "Apple Silicon (arm64)" || aviso "nao e Apple Silicon ($(uname -m)); o tutorial foi feito para Apple Silicon"
if /usr/bin/pgrep -q oahd || [ -d /Library/Apple/usr/libexec/oah ]; then ok "Rosetta 2 presente"; else aviso "Rosetta 2 nao encontrada (o Wine e o Fightcade de Mac sao Intel)"; fi

echo "== Wine CrossOver 24 + DXMT"
[ -x "$WDIR/bin/wine" ] && ok "wine: $WDIR/bin/wine" || falta "wine CX24 em $WDIR/bin/wine"
if [ -x "$WDIR/bin/wine" ]; then "$WDIR/bin/wine" --version 2>/dev/null | sed 's/^/       versao: /'; fi
DX=""
for d in $(find "$WDIR" -type d -name x86_64-windows 2>/dev/null); do [ -f "$d/winemetal.dll" ] && DX="$d"; done
[ -n "$DX" ] && ok "DXMT (winemetal.dll) em $DX" || falta "DXMT v0.81 nao instalado no Wine"
[ -e "$WDIR/lib/libfreetype.6.dylib" ] && ok "libfreetype.6.dylib em wswine.bundle/lib" || falta "libfreetype.6.dylib (menu sem texto) - rode corrigir-fontes-menu.sh"
[ -d "$PREFIX" ] && ok "prefixo $PREFIX" || aviso "prefixo ainda nao criado (abre na primeira execucao)"
[ -d "$PREFIX/drive_c/Temp" ] && ok "C:\\Temp existe" || aviso "C:\\Temp ainda nao existe (o inicializador cria)"

echo "== Jogo"
[ -f "$GAME/SF2HD.exe" ] && ok "SF2HD.exe" || falta "SF2HD.exe em $GAME"
[ -f "$GAME/fcadefbneo.exe" ] && ok "fcadefbneo.exe (emulador HD)" || falta "fcadefbneo.exe em $GAME"
[ -d "$GAME/sf2hd" ] && ok "pasta sf2hd/ (arte HD)" || falta "pasta sf2hd/"
if [ -f "$GAME/roms/sf2ce.zip" ]; then
  if bash "$(dirname "$0")/verificar-rom.sh" "$GAME/roms/sf2ce.zip" >/dev/null 2>&1; then ok "ROM sf2ce.zip conferida"; else falta "ROM em $GAME/roms/sf2ce.zip nao confere com sf2ce World 920513"; fi
else
  falta "ROM $GAME/roms/sf2ce.zip"
fi

echo "== Controle"
if [ -f "$PREFIX/user.reg" ]; then
  if grep -A6 '^\[Software\\\\Wine\\\\Drivers\\\\winebus\]' "$PREFIX/user.reg" | grep -qi '"Enable SDL"=dword:00000000'; then ok '"Enable SDL"=0'; else aviso '"Enable SDL"=0 nao aplicado (so precisa se o controle falhar)'; fi
else
  aviso "user.reg ainda nao existe"
fi

echo "== Fightcade"
[ -d "/Applications/FightCade2.app" ] && ok "FightCade2.app" || falta "/Applications/FightCade2.app"
if [ -f "$FC/VERSION.txt" ]; then echo "       versao: $(cat "$FC/VERSION.txt")"; fi
if [ -d "$FC/emulator/fbneo" ]; then
  if [ -f "$GAME/fcadefbneo.exe" ] && cmp -s "$GAME/fcadefbneo.exe" "$FC/emulator/fbneo/fcadefbneo.exe"; then ok "emulador HD dentro do Fightcade"; else aviso "Fightcade ainda usa o emulador original - rode integrar-fightcade.sh"; fi
  [ -f "$FC/emulator/fbneo/ROMs/sf2ce.zip" ] && ok "ROM no Fightcade ($FC/emulator/fbneo/ROMs/sf2ce.zip)" || falta "ROM no Fightcade"
  if [ -f "$FC/emulator/fcade.sh" ] && grep -q 'SF2HD-WRAPPER-CX24' "$FC/emulator/fcade.sh"; then ok "wrapper Wine CX24 no fcade.sh"; else aviso "fcade.sh ainda e o original - rode integrar-fightcade.sh"; fi
fi

echo "== Atalhos"
for n in "Street Fighter II HD" "Fightcade (SF2HD Online)"; do
  if [ -d "/Applications/$n.app" ] || [ -d "$HOME/Applications/$n.app" ]; then ok "app $n"; else aviso "app $n nao encontrado"; fi
  if [ -e "$HOME/Desktop/$n" ] || [ -L "$HOME/Desktop/$n" ]; then ok "atalho na Mesa: $n"; else aviso "atalho na Mesa nao encontrado: $n"; fi
done
[ -x "$BASE/iniciar.sh" ] && ok "iniciar.sh" || falta "iniciar.sh"
[ -x "$BASE/iniciar-fightcade.sh" ] && ok "iniciar-fightcade.sh" || falta "iniciar-fightcade.sh"

echo
if [ "$falhas" -eq 0 ]; then echo "RESULTADO: nenhum item obrigatorio faltando."; exit 0; fi
echo "RESULTADO: $falhas item(ns) faltando."
exit 1
