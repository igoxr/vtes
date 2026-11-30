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
- **Status:** aplicada nas T1, T6 e T8; D2 (esta AD) e D1 (nome de deck vazio válido e exibido como "Deck sem nome de <jogador>") ratificadas pelo usuário em 2026-11-29, junto com a AD-012.

### AD-014 — Sem testes de sistema em navegador
- **Decisão:** não criar testes de sistema em navegador. O frame lazy do perfil e do painel de sugestões, os filtros dentro do frame e os links `_top` (F5 e F6) seguem cobertos só por testes de integração.
- **Motivo:** escolha do usuário em 2026-11-29; risco aceito de uma regressão no comportamento em navegador não ser detectada pela suíte.

### AD-015 — Origem da cópia TWDA é um retrato que sobrevive à origem
- **Decisão:** a cópia de um deck TWDA grava, na mesma transação, um registro de origem com nome e ID do deck TWDA e as quantidades de cartas distintas e de cópias não reconhecidas. As contagens não são recalculadas, e o registro permanece quando uma reimportação remove o deck de origem (só o link deixa de existir).
- **Motivo:** escolha do usuário em 2026-11-29. O dado só existe no momento da cópia: cópias sem registro não podem ser reconstruídas depois, e a origem pode sumir da TWDA.

## Handoff

