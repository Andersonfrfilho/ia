---
paths:
  - "**/*.ts"
  - "**/*.tsx"
  - "**/*.js"
  - "**/*.jsx"
  - "**/*.mjs"
  - "**/*.sql"
  - "**/package.json"
  - "**/Dockerfile*"
  - "**/docker-compose*.yml"
  - "**/.github/workflows/**"
  - "**/railway.json"
  - "**/*.css"
  - "**/*.html"
---

# 🔎 Revisor de feats: o que o dono não deve precisar repetir

Regra global. Toda feat (tela, fluxo, e-mail, robô, API) passa por esta lista **antes** de ser anunciada como
pronta, e todo brief de agente que faz feat cita este arquivo. Levantada em 2026-11-27 a partir das revisões e do
`docs/checklist-ajustes.md` do Reservada (100+ itens), em que os mesmos pontos voltaram dezenas de vezes.
Item reprovado = feat não entregue.

Complementa `frontend/web.md` (§7, §11, §15, §16, Listagens), `code-standart.md` §2b, `security.md`,
`email-templates.md` e `generic-products.md`; não os substitui.

## 1. Pronto só com prova

- Aberto **no servidor que o dono usa** (a porta dele / o staging dele), nunca numa porta paralela; cada ajuste
  refletido lá na hora.
- Comparado lado a lado com o protótipo aprovado (quando existe) em **1366 e 375** (e tablet 768 quando o layout
  muda); print enviado junto do aviso. Tela fora do protótipo segue o design system dele.
- Medido, não "parece": alturas, alinhamento de base, overflow horizontal 0, alvos de toque ≥ 44px, contraste AA
  medido por ferramenta.
- Fluxo testado de ponta a ponta (clicar, salvar, recarregar, ver o resultado), não só renderizado. "Testei tudo"
  só com a matriz completa rodada — inclusive comandos globais no meio dos fluxos.
- Feedback visível em toda ação (salvar, excluir, enviar, erro); nunca falha em silêncio.
- Nenhuma tela em branco: menu leva a página que existe; aba aberta antes de um build novo recarrega sozinha.
- **Primeiro quadro já é da empresa:** nome, logo, título da aba e cores certos desde o primeiro paint (dados injetados no HTML pelo servidor); nunca a marca do produto nem cores padrão como estado de carregamento. Medir com log de quadros (Playwright), não só olhar.
- Link para o próprio site (botão de aviso, nota, e-mail) navega **sem recarregar a página**; ao mudar caminho/base do site, atualizar também os links gravados em dados (aviso, notas, pacote da empresa), não só o código.

## 2. Visual

- **Zero controle nativo**: select, date/time (AM/PM), file input em inglês, checkbox/radio, number. Componentes da
  casa (SelectMenu com busca acima de ~8 opções, range de datas com feriados e digitação, Stepper, upload próprio).
- **Só a paleta**; botão/link/tag do SDK em cor padrão é defeito → tematizar pelo hook do SDK.
- Todos os campos com **mesma altura, borda, fundo, fonte e peso** (um só conjunto de tokens de campo); rótulo em
  cima de todos (inclusive a busca); base alinhada; espaço entre grupos; foco sem borda branca nem quadrada.
- Ícone dentro de campo nunca cobre o texto.
- Menu/popover abre **dentro da viewport**; modal centralizado, sem cartão dentro de cartão; celular = folha em tela
  cheia; janela de tarefa grande (pedido, editor) é larga o bastante para o conteúdo.
- Rodapé sempre no fim da página, também sem conteúdo (painel e site), e igual ao protótipo.
- Cards de lista com a mesma altura; texto longo trunca com tooltip; nada inacessível ("+3" sem lista).
- **Pílula** para todo valor categórico (status, tipo, canal), cada um com sua cor; o texto nunca some no estado
  selecionado; tooltip (mouse, teclado, toque) em pílula e botão só de ícone.
- Logos oficiais (redes, WhatsApp, Google/Outlook/Apple), nunca genérico ou quebrado.
- Sem foto → **fallback** da marca; galeria adapta ao número de fotos.
- Logo e favicon da **empresa** no site, painel e login, em tamanho proporcional (nem minúsculo nem gigante).
- Fontes do par escolhido no design, nunca a fonte básica.
- Horário em 24 h.

## 3. Listagens (toda lista, sem exceção)

- Tabela **zebrada**, com colunas, ordenação, **paginação no servidor** e **total de resultados**.
- Barra: **busca primeiro, à esquerda** (com rótulo; busca por dígitos de telefone enquanto digita), filtros
  múltiplos ao lado, ações à direita, tudo na mesma base.
- **Exportar** em CSV **e** Excel, "todos do filtro" e "só esta página".
- Seleção com **ações em massa** quando fizer sentido, com resumo por item do que falhou e por quê.
- Filtro de período com o range da casa (digitável, atalhos, feriados).
- Celular: cards com as mesmas informações e pílulas. Item clicável abre o detalhe (ex.: catálogo abre os produtos).

## 4. Formulários e dados

- CPF/CNPJ: detectar pelo nº de dígitos, validar e formatar (`000.000.000-00` / `00.000.000/0000-00`, CNPJ
  alfanumérico incluso); exibição mascarada. CNPJ consulta a base pública e preenche razão social/fantasia.
- Telefone com máscara BR; nome de pessoa normalizado ("Maria da Silva").
- Data com dia da semana e aviso de feriado; datas ocupadas (confirmadas ou pendentes) bloqueadas em todo seletor.
- Horário com intervalos, "copiar para todos" e exceções por data.
- Upload: vários arquivos, arrastar em lote, reordenar, remover em lote, editar/recortar; foto de usuário em criar
  **e** editar, refletindo na lista e no formulário; URL assinada renovada antes de expirar.
