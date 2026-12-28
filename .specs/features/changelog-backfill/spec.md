# Changelog Backfill Specification

**Approved**: 2026-12-28 - user: "spec aprovada. Q2 a Q8 aprovadas como recomendadas. Q1 muda: em vez de uma seção por dia, UMA SEÇÃO POR ENTREGA NA MAIN."

## Problem Statement

O `CHANGELOG.md` começa na 0.1.0, um resumo único. As entregas feitas na `main` antes dela não aparecem em `/changelog`.

## Goals

- [ ] `/changelog` mostra, abaixo da 0.1.0, uma seção por entrega anterior com efeito para quem usa.

## Out of Scope

| Feature | Reason |
| --- | --- |
| Tag (inclusive retroativa), push, merge, PR, deploy e escrita no GitHub | Exigem aprovação nomeada |
| Novo bump e mudança na seção 0.1.0 | Decisão do dono |
| Parser, página, tradução, `bin/check-version`, paginação e gem nova | A entrega é de documentação e dados |

## Must never

| # | Must never | Criterion |
| --- | --- | --- |
| N1 | A página pública descrever uma falha de segurança | HIST-04 |
| N2 | A entrega alterar o que já foi publicado na 0.1.0 | HIST-05 |

## External behavior

None - nenhum terceiro é chamado.

## User Stories

### P1: Histórico por entrega ⭐ MVP

**User Story**: Como leitor, quero ver o que cada entrega anterior à 0.1.0 trouxe e quando.

**Why P1**: é a demanda.

**Acceptance Criteria**:

1. **HIST-01** The system SHALL ter no `CHANGELOG.md`, abaixo da 0.1.0 e em ordem decrescente, exatamente uma seção para cada versão `0.0.x` da tabela de entregas.
2. **HIST-02** The system SHALL datar cada seção `0.0.x` com a data e hora da tabela de entregas.
3. **HIST-03** The system SHALL ter de 1 a 6 itens em cada seção `0.0.x`.
4. **HIST-04** The system SHALL escrever todo item do grupo `Segurança` das seções `0.0.x` como "Reforço de segurança do sistema.".
5. **HIST-05** The system SHALL manter o texto da seção 0.1.0 igual ao publicado.
6. **HIST-06** The system SHALL registrar em `docs/versioning.md` que as seções `0.0.x` usam a data do commit e não têm tag.
7. **HIST-07** The system SHALL ter na seção 0.1.1 o item `Modificado` "O histórico de versões passa a mostrar também as entregas anteriores à 0.1.0, com a data de cada uma.".

**Independent Test**: abrir `/changelog` e ver as seções 0.0.17 a 0.0.1 abaixo da 0.1.0.

## Critério de agrupamento

- **Entrega:** uma demanda de `.specs/features`, com os commits `feat`, `fix`, `perf` e `style` da `main` que ela declara ou que seguem o seu escopo até o fechamento dela. Os demais tipos não contam.
- **Data:** a data de commit (committer) do último commit visível da entrega, no horário de Brasília.
- **Número:** `0.0.1` em diante, pela ordem dessa data.
- **Omitidas:** `strategy-admin` (tela administrativa, Q7) e `vtes-intelligence` (só documentos). `version-routine` é a própria 0.1.0 e `release-0-1-1` é a 0.1.1. O esqueleto de 2026-10-18 é `chore`.
- **Dentro de uma entrega**, item só administrativo (importação de torneios, correção de estratégia por moderador) fica fora do texto.

### Tabela de entregas

| Entrega | Commits visíveis | Data e hora | Versão |
| --- | --- | --- | --- |
| sources-provenance | `5662e9c`..`285e097` (8) | 2026-12-27 16:39 | 0.0.17 |
| layout-adjustments | `5e6d920`..`8edc706` (67) | 2026-12-26 16:44 | 0.0.16 |
| strategy-user-decks | `2dc3436`..`9960d2f` (3) | 2026-12-19 21:48 | 0.0.15 |
| strategy-admin | `d24b7c0`..`19f3e17` (2) | 2026-12-19 19:16 | omitida (Q7) |
| strategy-categories | `3cb3bbc`..`441d2be` (6) | 2026-12-19 18:41 | 0.0.14 |
| twda-admin-import | `9349997`..`12da1b2` (20) | 2026-12-19 13:45 | 0.0.13 |
| layout-refinements | `32d7696`..`233547b` (19) | 2026-12-16 16:40 | 0.0.12 |
| bootstrap-design-system | `89a9ea7`..`a8d371b` (11) | 2026-12-15 15:04 | 0.0.11 |
| design-system-v2 | `97b6c3a`..`c1166e2` (22) | 2026-12-14 19:52 | 0.0.10 |
| design-system | `47d89a8`..`daa141c` (21) | 2026-12-14 04:00 | 0.0.9 |
| usability-adjustments | `121a336`..`8930d30` (11) | 2026-11-30 07:20 | 0.0.8 |
| player-style | `3da8e00`..`955966c` (6) | 2026-11-29 07:32 | 0.0.7 |
| suggestions | `373b1f2`..`09b7f27` (6) | 2026-11-25 02:04 | 0.0.6 |
| twda-ingest | `5690d3e`..`6feb123` (14) | 2026-11-24 22:12 | 0.0.5 |
| deck-builder | `651e170`..`eb829fa` (22) | 2026-11-24 21:15 | 0.0.4 |
| collection | `3cba4a5`..`8c546c7` (14) | 2026-11-22 18:52 | 0.0.3 |
| card-catalog | `f34fb17`..`c051531` (32) | 2026-11-21 11:47 | 0.0.2 |
| foundation | `4523c26`..`e5ff633` (8) | 2026-11-20 23:06 | 0.0.1 |

