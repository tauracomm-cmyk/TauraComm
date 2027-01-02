#!/bin/bash
# integrar-fightcade.sh
# Coloca o emulador HD do SF2HD e a ROM da pessoa dentro do Fightcade 2 nativo do Mac,
# e faz o Fightcade abrir esse emulador pelo Wine CrossOver 24.
#
# Uso: bash scripts/integrar-fightcade.sh
#
# O que faz:
#  1. Guarda copia do emulador original do Fightcade (fcadefbneo.exe.original-fightcade).
#  2. Copia fcadefbneo.exe do SF2HD e a pasta sf2hd/ (arte HD) para emulator/fbneo.
#  3. Copia a ROM da pessoa para emulator/fbneo/ROMs/sf2ce.zip.
#  4. Troca emulator/fcade.sh por um wrapper que chama o Wine CX24 (guarda o original).
# Idempotente. Nao fecha o Fightcade nem outros processos: se estiver aberto, avisa e para.
set -u

BASE="${SF2HD_BASE:-$HOME/Games/SF2HD}"
GAME="$BASE/SF2HD"
FC="${FIGHTCADE_DIR:-/Applications/FightCade2.app/Contents/MacOS}"
EMU="$FC/emulator"
FB="$EMU/fbneo"
WDIR="$BASE/wine-cx24/wswine.bundle"

erro() { echo "ERRO: $*"; exit 1; }

[ -d "$FC" ] || erro "Fightcade nao encontrado em $FC"
[ -f "$GAME/fcadefbneo.exe" ] || erro "fcadefbneo.exe do SF2HD nao encontrado em $GAME"
[ -d "$GAME/sf2hd" ] || erro "pasta sf2hd/ nao encontrada em $GAME"
[ -f "$GAME/roms/sf2ce.zip" ] || erro "ROM nao encontrada em $GAME/roms/sf2ce.zip (rode antes a etapa da ROM)"
[ -x "$WDIR/bin/wine" ] || erro "Wine CrossOver 24 nao encontrado em $WDIR"
[ -d "$FB" ] || erro "pasta do emulador fbneo nao encontrada em $FB (abra o Fightcade uma vez e feche)"

if pgrep -f 'FightCade2.app/Contents/MacOS/Fightcade2' >/dev/null 2>&1; then
  echo "O Fightcade esta aberto. Peca para a pessoa fechar o Fightcade e rode de novo."
  echo "Nao feche o programa por conta propria."
  exit 3
fi
if [ ! -w "$FB" ] || [ ! -w "$EMU" ]; then
  erro "sem permissao de escrita em $FB. Rode com permissao de administrador so se a pessoa autorizar."
fi

# 1. backup do emulador original
if [ ! -f "$FB/fcadefbneo.exe.original-fightcade" ]; then
  cp -p "$FB/fcadefbneo.exe" "$FB/fcadefbneo.exe.original-fightcade"
  echo "backup: $FB/fcadefbneo.exe.original-fightcade"
fi

# 2. emulador HD + arte
if ! cmp -s "$GAME/fcadefbneo.exe" "$FB/fcadefbneo.exe"; then
  cp -p "$GAME/fcadefbneo.exe" "$FB/fcadefbneo.exe"
  echo "emulador HD copiado para $FB/fcadefbneo.exe"
else
  echo "emulador HD ja esta no lugar"
fi
mkdir -p "$FB/sf2hd"
cp -Rp "$GAME/sf2hd/." "$FB/sf2hd/"
echo "pasta sf2hd/ (arte HD) copiada"

# 3. ROM
mkdir -p "$FB/ROMs"
if ! cmp -s "$GAME/roms/sf2ce.zip" "$FB/ROMs/sf2ce.zip"; then
  cp -p "$GAME/roms/sf2ce.zip" "$FB/ROMs/sf2ce.zip"
  echo "ROM copiada para $FB/ROMs/sf2ce.zip"
else
  echo "ROM ja esta em $FB/ROMs/sf2ce.zip"
fi

# 4. wrapper do Wine
if [ -f "$EMU/fcade.sh" ] && ! grep -q 'SF2HD-WRAPPER-CX24' "$EMU/fcade.sh"; then
  if [ ! -f "$EMU/fcade.sh.original-fightcade" ]; then
    cp -p "$EMU/fcade.sh" "$EMU/fcade.sh.original-fightcade"
    echo "backup: $EMU/fcade.sh.original-fightcade"
  fi
fi

cat > "$EMU/fcade.sh" <<'EOF'
#!/bin/bash
# SF2HD-WRAPPER-CX24
# Chamado pelo Fightcade (link fcade://) para abrir a partida.
# Para o sf2ce, usa o Wine CrossOver 24 de ~/Games/SF2HD/wine-cx24.
# Para os outros jogos, chama o wine.sh que vem dentro do Fightcade.
cd "$(dirname "$0")"

BASE="$HOME/Games/SF2HD"
WDIR="$BASE/wine-cx24/wswine.bundle"
PREFIX="$BASE/prefix-cx24"
FCRES="/Applications/FightCade2.app/Contents/Resources"

if [ -f fcade.log ]; then mv -f fcade.log fcade-anterior.log; fi

usar_cx24=0
for a in "$@"; do
  case "$a" in
    *sf2ce*) usar_cx24=1 ;;
  esac
done

if [ "$usar_cx24" = "1" ] && [ -x "$WDIR/bin/wine" ]; then
  export WINEPREFIX="$PREFIX"
  export WINEDEBUG="-all"
  export TEMP='C:Temp'
  export TMP='C:Temp'
  export WINEDLLOVERRIDES="d3dx9_43,d3dcompiler_43,msvcp140,vcruntime140=n,b;d3d11,dxgi,d3d10core=n,b"
  mkdir -p "$PREFIX/drive_c/Temp"
  # O binario "fcade" do Fightcade decide qual emulador abrir; trocamos so o Wine que ele usa.
  if [ -x "$WDIR/bin/wine32on64" ]; then WBIN="$WDIR/bin/wine32on64"; else WBIN="$WDIR/bin/wine"; fi
  mkdir -p "$BASE/wine-shim"
  ln -sf "$WBIN" "$BASE/wine-shim/wine"
  export PATH="$BASE/wine-shim:$PATH"
  export DYLD_FALLBACK_LIBRARY_PATH="$WDIR/lib:$WDIR/lib64:/usr/lib:/usr/lib/system"
else
  export PATH="$FCRES/wine/bin:$PATH"
fi

./fcade "$@" > fcade.log 2>&1 &
EOF
chmod 755 "$EMU/fcade.sh"
echo "wrapper gravado: $EMU/fcade.sh"

echo
echo "OK: Fightcade preparado para o SF2HD."
echo "Observacao: se o Fightcade se atualizar sozinho, ele pode devolver o emulador e o fcade.sh originais."
echo "Nesse caso rode este script de novo."
echo "Para desfazer: copie fcadefbneo.exe.original-fightcade para fcadefbneo.exe e fcade.sh.original-fightcade para fcade.sh."
