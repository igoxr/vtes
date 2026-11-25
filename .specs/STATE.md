# STATE

## Decisions

### AD-001 — Ruby 4.0.7 e Rails 8.1.4 fixados no projeto
- **Decisão:** Ruby 4.0.7 fixado em `.tool-versions` (asdf) e `.ruby-version`; Rails 8.1.4 fixado em `Gemfile`/`Gemfile.lock`. Nada global.
- **Motivo:** versões mais recentes disponíveis em 2026-10-18; isoladas do resto da máquina.
- **Atualização (G-06):** Rails 8.1.4 → 8.1.4.1 (patch de segurança dentro de 8.1.x, `Gemfile` `~> 8.1.4` inalterado), com puma 8.1.2, rack 3.2.9 e demais gems transitivas corrigidas no `Gemfile.lock`; sem exceção de advisory.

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

### AD-013 — Identidade do evento TWDA por chave composta normalizada
- **Decisão:** o evento é identificado pela combinação normalizada de URL (vazia = ausente), nome, data, local e código do país, guardada em `twda_events.identity_key` (text NOT NULL UNIQUE) e calculada em Ruby por `Twda::Event.identity_key_for` (textos com `I18n.transliterate.downcase.squish`, separador `\u001F`). A URL nunca identifica o evento sozinha. Substitui a leitura "por URL quando presente" da Q1-A/TWDA-03.
- **Motivo:** no arquivo real, 9 URLs são compartilhadas por eventos distintos (ex.: `almadrava.net/damnans`, posts `groups.google.com` de "NAC 2001 Day 1/Day 2/Thursday"); fundi-las perderia nome, data e local (TWDA-01). 2.175 decks não têm URL, e o PostgreSQL 14 não tem `NULLS NOT DISTINCT`, então uma UNIQUE sobre colunas anuláveis não deduplicaria; a coluna calculada serve de `unique_by` do `upsert_all`. Decks do mesmo evento com metadados divergentes geram o aviso `event_conflict` (vale o primeiro `external_id`). Custo de reverter: refundir eventos e recalcular a chave; as tabelas e os `external_id` dos decks não mudam.
- **Status:** aplicada nas T1, T6 e T8; a D2 do design aguarda confirmação do usuário (a D1, nome de deck vazio válido e exibido como "Deck sem nome de <jogador>", também).

## Handoff

- **Fase atual:** F4 `twda-ingest` validada PASS (`.specs/features/twda-ingest/validation.md`, N3 `bin/ci` EXIT=0, 779 testes, 4641 asserts, 0 falhas/erros/skips, HEAD `7f6e700`). Ciclo de correções G-01 (`d24e9da`), G-02 (`92c0ebe`), G-03 (`1319e7b`) e G-04 (`7f6e700`) aplicado; G-06 resolvido (`eb829fa`).
- **Próximo passo:** merge local ff-only de `feature/twda-ingest` em `main` (ainda não executado quando este Handoff foi escrito); depois a F5 `suggestions` como nova demanda.
- **Git:** branch `feature/twda-ingest` (worktree `.worktrees/feature/twda-ingest`); G-06 `eb829fa`; T1 `5690d3e`, T2 `1416461`, T3 `0d9f107`, T4 `351d7cc`, T5 `cd0b50b`, T6 `95c8429`, T7 `a54b3d3`, T8 `004b5c1`, T9 `66d5b88`, T10 `c3498ad`, T11 `bfb74ed`, T12 `aaf306b`, T13 `22b6605`, T14 `d27c9d6`, T15 `6feb123`. Nada enviado ao remoto.
- **Ambiente:** Ruby 4.0.10 via asdf (AD-008). TCP em `localhost:5432` trava no sandbox; usar `PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root`. Testes com `flock /tmp/vtes-test-db.lock`, `RAILS_ENV=test`, `PARALLEL_WORKERS=2`; `bin/ci` roda completo (G-06 resolvido).
- **Operação:** a TWDA entra por `bin/rails twda:import FILE=/caminho/twda.json`, nunca por HTTP. Rodar `twda:import` depois de cada `catalog:import` (R3): a tarefa recalcula resolução de cartas e arquétipos (idempotente).
- **Medição (T9):** carga real de 4.709 decks, 174.112 linhas, 4.708 eventos e 38 países em ~37,6 s, pico ~590 MiB de memória; com o catálogo VEKN completo, 0 cartas não resolvidas.
- **Riscos residuais:** (0) G-03 residual Baixo: falta o caso de fronteira 2021-12-31/2022-01-01 com `year=2021` (o mutante `year + 2` do filtro de ano sobrevive). D1 (nome de deck vazio válido) e D2/AD-013 (identidade do evento) não foram confirmadas pelo usuário; o código já as segue. (1) R2: o arquivo é a fonte inteira; importar um arquivo parcial poda os decks ausentes dele (`removed` sempre impresso). (2) R3: catálogo reimportado sem novo `twda:import` deixa resoluções e arquétipos defasados. (3) R5: o `JSON.parse` leva o pico a ~590 MiB; limite de 64 MiB; parser em streaming adiado. (4) A importação manual com o arquivo real e as telas em navegador não são cobertas por teste automatizado (os testes de integração cobrem controllers e views; sem teste de sistema). (5) G-04 (comentário inline em linha de carta da F3 vira `card_not_found`) fica fora da F4. (6) Homônimos de cripta sem `(ADV)`/grupo seguem pedindo resolução manual (F3). (7) Concorrência real entre conexões e navegador não exercitados.