### Casos ambíguos, decididos pela demanda do commit

- `2ae94a0` e `955966c` têm escopo `suggestions`, mas tratam o fator de estilo, criado pela `player-style` (`0070ea9`): ficam nela, que fecha em 2026-11-29 07:32. `2ae94a0` também pluraliza o par das sugestões, sem item próprio.
- `3b0fbfd` e `0070ea9` têm escopo `suggestions` e são tarefas da `player-style`.
- `aa7aab4`..`daa141c` não têm spec própria: escopo `design-system`, antes da spec da v2.
- `c1166e2` fecha a `design-system-v2`; `3598226` e `a8d371b` corrigem a `bootstrap-design-system`.
- `951d93f`, `d17e6c4` e `eb829fa` são correções do ciclo de validação da `deck-builder`.
- `twda-admin-import` (S7 a S15) levou também conta, menu e ícones: a importação administrativa fica fora do texto, o resto entra.
- `layout-adjustments` teve fechamentos parciais entre 2026-12-20 e 2026-12-26 e é uma demanda só: uma seção.
- `285e097` (`fix(strategy)`) foi entregue dentro da `sources-provenance`.
- O rebase reescreveu a hora de commits de 2026-12-16: vale a hora de commit, não a de autoria.

## Proposta de formato

A amostra está em `amostra.md`. Sem paginação, a página passa de 2 para 19 seções. `bin/check-version --base main` falha por construção (0.1.1 = 0.1.1); a prova é `bin/check-version --base v0.1.0`.

## Assumptions & Open Questions

| Assumption / decision | Chosen default | Rationale | Confirmed? |
| --- | --- | --- | --- |

**Open questions:** none - all resolved or logged above.

## Answers

- Q1 Agrupamento: "Decisão do dono (2026-12-28): spec aprovada. Q2 a Q8 aprovadas como recomendadas. Q1 muda: em vez de uma seção por dia, UMA SEÇÃO POR ENTREGA NA MAIN. Como a main é linear e sem merges, defina "entrega" pela demanda entregue (cada feature/fix de .specs/features e seus commits na main, agrupados pelo escopo e pelo fechamento da demanda), ordenada pela data do último commit visível da entrega; cada entrega recebe 0.0.N em ordem cronológica (o total N pode diferir de 18; Q2 segue valendo para o formato 0.0.x), e a data da seção é a do último commit visível da entrega (Q3). Entregas sem item visível são omitidas (Q7 continua). Registre na spec a tabela entrega -> commits -> data -> versão e o critério usado; onde o agrupamento for ambíguo (demandas com commits intercalados), decida pela demanda do commit e liste o caso na spec." - criteria HIST-01, HIST-02, HIST-03
- Q2 a Q8: "Q2 a Q8 aprovadas como recomendadas." - criteria HIST-01, HIST-02, HIST-04, HIST-05, HIST-06
- Q6 Fechamento: "Fechamento (opção A do dono): esta entrega vai na 0.1.1, que ainda não foi publicada: SEM novo bump (VERSION fica 0.1.1; a exceção à AD-064 do Q6 vira "o backfill é absorvido pela 0.1.1"); acrescente ao CHANGELOG da 0.1.1 um item Melhoria neutro sobre o histórico anterior; registre o AD da Q3 (exceção à AD-063, datas por commit, sem tags) e docs/versioning.md; deixe uma nota na spec da version-routine ligando as duas demandas. Não crie tags retroativas. O push da main e a tag v0.1.1 ficam retidos até esta entrega ser mesclada." - criteria HIST-06, HIST-07 / Out of Scope

As recomendações aprovadas (Q2 a Q8), como enviadas: numeração `0.0.x`; data do commit como exceção à AD-063, sem tags; manter o rótulo "Publicada em"; manter a seção 0.1.0 intacta; omitir telas administrativas; testes em `test/models/changelog_backfill_test.rb`; Q6 substituída pelo fechamento acima.

## Requirement Traceability

| Requirement ID | Story | Phase | Status |
| --- | --- | --- | --- |
| HIST-01 | P1 | Execute | Pending |
| HIST-02 | P1 | Execute | Pending |
| HIST-03 | P1 | Execute | Pending |
| HIST-04 | P1 | Execute | Pending |
| HIST-05 | P1 | Execute | Pending |
| HIST-06 | P1 | Execute | Pending |
| HIST-07 | P1 | Execute | Pending |
