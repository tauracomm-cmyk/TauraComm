# Kit Cérebro

Crie o seu próprio painel **Cérebro**: um cérebro central, agentes ao redor e eventos ao vivo. Tudo roda localmente, sem contas pagas e sem dependências além do Python 3.9 ou mais recente.

Este kit prepara a pasta do projeto. O painel visual é construído pela ferramenta de terminal que você escolher: Grok Build, OpenAI Codex CLI ou Claude Code.

## Instalar o kit

Abra o terminal na pasta onde está este kit e execute:

```bash
bash install.sh
```

O comando cria `~/meu-cerebro` e copia os arquivos necessários. Para usar outra pasta:

```bash
bash install.sh ~/meu-cerebro-codex
```

Se a pasta já existir, o instalador para sem alterar nada.

## Escolher uma ferramenta

Instale apenas uma das ferramentas abaixo. Os instaladores oficiais independentes não exigem Node.js nem Homebrew.

| Ferramenta | Instalação no macOS ou Linux | Como abrir |
| --- | --- | --- |
| Grok Build | `curl -fsSL https://x.ai/cli/install.sh \| bash` | `grok` |
| OpenAI Codex CLI | `curl -fsSL https://chatgpt.com/codex/install.sh \| sh` | `codex` |
| Claude Code | `curl -fsSL https://claude.ai/install.sh \| bash` | `claude` |

Cada ferramenta pede login na primeira vez. O Codex oferece **Sign in with ChatGPT**. O Claude Code exige um plano compatível, como Pro ou Max, ou acesso pela API; o plano gratuito do Claude não inclui o Claude Code. O uso de cada ferramenta segue os limites da sua conta.

Se o comando não for encontrado depois da instalação, abra uma nova janela do terminal ou execute:

```bash
export PATH="$HOME/.local/bin:$HOME/.grok/bin:$PATH"
```

## Montar o painel

```bash
cd ~/meu-cerebro
grok
```

Troque `grok` por `codex` ou `claude` se preferir outra ferramenta. Dentro dela, cole todo o conteúdo de `PROMPT.md`. No Mac, você pode copiá-lo antes com:

```bash
pbcopy < ~/meu-cerebro/PROMPT.md
```

Uma alternativa, sem colar o texto inteiro, é abrir a ferramenta e escrever:

```text
Leia PROMPT.md e siga todas as instruções para montar o painel Cérebro nesta pasta.
```

## Enviar eventos

Depois que o painel estiver pronto, inicie-o em um terminal:

```bash
cd ~/meu-cerebro
python3 servidor.py
```

Abra http://127.0.0.1:8000 no navegador. Em outra janela do terminal, envie eventos:

```bash
cd ~/meu-cerebro
python3 emit.py --agent pesquisa --phase input --summary "Recebi um novo pedido de pesquisa"
python3 emit.py --agent pesquisa --phase processing --summary "Analisando as informações"
python3 emit.py --agent pesquisa --phase output --summary "Resumo da pesquisa concluído"
```

Para ver uma sequência de demonstração:

```bash
python3 demo.py
```

Os comandos `servidor.py` e `demo.py` só existem depois que a ferramenta escolhida montar o painel.

## Personalizar

Edite `agentes.json` para mudar nomes, funções, regiões e cores dos agentes. Mantenha os mesmos campos e use ids únicos. Use `memoria/decisoes.md` para guardar decisões compartilhadas.

## Privacidade

Não grave senhas, tokens ou dados pessoais nos eventos. O painel fica restrito ao seu computador. Para removê-lo, encerre o servidor com Ctrl+C e apague a pasta do projeto.
