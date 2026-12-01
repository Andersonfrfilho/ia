---
paths:
  - "**/packages/game-*/**"
  - "**/examples/*-test-area/**"
  - "**/examples/test-room/**"
  - "**/src/jogo/**"
  - "**/*game*/**"
---

# 🎮 Games — regras de todo jogo

Regras do dono para todo jogo e todo kit de jogo (adatechnology-game-kit, ZombiAdA e os próximos). Bloqueantes em code review. O repositório de
cada jogo detalha como cada uma se aplica nele (no kit: `CLAUDE.md` §17 e §18 e `specs/regras/`).

## 1. Uma montagem por objeto: a correção vale em todas as salas

Decidido em 2026-11-30, durante as correções do poste de entrada, que eram feitas e provadas numa sala só.

- **O mesmo objeto é montado pelo mesmo caminho em toda sala e em todo mundo do jogo.** Montar é levar o objeto do catálogo até o mundo: desenho,
  peças, materiais, juntas, partes que se movem. Isso mora numa função do pacote dono do objeto, e toda sala de teste, toda casa, todo mapa e o jogo
  chamam essa função. Nenhuma sala monta um objeto por conta própria, e nenhum objeto real tem dois construtores.
- **A correção vai nessa montagem**, nunca na sala onde o defeito foi visto (a sala é só onde a causa aparece).
- **O teste da correção cobre todas as salas onde o objeto aparece**: o teste unitário na montagem e o print no jogo em cada sala que mostra o objeto,
  não só naquela em que o defeito foi relatado. O PR lista as salas e o print de cada uma.
- **Achou dois caminhos?** Unifique antes de corrigir. Se a unificação não couber no PR, registre o caminho a mais na lista da verificação
  automática, com a causa, e corrija nos dois com o mesmo teste.
- **Verificação automática obrigatória**: todo projeto de jogo tem uma checagem no CI que acha um objeto montado por mais de um caminho (no kit:
  `tools/kit-audit/assembly.mjs`). Os casos antigos ficam numa lista que só diminui.

## 2. Toda ação tem animação

Decidido em 2026-11-30: uma ação que só muda o estado do objeto, sem o corpo fazer nada, parece um defeito.

- **Toda ação criada tem uma animação do corpo** que mostra o jogador fazendo a ação (a mão vai ao botão e aperta, o braço gira o registro, o corpo
  senta, a comida vai à boca). A animação do objeto sozinha não basta.
- A animação nasce **no mesmo PR da ação**, no módulo dono do corpo, reaproveitada por toda ação do mesmo tipo (um "apertar" serve à TV, ao
  interruptor e ao micro-ondas). Ação nova sem animação não entra.
- Validar em todas as câmeras (primeira e terceira pessoa), com print de cada uma.
- **Verificação automática obrigatória**: o CI lê todas as ações que o jogo declara e reprova a que não tem animação (no kit:
  `tools/kit-audit/actions.mjs`). As que já faltavam ficam numa lista que só diminui.
