# Assistant Debug Query Specification

**Approved**: 2027-01-01 - user: "Fechar também"

## Problem Statement

Com o nível de log em `debug`, os SELECTs da busca imprimem a consulta que o modelo reescreve, que pode repetir texto do arquivo anexado.

## Goals

- [ ] A consulta do modelo não aparece no log de SQL, sem mudar o resultado da busca.

## Out of Scope

| Feature | Reason |
| --- | --- |
| Mover ou reescrever a tag v0.7.0 | Versão já publicada |
| Push e PR | Exigem aprovação nomeada |

## Must never

| # | Must never | Criterion |
| --- | --- | --- |
| N1 | Texto derivado do arquivo anexado aparecer no log de SQL | ATT-25 |

## External behavior

None - nenhum terceiro é chamado pela mudança.

## User Stories

### P1: Consulta fora do log ⭐ MVP

**User Story**: Como jogador, quero que o que vem do meu arquivo não seja registrado em log.

**Why P1**: completa a regra de privacidade dos anexos.

**Acceptance Criteria**:

1. **ATT-25** The system SHALL deixar a consulta reescrita pelo modelo fora do log de SQL durante a busca, em nível `debug`.

**Independent Test**: com log em `debug`, responder uma pergunta com anexo e procurar a consulta no log.

## Assumptions & Open Questions

Nenhuma suposição pendente.

| Assumption / decision | Chosen default | Rationale | Confirmed? |
| --- | --- | --- | --- |

**Open questions:** none - all resolved or logged above.

## Answers

- Q1 consulta da busca em `debug`: "Fechar também" - criteria ATT-25

## Requirement Traceability

| Requirement ID | Story | Phase | Status |
| --- | --- | --- | --- |
| ATT-25 | P1 | Execute | Done |
