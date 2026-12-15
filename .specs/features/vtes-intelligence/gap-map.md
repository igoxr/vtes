# Mapa de lacunas — VtES Intelligence × estado atual

**Fonte da proposta:** `.specs/features/vtes-intelligence/proposta.md` (cópia verbatim de `.demand/proposta-vtes-intelligence.md`).
**Base do código:** branch `feature/vtes-intelligence-plan` em `c1166e2` (2026-12-15).
**Legenda:** **EXISTE** = já entregue, nada a fazer além de mapear nomes; **MUDA** = existe, mas precisa estender ou alterar; **NOVO** = não existe; **CONFLITO** = a proposta contraria uma AD, uma spec entregue ou uma decisão do usuário, e exige decisão (pergunta em `perguntas.md`).

## Veredito

A proposta descreve um produto que já está pela metade. As fases 1, 2 e 4 da proposta (fundação, ingestão de cartas/TWDA, deck builder) já foram entregues por F0–F4. As fases 3, 5, 6 e 7 (RAG, inteligência de deck, simulador/meta e avaliação) são quase todas NOVAS. Cinco conflitos exigem decisão do usuário: histórico × poda nas importações (que reabre AD-009, AD-010 e AD-012), sincronização por rede, `jsonb` (AD-003), regras de formato fixas no código e interface TUI × Web. O pgvector, que não existe no PostgreSQL 14 local, é uma decisão de ambiente (Q7). Outros três conflitos já são resolvidos pelo §12.14 da proposta ("não substituir estruturas existentes sem necessidade") e entram como premissas a ratificar na Q16, não como perguntas: Minitest em vez de RSpec, uma única tabela `cards` em vez de tabelas Crypt/Library e namespaces em `app/models/` em vez de `app/services/`.

## 1. Fundação e infraestrutura (proposta §1, §7, Fase 1)

| Capacidade da proposta | Classe | Evidência | Observação |
| --- | --- | --- | --- |
| Aplicação Rails 8 inicializada e testada | EXISTE | `Gemfile` (`rails ~> 8.1.4`), `bin/ci`, AD-001/AD-008 | A proposta pede "criar projeto Rails 8"; não se aplica. |
| PostgreSQL como banco único | EXISTE | AD-002; `db/schema.rb` | Coincide com §3.1 e §7.2. |
| Extensão pgvector | NOVO / CONFLITO de ambiente | `psql`: servidor 14.24, `pg_available_extensions` só tem `unaccent` e `pg_trgm`; `postgresql-14-pgvector 0.8.7` disponível no apt, não instalado | Instalar exige pacote de sistema (tensão com "nada global" da AD-001/AD-008). Prod: `config/deploy.yml` tem servidor placeholder `192.168.0.1` e nenhum acessório de banco. → Q7. |
| Monólito modular | EXISTE | namespaces `Catalog::`, `Deck::`, `Twda::`, `User::` em `app/models/` | A proposta sugere `app/services/{ingestion,knowledge,…}`. O padrão do projeto é PORO namespaced em `app/models/`; manter (§12.14). |
| Processamento assíncrono (Solid Queue) | MUDA | gem `solid_queue` e `config/queue.yml` existem; só `app/jobs/application_job.rb`; host `job` comentado em `config/deploy.yml` | Infra instalada, nenhum job real. Importações rodam síncronas por rake (`lib/tasks/catalog.rake`, `twda.rake`). |
| Cache Redis "quando necessário" | EXISTE (alternativa) | AD-002 (Solid Cache/Cable em PostgreSQL); gem `solid_cache` | A proposta diz que o banco é a única persistência obrigatória (§7.2); Redis fica de fora sem perguntar. |
| API REST (`controllers/api/`) | NOVO | `config/routes.rb` só tem rotas HTML; `jbuilder` está no Gemfile sem uso de API | Depende da escolha de interface (Q2). |
| Interface "TUI ou Web" | CONFLITO | `PRODUCT.md` "Platform: web"; nenhuma TUI no repositório | → Q2. |
| Testes RSpec + FactoryBot | CONFLITO (resolvido pela proposta) | `bin/ci` roda `bin/rails test` (Minitest, fixtures); centenas de testes | §12.14 "não substituir estruturas existentes sem necessidade": manter Minitest. Premissa A-03. |
| Docker / workers / logs estruturados | MUDA | `Dockerfile`, `config/deploy.yml` (Kamal) existem; logs padrão do Rails | Workers e logs estruturados das chamadas de IA são novos. |
| Credenciais fora do código | EXISTE (mecanismo) | Rails credentials/ENV (padrão `rails new`) | Chaves de LLM e embeddings são novas. |

