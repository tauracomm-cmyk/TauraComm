# Prompt para o Codex CLI

Como abrir: entre na pasta do kit no Terminal e rode

```bash
codex --sandbox danger-full-access --ask-for-approval on-request
```

Depois cole o texto abaixo. O sandbox `workspace-write` não serve aqui, porque a instalação grava em `~/Games/SF2HD` e em `/Applications`, fora da pasta do kit. Por isso usamos `danger-full-access` com aprovação `on-request`: o Codex pergunta antes de ações que precisam de aprovação. (O antigo `--full-auto` foi removido nas versões recentes.)

---

Você vai instalar o **Street Fighter II HD (SF2HD, Champion Edition, conjunto sf2ce World 920513)** neste Mac com Apple Silicon, do começo ao fim, com as correções já conhecidas e com jogo online pelo Fightcade 2. Trabalhe sozinho, confira cada etapa antes de passar para a próxima e fale comigo em português do Brasil.

A pasta deste kit (README, scripts e lista de CRC) é a pasta onde este prompt está, ou a pasta que eu indicar. Chame essa pasta de KIT.

## Regras obrigatórias

1. **ROM:** este kit não traz o jogo e você não pode procurar, baixar nem indicar onde conseguir a ROM. Pergunte a mim: **"Qual é o caminho do seu arquivo sf2ce.zip?"** e espere a resposta. Use só o arquivo que eu indicar. Se eu não tiver o arquivo, pare essa etapa, mostre o quadro "Não caia em golpe: use a cópia original" do README (compra oficial: https://store.steampowered.com/app/586200/Street_Fighter_30th_Anniversary_Collection/) e continue o resto da instalação sem a ROM.
2. **Senhas:** nunca leia, digite ou grave senhas. O login do Fightcade é feito por mim.
3. **Não feche programas que já estão abertos** no Mac. Nunca use `kill`, `killall` ou `pkill`. Se algum programa precisar ser fechado (por exemplo o Fightcade), peça para eu fechar.
4. **Não apague** nada fora de `~/Games/SF2HD`, dos atalhos criados por este kit e dos arquivos do Fightcade que os scripts guardam em backup. Antes de alterar qualquer arquivo que já existe, confirme que o script fez backup.
5. Não use `sudo` sem me perguntar.
6. Se uma etapa falhar, leia a mensagem, corrija e tente de novo. Não pule conferências.

## Etapas

**1. Conferir o Mac**
- `uname -m` deve mostrar `arm64`.
- Confira o Rosetta 2 (`/usr/bin/pgrep -q oahd` ou `/Library/Apple/usr/libexec/oah`). Se faltar, rode `softwareupdate --install-rosetta --agree-to-license`.
- Confira o espaço livre: `df -h ~` (precisa de uns 8 GB).
- Crie `~/Games/SF2HD`.

**2. Baixar o SF2HD oficial**
- Baixe a versão mais recente de https://github.com/sonidodescriptivo-ux/SF2HD/releases/latest (hoje é a `SF2HD-v1.0.7b.zip`). Essa é a fonte oficial do autor. Não use outros sites.
- Descompacte em `~/Games/SF2HD/SF2HD` (a pasta deve ter `SF2HD.exe`, `fcadefbneo.exe`, `sf2hd/` e `roms/`).
- Confira: `ls ~/Games/SF2HD/SF2HD/SF2HD.exe`.
- No SF2HD 1.0.7b, copie `~/Games/SF2HD/SF2HD/bibliotecas/d3dx9_43.dll` e `~/Games/SF2HD/SF2HD/bibliotecas/D3DCompiler_43.dll` para a pasta do `fcadefbneo.exe` (`~/Games/SF2HD/SF2HD/`) antes de abrir o jogo. Sem isso, o FBNeo trava com Guru Meditation #C0000005 em `d3dx9_43.dll`.
- Observação: a primeira instalação foi feita com a 1.0.6; em 02/01/2027 a 1.0.7b funcionou no Mac depois dessa cópia. Se uma versão mais nova der problema, diga isso no relatório.

**3. Wine CrossOver 24.0.7**
- O menu só funciona com Wine CrossOver 24.0.7 + DXMT v0.81. Não troque por Wine Staging: com ele o menu fica branco.
- Procure uma cópia já existente: `~/Games/SF2HD/wine-cx24/wswine.bundle/bin/wine`. Se não existir, procure no Mac (`mdfind`, `~/Games`, `/Applications`) uma pasta `wswine.bundle` de Wine CrossOver 24.
- Se não houver nenhuma, **não baixe de sites não oficiais**. O código-fonte aberto está em https://media.codeweavers.com/pub/crossover/source/crossover-sources-24.0.7.tar.gz, mas compilar é trabalhoso. Pare e me pergunte como seguir.
- Confira: `~/Games/SF2HD/wine-cx24/wswine.bundle/bin/wine --version`.

**4. DXMT v0.81**
- Baixe https://github.com/3Shain/dxmt/releases/download/v0.81/dxmt-v0.81.tar.gz
- Rode `bash KIT/scripts/instalar-dxmt.sh <arquivo baixado>`. O script confere o SHA256 `476e59eccd974c3dc74510ea8a9d8d923684414ff1a67c3c76d919cc05eccbe3` e guarda backup do que substituir.

**5. Fontes do menu**
- Rode `bash KIT/scripts/corrigir-fontes-menu.sh`. Ele coloca `libfreetype.6.dylib` e as bibliotecas de fonte em `wine-cx24/wswine.bundle/lib`. Sem isso o menu abre sem texto.
- Se faltar `libfreetype`, instale com `brew install freetype fontconfig` (se o Homebrew existir) e rode de novo.

**6. Prefixo**
- `export WINEPREFIX=~/Games/SF2HD/prefix-cx24` e rode o wineboot do CX24 para criar o prefixo.
- Crie `~/Games/SF2HD/prefix-cx24/drive_c/Temp`.
- No `sf2hd/lanzador/lanzador.ini`, deixe `idioma=pt`.

**7. ROM (a sua)**
- Pergunte o caminho do seu `sf2ce.zip` e espere.
- Rode `bash KIT/scripts/instalar-rom.sh "<caminho que eu passei>"`. Ele confere nome, tamanho e CRC32 do conjunto World 920513 e copia como `sf2ce.zip` para `~/Games/SF2HD/SF2HD/roms/`.
- Se a conferência falhar, não instale. Diga o que está diferente e peça outro arquivo.

**8. Fightcade 2 nativo do Mac**
- Baixe https://web.fightcade.com/download/Fightcade-osx-v2.1.45.tar.gz e confira o SHA256 `926e18895d19ea74c47facbdd1463987700590e73839f5385f8c03dd68066046`.
- Descompacte e coloque `FightCade2.app` em `/Applications`.
- Abra uma vez com `open -a /Applications/FightCade2.app` para registrar o link `fcade://`, e peça para eu fechar o Fightcade.
- Confira a versão: `cat /Applications/FightCade2.app/Contents/MacOS/VERSION.txt` (2.1.45).

**9. Integrar o SF2HD ao Fightcade**
- Rode `bash KIT/scripts/integrar-fightcade.sh`. Ele guarda o emulador original, copia o emulador HD e a pasta `sf2hd/`, copia a ROM para `/Applications/FightCade2.app/Contents/MacOS/emulator/fbneo/ROMs/sf2ce.zip` e instala o wrapper que usa o Wine CX24.
- Se ele disser que o Fightcade está aberto, peça para eu fechar e rode de novo.

**10. Controle**
- Rode `bash KIT/scripts/corrigir-controle.sh`. Ele faz backup do `user.reg` e grava `"Enable SDL"=0` em `HKCU\Software\Wine\Drivers\winebus`.

**11. Atalhos**
- Rode `bash KIT/scripts/criar-atalhos.sh`. Cria "Street Fighter II HD" (menu) e "Fightcade (SF2HD Online)" em Aplicativos e na Mesa.

**12. Teste final**
- Rode `bash KIT/scripts/verificar-instalacao.sh` e corrija tudo o que aparecer como FALTA.
- Abra `open -a "Street Fighter II HD"`, espere uns 15 segundos e tire um print da tela (`screencapture`). Confira no print que o menu aparece **com os textos** (JOGAR SOZINHO, VERSUS LOCAL, JOGAR ONLINE...).
- Abra `open -a "Fightcade (SF2HD Online)"` e confira que a tela de login abre sem erro de pasta temporária. Não faça login.
- Feche só o que você mesmo abriu, e só se eu pedir.

## Relatório final
Diga, em português simples: o que foi instalado, a versão do SF2HD, o resultado de cada conferência, o que ficou pendente (por exemplo a ROM, se eu não tinha) e como jogar online: abrir o Fightcade, pesquisar "Champion Edition", clicar em Join e desafiar alguém livre no grupo "Looking to play".

No menu do SF2HD 1.0.7b pode aparecer **Fightcade FALTA**. Avise que o jogo online é aberto pelo atalho separado **Fightcade (SF2HD Online)**.
