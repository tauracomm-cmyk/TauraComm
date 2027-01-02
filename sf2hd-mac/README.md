# Street Fighter II HD no Mac (Apple Silicon), com jogo online

Tutorial para instalar o **Street Fighter II' Champion Edition em HD (SF2HD)** num Mac com chip Apple, com todas as correções que encontramos, e jogar online pelo **Fightcade 2**.

Muita gente acha que Street Fighter II só roda no Windows. Não é assim: aqui o jogo, o menu em HD e o online funcionam no Mac. E quem faz a instalação é uma IA de linha de comando (Claude Code, Codex CLI ou Grok CLI), do começo ao fim.

> Este kit foi montado a partir da instalação feita em 31/12/2026 num MacBook Air M5 com macOS 27 e atualizado com a reinstalação do SF2HD **1.0.7b** no mesmo Mac, em 02/01/2027. Antes da reinstalação, os scripts também foram conferidos numa simulação em Linux.

## O que tem neste kit

| Arquivo | Para que serve |
| --- | --- |
| `README.md` | Este guia |
| `prompts/PROMPT-CLAUDE.md` | Prompt pronto para colar no Claude Code |
| `prompts/PROMPT-CODEX.md` | Prompt pronto para colar no Codex CLI |
| `prompts/PROMPT-GROK.md` | Prompt pronto para colar no Grok CLI |
| `scripts/verificar-rom.sh` | Confere se o seu arquivo é o `sf2ce` World 920513 (nome, tamanho e CRC32) |
| `scripts/instalar-rom.sh` | Confere e copia a sua ROM para o jogo e para o Fightcade |
| `scripts/instalar-dxmt.sh` | Instala o DXMT v0.81 dentro do Wine (confere o SHA256) |
| `scripts/corrigir-fontes-menu.sh` | Corrige o menu sem texto |
| `scripts/corrigir-controle.sh` | Corrige controle que não responde (faz backup do registro antes) |
| `scripts/integrar-fightcade.sh` | Coloca o emulador HD, a ROM e o Wine CX24 dentro do Fightcade |
| `scripts/criar-atalhos.sh` | Cria os atalhos "Street Fighter II HD" e "Fightcade (SF2HD Online)" |
| `scripts/verificar-instalacao.sh` | Confere tudo no final |
| `rom/sf2ce-world-920513.crc` | Lista de CRC32 usada na conferência da ROM |
| `ROTEIRO-VIDEO.md` | Roteiro do vídeo de instalação |

**Este kit não contém o jogo.** Não há ROM aqui, nem link para ROM.

---

## Não caia em golpe: use a cópia original

