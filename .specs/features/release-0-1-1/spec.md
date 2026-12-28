# Release 0.1.1 Specification

**Approved**: 2026-12-28 - user: "O dono autorizou (2026-12-28) a atualização do puma 8.1.2 para 8.1.3 nesta mesma entrega 0.1.1, só o patch e sem gem nova."; "retire a largura que foi fixada em d-flex gap-2 align-items-baseline"

## Problem Statement

O passo de auditoria de gems do `bin/ci` falha com nokogiri 1.19.7 e puma 8.1.2.

## Goals

- [ ] `bin/ci` verde na versão 0.1.1.
- [ ] Os itens do histórico de versões ocupam a largura do quadro.

## Out of Scope

| Feature | Reason |
| --- | --- |
| Gem nova ou atualização de outra gem, inclusive versão minor | Dono autorizou só os dois patches |
| Push, tag, merge e escrita no GitHub | Exigem aprovação nomeada |

## Must never

| # | Must never | Criterion |
| --- | --- | --- |
| N1 | A entrega mudar outra gem além de nokogiri e puma | DEP-01 |
| N2 | A medida de leitura de 72ch deixar de valer nos outros textos | UI-01 |

## External behavior

None - nenhum terceiro é chamado pela mudança.

## User Stories

### P1: Gems corrigidas ⭐ MVP

**User Story**: Como dono, quero as gems com o patch corrigido para publicar com o gate verde.

**Why P1**: o gate está vermelho.

**Acceptance Criteria**:

1. **DEP-01**: The system SHALL lock nokogiri at 1.19.8 and puma at 8.1.3.

**Independent Test**: `bin/bundler-audit` sem avisos.

### P2: Item do histórico sem largura fixa

**User Story**: Como leitor, quero o item do histórico usando a largura do quadro.

**Why P2**: ajuste visual pedido pelo dono.

**Acceptance Criteria**:

1. **UI-01**: The changelog page SHALL render each item row without the 72ch maximum width.

**Independent Test**: `/changelog` mostra o item até a borda do quadro.

## Assumptions & Open Questions

Nenhuma suposição pendente.

| Assumption / decision | Chosen default | Rationale | Confirmed? |
| --- | --- | --- | --- |

**Open questions:** none - all resolved or logged above.

## Answers

- Patch do puma: "O dono autorizou (2026-12-28) a atualização do puma 8.1.2 para 8.1.3 nesta mesma entrega 0.1.1, só o patch e sem gem nova." - DEP-01

- Largura: "retire a largura que foi fixada em d-flex gap-2 align-items-baseline" - UI-01

## Requirement Traceability

| Requirement ID | Story | Phase | Status |
| --- | --- | --- | --- |
| DEP-01 | P1 | Execute | Done |
| UI-01 | P2 | Execute | Done |
