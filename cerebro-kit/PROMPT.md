# Monte o painel Cérebro

Construa nesta pasta um painel web local chamado **Cérebro**, em português do Brasil. Trabalhe somente dentro desta pasta e use apenas arquivos deste projeto. Não leia credenciais nem arquivos pessoais fora dela. Não publique o painel na internet.

## O que já existe

- `agentes.json`: lista dos agentes, com id, nome, função, região e cor.
- `emit.py`: grava eventos locais em `data/eventos.jsonl`, um objeto JSON por linha.
- `memoria/decisoes.md`: memória compartilhada da equipe.

Exemplo de evento:

```bash
python3 emit.py --agent pesquisa --phase input --summary "Recebi um novo pedido de pesquisa"
```

Cada evento tem `id`, `time` (ISO 8601 em UTC), `agent`, `phase` (`input`, `processing` ou `output`) e `summary`. As fases significam Entrada, Em andamento e Concluído.

## Como deve ser

1. **Cérebro central:** desenhe um cérebro estilizado e luminoso no centro, com movimento suave. Ele é o ponto central que recebe e distribui as informações.
2. **Agentes em volta:** mostre em volta do cérebro todos os agentes de `agentes.json`, cada um com avatar ilustrado ou ícone, nome e função. Ao clicar em um agente, destaque-o e mostre suas atividades recentes.
3. **Eventos ao vivo:** ligue cada agente ao cérebro com conexões animadas. Quando chegar um evento, acenda o agente e envie um pulso pela conexão. Mostre uma lista dos eventos mais recentes, com horário e fase.
4. **Visual moderno:** fundo escuro, degradês suaves em ciano, violeta e dourado, cartões com efeito de vidro e tipografia moderna do sistema. Sem visual retrô. O painel deve funcionar no computador e no celular. Respeite a preferência por movimento reduzido.

## Como implementar

- Use somente Python 3.9 ou mais recente e HTML, CSS e JavaScript puros. Não instale dependências e não dependa de internet, CDN ou serviços externos.
- Crie `servidor.py` escutando apenas em `127.0.0.1`, porta `8000`, com opção `--port`.
- A página fica em `/`. Sirva apenas os arquivos públicos necessários.
- `GET /api/agentes`: devolve o conteúdo de `agentes.json`.
- `GET /api/eventos`: devolve os últimos 100 eventos.
- `GET /api/stream`: envia novos eventos com Server-Sent Events, sem duplicar nem perder eventos. Se a conexão cair, a página deve reconectar.
- Trate arquivo de eventos ausente e linhas incompletas durante a gravação.
- Exiba textos dos eventos com `textContent`, nunca como HTML.
- Em estado vazio, mostre uma mensagem explicando como enviar o primeiro evento.
- Crie `demo.py`, que gera uma sequência curta de eventos fictícios com a função `record` de `emit.py`. Não apague eventos existentes.
- Atualize o README com as instruções para iniciar o painel e execute testes básicos de sintaxe e do servidor. Encerre apenas os processos de teste que você mesmo iniciou.

Ao terminar, diga quais comandos devo executar para abrir o painel e gerar a demonstração.