- **Fase atual:** F6 `player-style` concluída (T1–T5; 13 STY implementados, rastreabilidade em `.specs/features/player-style/spec.md`), validada **PASS** (`.specs/features/player-style/validation.md`; N3 `bin/ci` EXIT=0 em `a68c495`: 855 runs, 0 falhas; sensor 7/7 mutantes mortos) e integrada em `main` por ff-only local (`4733022`). Depois dela, `main` recebeu por ff-only `chore/test-hardening` (`7580009`) e `fix/residual-gaps` (`ae22a64`). F5 `suggestions` já está em `main` (`fd8da76`), validada PARTIAL. Na branch `fix/pending-adjustments` (base `ae22a64`) foram corrigidos V-01 (`955966c`: fator com no mínimo 2 e no máximo 4 casas; N2 de seleção manual: 100 runs, 0 falhas/erros/skips) e F5 G-07 (`7e56e2a`: citações de linha de T2–T4, só docs). Validação independente de `36e327a`: **PASS** (N2 107 runs e N3 `bin/ci` 869 runs, 0 falhas/erros/skips; sensor 7/7 mutantes mortos), registrada em `.specs/features/suggestions/validation.md` (commit `504520d`).
- **Próximo passo:** nenhuma correção de V-01 ou V-03 (F5 G-07) em aberto. A presença das correções e da validação em `main` se confere com `git branch --contains <sha>` (`955966c`, `7e56e2a`, `504520d`, branch `fix/pending-adjustments`). Nada de push, MR ou deploy sem autorização.
- **Git:** retrato da base `ae22a64` (2026-11-29): `main` apontava para ela, 168 commits à frente de `origin/main`. Branch `fix/pending-adjustments`, criada dessa base: V-01 `955966c`, G-07 `7e56e2a`, Handoff e AD-014 `36e327a`, validação `504520d`; presença em `main` se confere com `git branch --contains <sha>`. F6: spec/design/tarefas `7c5d25f`; T1 `3da8e00`, T2 `3b0fbfd`, T3 `2bfabae`, T4 `0070ea9`, T5 `a68c495`, validação `4733022`. Nenhum push foi feito nestas entregas até este registro.
- **Ambiente:** Ruby 4.0.10 via asdf (AD-008). TCP em `localhost:5432` trava no sandbox; usar `PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root`. Testes com `flock /tmp/vtes-test-db.lock`, `RAILS_ENV=test`, `PARALLEL_WORKERS=2`. O banco `vtes_development` tem o catálogo (4.212 cartas), mas nenhuma TWDA, usuário nem deck. O arquivo da TWDA usado nas medições fica fora do repositório, em `/tmp/claude-1831212669/twda/twda.json` (não versionado, pode sumir).
- **Operação:** o perfil de estilo (`GET /style_profile`, só o usuário logado; frame lazy na página do deck só para o dono) e a ponderação das sugestões (`style`, padrão `"1"`) são calculados sob demanda, sem tabela derivada, cache nem migração (STY-05). A TWDA entra por `bin/rails twda:import FILE=/caminho/twda.json`, rodado depois de cada `catalog:import` (R3 da F4).
- **Medição (T5, STY-05):** banco descartável `vtes_pst_measure` clonado de `vtes_development` (`createdb -T`) e removido ao final (`dropdb`; `vtes_development` conferido intacto: 0 decks TWDA, 0 decks, 0 usuários). TWDA real importada no clone: 4.709 decks, 174.112 linhas, 0 não resolvidas, em 14,4 s. Mesmo cenário do T8 da F5: deck copiado do deck TWDA `2k6munduko` (78 linhas, 12 cripta + 89 biblioteca); o perfil do dono soma esse deck e o deck TWDA `0bbf344e-f63e-41bf-9b74-0fc82e91ae61`. `base_total` 4.660, 3.660 candidatas (`total_count` igual com `style=1` e `style=0`). Sem `ANALYZE` explícito após a importação. Resultado no modelo (`Deck::Suggestions#results`, 5 execuções): página 1 com `style=1` em 626–639 ms na 1ª rodada (logo após a importação) e 427–450 ms na 2ª, com 20 consultas; com `style=0`, 221–236 ms e 7 consultas (as da F5); página 2 com `style=1` 367–400 ms e 21 consultas; `User::StyleProfile` 13–27 ms e 8 consultas. Em requisição HTTP (sessão de integração, dono logado): `/decks/:id/suggestions` 437–449 ms e 23 consultas; com `style=0` 226–229 ms e 10 consultas; `/style_profile` 17–28 ms e 10 consultas; `decks#show` 31–35 ms e 11 consultas. `EXPLAIN ANALYZE`: a consulta ponderada da página leva 243–288 ms (contra 87–90 ms sem ponderação), dominada pelo `Index Scan` em `cards` que calcula o fator por candidata (~152 ms em 4.098 linhas) no `Merge Join` com a agregação das candidatas (`GroupAggregate` sobre `Sort` de 172.634 linhas, ~79 ms) e o `Sort` top-50 por `support * affinity_factor`; o planejador estimou 1.436 linhas contra 3.660 reais. O par leva 135–141 ms, a contagem 39–49 ms e o `base_total` 7–8 ms. Pior caso medido (639 ms) abaixo do limite de 1 s: sem índice novo nem tabela derivada.
- **Riscos residuais:** (1) A ponderação dobra o tempo da página (~230 ms → ~440–640 ms), porque o fator é calculado para toda candidata antes do `LIMIT` (R4 do design). Se o corpus crescer, a proposta é pré-calcular os baldes por carta ou uma tabela derivada, com nova medição e decisão do usuário; nada implementado. (2) `style` padrão `"1"` muda a ordem padrão da F5 para quem tem perfil; a ordem da F5 só volta com `style=0` (STY-09). (3) Sem teste de sistema em navegador: o frame lazy do perfil e do painel, os filtros dentro do frame e os links `_top` só têm testes de integração (vale para F5 e F6); risco aceito pelo usuário (AD-014). (4) `.specs/features/player-style/tasks.md` foi editado depois do `bin/ci` da T4 (marcações e Evidence da T4 e da T5); só documentação, sem bateria nova. (5) Gaps Baixos da F5: G-01..G-05 fechados no endurecimento de testes (G-02 já estava coberto, M06 morto) e G-06 ("1 de 1 decks" sem plural) fechado em `2ae94a0`; o G-07 (citações de linha em `suggestions/tasks.md`) foi corrigido em `fd8da76`, voltou a defasar após a F6 e foi corrigido de novo em `7e56e2a` (branch `fix/pending-adjustments`); as citações podem defasar a cada mudança nos arquivos citados. (6) Pendências da F4 seguem valendo: G-03 residual (fronteira de ano), D1/D2/AD-013 sem confirmação do usuário, R2 (arquivo parcial poda decks), R5 (pico de memória do `JSON.parse`). (7) P-01 (Baixo, docs): as Evidence de T5 em diante em `.specs/features/suggestions/tasks.md` têm citações de linha defasadas (detalhe na validação de `36e327a`); não corrigidas, fora do escopo do G-07.
- **Endurecimento de testes (`chore/test-hardening`):** fecha os gaps de teste das validações F2 (M24/M25 mortos; M08b/M08c já mortos por `8a6871a`), F5 (G-01, G-03, G-04, G-05; M02/M10/M11/M25/M28 mortos) e F6 (G-01..G-03), só com testes e docs. Resíduos fechados em `fix/residual-gaps`: F5 G-06 (plural do par, `2ae94a0`), F6 G-04 (fator com até 4 casas, `2ae94a0`) e F2 G4–G6 (docs, já feitos em `28f62b3`). Detalhes na seção "Endurecimento" de cada `validation.md`. Validação independente de `2ae94a0` em 2026-11-29: **PASS** (N2 105 runs e N3 `bin/ci` 867 runs, 0 falhas/erros/skips; 7/7 mutantes mortos; só gaps Baixos: V-01, `strip_insignificant_zeros` faz 1,00 virar "1", não pedido; V-02, contradição neste Handoff, corrigida em `ae22a64`; V-03 = F5 G-07), registrada nos `validation.md` de `suggestions` e `player-style` (commit `7000291`). Em seguida, integração local ff-only em `main` (`ae22a64`), sem push. Em `fix/pending-adjustments`, V-01 foi corrigido em `955966c` e V-03/G-07 em `7e56e2a`; o fechamento está registrado nos `validation.md` de `suggestions` e `player-style` (commit `504520d`).
