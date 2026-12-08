@RTK.md

# Regras sob demanda

Standards (`standards/*.md`) e as regras de código (`rules/security`, `code-standart`, `feature-review`,
`generic-products`) carregam sozinhas por `paths:` quando a sessão lê ou edita código. Fora disso, ler na hora:

- Escrever ou revisar spec/`tasks.md`, ou delegar fase a subagente → `~/.claude/rules/rules/model-economy.md`.
- Modo OMC ativo, stop hook bloqueando ou `[AUTOPILOT ...]` sem autopilot → `~/.claude/rules/rules/omc-sessions.md`.
- Brief de subagente que vai escrever código → mandar ler `security.md`, `code-standart.md` e `feature-review.md`.
# Leitura de arquivos — economia de contexto

Metade do contexto gasto com `Read` é releitura do mesmo arquivo na mesma sessão.
Isso se auto-alimenta: a compactação descarta o conteúdo, o arquivo é lido de novo,
o contexto enche, compacta outra vez. Um único hook chegou a ser lido 33 vezes numa
sessão, 118.000 tokens.

- Antes de ler, verificar se o arquivo já foi lido nesta sessão. Se foi e não houve
  edição desde então, o conteúdo já está no contexto — não reler.
- Depois de editar, nunca reler o arquivo para conferir: `Edit` e `Write` falham em
  voz alta se não aplicarem, e o harness rastreia o estado.
- Ler o trecho, não o arquivo: `offset` e `limit` quando já se sabe onde está o alvo.
  Arquivo inteiro só quando a estrutura completa importa de fato.
- Varredura ampla — "onde está X", "que arquivos usam Y", convenções espalhadas —
  vai para o agente `Explore`, que lê em contexto separado e devolve só a conclusão.
- Com o índice do socraticode disponível, `codebase_search` antes de `Read`: devolve
  o trecho relevante em vez do arquivo inteiro.
- Reler é legítimo depois de uma compactação ou quando o arquivo mudou por fora
  (git pull, script, outro agente). Nesses casos, reler só a parte que importa.

# Browser — economia de contexto

Imagem de browser é o maior consumidor de contexto que existe: um `screenshot`
custa ~30.000 tokens, um `scroll`/`zoom` do claude-in-chrome ~21.000, e um
`browser_batch` até 72.000 — mais de um terço da janela numa única chamada.
Um clique custa 61 tokens e um `read_page` inteiro custa 600.

- Verificação de UI é por texto: `read_page` (árvore de acessibilidade),
  `get_page_text`, `read_console_messages`, `read_network_requests`, e
  `javascript_tool` para CSS computado ou geometria.
- `screenshot` só como prova final ao usuário, uma vez, ao fim da tarefa —
  nunca para conferir estado intermediário nem para confirmar um clique.
- Nunca usar `zoom` para inspecionar: usar `read_page` com `ref_id`.
- Nunca usar `browser_batch`.
- Rolar com `javascript_tool` (`window.scrollTo`) em vez da ação `scroll`
  quando a ferramenta devolver screenshot.
- Usar só a stack `Claude_Browser`; `claude-in-chrome` apenas quando a tarefa
  exigir sessão logada do Chrome real.

# Trabalho sem supervisão (madrugada)

Sessão que encerra o turno esperando um aviso de tarefa em segundo plano fica parada se o aviso
se perde (2026-11-06: testes do PR #201 terminaram às 05:20 e a sessão nunca voltou).

- Nunca encerrar o turno com item pendente no task list só porque algo roda em segundo plano.
- Esperar trabalho em segundo plano dentro do shell (`until`/`Monitor`), com prazo; nunca
  "vou avisar quando terminar". Espera no shell não chama o modelo: custa zero token.
- Despertador de reserva (`ScheduleWakeup`) de 20–30 min; proibido checar de minuto em minuto.
- Mesmo passo falhou 2x pelo mesmo motivo: registrar o bloqueio e seguir para o próximo item.
- No máximo 2 sessões pesadas (build, testes de navegador/GPU) ao mesmo tempo: com a máquina
  sobrecarregada os testes saem inúteis e o trabalho é refeito.
- Modelo da fase diferente do da sessão: não parar pedindo `/model` (§2 do `model-economy.md`).
  Delegar a fase a um subagente `executor` com `model=<modelo da fase>`; a sessão principal só
  coordena, confere os gates e registra. Task 🧠 que exige `opus` e não pode ser delegada:
  registrar como pendente e seguir.
- Ao fim: resumo do que terminou, do que ficou bloqueado e por quê.

# Máquina ocupada: subir e deixar o CI testar

Em 2026-12-03 dois PRs do game-kit ficaram horas parados com a correção pronta: o pre-push local estourava
tempo com a máquina em carga 25–45 (várias sessões) e esperava o lock de CPU de outro push.

- Branch de PR com a máquina carregada (pre-push estourando tempo, esperando lock, carga alta): `git push --no-verify`
  e deixar o CI do GitHub testar. Depois acompanhar o CI e corrigir o que falhar.
- Só branch de PR (o CI roda em `pull_request`); nunca push direto na `main`/`staging`.
- Merge continua só com CI verde sobre a base atual. Brief de agente que faz push cita esta regra.

# Worktrees e cópias de build — disco

Em 2026-11-26 o `/home` encheu (39 MB livres de 622 GB): 338 worktrees do game-kit, 47 do
transportada e 198 cópias de preview em `~/.cache/zombiada-preview`, todas criadas por sessões e
nunca apagadas (~375 GB).

- Worktree criado pela sessão é responsabilidade dela: mesclado o trabalho, `git worktree remove`
  na mesma sessão. Abandonado sem nada útil: remover também, e dizer no resumo final.
- Nunca copiar o projeto inteiro (com `node_modules`) para medir, bisectar ou comparar; reaproveitar
  um worktree existente ou apagar a cópia ao terminar.
- Rede de segurança: `global/tools/cleanup-worktrees.sh` roda todo dia pelo timer de usuário
  `cleanup-worktrees.timer` e remove só worktree limpo, já em `origin/main|master|staging`, sem uso
  e parado há 7 dias. Log em `~/.local/state/cleanup-worktrees/`. Não contar com ele para o resto.

# graphify
- **graphify** (`~/.claude/skills/graphify/SKILL.md`) - any input to knowledge graph. Trigger: `/graphify`
When the user types `/graphify`, use the installed graphify skill or instructions before doing anything else.


<!-- OMC:IMPORT:START -->
@CLAUDE-omc.md
<!-- OMC:IMPORT:END -->
