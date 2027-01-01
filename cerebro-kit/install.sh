#!/bin/bash
# Cria a pasta de um projeto Cérebro e copia os arquivos iniciais.
set -eu

KIT_DIR="$(cd "$(dirname "$0")" && pwd -P)"

if [ "$#" -gt 1 ]; then
  echo "Uso: bash install.sh [pasta-do-projeto]" >&2
  exit 1
fi

case "${1:-}" in
  -h|--help)
    echo "Uso: bash install.sh [pasta-do-projeto]"
    echo "Padrão: ~/meu-cerebro"
    exit 0
    ;;
  -*)
    echo "Opção desconhecida: $1" >&2
    exit 1
    ;;
esac

DEST="${1:-$HOME/meu-cerebro}"

if ! command -v python3 >/dev/null 2>&1 || ! python3 -c 'import sys; sys.exit(0 if sys.version_info >= (3, 9) else 1)'; then
  echo "É necessário ter o Python 3.9 ou mais recente instalado." >&2
  exit 1
fi

if [ -e "$DEST" ] || [ -L "$DEST" ]; then
  echo "A pasta $DEST já existe. Nada foi alterado. Escolha outro nome de pasta." >&2
  exit 1
fi

for f in README.md PROMPT.md agentes.json emit.py; do
  if [ ! -f "$KIT_DIR/$f" ]; then
    echo "Arquivo ausente no kit: $f" >&2
    exit 1
  fi
done

mkdir -p "$DEST/data" "$DEST/memoria"
for f in README.md PROMPT.md agentes.json emit.py; do
  cp "$KIT_DIR/$f" "$DEST/$f"
done

printf '# Memória do Cérebro\n\nRegistre aqui decisões e informações compartilhadas pela equipe.\nNão grave senhas, tokens ou dados pessoais.\n' > "$DEST/memoria/decisoes.md"
printf 'data/eventos.jsonl\n__pycache__/\n.DS_Store\n' > "$DEST/.gitignore"

DEST_ABS="$(cd "$DEST" && pwd)"
echo "Projeto criado em: $DEST_ABS"
printf 'Próximo passo: cd %q\n' "$DEST_ABS"
echo "Abra o Grok, o Codex ou o Claude Code e cole o conteúdo de PROMPT.md."
