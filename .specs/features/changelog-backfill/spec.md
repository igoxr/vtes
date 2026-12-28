# Changelog Backfill Specification

## Problem Statement

O `CHANGELOG.md` começa na 0.1.0, um resumo único. As entregas feitas na `main` entre 2026-11-20 e 2026-12-27 não aparecem por data em `/changelog`.

## Goals

- [ ] `/changelog` mostra as entregas anteriores à 0.1.0 agrupadas por data.

## Out of Scope

| Feature | Reason |
| --- | --- |
| Tag, push, merge, PR, deploy e escrita no GitHub | Exigem aprovação nomeada |
| Mudar a tag `v0.1.0` ou a seção 0.1.0 | Pedido da demanda |
| Parser, página, tradução, paginação e gem nova | A entrega é de documentação e dados |

## Must never

| # | Must never | Criterion |
| --- | --- | --- |
| N1 | A página pública descrever uma falha de segurança | HIST-04 |
| N2 | A entrega alterar o que já foi publicado na 0.1.0 | HIST-05 |

## External behavior

None - nenhum terceiro é chamado.

## User Stories

### P1: Histórico por data ⭐ MVP

**User Story**: Como leitor, quero ver o que foi entregue em cada data antes da 0.1.0.

**Why P1**: é a demanda.

**Acceptance Criteria**:

1. **HIST-01** The system SHALL ter no `CHANGELOG.md`, abaixo da 0.1.0 e em ordem decrescente, exatamente uma seção `0.0.1` a `0.0.18` para cada dia da tabela de versões.
2. **HIST-02** The system SHALL datar cada seção `0.0.x` com a data e hora de Brasília da tabela de versões.
3. **HIST-03** The system SHALL ter de 1 a 6 itens em cada seção `0.0.x`.
4. **HIST-04** The system SHALL escrever todo item do grupo `Segurança` das seções `0.0.x` como "Reforço de segurança do sistema.".
5. **HIST-05** The system SHALL manter a seção 0.1.0 byte a byte igual à da `main`.
6. **HIST-06** The system SHALL registrar em `docs/versioning.md` que as seções `0.0.x` usam a data do commit e não têm tag.

**Independent Test**: abrir `/changelog` e ver as seções 0.0.18 a 0.0.1 abaixo da 0.1.0.

## Proposta de formato

- **Agrupamento:** um dia de calendário com efeito para quem usa. A `main` é linear (nenhum merge em 596 commits) e as specs se sobrepõem no tempo, então "por merge" ou "por demanda" não dá datas claras.
- **Numeração:** `0.0.1` a `0.0.18`. O parser só aceita `X.Y.Z`.
- **Data:** data de commit (committer) do último commit `feat`, `fix`, `perf` ou `style` do dia.
- **Fora:** commits só de `docs`, `test`, `chore`, `refactor` e `build`. O dia 2026-10-18 (esqueleto do projeto) não gera seção. O 28/12 já é da 0.1.0 e da 0.1.1.
- **Texto:** consolidado por resultado, sem transcrever commits e sem antecipar o que veio depois.

### Tabela de versões

| Versão | Data e hora | Tema |
| --- | --- | --- |
| 0.0.18 | 2026-12-27 16:39 | Cartas retiradas, rulings, atualização diária do catálogo |
| 0.0.17 | 2026-12-26 20:28 | Modos de exibição dos decks, origem das cartas |
| 0.0.16 | 2026-12-25 21:57 | Página Meu estilo e ajustes da página do deck |
| 0.0.15 | 2026-12-24 18:11 | Página do deck redesenhada, botões preenchidos |
| 0.0.14 | 2026-12-21 00:09 | Ajuste nos decks vencedores |
| 0.0.13 | 2026-12-20 23:56 | Ícones de disciplina, coleção e detalhes de decks |
| 0.0.12 | 2026-12-19 21:48 | Estratégia dos decks, foto de perfil, menu de conta |
| 0.0.11 | 2026-12-16 19:13 | Trilha de navegação, página da carta, importação de torneios |
| 0.0.10 | 2026-12-15 23:15 | Bundles e precons, visual novo |
| 0.0.9 | 2026-12-14 19:52 | Menu lateral, página inicial, filtros |
| 0.0.8 | 2026-12-13 23:11 | Tema escuro e acessibilidade |
| 0.0.7 | 2026-11-30 07:20 | Preferências das sugestões, origem das cópias |
| 0.0.6 | 2026-11-29 07:32 | Ajuste nas sugestões |
| 0.0.5 | 2026-11-25 06:33 | Sugestões e perfil de estilo |
| 0.0.4 | 2026-11-24 22:12 | Montagem de decks e decks vencedores |
| 0.0.3 | 2026-11-22 18:52 | Coleção |
| 0.0.2 | 2026-11-21 11:47 | Catálogo de cartas |
| 0.0.1 | 2026-11-20 23:06 | Conta de usuário |

A amostra redigida está em `amostra.md`; com a 0.1.1 e a 0.1.0 ela passa por `ChangelogRules.problems` sem problemas.

### Página e gate

- Sem paginação: a página passa de 2 para 20 seções, com cerca de 50 itens no total (estimativa).
- A ordem é semântica no arquivo e na página; datas no passado passam em CHG-09. Nenhuma mudança de parser.
- Sem bump próprio (Q6), `bin/check-version --base main` falha por construção ("não é maior que 0.1.1"); o gate fica em `bin/ci` e a conferência passa no bump da I2.

## Assumptions & Open Questions

| Assumption / decision | Chosen default | Rationale | Confirmed? |
| --- | --- | --- | --- |
| Q1 Agrupamento | Por dia com entrega visível; 29/11 e 21/12, com um item, ficam separados | Data é o pedido; log sem merges | n |
| Q2 Numeração | 0.0.1 a 0.0.18 | Cabe no parser e ordena abaixo da 0.1.0 | n |
| Q3 Data sem tag | Data do commit, como exceção a AD-063, registrada em novo AD e em `docs/versioning.md` | Pela regra atual seriam "Sem publicação" e a página as ocultaria | n |
| Q4 Rótulo "Publicada em" | Manter; nas 0.0.x significa a data da entrega | Mudar o texto é mudança de código | n |
| Q5 Seção 0.1.0 | Manter intacta, repetindo como resumo o que as 0.0.x detalham | Aprovada na rotina de versões (Q1) e já na tag | n |
| Q6 Bump | Sem bump próprio: a entrega entra na `main` antes do bump da I2 e vai junto dele | AD-064 exige bump; a demanda proíbe mexer na versão; não há tag `v0.1.1` | n |
| Q7 Telas administrativas (importação de torneios, estratégias) | Omitir da página pública | O leitor é quem usa o sistema | n |
| Q8 Teste nomeado por requisito | Um arquivo novo `test/models/changelog_backfill_test.rb` | O fluxo exige; não toca arquivo da I2 | n |

**Open questions:** Q1 a Q8, enviadas ao dono. Sem resposta do coordenador, que mandou o executor decidir (2026-12-28): o executor adotou os padrões acima como proposta. Isso não é aprovação do dono: as linhas seguem `n` e o `CHANGELOG.md` não é gravado antes dela.

## Answers

none - no question was answered yet

## Requirement Traceability

| Requirement ID | Story | Phase | Status |
| --- | --- | --- | --- |
| HIST-01 | P1 | Specify | Pending |
| HIST-02 | P1 | Specify | Pending |
| HIST-03 | P1 | Specify | Pending |
| HIST-04 | P1 | Specify | Pending |
| HIST-05 | P1 | Specify | Pending |
| HIST-06 | P1 | Specify | Pending |
