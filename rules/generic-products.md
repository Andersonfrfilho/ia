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
---

# 🏭 Produto genérico: a empresa contratante é dado, nunca código

Regra global para todo produto novo da Ada (e para os existentes, quando forem tocados). Decidida pelo dono em
2026-11-26, depois de um produto nascer com o primeiro cliente espalhado por 192 arquivos, contratos e orçamentos no
repositório e um número de WhatsApp real no seed — e ter de ser desmontado para virar público.

## Modelo — **OBRIGATÓRIO**

1. **Um repositório por produto, genérico, para todas as empresas.** Cada empresa contratante ganha o seu deploy no
   Railway (mesma imagem; banco e variáveis próprios). Nunca um repositório ou branch por cliente.
2. **Tudo o que é da empresa é dado no banco**, editável no painel: nome, marca (logo, símbolo, versão clara, favicon,
   cores), textos, links, localização, horário, catálogo, fotos, textos do robô, FAQ. O deploy só diz qual é a empresa
   (`DEFAULT_TENANT_SLUG` ou equivalente), exposto em runtime por endpoint — nunca compilado no bundle.
3. **Fallback do produto.** Sem configuração, o app mostra o nome e a marca do **produto** (título da aba, topo, login,
   rodapé, favicon). Enquanto carrega, também o do produto. Nunca vazio, nunca o nome de outra empresa.
4. **Empresa com unidades.** Modelar desde o início empresa → unidades (sede e filiais). É da unidade: endereço e
   localização, horário, WhatsApp, catálogo/pacotes, equipe (recepção e gerente veem só a sua; dono vê todas). É da
   empresa: nome, marca, site, textos padrão, FAQ comum. Como o cliente escolhe a unidade é configurável por empresa.
5. **Entrada de uma empresa = pacote da empresa** (diretório versionado por schema: dados + imagens, com lista de
   unidades), aplicado por um comando idempotente (`make tenant-import PACK=<dir>`) que chama os use cases do produto
   (nada de `INSERT` bruto). O repositório traz só um pacote **fictício** de demonstração, que é o seed de dev.

6. **Site da empresa é a home (`/`).** Painel em `/painel`, API em `/v1`. Subpasta só por variável do deploy
   (`SITE_BASE_PATH`), com redirecionamento 301 dos caminhos antigos quando mudar.
7. **Ambiente fora de produção se anuncia pela faixa e pelo ícone da aba:** faixa fixa no topo do site, do painel e
   dos e-mails ("🚧 Ambiente de homologação — dados de teste"; e-mail também com "[Teste]" no assunto e no remetente) e
   **favicon com 🚧 no canto inferior esquerdo** (marca recuada para cima/direita, dentro do ícone). Os logos dentro das
   páginas seguem os reais. Em produção: nada disso. A mesma imagem roda nos dois ambientes; quem decide é `APP_ENV`,
   exposta em runtime. (Revisto pelo dono em 2026-11-27: antes o favicon ficava sem 🚧.)

## O que nunca entra no repositório

- Nome, cidade, domínio, telefone, fotos, logo ou qualquer dado de empresa contratante — nem em seed, teste, fixture,
  e2e, comentário, spec, evidência, mensagem de commit ou nome de arquivo. Spec cita "cliente piloto".
- Orçamento, proposta, contrato, margem, divisão de lucro, custo de ferramenta embutido no preço.
- Protótipo feito com a marca do cliente.

**Onde ficam:** `~/Documents/personal/ada-technology/projetos-fechados/<cliente>/` (`comercial/`, `dados/tenant-pack/`,
`prototipo/`, `historico/`), ignorado pelo `gitignore_global` (`projetos-fechados/`) e pelo `.gitignore` do
`ada-technology`. Nunca em repositório, nem privado, sem decisão do dono.

## Trava contra vazamento

- Lista de termos proibidos **fora** do repositório (`~/.config/<produto>/forbidden-terms.txt`, segredo
  `FORBIDDEN_TERMS` no CI). Um teste/`make guard` varre os arquivos rastreados e falha; padrões genéricos de arquivo
  comercial (`orcamento*`, `proposta*`, `contrato*`) ficam versionados.
- Antes de commitar em produto com cliente: `git diff --cached | grep '^+' | grep -iFf <lista>` vazio.
- Primeiro cliente de um produto novo: criar a lista no mesmo dia em que o cliente aparece.

## Licença e publicação

- Repositórios de produto da Ada podem ser públicos. Licença: **PolyForm Noncommercial 1.0.0**, copyright Ada
  Technology — análise e uso como exemplo liberados, uso comercial só da Ada. Cabeçalho dos arquivos cita a licença.
- Publicar só depois de uma varredura independente do conteúdo exato que sobe (texto, imagens com metadados, PDFs,
  base64 embutido). Histórico que já citou cliente não vai a público: repositório nasce com histórico novo e o antigo
  vira `git bundle` em `projetos-fechados/<cliente>/historico/`.

## Por quê

Cliente no código obriga deploy para mudar uma foto, impede o segundo cliente sem bifurcar o produto e vaza dado
comercial e pessoal quando o repositório é aberto. Com a empresa como dado, o próximo cliente é um pacote e um deploy,
não uma spec.
