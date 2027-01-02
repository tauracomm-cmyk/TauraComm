#!/bin/bash
# verificar-rom.sh - confere se o arquivo informado e a ROM sf2ce (World 920513).
# Uso: bash scripts/verificar-rom.sh "/caminho/para/sf2ce.zip"
# Nao baixa nada e nao altera o arquivo. So le e compara nome, tamanho e CRC32.
# Codigos de saida: 0 = OK (pode ter avisos), 1 = nao e o conjunto certo, 2 = erro de uso/arquivo.
set -u

ARQ="${1:-}"
AQUI="$(cd "$(dirname "$0")/.." && pwd)"
LISTA="${SF2CE_CRC_LIST:-$AQUI/rom/sf2ce-world-920513.crc}"

if [ -z "$ARQ" ]; then
  echo "Uso: bash scripts/verificar-rom.sh \"/caminho/para/sf2ce.zip\""
  exit 2
fi
if [ ! -f "$ARQ" ]; then
  echo "ERRO: arquivo nao encontrado: $ARQ"
  exit 2
fi
if [ ! -f "$LISTA" ]; then
  echo "ERRO: lista de CRC nao encontrada: $LISTA"
  exit 2
fi

NOME="$(basename "$ARQ" | tr '[:upper:]' '[:lower:]')"
case "$NOME" in
  sf2ce.zip) echo "Nome: sf2ce.zip (certo)";;
  sf2ce.7z)  echo "AVISO: o SF2HD aceita sf2ce.7z, mas este verificador so le .zip. Peca um sf2ce.zip."; exit 2;;
  *) echo "AVISO: o nome e '$NOME', mas o emulador procura exatamente 'sf2ce.zip'. Se o conteudo estiver certo, ele sera copiado com o nome sf2ce.zip.";;
esac

ARQ="$ARQ" LISTA="$LISTA" /usr/bin/python3 - <<'PY'
import os, sys, zipfile

arq = os.environ["ARQ"]
lista = os.environ["LISTA"]

esperado = {}
for linha in open(lista, encoding="utf-8"):
    linha = linha.strip()
    if not linha or linha.startswith("#"):
        continue
    nome, tam, crc, obrig = linha.split()
    esperado[nome.lower()] = (int(tam), crc.lower(), obrig == "1")

try:
    z = zipfile.ZipFile(arq)
    itens = {}
    for i in z.infolist():
        if i.is_dir():
            continue
        base = os.path.basename(i.filename.replace("\\", "/")).lower()
        itens[base] = (i.file_size, "%08x" % i.CRC)
except zipfile.BadZipFile:
    print("ERRO: o arquivo nao e um .zip valido.")
    sys.exit(1)

# Outras versoes parecidas, so para dar uma mensagem melhor.
pistas = {
    "s92_21a.6f": None,
}
nomes = set(itens)
if any(n.startswith("s92u_") or n.startswith("s92j_") for n in nomes):
    print("DICA: parece outro conjunto (USA ou Japao). O SF2HD usa o sf2ce World 920513.")

faltando, errados, avisos, ok = [], [], [], 0
for nome, (tam, crc, obrig) in esperado.items():
    if nome not in itens:
        (faltando if obrig else avisos).append("faltando: " + nome + ("" if obrig else " (PLD, opcional)"))
        continue
    t, c = itens[nome]
    if c != crc or (tam and t != tam):
        msg = "%s: tamanho %d crc %s (esperado %d / %s)" % (nome, t, c, tam, crc)
        if obrig:
            errados.append(msg)
        else:
            avisos.append(msg + " (PLD, aceito com aviso)")
        continue
    ok += 1

extras = sorted(n for n in nomes if n not in esperado)

print("Arquivos conferidos e corretos: %d de %d" % (ok, len(esperado)))
for a in avisos:
    print("AVISO:", a)
if extras:
    print("AVISO: arquivos a mais no zip (normalmente nao atrapalham):", ", ".join(extras[:10]))
for f in faltando:
    print("ERRO:", f)
for e in errados:
    print("ERRO:", e)

if faltando or errados:
    print("RESULTADO: este arquivo NAO e o sf2ce World 920513 completo.")
    sys.exit(1)
print("RESULTADO: OK - conjunto sf2ce (World 920513) reconhecido.")
sys.exit(0)
PY
