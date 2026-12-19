# Strategy Admin Specification (B: CRUD administrativo)

**Approved**: 2026-12-19 - user: "Aprovo as specs"

Feature B de três, na mesma branch e em sequência, depois de **A** `strategy-categories` e antes de **C** `strategy-user-decks`. IDs da spec aprovada em 2026-12-19, sem renumeração; cada ID vive em uma só feature. Design comum: `.specs/features/strategy-categories/design.md` (seções "Strategy (model) e regras", "Controllers e rotas", "Data Models", "Must never" N8 e N9).

## Problem Statement

A feature A instala por seed a configuração aprovada das estratégias e a usa na classificação TWDA. Administradores precisam criar, editar e desativar estratégias, sinais, assinaturas Combo e a configuração global, com validação e auditoria, sem que a mudança reprocesse decks já guardados.

## Goals

- [ ] CRUD administrativo completo de estratégias e regras, com auditoria.
- [ ] Mudança de parâmetro vale só para eventos futuros de classificação.

## Out of Scope

| Feature | Reason |
| --- | --- |
| Classificador, seed, importação, lista, filtro e correção TWDA | Feature A `strategy-categories`, por resposta "3 features". |
| Classificação e correção de decks do usuário | Feature C `strategy-user-decks`, por resposta "3 features". |
| Layout refinements, My Profile, card images | Explicitly deferred to a future demand. |

---

## Must never

| # | Must never | Criterion |
| --- | --- | --- |
| N8 | Changing a parameter must not silently reclassify stored decks outside an explicit classify, save or import event. | STRAT-24 |
| N9 | A non-admin must not change strategy definitions or parameters. | STRAT-23, STRAT-26 |

## External behavior

None - configuração local; nenhuma chamada externa.

## Assumptions & Open Questions

**Open questions:** none - P8, R2 e P6 respondidos abaixo.

## Answers

- Pedido de ampliação (verbatim): "Crie uma tabela de parametrização para configurar os parâmetros de configuração de cada estratégia. Um CRUD administrativo, que deve ser utilizando durante a classificação da estratégia, ao pressionar a ação para identificar no deck, ou ao importar/salvar se ainda não estiver definida." - criteria STRAT-23, STRAT-24, STRAT-26
- Q: "Parâmetros: "Regra completa" — sinais (tipo de carta ou texto), peso, limiar, mínimo de pontos, ordem de desempate, ativo/inativo; margem do Toolbox, cobertura e assinaturas de Combo (substitui o arquivo versionado da Q17)." - criteria STRAT-23, STRAT-26
- Q: "Estratégias: "Criar e desativar" — CRUD completo; estratégia em uso é desativada em vez de excluída." - criteria STRAT-23, STRAT-26
- Q24: "Próxima importação" — Ou deck a deck pelo botão. - criteria STRAT-24
- Divisão (feature grande demais para uma janela): "3 features" — A: TWDA de ponta a ponta (S1–S6); B: CRUD admin (S7–S8); C: decks do usuário (S9–S10); mesma branch, em sequência. - criteria STRAT-23, STRAT-24, STRAT-26
- P6 (estratégia desativada ainda usada) -> "Até reclassificar". - criteria STRAT-24
- P8 (link "Estratégias" na sidebar, só admin) -> "Confirmo". - criteria STRAT-23
- R2 (assinatura sem carta ou com mínimo 0) -> "Exigir" — assinatura ativa exige ao menos 1 carta, min_quantity >= 1. - criteria STRAT-26

## User Stories

### P1: Administrar a parametrização das estratégias

**User Story**: As an admin, I want to maintain strategies and their rules so that classification follows the current configuration.

**Acceptance Criteria**:

1. **STRAT-23** WHEN an admin opens the strategy configuration THEN the system SHALL provide create, read, update and deactivate operations for strategies and their complete rule parameters (signals, thresholds, minimum points, tie-break order, Toolbox margin, coverage and Combo signatures); a strategy SHALL be deactivated and never physically deleted. The initial seed of feature A SHALL idempotently keep Bleed, Vote, Wall, Toolbox, Rush and Combo and the Q16/Q17 approved parameters/signatures without duplicating or overwriting subsequent admin edits. The sidebar “Administração” group SHALL show a “Estratégias” link only to admins.
2. **STRAT-24** WHEN an admin changes strategy parameters or active state THEN the system SHALL apply them to future classify/save/import actions only; stored decks SHALL not be reprocessed solely because configuration changed. A deactivated strategy already stored on a deck SHALL remain displayed until that deck is reclassified (P6).
3. **STRAT-26** WHEN an admin creates or edits a strategy or rule THEN the system SHALL validate required names, unique strategy identity, supported strategy kind, nonnegative integer weights/points, Combo card minimum quantities of at least 1 and at least one required card per active Combo signature, ratios and margins within 0..1, valid regex syntax that also completes within the classifier's regex timeout over the catalog's card texts and types, resolvable card IDs of the required kind, and a deterministic tie-break order without duplicate positions; invalid submissions SHALL be rejected atomically with field errors. Create/update/deactivate operations SHALL append audit records with actor ID, timestamp, operation, and before/after values. Unauthenticated requests SHALL follow the existing sign-in flow and authenticated non-admin requests SHALL return HTTP 404.

**Independent Test**: Como admin, editar o limiar de Bleed, desativar Rush e criar uma assinatura; conferir a auditoria, os decks guardados intactos e a nova configuração aplicada na próxima importação TWDA.

## Sources

- `.specs/features/strategy-categories/spec.md` e `design.md` — classificador, seed e esquema (feature A).
- `.specs/features/strategy-categories/review.md` — achados R2, R5, R6, R8 e R9.
- `app/controllers/admin/twda_imports_controller.rb` — padrão de autorização admin com 404.