## 2. Fontes e procedência (proposta §2)

| Capacidade | Classe | Evidência | Observação |
| --- | --- | --- | --- |
| Catálogo de cartas a partir do VEKN | EXISTE | AD-004; `Catalog::Importer`; `bin/rails catalog:import FILE=…vtescsv_utf8.zip` | 4.212 cartas em `vtes_development`. |
| TWDA via KRCG `twda.json` | EXISTE | AD-004; `Twda::Importer`; `bin/rails twda:import FILE=…` | 4.709 decks, 174.112 linhas, 0 não resolvidas. |
| KRCG `vtes.json` (rulings, traduções) | NOVO | `card-catalog/spec.md:22-23` põe rulings e tradução fora de escopo; nenhuma referência a rulings em `app/` | Exige estender AD-004 (VEKN canônico para cartas, KRCG como L2 para rulings/traduções). → Q11. |
| Documentos oficiais (Rulebook, Tournament Rules, Judges' Guide) | NOVO | `.specs/ROADMAP.md` lista "Rulebook V5 1.1" só como referência | Ingestão de PDF/HTML é nova (`pdf-reader`/`nokogiri` não estão no Gemfile). |
| VDB | NOVO | nenhuma integração | Termos de uso não verificados. → Q9. |
| Fontes comunitárias | NOVO | nenhuma | Licenças não verificadas. → Q10. |
| Tabela `Sources` com nível L1–L5, licença, atribuição | NOVO | não há tabela de fontes; a origem é implícita no importador | Base de toda procedência. |
| Metadados por item importado (URL, hash, versão, datas, idioma, status) | NOVO | `cards` não guarda hash/versão/data de coleta; `twda_decks` guarda `external_id` | |
| Importação incremental, sem apagar histórico | CONFLITO | `README.md:58` "Cartas e impressões que saíram da fonte são removidas"; `cards.text` é sobrescrito; Handoff F4 R2 "arquivo parcial poda decks"; AD-009/AD-010 bloqueiam a poda só quando há uso | A proposta (§2.4) pede preservar versões anteriores. → Q11. |
| Sincronização por rede com a fonte | CONFLITO | `twda-ingest/spec.md:20` exclui download/sincronização com a KRCG; importação só por arquivo local | Também cruza com a demanda B (upload admin; a UA-Q8 descartou baixar pelo servidor). → Q4, Q11. |
| Registro de falhas e histórico das importações | NOVO (sobrepõe demanda B) | `ImportResult` só devolve resultado ao terminal; não persiste execuções | Igual às UA-Q8/UA-Q9 da demanda B (`usability-adjustments/context.md:254-262`). → Q4. |

## 3. Modelo de dados (proposta §3)

| Entidade da proposta | Classe | Equivalente atual | Observação |
| --- | --- | --- | --- |
| Cards (identidade canônica) | EXISTE | `cards` (id VEKN como PK, `kind` crypt/library) | |
| CryptCards / LibraryCards em tabelas próprias | CONFLITO (recomenda-se manter) | `cards` única com `CHECK cards_kind_columns` | §12.14 e §3.5 "separar Crypt e Library" já se cumprem pelo `kind` e pela restrição. Premissa A-04. |
| CardPrintings | EXISTE | `printings`, `card_sets`, `printing_segments` | |
| CardTexts por idioma e versão | NOVO | `cards.text` único, em inglês, sobrescrito | Depende de Q11. |
| Disciplines, Clans | EXISTE | `disciplines`, `clans`, `card_disciplines`, `card_discipline_requirements` | |
| Archetypes com `strategic_profile` | MUDA (sobrepõe demanda C) | `Twda::Archetype` calcula clã + tags de disciplina (`twda_decks.archetype_label`) | O "perfil estratégico" é a categoria de estratégia da demanda C (UA-Q10–UA-Q13). → Q4. |
| CardRelations (sinergia, combo, counter…; documentada × inferida) | NOVO (parcial) | `Deck::Suggestions` calcula coocorrência TWDA sob demanda (sem tabela) | Relações tipadas e com procedência são novas. |
| Decks com format, archetype, strategy, version, source | MUDA | `decks` tem `user_id`, `name`, `public` | Sem formato, arquétipo, estratégia nem versão. |
| DeckCards com `section` | EXISTE (forma diferente) | `deck_cards` sem coluna de seção, derivada de `cards.kind` (AD-010) | Manter AD-010. |
| Formats, Rulesets, BanlistEntries versionados | NOVO / CONFLITO | `Deck::Legality` tem `CRYPT_MIN = 12` e `LIBRARY_RANGE` fixos; não lê `cards.banned` (a coluna existe); `deck-builder/spec.md:22` excluiu banimento e formato | A proposta proíbe regra de formato no código (§5.2). |
| Tournaments | EXISTE (nome diferente) | `twda_events` | Só torneios com deck vencedor. |
| DeckResults | EXISTE (parcial) | `twda_decks.score_*`, `raven` | Só vencedores; não há colocações gerais. |
| Sources | NOVO | — | |
| KnowledgeDocuments / KnowledgeChunks com embedding | NOVO | — | Exige pgvector e AD sobre `jsonb` (metadata). |
| AI Interactions (log) | NOVO | — | Privacidade → Q15; acesso e custo → Q8. |
| JSONB "quando necessário" (`rules_data`, `metadata`) | CONFLITO | AD-003 "Sem colunas `jsonb` até F7" | → Q12. |
| Evaluations | NOVO | — | |

## 4. Busca e RAG (proposta §4, Fase 3)

| Capacidade | Classe | Evidência | Observação |
| --- | --- | --- | --- |
| Busca estruturada de cartas | EXISTE | `Catalog::CardSearch` com filtros de cripta, biblioteca e impressão | |
| Busca lexical (FTS) | NOVO | `Catalog::Search::TextTerm` usa `ILIKE unaccent`; `RegexTerm` usa regex; sem `tsvector`; `pg_trgm` disponível, não habilitado | |
| Busca vetorial (pgvector/HNSW) | NOVO | — | Depende de Q6/Q7. |
| RRF, reranking, context builder | NOVO | — | |
| Query understanding (10 intenções + entidades) | NOVO | — | Exige LLM ou classificador. Q5. |
| Respostas fundamentadas com citações | NOVO | — | |
| Proteção contra prompt injection em documentos | NOVO | — | Invariante na spec (RAG-06). |
| Prompts versionados | NOVO | — | |

## 5. Deck Engine (proposta §5, Fases 4–6)

| Capacidade | Classe | Evidência | Observação |
| --- | --- | --- | --- |
| CRUD de decks, Crypt e Library, quantidades | EXISTE | `DecksController`, `DeckCardsController`, F3 | |
| Importação/exportação de decklist | EXISTE | `Deck::TextImport`, `Deck::TextExport`, AD-011 | |
| Cartas inexistentes rejeitadas | EXISTE | `Deck::TextImport` resolve nomes; FK `deck_cards.card_id` | |
| Seleção de formato | NOVO | — | Depende de Rulesets. |
| Alterações rastreáveis / versões de deck | NOVO | `decks` sem histórico; `deck_comparisons` é "tenho × falta" com a coleção, não comparação de versões | |
| Deck Validator determinístico | MUDA | `Deck::Legality` (cripta ≥ 12, biblioteca 60–90, grupos) | Falta banlist, ruleset versionado, `ruleset_version`/`validated_at`, separação erro × aviso, card pool. |
| Análise de composição (Crypt e Library) | MUDA | `Deck::Statistics` | Categorias funcionais (bleed, combate, defesa…) são novas e tocam a demanda C. |
| Deck Optimizer (substituições com evidência e confiança) | MUDA | `Deck::Suggestions` (coocorrência TWDA, F5) e `User::StyleProfile` (F6) | Sugere adições, não substituições; sem confiança nem fonte textual. |
| Deck Generator (deck a partir de objetivo) | NOVO | — | |
| Deck Simulator Monte Carlo com seed | NOVO | — | Não depende de LLM; compatível com AD-006 (não é motor de regras). |
| Meta Analysis (frequência, tendências, comparação de arquétipos) | MUDA | TWDA navegável por ano, clã, arquétipo e carta (`Twda::DeckSearch`) | Estatísticas agregadas e tendências são novas. Não confundir com F7 `stats` do ROADMAP (resultados de partidas). |

## 6. Agentes e orquestração (proposta §6)

| Capacidade | Classe | Evidência | Observação |
| --- | --- | --- | --- |
| AI Orchestrator com limites de chamadas | NOVO | — | |
| Rules Specialist, Card Researcher, Archetype Analyst, Combo Analyst, Deck Builder, Deck Optimizer, Meta Analyst | NOVO | — | A proposta aceita serviços em vez de agentes autônomos. → Q3. |
| Deck Validator como "agente" | MUDA | `Deck::Legality` | Fica determinístico; o "agente" só o chama. |
| Adaptadores de provedor LLM e embeddings | NOVO | nenhum cliente HTTP de IA no Gemfile | → Q5, Q6. |

## 7. Avaliação e não funcionais (proposta §10, §11, Fase 7)

| Capacidade | Classe | Evidência | Observação |
| --- | --- | --- | --- |
| Testes determinísticos do Validator, simulador e dados de carta | EXISTE (forma) | Minitest em `bin/ci`; `card-catalog`/`deck-builder` testam importação e legalidade | Ampliar para rulesets. |
| Golden set versionado e métricas de recuperação (Recall@K, MRR, NDCG) | NOVO | — | → Q13. |
| Métricas de fundamentação (Faithfulness, Citation Coverage) | NOVO | — | Exigem juiz LLM ou revisão humana. → Q14. |
| Metas de latência P95 | MUDA | medições ad hoc no Handoff (painel de sugestões 300–778 ms) | Sem instrumentação contínua. |
| Observabilidade (tokens, modelo, scores) | NOVO | — | |
| Reprodutibilidade (versão de modelo, prompt, embeddings, ruleset, seed) | NOVO | — | |

## 8. ADs existentes × proposta

| AD | Assunto | Efeito da proposta | Recomendação |
| --- | --- | --- | --- |
| AD-001/AD-008 | Ruby/Rails fixados, nada global | pgvector é pacote de sistema do PostgreSQL | Manter; a instalação do pgvector é decisão de ambiente (Q7). |
| AD-002 | PostgreSQL único, Solid Queue/Cache/Cable | Coincide; Redis opcional | Manter. Redis fora. |
| AD-003 | Relacional, sem `jsonb` até F7 | Proposta usa JSONB em metadados, `rules_data` e logs | Superar parcialmente (Q12). |
| AD-004 | VEKN CSV canônico; TWDA da KRCG | Acrescenta KRCG `vtes.json`, VDB, comunitárias, docs oficiais | Estender (Q11, Q9, Q10). |
| AD-005 | Coleção por impressão | Sem efeito | Manter. |
| AD-006 | Motor de regras adiado para F9 | Simulador é probabilístico, não motor de regras (§5.4) | Manter; o simulador não cria modelos de partida. |
| AD-007 | Código em inglês, UI pt-BR | Proposta: pt-BR com conteúdo em inglês | Manter; texto de carta e nomes ficam em inglês. |
| AD-009/AD-010 (poda) | Reimportação falha inteira se for apagar carta em deck ou impressão em coleção | Se a Q11 for A, a importação não apaga mais cartas nem impressões, que passam a "retiradas". A falha `:card_in_deck`/`:printing_in_collection` deixa de ocorrer na importação; as FKs `RESTRICT` ficam só como guarda contra exclusão manual. | Reformular se Q11 = A (nova AD); manter se Q11 = D. |
| AD-010 (seção) | `deck_cards` sem coluna `section`, seção derivada de `cards.kind` | Proposta pede coluna `section` | Manter (premissa A-04, Q16). |
| AD-011 | Formato canônico de texto | Proposta pede "importação e exportação de decklists" | Manter. |
| AD-012 | Linha TWDA com `ON DELETE SET NULL` | Se a Q11 for A, a carta nunca é apagada, então o `SET NULL` não dispara e a linha TWDA continua ligada à carta retirada. A F5 (`Deck::Suggestions`) passaria a poder sugerir cartas retiradas sem um filtro novo (SRC-09). | Reformular se Q11 = A. |
| AD-013/AD-015 | Identidade e retrato TWDA | Sem conflito | Manter. |
| AD-014 | Sem testes de sistema em navegador | Interface de chat/streaming fica sem teste de navegador | Manter (risco a registrar no design). |
| AD-016 | Preferência "priorizar meu estilo" | Optimizer pode reutilizar o perfil | Manter. |
| AD-028–AD-033 (superam AD-017, AD-021 e AD-024) e AD-018–AD-027 vigentes | Design system em Bootstrap 5.3, dartsass-rails e ViewComponent em `app/shared` | Telas novas seguem o DS | Manter (atualizado após o rebase sobre a demanda `bootstrap-design-system`, 2026-12-15). |
| ROADMAP F7/F8/F9 | `stats`, `online-play`, `rules-engine` reservados | Numerar as fases novas como F7+ colidiria com essas reservas e com AD-003 ("até F7") e AD-006 ("F9") | Usar prefixo próprio `I1…I8` (ver `roadmap-proposto.md`). |

## 9. Demandas pausadas

| Demanda | O que é (STATE.md, `usability-adjustments/context.md`) | Interseção com a proposta |
| --- | --- | --- |
| **B** | Tela administrativa de importação da TWDA, com papel admin, upload seguro, execução em segundo plano e histórico (UA-Q7–UA-Q9) | Q4 = B: feita **antes** da I1, como demanda própria. É pré-requisito da I1, que parte do papel admin e do registro de execuções de B. A sincronização por rede da I1 (Q11 = B, AD-035) supera o descarte do download pelo servidor na UA-Q8; o upload manual de B continua. |
| **C** | Categoria de estratégia (Bleed, Vote, Wall, Toolbox, Rush, Combo) somada ao arquétipo TWDA (UA-Q10–UA-Q13) | Q4 = B: feita **antes** da I1, como demanda própria. A I6 consome a categoria de estratégia entregue por C (DIQ-08) e a I7 a usa na comparação de arquétipos. |

## 10. Referência copa26 (lida em 2026-12-15, só leitura)

Projeto `/home/igo.rodrigues/Workspaces/workspace-copa26/copa26`. Pedido do usuário: observar como a integração de modelos por token de API foi feita lá. Neste projeto, porém, o padrão é o Ollama local/Docker quando o usuário não cadastra credencial.

| Peça no copa26 | O que faz | Reaproveitar aqui? |
| --- | --- | --- |
| `app/services/llm/adapters.rb` (`REGISTRY` por `adapter_key`) e `adapters/{anthropic,openai,openai_compatible,gemini}.rb` sobre `Base` | Um adaptador por família de API. `OpenaiCompatible` herda de `Openai` e só troca o `base_url` (`provider.api_base_url`). | **Sim, como padrão.** O Ollama entra como `openai_compatible` com `api_base_url` apontando para o Ollama e sem chave (a verificar por spike: External behavior). O Gemini fica fora, porque o usuário citou Anthropic e OpenAI-compatível. |
| `Base#generate` / `#validate_key` | HTTParty, timeout padrão de 240 s, 2 retentativas (5 s e 15 s) em timeout e 5xx, erro classificado (`timeout`, `network`, `provider_error`…), validação de chave por GET leve com timeout de 10 s | **Sim**, a classificação de erros e o `validate_key` (LLM-02, LLM-05). **Não** o `sleep` dentro da requisição web: aqui a chamada roda em job ou com timeout curto, definido no design da I5. HTTParty não está no Gemfile do vtes; o cliente HTTP (Net::HTTP ou gem) fica para o design. |
| `Llm::Client.generate` com `bridge` para `LLM_PROVIDER` e `Credentials::Resolver` (credencial do usuário, senão a `system_default`) | Resolve o provedor e a credencial, chama o adaptador e grava a chamada | **Em parte.** A ordem "credencial do usuário, senão padrão" vale (LLM-01, LLM-03), mas aqui o padrão é o Ollama sem credencial, e não uma chave `system_default` de admin (a Q18-C reabre isso). |
| `UserLlmCredential` (`encrypts :api_key`, `key_last4`, `masked_key`, `serializable_hash` sem `api_key`, `last_validated_at`, `last_error`, `active`, `label`) e `filter_parameters += [:api_key]` | Credencial por usuário e provedor, cifrada com Active Record encryption e mascarada | **Sim, quase igual** (LLM-02, LLM-04, N7). O vtes ainda não configura Active Record encryption: as chaves entram nas credentials do Rails, e a fase I5 cuida disso. |
| `LlmProvider` (`slug`, `adapter_key`, `api_base_url`, `active`) e `LlmModel` (`slug`, `context_window`, `input/output_cost_per_mtok`, `active`) | Catálogo de provedores e modelos, com preço para calcular o custo | **Sim, as tabelas.** As telas dependem da Q19. |
| `Admin::LlmProvidersController` / `Admin::LlmModelsController` (`require_admin!`) e `UserLlmCredentialsController` (index, new, create, revalidate, toggle_active; `system_default` só para admin) | CRUD admin do catálogo e tela "Minhas chaves de IA" | **Sim, as duas** (Q19): tela do usuário (LLM-02) e CRUD admin de provedores e modelos na I5 (LLM-07..LLM-10, AD-042), sem exibir credenciais. O `system_default` fica de fora: o padrão é o Ollama sem chave. |
| `LlmCall` + `Llm::CallRecorder` (tokens, `cost_usd`, `latency_ms`, `status`, `error_kind`, `request_digest`, credencial, `purpose`, `callable` polimórfico; falha ao gravar só gera log) | Registro de cada chamada com custo calculado pelo preço do modelo | **Sim**, como base do VIN-06 e do custo estimado no log (sem teto: Q18). Aqui também se grava a pergunta e a resposta (Q15 = A) e se apaga após 90 dias (VIN-07), o que o copa26 não faz. |
| Teto de custo | **Não existe no copa26.** O custo só é somado em relatórios (`calibration/report_service.rb`). | Aqui também não haverá teto mensal (Q18): só o limite diário de 30 perguntas por usuário (VIN-03). O custo estimado fica registrado no log. |
| `ENV["LLM_PROVIDER"]` padrão `"gemini"` | Provedor padrão por variável de ambiente | Padrão aqui: Ollama, configurável por ambiente. |

**Consequência para N8:** os embeddings não seguem a credencial do usuário. O índice é um só, então usa sempre o modelo de embeddings do Ollama (LLM-06, KNW-03).

## 11. Conflitos resolvidos pelas respostas (2026-12-15)

| Conflito (seções acima) | Resposta | Resolução | AD proposta |
| --- | --- | --- | --- |
| Histórico × poda (§2, §8) | Q11 = B | Retirada em vez de poda; versões preservadas (SRC-03, SRC-04, SRC-09) | AD-036 |
| Sincronização por rede (§2) | Q11 = B | Job agendado com timeout, hash, falha segura, desligado em dev/test e downloader falso nos testes (SRC-10, SRC-11, SRC-12). Supera `twda-ingest/spec.md:20` e a UA-Q8. | AD-035 |
| `jsonb` (§3, AD-003) | Q12 = A | Só metadados que não são domínio | AD-037 |
| Regras de formato no código (§3, §5) | Q1 = A | I2 é a segunda fase (FMT-01..07) | — |
| TUI × Web (§1) | Q2 = A | Só Web; API JSON e TUI fora de escopo | — |
| pgvector (§1) | Q7 = B | PostgreSQL com pgvector em Docker só para o projeto. **Riscos:** o TCP em `localhost:5432` trava no sandbox (Handoff), então o design da I4 define porta ou socket e o `config/database.yml`; catálogo e TWDA precisam ser reimportados nesse banco; a extensão é habilitada por migração (KNW-09). | AD-034 |
| Provedor de LLM e embeddings (§6) | Q5 = A + ajuste; Q6 = C; Q18–Q21 | Ollama local/Docker como padrão (7–8B em CPU); credencial própria opcional, com erro e sem fallback silencioso; embeddings sempre no Ollama; sem teto mensal, só limite diário; telas admin de provedores e modelos na I5 (LLM-01..10, VIN-03) | AD-038, AD-042 |
| VDB (§2) | Q9 = B | Termos verificados na I1; importação como L3 só se permitido, senão links (SRC-13, SRC-14) | AD-041 |
| Fontes comunitárias (§2) | Q10 = A | Fora do MVP | — |
| Demandas B e C (§9) | Q4 = B | Feitas antes, como pré-requisitos | AD-040 |
| RSpec, tabelas Crypt/Library, `app/services/`, numeração F7+ (§1, §3, §8) | Q16 | Mantidos Minitest, `cards` com `kind`, `app/models/` e prefixo I | AD-039 |
