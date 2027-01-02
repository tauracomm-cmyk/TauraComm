#!/bin/bash
# manter-monitor2.sh [segundos]
# Logo depois de abrir, leva as janelas do SF2HD e do Fightcade para o monitor externo 2
# (x=-1092, y=-1080, 1920x1080).
# - SF2HD: o macOS nao consegue mudar a posicao vertical da janela do Wine em tela cheia.
#   Por isso a janela e posicionada por dentro do Wine, com show.exe (SetWindowPos).
# - Fightcade2: posicionada pelo macOS, centralizada e inteira dentro do monitor 2.
# So mexe nesses dois programas. Nao fecha nada.
DUR="${1:-45}"
BASE="$HOME/Games/SF2HD"
fim=$((SECONDS + DUR))
while [ $SECONDS -lt $fim ]; do
  if /usr/bin/pgrep -f '[S]F2HD[.]exe' >/dev/null; then
    pos=$(/usr/bin/osascript -e 'tell application "System Events" to tell process "SF2HD.exe" to get position of window 1' 2>>/tmp/manter-monitor2.err | tr -d ' ')
    echo "$(date +%T) pos=[$pos]" >>/tmp/manter-monitor2.log
    if [ "$pos" != "-1092,-1080" ]; then
      ( cd "$BASE" && WINEPREFIX="$BASE/prefix-cx24" WINEDEBUG=-all "$BASE/wine-cx24/wswine.bundle/bin/wine" "$BASE/show.exe" >>/tmp/manter-monitor2.log 2>&1; echo "show rc=$?" >>/tmp/manter-monitor2.log )
    fi
  fi
  if /usr/bin/pgrep -f '[f]cadefbneo[.]exe' >/dev/null && [ -f "$BASE/show-fbneo.exe" ]; then
    fpos=$(/usr/bin/osascript -e 'tell application "System Events" to tell process "fcadefbneo.exe" to get position of window 1' 2>>/tmp/manter-monitor2.err | tr -d ' ')
    fsize=$(/usr/bin/osascript -e 'tell application "System Events" to tell process "fcadefbneo.exe" to get size of window 1' 2>>/tmp/manter-monitor2.err | tr -d ' ')
    echo "$(date +%T) fbneo pos=[$fpos] size=[$fsize]" >>/tmp/manter-monitor2.log
    if [ "$fpos" != "-1092,-1080" ] || [ "$fsize" != "1920,1080" ]; then
      ( cd "$BASE" && WINEPREFIX="$BASE/prefix-cx24" WINEDEBUG=-all "$BASE/wine-cx24/wswine.bundle/bin/wine" "$BASE/show-fbneo.exe" >>/tmp/manter-monitor2.log 2>&1; echo "show-fbneo rc=$?" >>/tmp/manter-monitor2.log )
    fi
  fi
  if /usr/bin/pgrep -x Fightcade2 >/dev/null && [ -x "$BASE/mover-fightcade-monitor2" ]; then
    "$BASE/mover-fightcade-monitor2" 1 >>/tmp/manter-monitor2.fc.log 2>&1
  fi
  sleep 0.5
done
