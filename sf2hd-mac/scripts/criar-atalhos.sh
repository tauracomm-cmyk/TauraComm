#!/bin/bash
# criar-atalhos.sh
# Cria os inicializadores e os atalhos:
#   "Street Fighter II HD"      -> menu do jogo (SF2HD.exe) com Wine CrossOver 24 + DXMT
#   "Fightcade (SF2HD Online)"  -> Fightcade nativo do Mac (/Applications/FightCade2.app)
# Baseado nos inicializadores usados em 31/12/2026. Idempotente: reescreve os .sh e
# so cria os apps/atalhos que ainda nao existem. Nao mexe em processos abertos.
set -u

BASE="${SF2HD_BASE:-$HOME/Games/SF2HD}"
mkdir -p "$BASE"

cat > "$BASE/iniciar.sh" <<'EOF'
#!/bin/bash
BASE="$HOME/Games/SF2HD"
GAME="$BASE/SF2HD"
WDIR="$BASE/wine-cx24/wswine.bundle"
WINE="$WDIR/bin/wine"
export WINEPREFIX="$BASE/prefix-cx24"
export WINEDEBUG="-all"
export SF2HD_DEBUG_LOG=0
export LANG="pt_BR.UTF-8"
export TEMP='C:\Temp'
export TMP='C:\Temp'
export WINEDLLOVERRIDES="d3dx9_43,d3dcompiler_43,msvcp140,vcruntime140=n,b;d3d11,dxgi,d3d10core=n,b"

mkdir -p "$WINEPREFIX/drive_c/Temp" "$WINEPREFIX/drive_c/windows/temp"

ativar() {
  /usr/bin/osascript -l JavaScript -e 'ObjC.import("AppKit"); var apps=$.NSWorkspace.sharedWorkspace.runningApplications; for(var i=0;i<apps.count;i++){var a=apps.objectAtIndex(i); var n=ObjC.unwrap(a.localizedName)||""; if(/^(wine|SF2HD|fcadefbneo)/i.test(n)){a.activateWithOptions(3);}}' >/dev/null 2>&1
}

# Se o menu ja estiver aberto, so traz para frente. Nao fecha nada.
if /usr/bin/pgrep -f '[S]F2HD[.]exe' >/dev/null; then
  ativar
  exit 0
fi

if ! cd "$GAME"; then
  /usr/bin/osascript -e 'display alert "Street Fighter II HD" message "A pasta ~/Games/SF2HD/SF2HD nao foi encontrada."'
  exit 1
fi

[ -f "$BASE/game.log" ] && /bin/mv -f "$BASE/game.log" "$BASE/game-anterior.log"
"$WINE" "$GAME/SF2HD.exe" > "$BASE/game.log" 2>&1 < /dev/null &
pid=$!
( sleep 4; ativar; sleep 4; ativar ) &
wait "$pid"
status=$?
echo "Wine exit status: $status" >> "$BASE/game.log"
exit "$status"
EOF
chmod 755 "$BASE/iniciar.sh"

cat > "$BASE/iniciar-fightcade.sh" <<'EOF'
#!/bin/bash
# Abre o Fightcade 2 nativo do Mac. O login e a senha sao digitados pela pessoa.
if [ -d "/Applications/FightCade2.app" ]; then
  /usr/bin/open -a "/Applications/FightCade2.app"
else
  /usr/bin/osascript -e 'display alert "Fightcade (SF2HD Online)" message "O FightCade2.app nao esta em /Applications."'
  exit 1
fi
EOF
chmod 755 "$BASE/iniciar-fightcade.sh"

criar_app() {
  nome="$1"; exe="$2"; ident="$3"; script="$4"
  if [ -w /Applications ]; then app="/Applications/$nome.app"; else app="$HOME/Applications/$nome.app"; mkdir -p "$HOME/Applications"; fi
  if [ ! -d "$app" ]; then
    mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
    printf '#!/bin/bash\nexec /bin/bash "$HOME/Games/SF2HD/%s"\n' "$script" > "$app/Contents/MacOS/$exe"
    chmod 755 "$app/Contents/MacOS/$exe"
    cat > "$app/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleName</key><string>$nome</string>
  <key>CFBundleDisplayName</key><string>$nome</string>
  <key>CFBundleIdentifier</key><string>$ident</string>
  <key>CFBundleExecutable</key><string>$exe</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>1.0</string>
  <key>LSMinimumSystemVersion</key><string>10.15</string>
  <key>NSHighResolutionCapable</key><true/>
</dict>
</plist>
PLIST
    echo "app criado: $app"
  else
    echo "app ja existe: $app"
  fi
  mkdir -p "$HOME/Desktop"
  atalho="$HOME/Desktop/$nome"
  if [ ! -e "$atalho" ] && [ ! -L "$atalho" ]; then
    ln -s "$app" "$atalho"
    echo "atalho criado: $atalho"
  else
    echo "atalho ja existe: $atalho"
  fi
}

criar_app "Street Fighter II HD" "StreetFighterIIHD" "local.sf2hd.menu" "iniciar.sh"
criar_app "Fightcade (SF2HD Online)" "FightcadeSF2HD" "local.sf2hd.fightcade" "iniciar-fightcade.sh"
echo "OK: atalhos prontos."
