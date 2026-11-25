# STATE

## Decisions

### AD-001 — Ruby 4.0.7 e Rails 8.1.4 fixados no projeto
- **Decisão:** Ruby 4.0.7 fixado em `.tool-versions` (asdf) e `.ruby-version`; Rails 8.1.4 fixado em `Gemfile`/`Gemfile.lock`. Nada global.
- **Motivo:** versões mais recentes disponíveis em 2026-10-18; isoladas do resto da máquina.
- **Atualização (G-06):** Rails 8.1.4 → 8.1.4.1 (patch de segurança dentro de 8.1.x, `Gemfile` `~> 8.1.4` inalterado), com puma 8.1.2, rack 3.2.9 e demais gems transitivas corrigidas no `Gemfile.lock`; sem exceção de advisory (AD-012 não necessária).

### AD-002 — PostgreSQL como único banco
- **Decisão:** PostgreSQL (ActiveRecord) para todo o domínio e para a infraestrutura do Rails 8 (Solid Queue/Cache/Cable, Active Storage, autenticação gerada). Substitui a escolha inicial por MongoDB e o SQLite gerado pelo `rails new`.
- **Motivo:** escolha do usuário em 2026-10-18; evita banco híbrido e mantém o stack padrão do Rails 8.
- **Ambiente:** PostgreSQL 14.22 local. Credenciais vêm de variáveis de ambiente, nunca versionadas no repositório.

### AD-003 — Modelo totalmente relacional
- **Decisão:** todo o domínio é relacional, com tabelas associativas para relações N:N (ex.: `card_discipline_requirements (card_id, discipline_id, group)`, onde linhas do mesmo grupo são "e" e grupos distintos são "ou"). Sem colunas `jsonb` até F7.
- **Motivo:** escolha do usuário em 2026-10-18; integridade referencial, joins e consultas de sinergia em SQL.
- **Revisitar:** registro de eventos de partida (F8/F9), cujo conteúdo varia por tipo de jogada.

### AD-004 — Catálogo a partir do CSV VEKN; TWDA a partir da KRCG
- **Decisão:** CSV oficial VEKN é a fonte canônica de cartas; TWDA importada do JSON da KRCG.
- **Motivo:** confirmado pelo usuário; URLs respondendo em 2026-10-18.

### AD-005 — Coleção por impressão
- **Decisão:** item de coleção referencia a impressão (carta × expansão), não a carta.
- **Motivo:** confirmado pelo usuário; preserva expansão e arte.

### AD-006 — Motor de regras adiado
- **Decisão:** o simulador terá motor que aplica as regras, mas só na última fase (F9). Até lá nada de modelos de partida.
- **Motivo:** prioridade é o deckbuilder inteligente.

### AD-007 — Código em inglês, interface em pt-BR
- **Decisão:** código, rotas, tabelas, colunas e chaves I18n em inglês; todo texto exibido vem do locale `pt-BR`.
- **Motivo:** decisão do usuário em 2026-10-18.

### AD-008 — Ruby atualizado para 4.0.10 por correção de segurança
- **Decisão:** Ruby 4.0.7 → 4.0.10 em `.tool-versions`, `.ruby-version`, `Dockerfile` e `config/deploy.yml`. Supera o patch fixado na AD-001; Rails 8.1.4 e o isolamento (asdf, nada global) permanecem.
- **Motivo:** Brakeman 8.1.1 (Ruby2Shell) aponta CVE-2026-132825, execução remota de código no Ruby 4.0.7, corrigida na 4.0.10. Usuário mandou corrigir a vulnerabilidade, sem `brakeman.ignore`, em 2026-11-20.

### AD-009 — Impressão em coleção bloqueia a poda do catálogo
- **Decisão:** `collection_items.printing_id` referencia `printings` com `ON DELETE RESTRICT`. Uma reimportação do catálogo (F1) que removeria carta ou impressão presente em alguma coleção falha inteira com `ImportResult.failure(:printing_in_collection)`; catálogo e coleções ficam intactos. Tabelas de rascunho (prévia de importação da coleção) usam `ON DELETE NULLIFY` para não bloquear o catálogo.
- **Motivo:** risco R7 do design da F1; AD-005 exige que o item aponte para uma impressão existente e a posse do usuário não pode ser apagada por efeito colateral de importação. Reverter exigiria migrar dados de coleções já existentes.

