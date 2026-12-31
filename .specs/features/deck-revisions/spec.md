# Revisões de deck: versões guardadas do mesmo deck

## Problem Statement

Hoje o app não guarda histórico de um deck: toda mudança de carta grava por cima. O dono quer criar uma nova revisão por um botão, manter a anterior como retrato e ver como o deck evoluiu.

## Goals

- [ ] "Nova revisão" congela o estado atual; a partir dali as mudanças valem só na revisão nova.
- [ ] As revisões anteriores continuam guardadas, podem ser vistas e permitem voltar.

## Out of Scope

| Feature | Reason |
| --- | --- |
| Implementação nesta entrega | o coordenador separou a entrega; só especificar |

## Must never

| # | Must never | Criterion |
| --- | --- | --- |
| N1 | uma revisão guardada mudar depois de congelada | REV-02 |
| N2 | migração em produção sem backup e aprovação do dono | REV-05 |

## External behavior

None - nenhuma chamada a terceiro.

## Assumptions & Open Questions

Quem grava cartas hoje (todos precisam gravar na revisão atual): painel e página do deck (`DeckCardsController#update`/`#destroy`), adicionar pela carta (`DeckCard.add`), importar texto e cópia de deck TWDA/precon (`Deck#replace_lines!`) e "Aplicar" do assistente (`Assistant::ApplyProposal`).

| Assumption / decision | Chosen default | Rationale | Confirmed? |
| --- | --- | --- | --- |
| V1: decks que já existem | ganham a revisão 1 com as cartas atuais, na migração | ninguém começa sem histórico | n - pergunta V1 |
| V2: nome e nota | número automático e nota opcional | um clique basta, com contexto para quem quiser | n - pergunta V2 |
| V3: o que entra no retrato | só as cartas e quantidades; nome, formato, visibilidade e estratégia são do deck | é a evolução da lista que se quer ver | n - pergunta V3 |
| V4: como voltar | cria uma revisão nova igual à antiga; nada é apagado | mantém a linha do tempo inteira | n - pergunta V4 |
| V5: onde ver as revisões | numa lista na página do deck, abrindo cada uma só para leitura | é onde o deck é visto | n - pergunta V5 |
| V6: assistente | usa sempre a revisão atual; proposta feita sobre outra é recusada como desatualizada | é o comportamento de hoje | n - pergunta V6 |
| V7: exportar e comparar | exportar qualquer revisão; comparar duas fica para depois | comparar é uma tela própria | n - pergunta V7 |
| V8: limite | até 50 por deck, avisando ao chegar | evita crescimento sem fim | n - pergunta V8 |
| V9: visibilidade | só o dono vê as revisões, mesmo em deck público | o público vê a atual | n - pergunta V9 |

**Open questions:** V1 a V9, aguardando o dono.

## Answers

- Melhoria 2, R1: "Deve existir um botão onde se ao clicar cria uma nova revisão, como se fosse uma nova versão, e todas essas alterações passam a persistir nesta nova revisão. A versão anterior continua com o snapshot dela salvo para o cara poder voltar ou poder ver várias versões do deck. [...] para eu poder ver o deck como o deck foi evoluindo com as modificações. Mas seria uma ação que cria, a partir dali, todas as mudanças são aplicadas na nova versão. Os dados anteriores continuariam." - criteria REV-01, REV-02, REV-03, REV-04

## User Stories

### P1: Criar e consultar revisões ⭐ MVP

**User Story**: As a dono do deck, I want guardar versões dele so that eu veja como evoluiu e possa voltar.

**Acceptance Criteria**:

1. **REV-01** WHEN o dono usa "Nova revisão" THEN the system SHALL guardar o estado atual como retrato e abrir a revisão seguinte, onde passam a valer as mudanças.
2. **REV-02** The system SHALL manter cada revisão anterior exatamente como foi guardada.
3. **REV-03** WHEN o dono abre uma revisão anterior THEN the system SHALL mostrar as cartas e quantidades dela, só para leitura.
4. **REV-04** WHEN o dono escolhe voltar a uma revisão THEN the system SHALL tornar o conteúdo dela o atual sem apagar nenhuma revisão.
5. **REV-05** IF a entrega inclui migração THEN the system SHALL ser publicado só depois de backup do banco e aprovação do dono.

**Independent Test**: criar uma revisão, mudar cartas, abrir a anterior e voltar a ela.

---

## Sources

- Melhoria 2 de `layout-0-6-3`, resposta R1 do dono.
