---
paths:
  - "**/contratos/**"
  - "**/contrato*"
  - "**/aditivo*"
---

# Contratos e aditivos com clientes

Regra do Anderson (2026-12-01). Todo contrato de prestação de serviços e todo aditivo com cliente da Ada Technology
segue os modelos desta pasta. Não se escreve contrato do zero nem em outro formato.

## Modelos

| Documento | Arquivo | Quando usar |
|---|---|---|
| Contrato de prestação de serviços | [`templates/contratos/contrato-prestacao-servicos.html`](templates/contratos/contrato-prestacao-servicos.html) | Primeira contratação de um produto ou pacote |
| Termo aditivo | [`templates/contratos/aditivo.html`](templates/contratos/aditivo.html) | Evolução de pacote, opcional novo, mudança de preço, prazo ou escopo de um contrato já assinado |

A base dos modelos é o contrato do Reservada — Pacote A assinado em 2026-11-24. Mudança de estrutura nos modelos só
com aprovação do Anderson.

## Montagem (não mudar)

1. Topo: logo completo da Ada à esquerda e "Contrato · Confidencial" à direita.
2. Faixa de título: tipo do documento, `Produto — Pacote` e o estabelecimento atendido.
3. Nota interna (só na tela, some na impressão).
4. **Das partes** em dois quadros: CONTRATANTE (pessoa física com CPF, RG, endereço e "estabelecimento atendido, do
   qual é responsável", ou pessoa jurídica com CNPJ e representante) e CONTRATADA (Ada Technology, CNPJ, sede,
   representante, e-mail e WhatsApp).
5. Cláusulas numeradas `Cláusula N — Do <assunto>` com subitens `N.1.`, `N.2.`; itens listados como (a), (b), (c).
   Ordem do contrato: objeto (entregas, treinamento, exclusões, rodadas de ajuste, limite do escopo) · prazo de
   implantação (data de início, versão testável, dependências do cliente, entrada em funcionamento, aprovação em 5 dias
   úteis, aceite após 30 dias) · preço e pagamento (implantação em parcelas, mensalidade, vencimento, IPCA, multa 2% e
   juros 1%) · custos de terceiros · obrigações da CONTRATADA · obrigações da CONTRATANTE · alterações de escopo (hora
   extra, evoluções com abatimento, aditivo) · garantia de 30 dias · propriedade intelectual · LGPD · confidencialidade
   (2 anos) · vigência e rescisão · disposições gerais e foro.
6. **Assinaturas** em página própria na impressão: local e data, CONTRATANTE, CONTRATADA, testemunha e o quadro de
   assinatura digital.
7. Rodapé: símbolo da Ada + "© <ano> Ada Technology. Todos os direitos reservados." (nome uma vez só, regra de
   `ada-branding.md`).

O aditivo segue a mesma montagem, abre citando a data do Contrato Original e só traz o que muda: o resto remete às
cláusulas do original ("permanecem em vigor").

## Como preencher

- Campos a preencher: `{{NOME_DO_CAMPO}}` (destacados em amarelo na tela, sem destaque na impressão). Comentários
  `<!-- ... -->` explicam o que vai em cada bloco; apagar antes de enviar.
- Gerar a cópia do cliente no repositório do projeto (ex.: `docs/contratos/contrato-<pacote>-<cliente>.html`) e o PDF
  a partir dela, impressão A4.
- Valores: parcelas somam exatamente o total; a diferença de centavos vai na última parcela. Valor também por extenso.
  Datas têm de existir (fevereiro).
- Aditivo de evolução: dizer quanto do contrato anterior já foi pago e abatido, o que acontece com as parcelas que
  faltavam (absorvidas ou mantidas) e quais cláusulas do original ele substitui (ex.: valores de evolução).
- Mensalidade: dizer qual vale até a entrega nova e qual vale depois, e se o prazo mínimo recomeça.
- Conferir o contrato assinado anterior antes de escrever o aditivo: numeração das cláusulas citadas, valores,
  mensalidade, chave Pix e qualificação das partes.

## O que nunca entra

- Divisão de lucro com a P.O., custo do plano do Claude, margem ou valor/hora: são do orçamento interno.
- Dados reais de clientes (nome, CPF, endereço, contatos) nos modelos ou neste repositório de regras. Eles ficam só
  na cópia do contrato do cliente.

## Revisão

Todo contrato e aditivo é revisado por advogado antes da assinatura. O modelo não substitui essa revisão.