### AD-010 — Linha de deck por carta lógica; carta em deck bloqueia a poda do catálogo
- **Decisão:** `deck_cards` referencia a carta (`card_id`), não a impressão (DKB-01 A), com `UNIQUE (deck_id, card_id)` e seção derivada de `cards.kind` (sem coluna de seção). `deck_cards.card_id` referencia `cards` com `ON DELETE RESTRICT`; uma reimportação do catálogo (F1) que removeria carta presente em algum deck falha inteira com `ImportResult.failure(:card_in_deck)`, estendendo a AD-009. A comparação com a coleção agrega as impressões da carta (AD-005) apenas para leitura.
- **Motivo:** decklists VTES listam cartas por nome, e F5/F6 leem decks por carta lógica; um rascunho do usuário não pode ser apagado por efeito colateral de importação. Reverter exigiria migrar linhas de decks existentes para impressões.

### AD-011 — Formato canônico de deck em texto e resolução de nomes
- **Decisão:** exportação em UTF-8 com `Deck Name:`, cabeçalhos `Crypt (N cards)` / `Library (N cards)` e linhas `<q>x <rótulo>`; o rótulo da cripta segue o `full_name` da KRCG: `Nome (G<n>)` ou `Nome (G<n> ADV)` (grupo `ANY`: `Nome` ou `Nome (ADV)`); biblioteca usa o nome. Importação exige o `x` após a quantidade, casa `lower(name_search) = lower(unaccent(nome))` por tipo e filtra pelos qualificadores informados; nome sem qualificador que case com várias cartas é ambíguo e exige escolha explícita (DKB-04). `Catalog::CardReference` é o resolvedor compartilhado (F4 reutiliza para a TWDA).
- **Motivo:** 78 nomes de cripta se repetem (15 diferem só pelo grupo), e `(kind, lower(name_search), crypt_group, advanced)` é único no catálogo de desenvolvimento; sem qualificador o round-trip (DECK-17) falharia. Textos já exportados por usuários dependem do formato, por isso mudar o rótulo depois quebra reimportações.

### AD-012 — Linha de deck TWDA referencia a carta com ON DELETE SET NULL
- **Decisão:** `twda_deck_cards.card_id` é anulável e referencia `cards` com `ON DELETE SET NULL`; a linha preserva o ID VEKN externo, o nome impresso e os sufixos. Diferente de `deck_cards` (AD-010, RESTRICT), a TWDA não bloqueia a poda do catálogo (Q3-A). Cartas não resolvidas são registradas, não derrubam a importação.
- **Motivo:** a TWDA é histórico externo e somente leitura; a F1 é a fonte canônica e não pode falhar para sempre por causa de uma linha histórica. Reverter para RESTRICT exigiria limpar linhas órfãs.
## Handoff

- **Fase atual:** F3 `deck-builder` — T1–T19 implementadas; validação independente PARTIAL (apenas `bin/bundler-audit`, preexistente), ver `.specs/features/deck-builder/validation.md`. Ciclo 1 de correções (G-01, G-02, G-03, G-05, G-07) aplicado; o Validador reverifica. `bin/ci`: rubocop (170 arquivos, 0 ofensas), importmap audit, brakeman (0 avisos), 623 testes (3672 asserts, 0 falhas/erros/skips) e seeds verdes; `bin/bundler-audit` falha (G-06).
- **Próximo passo:** F3 revalidada (PASS, ver `validation.md`, reverificação do ciclo 1) e mesclada em `main` por merge local fast-forward; próxima fase do roadmap é F4 `twda-ingest` (nova demanda).
- **Git:** branch `feature/deck-builder` (worktree `.worktrees/feature/deck-builder`); primeiro commit `e85abc7` (spec), validação `875bb3a`, correções do ciclo 1 `af5dea2` (G-01), `1eaefd4` (G-02), `951d93f` (G-03), `d17e6c4` (G-05), `73ba50c` (G-07). Nada enviado ao remoto.
- **Ambiente:** Ruby 4.0.10 via asdf (AD-008). TCP em `localhost:5432` trava no sandbox; usar `PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root`. Testes com `flock /tmp/vtes-test-db.lock`, `RAILS_ENV=test`, `PARALLEL_WORKERS=2`; `bin/ci` para no `bundler-audit`, então rodar os passos seguintes à parte.
- **Riscos residuais:** (1) `bin/bundler-audit` falha por advisories do Rails 8.1.4 e gems transitivas (G-06, preexistente em `main`; demanda própria antes do deploy). (2) G-04: comentário inline em linha de carta (`3x Carta  -- nota`) vira `card_not_found`; limite conhecido, não tratado. (3) Interoperabilidade TWDA sem amostra real: a F4 deve confirmar o formato (separadores, cabeçalhos) com dados reais. (4) Homônimos de cripta sem `(ADV)`/grupo sempre pedem resolução manual (a coluna `Clã:grupo` não desambigua). (5) Concorrência real entre conexões e navegador (`turbo_confirm`, download) não exercitados.