- Editor de texto rico com formatação, emoji e imagem quando o conteúdo é publicado.
- Links públicos curtos e estáveis (id + slug, redirecionando slug antigo).
- Erro no campo, em pt-BR claro; mensagem genérica onde há risco de enumeração.
- Mais de uma pessoa = seletor Adultos/Crianças (idade de cada criança) e acompanhantes opcionais em seções expansíveis, uma por pessoa, no mesmo passo — em todo fluxo (site, mesa, orçamento, área do hóspede, painel, robô).

## 5. Textos e dados de exemplo

- Tudo em **pt-BR**, sem rótulo técnico vazado ("MAIL", enum, chave de i18n).
- Prévia, exemplo e placeholder com os **dados da empresa atual** — nunca "Pousada Exemplo" nem dado de outro cliente.
- Nada prometendo canal que não está ativo ("responderemos pelo WhatsApp" sem WhatsApp ligado).
- Botões com fluxos distintos têm nomes distintos (não três botões que fazem a mesma coisa).
- Seeds/dados de demonstração para cada área nova (posts, pedidos, conversas), removíveis por comando.

## 6. Prévias

- Toda prévia (e-mail, WhatsApp, push, sino, site) **renderiza de verdade**, igual ao enviado/publicado — nunca
  código cru — com seletor **Computador / Tablet / Celular**.
- Cada canal com sua moldura (e-mail montado com logo/botão/rodapé; WhatsApp em balão com botões e listas; push
  como notificação do sistema; sino como item do painel; site com zoom, expandir, rolagem e destaque do trecho
  em edição).
- Prévia ao vivo **rola sozinha até a seção que está sendo editada** (todas as seções, inclusive fotos/galeria) e a
  destaca; nunca volta para o início ao trocar de aba ou salvar.
- A prévia vem do **SDK**: quebrada lá, corrige-se lá.

## 7. SDK primeiro e produto genérico

- Antes de escrever: `adatechnology-packages/docs/CATALOGO.md`. Existe módulo → usar e tematizar; nada de select
  nativo ou cor padrão sobrando dentro do SDK.
- O que é **genérico** (histórico de envios e reenvio, força bruta, recuperação de senha, documentos, prévias,
  listas, tooltip) vai para a **lib** por PR (branch + changeset + testes); o app só configura. Merge e publicação
  da lib só com ok escrito do dono, um PR por vez.
- Nada de dado de cliente no código, seed, teste, print ou commit (`generic-products.md`).

## 8. Robô / WhatsApp

- Limites respeitados (3 botões ≤ 20 caracteres, lista ≤ 10 linhas com paginação), `cta_url`, localização nativa,
  confirmação (Confirmar / Corrigir / Cancelar) com resumo completo antes de gravar.
- Sair/voltar/menu funcionam em qualquer passo; quem já tem reserva é reconhecido e recebe o menu próprio.
- Horário de atendimento e status "agora" nas mensagens de entrada e saída.
- Código sozinho em monoespaçado; links como botão.
- Empresa importada já sai com os fluxos (sem reiniciar). Simulador funciona em staging (mídia de prévia).

## 9. Segurança, dados e operação

- Força bruta: limite por IP e por conta, bloqueio progressivo persistido, IP real atrás do proxy, mensagem genérica.
- Nenhum PII em log/auditoria; CSP sem `unsafe-inline` (tema por folha construída).
- Alteração relevante grava histórico **com antes e depois** e a origem (painel, hóspede, WhatsApp).
- Tempo real reconecta quando o token renova (sem cair para polling).
- Migration sempre no journal do Drizzle (nada criado fora); um só lugar para tokens/estilos compartilhados.
- Teste que cria dado em ambiente compartilhado limpa **tudo** o que criou (conversas, reservas, avisos, bancos
  `*_test` temporários).
- Commit com pathspec explícito quando há outros trabalhando na mesma árvore; HEAD sempre compila.
- Staging: o que for corrigido sobe (deploy de export limpo do HEAD); produção e gravação de dados em staging só
  com ok.
- Fora de produção tudo se anuncia: faixa "🚧 Ambiente de homologação — dados de teste" no site, painel e e-mails,
  favicon com 🚧 no canto inferior esquerdo, e-mail com "[Teste]" no assunto e remetente — tudo por `APP_ENV`, nunca
  em produção.

## 10. Como o revisor usa esta lista

1. Ler a feat contra as seções que se aplicam; anotar cada item reprovado com print/medida.
2. **Toda tela passa por um agente revisor de telas e usabilidade, separado de quem escreveu**, antes de ser anunciada
   (pedido do dono em 2026-12-02, depois de um editor de faixas sair com campos encostados e texto quebrando no campo).
   Ele abre a tela no navegador em **1366, 1150, 768 e 375** e **mede por JS**, não olha: nenhum par de elementos
   interativos se sobrepõe ou se encosta (retângulos com folga ≥ 4 px), nenhum texto quebra dentro de campo ou de
   sufixo, `scrollWidth ≤ clientWidth` em campos e na página, alvos de toque ≥ 44 px no celular, estado desabilitado
   visível (contraste ≥ 3:1), celular com um item por cartão e campos empilhados. Tabela de medidas e prints vão
   para a evidência; item reprovado volta para correção.
3. Corrigir antes de anunciar — o dono não é o revisor.
4. Ponto novo que o dono apontar e não estiver aqui → **acrescentar nesta lista na mesma sessão**.
