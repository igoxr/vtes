# Layout 0.6.3: melhorias de layout

Spec acumulada: um bloco por melhoria, IDs `LY3-NN`. Fechamento (versão, CHANGELOG, Verifier, PR) só depois da última.

## Problem Statement

Os ajustes de layout da 0.6.3 são pedidos um a um pelo dono. O primeiro: a página inteira rola, levando junto topo, menu e rodapé.

## Goals

- [ ] Só o conteúdo (`main#conteudo`) tem barra de rolagem.

## Out of Scope

| Feature | Reason |
| --- | --- |
| Verificação visual em navegador e teste de sistema | AD-014 |
| Impressão | segue como hoje; a moldura vale só para tela |
| Recolhimento da barra de endereço do navegador no celular | só acontece com rolagem da página; efeito esperado do pedido |

## Must never

| # | Must never | Criterion |
| --- | --- | --- |
| N1 | algum conteúdo ficar inalcançável por falta de altura | LY3-03, LY3-04 |

## External behavior

None - nenhuma chamada a terceiro.

## Assumptions & Open Questions

| Assumption / decision | Chosen default | Rationale | Confirmed? |
| --- | --- | --- | --- |
| Q1: rodapé nas telas de detalhe (LRF-19 o punha depois do conteúdo) | sempre visível, como nas outras telas; substitui essa parte de LRF-19 | "só o conteúdo rola" | y - Q1 |
| Q2: celular e telas baixas | vale em toda largura; abaixo de 30rem (480px) de altura a página rola inteira | nada cortado em celular deitado ou zoom alto | y - Q2 |
| Q3: foco ao abrir uma tela | não mover o foco; `main` recebe foco por clique ou pelo link "Ir para o conteúdo" | o Tab continua começando pelo topo | y - Q3 |
| Sem JavaScript | rolagem da página, como hoje | abaixo de 48rem o menu fica no fluxo e esmagaria o conteúdo | n - decidido pelo executor |

**Open questions:** Sem JavaScript: aplicado o default da tabela.

## Answers

- Q1 rodapé nas telas de detalhe (a: sempre visível, substitui LRF-19): "1. A; 2. A; 3. A" - criteria LY3-01
- Q2 celular e telas baixas (a: toda largura, página rola abaixo de 480px de altura): "1. A; 2. A; 3. A" - criteria LY3-01, LY3-03
- Q3 foco do teclado (a: não mover o foco): "1. A; 2. A; 3. A" - criteria LY3-06

Relato do coordenador junto da resposta: as suposições "créditos abertos encolhem o conteúdo; voltar restaura a rolagem; impressão como hoje" valem.

## User Stories

### P1: Só o conteúdo rola ⭐ MVP

**User Story**: As a pessoa usuária, I want a barra de rolagem só no conteúdo so that topo, menu e rodapé fiquem sempre no lugar.

**Acceptance Criteria**:

1. **LY3-01** WHILE a janela de tela tem ao menos 30rem de altura e há JavaScript, the system SHALL dar ao `body` a altura da janela e rolar somente `main#conteudo`, com topo, barra da trilha e rodapé fora da rolagem, inclusive nas telas de detalhe.
2. **LY3-02** WHILE a moldura de LY3-01 vale a partir de 48rem de largura, the system SHALL dar ao menu lateral a altura da linha do conteúdo, com rolagem própria, sem barra falsa quando os créditos abrem.
3. **LY3-03** IF a janela tem menos de 30rem de altura, não há JavaScript ou a saída é impressão THEN the system SHALL manter a rolagem da página como antes, sem cortar conteúdo.
4. **LY3-04** WHEN os créditos estão abertos THEN the system SHALL encolher o conteúdo e limitar o painel a `min(50vh, 100vh - 22rem)`, com rolagem própria.
5. **LY3-05** WHEN a pessoa volta ou avança no histórico THEN the system SHALL restaurar a posição de rolagem do conteúdo; uma navegação nova ou a página redesenhada por erro de formulário (422) SHALL começar no topo.
6. **LY3-06** The system SHALL deixar `main#conteudo` focável (`tabindex="-1"`) como destino do link de pular, sem receber foco ao carregar.
7. **LY3-07** WHILE a moldura de LY3-01 vale, the system SHALL manter o rodapé como aprovado em `footer-layout` (FTR-01..05, com o ajuste Q4): aviso e botão na linha 1, painel abaixo em duas colunas, versão alinhada e no estilo do botão, sem barra de rolagem no rodapé.

**Independent Test**: abrir o catálogo e uma carta, rolar, abrir os créditos, voltar.

---

## Sources

- Melhoria 1, pedido do dono: "Em outras telas, a exemplo: gostaria da barra de rolagem apenas dentro do elemento <main id=\"conteudo\"> e não na página toda."
- Melhoria 1, retorno do dono: "atualiza a branch com o código main. não estou mais vendo as melhorias do rodapé". Causa: `b2400d9` e `5465735` (ajuste Q4 de `footer-layout`) ficaram fora do PR 73; trazidos por cherry-pick. O Q4 substitui o pedido anterior de não tocar na versão.

---

**Run footer**: `flock /tmp/vtes-test-db.lock env PGHOST=127.0.0.1 PGPORT=5433 PGUSER=postgres PGPASSWORD="$(docker inspect vtes-db --format '{{range .Config.Env}}{{println .}}{{end}}' | sed -n 's/^POSTGRES_PASSWORD=//p')" RAILS_ENV=test PARALLEL_WORKERS=2 bin/rails test test/integration/layout_0_6_3_test.rb -v | sed "s/#test_/# /; s/_/ /g"`
**Build**: `flock /tmp/vtes-test-db.lock env PGHOST=127.0.0.1 PGPORT=5433 PGUSER=postgres PGPASSWORD="$(docker inspect vtes-db --format '{{range .Config.Env}}{{println .}}{{end}}' | sed -n 's/^POSTGRES_PASSWORD=//p')" RAILS_ENV=test PARALLEL_WORKERS=2 bin/ci`