> **Street Fighter II é da Capcom.** O SF2HD é um projeto de fã, gratuito e não oficial, e **não inclui o jogo**. O próprio autor avisa: *"THIS PROJECT DOES NOT INCLUDE THE GAME ROM"*.
>
> Desconfie de sites que oferecem "ROM grátis", de pastas com senha e de links encurtados. Muitos vêm com vírus, propaganda enganosa ou arquivos errados.
>
> **Baixe do local seguro e correto.** A forma oficial de ter o Street Fighter II: Champion Edition é comprar a **Street Fighter 30th Anniversary Collection**, publicada pela Capcom:
>
> **https://store.steampowered.com/app/586200/Street_Fighter_30th_Anniversary_Collection/**
>
> A Capcom confirma que a coleção inclui *Street Fighter II: Champion Edition*: [notícia oficial da Capcom](https://news.capcomusa.com/2018/05/29/street-fighter-30th-anniversary-collection-is-now-available-on-playstation-4-xbox-one-nintendo-switch-and-steam/).

**Um aviso honesto sobre a versão da Steam:**

- A página da Steam lista a coleção **só para Windows** (a consulta à loja em 01/01/2027 mostrou Windows: sim, Mac: não).
- A coleção **não entrega um arquivo `sf2ce.zip` pronto**. Os jogos ficam guardados no formato próprio da coleção, dentro da pasta de instalação da Steam.
- Ou seja: comprar a coleção é o jeito oficial de ter o jogo, mas **não existe hoje um caminho oficial publicado pela Capcom** que transforme essa compra num `sf2ce.zip` para o SF2HD ou o Fightcade. Este tutorial não ensina a extrair nem a converter esses arquivos.
- Por isso, a IA vai **pedir o caminho do seu próprio `sf2ce.zip`**, conferir se é mesmo o conjunto World 920513 e instalar. Ela não procura, não baixa e não indica onde conseguir a ROM.

---

## O que você precisa

- Mac com **Apple Silicon** (M1 ou mais novo).
- **Rosetta 2**, porque o Wine e o Fightcade de Mac são programas Intel: `softwareupdate --install-rosetta --agree-to-license`
- Cerca de **8 GB livres** (o jogo ocupa uns 1,5 GB, e a arte HD é copiada também para o Fightcade).
- Internet, para baixar o SF2HD, o Wine, o DXMT e o Fightcade.
- **O seu `sf2ce.zip`** (World 920513).
- Uma conta gratuita no Fightcade, só para jogar online. A senha é sempre digitada por você.
- Uma destas ferramentas de IA instalada: Claude Code, Codex CLI ou Grok CLI.

### De onde vem cada peça

| Peça | Fonte | Observação |
| --- | --- | --- |
| SF2HD | [GitHub oficial do autor, Alex Cruz (Sonido Descriptivo)](https://github.com/sonidodescriptivo-ux/SF2HD/releases/latest) | Link publicado pelo autor no [canal dele no YouTube](https://www.youtube.com/@sonidodescriptivo4560). Hoje a versão mais nova é a **1.0.7b**. A instalação de 31/12/2026 usou a **1.0.6**, que não aparece mais nas versões do GitHub. A **1.0.7b** foi testada no Mac em 02/01/2027 e funcionou depois de copiar as duas DLLs do passo 3. |
| DXMT v0.81 | [3Shain/dxmt, versão 0.81](https://github.com/3Shain/dxmt/releases/tag/v0.81) | SHA256 `476e59eccd974c3dc74510ea8a9d8d923684414ff1a67c3c76d919cc05eccbe3` (conferido) |
| Fightcade 2.1.45 para Mac | [fightcade.com](https://www.fightcade.com/) | Arquivo `https://web.fightcade.com/download/Fightcade-osx-v2.1.45.tar.gz`, SHA256 `926e18895d19ea74c47facbdd1463987700590e73839f5385f8c03dd68066046` (o mesmo publicado pelo Homebrew) |
| Wine CrossOver 24.0.7 | Código-fonte aberto publicado pela CodeWeavers | Veja o aviso abaixo |

**Aviso sobre o Wine CrossOver 24.0.7:** o menu do SF2HD só funcionou com essa versão do Wine, junto com o DXMT v0.81. Com o Wine Staging 11.23, o menu ficava branco. O problema é que **hoje não há download público do Wine CrossOver 24.0.7 já compilado para Mac**: o repositório que distribuía essas compilações (Gcenx/winecx) responde "não encontrado". Na reinstalação de 02/01/2027, reaproveitamos uma cópia que já estava no Mac. A CodeWeavers publica o código-fonte ([crossover-sources-24.0.7.tar.gz](https://media.codeweavers.com/pub/crossover/source/crossover-sources-24.0.7.tar.gz), o arquivo existe), mas compilar o Wine no Mac é trabalhoso e não foi testado aqui. Se você já tem essa versão guardada, use-a. Não baixe de sites de programas piratas.

---

## Passo a passo (visão geral)

A IA faz tudo isto sozinha. O passo a passo serve para você acompanhar.

1. **Preparar a pasta.** Criar `~/Games/SF2HD`. Conferir Apple Silicon e Rosetta 2.
2. **Baixar o SF2HD** do GitHub oficial do autor e descompactar em `~/Games/SF2HD/SF2HD`.
3. **Copiar as DLLs do DirectX** (obrigatório no SF2HD 1.0.7b): copie `bibliotecas/d3dx9_43.dll` e `bibliotecas/D3DCompiler_43.dll` para a mesma pasta de `fcadefbneo.exe`, antes de abrir o jogo:

   ```bash
   cd ~/Games/SF2HD/SF2HD
   cp bibliotecas/d3dx9_43.dll bibliotecas/D3DCompiler_43.dll .
   ```

   Sem essas DLLs, ao iniciar a luta o FBNeo trava com **Guru Meditation #C0000005** em `d3dx9_43.dll`.

4. **Instalar o Wine CrossOver 24.0.7** em `~/Games/SF2HD/wine-cx24` (o programa fica em `wine-cx24/wswine.bundle/bin/wine`).
5. **Instalar o DXMT v0.81** no Wine: `bash scripts/instalar-dxmt.sh ~/Downloads/dxmt-v0.81.tar.gz`
6. **Corrigir as fontes do menu**: `bash scripts/corrigir-fontes-menu.sh`
7. **Criar o prefixo** `~/Games/SF2HD/prefix-cx24` e as pastas `C:\Temp`.
8. **Pedir a sua ROM**, conferir e instalar: `bash scripts/instalar-rom.sh "/caminho/do/seu/sf2ce.zip"`
9. **Instalar o Fightcade 2 nativo** em `/Applications/FightCade2.app` e abrir uma vez, para ele registrar o link `fcade://`.
10. **Integrar o SF2HD ao Fightcade**: `bash scripts/integrar-fightcade.sh`
11. **Corrigir o controle**, se precisar: `bash scripts/corrigir-controle.sh`
12. **Criar os atalhos**: `bash scripts/criar-atalhos.sh`
13. **Teste final**: `bash scripts/verificar-instalacao.sh`, abrir o menu e abrir o Fightcade.

Todos os scripts aceitam `SF2HD_BASE` se a pasta base for outra, e podem ser rodados mais de uma vez sem estragar nada.

---

## Problemas e soluções

| Problema | O que acontecia | Solução |
| --- | --- | --- |
| Guru Meditation #C0000005 em `d3dx9_43.dll` | No SF2HD 1.0.7b, o FBNeo fechava ao iniciar a luta porque as DLLs nativas estavam só em `bibliotecas/` e o emulador carregava a DLL embutida do Wine | Copiar `bibliotecas/d3dx9_43.dll` e `bibliotecas/D3DCompiler_43.dll` para a pasta de `fcadefbneo.exe` (`~/Games/SF2HD/SF2HD/`) |
| O menu mostra **Fightcade FALTA** | O menu do SF2HD 1.0.7b não detecta o Fightcade nativo do Mac | Para jogar online, usar o atalho separado **Fightcade (SF2HD Online)** |
| Menu branco | Com Wine Staging 11.23 o jogo rodava, mas o menu ficava branco | Usar **Wine CrossOver 24.0.7 + DXMT v0.81**, com o prefixo `~/Games/SF2HD/prefix-cx24` |
| Menu sem texto | O menu abria com a arte, mas sem as letras | `bash scripts/corrigir-fontes-menu.sh`: cria links de `libfreetype.6.dylib` e das bibliotecas de fonte dentro de `wine-cx24/wswine.bundle/lib` |
| Fightcade "INTERNAL ERROR: cannot create temporary directory!" | O Fightcade para Windows, aberto pelo Wine, mostrava esse erro | Definir `TEMP` e `TMP` como `C:\Temp`, criar a pasta `C:\Temp` no prefixo. No caminho Windows, abrir direto o `fc2-electron.exe --no-sandbox --disable-gpu --in-process-gpu`. Neste kit o online usa o **Fightcade nativo do Mac**, que evita esse erro |
| Controle com problema | Controle não respondia direito | `bash scripts/corrigir-controle.sh`: grava `"Enable SDL"=dword:00000000` em `HKCU\Software\Wine\Drivers\winebus`, depois de salvar uma cópia do `user.reg` |
| Salas não aparecem no lobby | A lista de salas parece vazia | No lobby, **pesquise "Champion Edition"** e clique em **Join** |
| Fightcade se atualizou | O Fightcade pode devolver o emulador original | Rodar `bash scripts/integrar-fightcade.sh` de novo |
| macOS bloqueia o app baixado | Aviso do Gatekeeper ao abrir o Fightcade ou o Wine | Abrir Ajustes do Sistema > Privacidade e Segurança e escolher "Abrir Mesmo Assim". Só faça isso com arquivos das fontes oficiais acima |

**Regra durante os testes:** não feche programas que já estavam abertos no Mac. Se o Fightcade estiver aberto na hora de integrar, a IA pede para você fechar.

---

## Como jogar online

No SF2HD 1.0.7b, o menu HD mostra **Fightcade FALTA**, porque não enxerga o Fightcade nativo do Mac. O jogo online funciona pelo atalho separado **Fightcade (SF2HD Online)**.

1. Abra o atalho **Fightcade (SF2HD Online)** (ou o FightCade2 em Aplicativos).
2. Entre com a sua conta. **Você digita a sua senha**; a IA não lê nem digita senha.
3. Clique no botão de adicionar canal (a lupa) e **pesquise "Champion Edition"**.
4. Passe o mouse sobre o canal e clique em **Join**.
5. Use **Test game**, no canto superior direito do canal, para ver se o jogo abre em HD.
6. Procure alguém livre no grupo **"Looking to play"**, de preferência com boa conexão (pelo menos 2 barras de ping). Clique com o botão direito e escolha **Challenge**.
7. Quando a pessoa aceitar, a partida abre com o emulador HD.

O seu adversário não precisa ter o SF2HD. O autor do SF2HD avisa que o Fightcade não aprovou emuladores modificados: usar o SF2HD lá é decisão sua.

---

## Desinstalar

1. Se quiser voltar o Fightcade ao original: copie `fcadefbneo.exe.original-fightcade` para `fcadefbneo.exe` e `fcade.sh.original-fightcade` para `fcade.sh`, dentro de `/Applications/FightCade2.app/Contents/MacOS/emulator` (o `.exe` fica em `emulator/fbneo`).
2. Apague `~/Games/SF2HD`, os apps "Street Fighter II HD" e "Fightcade (SF2HD Online)" e os atalhos da Mesa.
3. Se quiser, apague `/Applications/FightCade2.app`.

---

## Créditos e direitos

- Street Fighter II, seus personagens e seu logotipo são da Capcom.
- SF2HD: projeto de fã criado por Alex Cruz (Sonido Descriptivo). Modo treino: Ulgrot.
- Fightcade: Pau Oliva, Jordi Ros, César Botana e Jorge Fuentes.
- DXMT: 3Shain.


---

## O que o Mac real mostrou em 02/01/2027 (SF2HD 1.0.7b)

- A versão instalada foi a **1.0.7b**, baixada do GitHub oficial do autor. O menu mostra **v1.0.7b**.
- Não há hoje download público do **Wine CrossOver 24.0.7** já compilado para Mac. Foi reaproveitada uma cópia que já estava no Mac, junto com o DXMT v0.81 e o prefixo `prefix-cx24`.
- A instalação anterior, versão **1.0.6**, ficou guardada numa pasta de backup local antes da reinstalação.
- **Travamento do FBNeo:** ao abrir a luta, apareceu "FB Neo has encountered an unrecoverable problem" com **Guru Meditation #C0000005**. O arquivo sf2hd/cierre.txt registrou codigo C0000005 en d3dx9_43.dll+00053F42, cerca de 3 segundos depois de lançar o emulador, antes da partida. A causa não foi o teclado nem o script Lua. O 1.0.7b deixou as DLLs nativas só em bibliotecas/, e o fcadefbneo.exe carregou a d3dx9_43.dll embutida do Wine. A 1.0.6 já tinha essas DLLs ao lado do executável.
- **Correção:** copiar bibliotecas/d3dx9_43.dll e bibliotecas/D3DCompiler_43.dll para a pasta do fcadefbneo.exe (~/Games/SF2HD/SF2HD/). Depois disso o 1.0.7b abriu o jogo e deu para jogar contra a CPU. Não foi preciso voltar ao backup.
- O menu HD marca **Fightcade FALTA** porque não enxerga o Fightcade nativo do Mac. O online continua pelo atalho separado **Fightcade (SF2HD Online)**.
- As janelas do menu e do emulador abrem na tela principal. show.exe move só o SF2HD.exe. O emulador fcadefbneo.exe é movido por show-fbneo.exe para o monitor 2, em -1092,-1080, tamanho 1920x1080. O vigia manter-monitor2.sh passou a chamar os dois e roda por 300 segundos depois do atalho.
- O Fightcade nativo só vai para o monitor 2 pelo ajudante de Acessibilidade quando ele é chamado pelo Terminal. Aberto pelo atalho, o macOS recusa esse acesso assistivo, então essa parte ainda não fica garantida sem liberar Acessibilidade.
- Teclas curtas enviadas pelo sistema não entraram no FBNeo. O que funcionou foi segurar a tecla e mandar o evento direto para o processo do emulador: 5 coloca a ficha, 1 dá start, Q confirma o lutador.
