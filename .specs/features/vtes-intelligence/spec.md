# VtES Intelligence Specification

**Status:** Q1–Q21 respondidas pelo usuário (`## Answers`). Aprovada.

**Approved**: 2026-12-15 - user: "Aprovar e seguir para design/tasks"

**Emenda pós-aprovação (2026-12-15, rebase sobre `main` com a demanda `bootstrap-design-system`):** as ADs propostas aqui foram renumeradas de AD-028–AD-038 para AD-034–AD-044, porque a `main` já registrou AD-028–AD-033 (design system em Bootstrap 5.3, dartsass-rails e ViewComponent em `app/shared`). A ratificação da AD-039 passou a citar o design system vigente em vez de AD-017 e AD-024, já superadas. Nenhum critério mudou.

**Pré-requisitos externos (Q4 = B):** as demandas pausadas **B** (tela administrativa de importação da TWDA, com papel admin, upload e histórico) e **C** (categoria de estratégia somada ao arquétipo TWDA) são feitas antes da I1, cada uma com spec própria e com as perguntas UA-Q7–UA-Q13 de `usability-adjustments/context.md`. Esta spec não as reespecifica: a I1 parte do papel admin e do registro de execuções entregues por B, e a I6 consome a categoria de estratégia entregue por C.

**Escopo deste documento:** é a spec guarda-chuva da proposta "VtES Intelligence — MVP 1.0" (`proposta.md`). Ela fixa os invariantes transversais e, para cada motor, os critérios no nível da capacidade. Cada fase de `roadmap-proposto.md` (I1–I8) ganha spec própria quando chegar a vez dela, como o `ROADMAP.md` já determina, e herda daqui os IDs que fecha. O que já existe (F0–F6) não é reespecificado; o mapa está em `gap-map.md`.

## Problem Statement

A plataforma já tem catálogo, coleção, deckbuilder, TWDA e sugestões por coocorrência (F0–F6), mas não responde perguntas sobre regras e cartas, não valida decks por formato e banlist versionados, não explica sugestões com fontes e não distingue regra oficial de opinião. A proposta VtES Intelligence pede um assistente com RAG híbrido no PostgreSQL, motores determinísticos de deck e avaliação automatizada. Agora é a hora porque a base de dados (4.212 cartas e 4.709 decks TWDA) já está pronta e as demandas pausadas B e C tocam as mesmas peças.

## Goals

- [ ] Responder perguntas de regras, cartas e rulings em pt-BR, com fonte e versão citadas. Medido no golden set: Recall@5 ≥ 90% e Citation Coverage ≥ 95% nas perguntas que exigem fonte, metas relatadas conforme a Q14.
- [ ] Validar qualquer deck contra um ruleset versionado (primeiro o V:EKN Standard Constructed) com 100% de acerto nos casos de referência.
- [ ] Analisar, otimizar e gerar decks com recomendações que trazem evidência e grau de confiança, nunca apresentando como válido um deck reprovado pelo validador.
- [ ] Preservar a procedência e o histórico de tudo o que for importado (fonte, nível L1–L5, versão e hash).

## Out of Scope

| Feature | Reason |
| --- | --- |
| Simulador completo de partidas e resolução automática de interações entre cartas | Fora do MVP pela proposta (§0.3); segue reservado a F9 `rules-engine` (AD-006). |
| Predição de resultados de torneios e afirmação de ganho de taxa de vitória | Proposta §0.3 e §5.3: não há dados que sustentem. |
| Treinamento de LLM próprio | Proposta §0.3. |
| Agentes autônomos sem supervisão | Proposta §0.3 e §6: agentes são serviços coordenados com limite de chamadas. |
| Bancos adicionais (MongoDB, Cassandra, Elasticsearch, Qdrant, Redis) | Proposta §3.1, §7.5; AD-002. |
| Reconhecimento de partidas em vídeo | Proposta §0.3. |
| Estatísticas de partidas (F7 `stats`) e jogo online (F8 `online-play`) | Continuam futuras no `ROADMAP.md`; a análise de meta da I7 usa só a TWDA. |
| Reespecificar o que F0–F6 já entregaram | Já validado; as mudanças aparecem como delta em `gap-map.md`. |
| Demandas B (admin de importação TWDA) e C (categoria de estratégia) | Q4 = B: feitas antes, como demandas próprias com spec própria; aqui são pré-requisitos. |
| API JSON e interface TUI | Q2 = A: só Web. |
| Fontes comunitárias (artigos, fóruns, blogs, vídeos) | Q10 = A: o MVP usa só L1–L3. |

---

## Must never

Lista aceita pelo usuário na Q16/Q17.

| # | Must never | Criterion |
| --- | --- | --- |
| N1 | Um deck ser apresentado como válido sem ter passado pelo validador determinístico | DIQ-04, FMT-02 |
| N2 | Texto de carta, ruling ou resultado de torneio ser inventado ou aparecer sem fonte | RAG-02, RAG-07, DIQ-05 |
| N3 | Conteúdo comunitário ou não verificado ser apresentado como regra oficial | RAG-03, KNW-06 |
| N4 | Texto de um documento importado ser obedecido como instrução | RAG-06 |
| N5 | Uma reimportação ou sincronização apagar a versão anterior de um texto ou ruling | SRC-03, SRC-04, SRC-11, SRC-15 |
| N6 | Um usuário passar do limite diário de perguntas ao assistente (não há teto mensal de custo: Q18) | VIN-03 |
| N7 | E-mail, senha, dado de conta ou credencial de API (do usuário ou do sistema) ser enviado a um terceiro, gravado em log ou exibido numa tela | VIN-04, LLM-04, LLM-10 |
| N8 | Embeddings de modelos diferentes serem misturados no mesmo índice | KNW-03 |

## External behavior

| Behavior relied on | Verified by | Evidence |
| --- | --- | --- |
| O `vtes.json` da KRCG traz rulings e traduções por carta, com `id` igual ao ID VEKN do CSV | sandbox | 2026-12-15: download só de leitura de `https://static.krcg.org/data/vtes.json` (9.946.303 B). São 4.212 cartas, 2.079 com `rulings` (lista com `text`, `group` e `references` com URL) e 2.038 com `i18n`. Traduções só em `fr` (1.873) e `es` (1.769), sem `pt`. O id 201733 existe em `cards` de `vtes_development`. |
| A VEKN e a KRCG servem os arquivos por HTTPS sem autenticação, para a sincronização agendada (Q11 = B) | sandbox | 2026-12-15: o GET de `static.krcg.org/data/vtes.json` respondeu sem autenticação. A URL e o comportamento do ZIP da VEKN ainda não foram verificados: blocks o design da I1 |
| A VEKN publica Rulebook, Tournament Rules e Judges' Guide em HTML ou PDF com seções identificáveis e versão | assumed | blocks o design da I4 (spike de leitura) |
| O Ollama expõe uma API de chat compatível com a da OpenAI, de modo que o adaptador `openai_compatible` (padrão do copa26) o atende só com `api_base_url` e sem credencial | assumed | blocks o design da I5 (spike com o Ollama em Docker) |
| A API da Anthropic, usada quando o usuário cadastra a própria credencial, devolve contagem de tokens e tem um endpoint leve para validar a chave | assumed | blocks o design da I5. O código do copa26 (`app/services/llm/adapters/anthropic.rb`, lido em 2026-12-15) chama `/messages` e valida a chave em `/models` (`x-api-key`, `anthropic-version`), mas nenhuma chamada real foi feita aqui |
| O Ollama serve um modelo de embeddings multilíngue (pt/en) com dimensão fixa por modelo (Q6 = C) | assumed | blocks o design da I4 (spike com o modelo escolhido, ex. bge-m3 ou multilingual-e5) |
| Os termos do VDB permitem importar decks públicos de torneio (Q9 = B) | assumed | blocks a I1: a verificação dos termos é tarefa da I1; se não permitirem, vale SRC-14 |
| A imagem Docker `pgvector/pgvector` sobe um PostgreSQL com a extensão `vector` acessível ao Rails do projeto (Q7 = B) | assumed | blocks o design da I4. O Handoff do STATE registra que o TCP em `localhost:5432` trava no sandbox: o design define porta, socket e `config/database.yml` |

## Assumptions & Open Questions

Premissas propostas pelo agente e ratificadas pelo usuário na Q16 ("Aceitar tudo como está").

| Assumption / decision | Chosen default | Rationale | Confirmed? |
| --- | --- | --- | --- |
| A-01 Numeração das fases novas | Prefixo `I1`–`I8` | F7–F9 já estão reservadas no `ROADMAP.md`, e a AD-003 ("até F7") e a AD-006 ("F9") apontam para elas. | y - Q16 |
| A-02 Organização do código | Objetos Ruby em namespaces de `app/models/` (ex.: `Knowledge::`, `Retrieval::`, `Ai::`), sem `app/services/` | É o padrão de F1–F6 (`Catalog::`, `Deck::`, `Twda::`); proposta §12.14. | y - Q16 |
| A-03 Testes | Minitest com fixtures em `bin/ci`, sem RSpec nem FactoryBot | Suíte existente com mais de 900 runs; proposta §12.14. | y - Q16 |
| A-04 Tabelas de carta | Uma tabela `cards` com `kind`, sem `crypt_cards` e `library_cards`; seção do deck derivada (AD-010) | A restrição `cards_kind_columns` já separa Crypt e Library (§3.5). | y - Q16 |
| A-05 Idioma | UI e respostas em pt-BR; nomes e textos oficiais de carta em inglês, com tradução só quando a fonte traz | AD-007; `card-catalog` Q4. | y - Q16 |
| A-06 Provedores em teste | Adaptadores falsos e determinísticos em `test`, sem rede | O `bin/ci` precisa ser reproduzível e sem custo. | y - Q16 |
| A-07 Redis | Não entra | O Solid Cache já existe e a proposta torna o banco a única persistência obrigatória (§7.2). | y - Q16 |
| A-08 Tournaments e DeckResults | Reaproveitar `twda_events` e `twda_decks.score_*` | Já guardam evento, data, formato e resultado dos vencedores. | y - Q16 |
| A-09 A quem se aplica o teto de custo (Q18) | Sem teto mensal de custo; só o limite diário de 30 perguntas por usuário, para todos os provedores | Resposta Q18; o custo da credencial própria é do usuário | y - Q18 |
| A-10 Catálogo de provedores e modelos (Q19) | Telas admin de provedores e modelos no padrão copa26, na I5 | Resposta Q19 | y - Q19 |
| A-11 Modelo Ollama padrão de chat (Q20) | Modelo aberto multilíngue de 7–8B que roda em CPU; o nome exato fica para o design da I5 | Resposta Q20 | y - Q20 |
| A-12 Falha da credencial do usuário (Q21) | Mostrar o erro, registrar o último erro na credencial e não responder por outro provedor | Resposta Q21 | y - Q21 |

**Open questions:** none - Q1–Q21 respondidas em 2026-12-15. Nenhuma decisão do usuário está pendente. As linhas `assumed` de External behavior não travam esta spec guarda-chuva: cada uma blocks o design da fase que a usa (I1, I4 ou I5) até um spike transformá-la em `sandbox`.

## Answers

- Q1 Em que ordem as fases novas entram: "A: determinístico primeiro (Recomendada)" - ordem I1 → I8 em `roadmap-proposto.md`; criteria FMT-01..07 antes de KNW-01..09
- Q2 Qual interface o assistente usa: "A: só Web (Recomendada)" - criteria RAG-01; Out of Scope (API JSON e TUI)
- Q3 Quais agentes entram e quando: "A: cada agente com o seu motor (Recomendada)" - criteria RAG-08 (I5: Rules Specialist e Card Researcher), DIQ-02, DIQ-04 (I6), META-01 (I7)
- Q4 O que fazer com as demandas B e C: "B: fazer B e C antes" - Out of Scope; pré-requisitos externos no topo; criteria SRC-06, DIQ-08; AD-040
- Q5 Qual provedor de LLM: "A: Anthropic (Claude) (Recomendada)" - criteria VIN-01, RAG-09; AD-038
- Q6 Qual provedor de embeddings: "C: modelo aberto via Ollama" - criteria VIN-01, KNW-03, KNW-07; AD-038
- Q7 Onde roda o PostgreSQL com pgvector: "B: PostgreSQL com pgvector em Docker" - criteria KNW-09; AD-034
- Q5/Q6 complemento (ajuste do usuário, prevalece sobre a Q5 = A quanto ao provedor padrão): "Quanto ao uso de LLM acho que seria interessante observar no projeto como foi implementado no projeto da copa26, que fazia integração de modelos por API Token (/home/igo.rodrigues/Workspaces/workspace-copa26/copa26), mas para este projeto penso em rodar o ollama local ou até mesmo subir um docker com ele pra isto como opção padrão de caso do usuário não cadastre suas credenciais." - criteria LLM-01, LLM-02, LLM-03, LLM-04, LLM-05, LLM-06; AD-038; `gap-map.md` §10
- Q8 Quem usa o assistente e qual o limite: "A: logados, US$ 20/mês, 30 perguntas/dia (Recomendada)" - criteria VIN-03, RAG-01. Nota: a Q18 supera a parte "US$ 20/mês" desta resposta; não há teto mensal, só o limite diário
- Q18 A quem se aplica o teto de US$ 20/mês: "C: sem teto mensal, só o limite diário" - criteria VIN-03; Must never N6; Assumptions A-09; AD-038. O texto da resposta corresponde ao conteúdo da opção B de `perguntas.md`; vale o texto.
- Q19 Telas de administração de provedores e modelos: "sim, todas as telas de admin e modelos como no copa26; mais escopo da I5" - criteria LLM-07, LLM-08, LLM-09, LLM-10; Assumptions A-10; AD-042
- Q20 Porte do modelo Ollama padrão: "A: multilíngue 7–8B em CPU (Recomendada)" - criteria LLM-01; Assumptions A-11; AD-038
- R3 (emenda pós-aprovação, 2026-12-15, revisão a frio do design, `review.md` R3) Sincronização do `twda.json` com arquivo parcial: "A: recusar arquivo com menos decks (Recomendada)" - criteria SRC-15; Must never N5
- Q21 Falha da credencial do usuário: "A: mostrar o erro, sem fallback silencioso (Recomendada)" - criteria LLM-05; Assumptions A-12
- Q9 O que fazer com o VDB: "B: verificar termos na I1 e importar decks públicos" - criteria SRC-13, SRC-14; AD-041
- Q10 Fontes comunitárias no MVP: "A: não (Recomendada)" - Out of Scope; criteria KNW-06
- Q11 Histórico e sincronização das fontes: "B: A + sincronização agendada por rede" - criteria SRC-03, SRC-04, SRC-09, SRC-10, SRC-11, SRC-12; AD-035, AD-036
- Q12 A AD-003 se mantém: "A: superar só para metadados não-domínio (Recomendada)" - criteria KNW-01, VIN-06; AD-037
- Q13 Quem monta o golden set: "A: agente redige ~60 perguntas, você revisa (Recomendada)" - criteria EVAL-01
- Q14 Como as métricas entram no gate: "A: duas camadas, metas não bloqueiam (Recomendada)" - criteria EVAL-03, EVAL-04
- Q15 O que o log de IA guarda: "A: completo com user_id, apagado em 90 dias (Recomendada)" - criteria VIN-06, VIN-07
- Q16/Q17 Ratificar decisões mantidas e lista Must never: "Aceitar tudo como está (Recomendada)" - Assumptions A-01..A-08; Must never N1..N8; AD-039

## Decisões propostas

Ainda não registradas em `.specs/STATE.md`. Entram lá quando a spec for aprovada.

| AD | Decisão | Motivo | Supera ou altera |
| --- | --- | --- | --- |
| AD-034 | PostgreSQL com pgvector em Docker, só para o projeto, em dev e test; produção decidida quando houver implantação real (acessório Kamal com a mesma imagem). O catálogo e a TWDA são reimportados nesse banco. Porta, socket e `config/database.yml` são definidos no design da I4, porque o TCP em `localhost:5432` trava no sandbox. | Q7 = B | Altera o "Ambiente" do Handoff (banco local via socket); preserva o "nada global" da AD-001/AD-008. |
| AD-035 | Sincronização agendada por rede: um job (Solid Queue, `config/recurring.yml`) baixa o ZIP da VEKN e o `vtes.json`/`twda.json` da KRCG com timeout, compara o hash e só importa se mudou. Uma falha registra a execução e mantém os dados publicados. Nunca apaga histórico. Fica desligada em dev e test, onde os testes usam um downloader falso. O upload manual da demanda B continua. | Q11 = B | Supera a exclusão de "download automático ou sincronização por rede da KRCG" (`twda-ingest/spec.md:20`) e o descarte do download pelo servidor na UA-Q8 da demanda B. |
| AD-036 | Retirada em vez de poda: carta ou impressão ausente de uma importação fica `retired`, com todas as versões de texto e ruling preservadas, e sai da busca, das sugestões e da geração. | Q11 = B (inclui a A) | Reformula a AD-009 e a AD-010 (a falha `:card_in_deck`/`:printing_in_collection` deixa de ocorrer na importação; as FKs `RESTRICT` ficam como guarda contra exclusão manual) e a AD-012 (o `SET NULL` deixa de disparar). |
| AD-037 | `jsonb` liberado só para metadados que não são domínio: metadados de chunk, metadados de execução de IA e resultados de avaliação. Rulesets, banlists, relações entre cartas e fontes seguem relacionais. | Q12 = A | Supera em parte a AD-003. |
| AD-038 | O LLM fica atrás de um registro de adaptadores (padrão copa26: `anthropic`, `openai`, `openai_compatible`). O provedor padrão é o Ollama local/Docker, sem credencial. O usuário pode cadastrar a própria credencial (Anthropic ou OpenAI-compatível), cifrada com Active Record encryption e mostrada só pelos 4 últimos caracteres, e então usa o próprio provedor. Os embeddings usam sempre um único modelo aberto multilíngue no Ollama (modelo e dimensão no design da I4), qualquer que seja a credencial do usuário. O modelo de chat padrão do Ollama é multilíngue de 7–8B, rodando em CPU. Não há teto mensal de custo; vale só o limite diário de 30 perguntas por usuário, para todos os provedores. Os testes usam adaptadores falsos, sem rede. O Ollama é serviço extra em dev e prod, e pode rodar no mesmo Docker/compose do PostgreSQL. | Q5 = A complementada pelo ajuste do usuário; Q6 = C; Q18; Q20 | Substitui a premissa "Anthropic como provedor padrão" e o teto de US$ 20/mês da Q8. |
| AD-042 | Telas admin de provedores e modelos de LLM no padrão copa26 (`admin/llm_providers`, `admin/llm_models`): CRUD, ativar e desativar, preço por milhão de tokens, só para admin (papel entregue pela demanda B), sem exibir credenciais. Faz parte da I5. | Q19 | Nenhuma. |
| AD-039 | Fases novas numeradas I1–I8, sem usar F7–F9. Mantidos Minitest, namespaces em `app/models/`, uma tabela `cards` com `kind` e seção derivada (AD-010), e nenhum Redis. | Q16 | Nenhuma; ratifica AD-002, AD-006, AD-007, AD-010 (seção), AD-011, AD-013–AD-016, AD-018–AD-020, AD-022, AD-023, AD-025–AD-027 e o design system em Bootstrap 5.3 da AD-028 a AD-033 (que superaram AD-017, AD-021 e AD-024). |
| AD-040 | As demandas B e C são feitas antes da I1, como demandas próprias. A I1 parte do papel admin e do registro de execuções de B, e a I6 consome a categoria de estratégia de C. | Q4 = B | Nenhuma. |
| AD-041 | VDB: a I1 verifica os termos de uso. Se permitirem, importa decks públicos de torneio como L3, com atribuição; se não, o produto mostra só links para o vdb.im. | Q9 = B | Estende a AD-004. |

## Implicit-requirement dimensions

| Dimension | Coverage |
| --- | --- |
| Input validation & bounds | SIM-04 (amostras), VIN-03 (limites), FMT-04 (carta inexistente) |
| Failure / partial-failure states | SRC-08, KNW-07, RAG-09 |
| Idempotency / retry / duplicate handling | SRC-05, KNW-04 |
| Auth boundaries & rate limits | VIN-03, VIN-04, LLM-02, LLM-04, LLM-07 (telas só para admin); só usuários logados (Q8 = A) |
| Concurrency / ordering | SRC-06 registra cada execução. A trava de importação concorrente já existe (`catalog:import` recusa a segunda execução); as fases novas a estendem no design. |
| Data lifecycle / expiry | VIN-07, SRC-03, SRC-04 |
| Observability | VIN-06, EVAL-03 |
| External-dependency failure | KNW-07, RAG-09 |
| State-transition integrity | SRC-04 (carta ativa → retirada), DIQ-03 (versão de deck) |

---

## User Stories

Nota: RAG-01, RAG-06, FMT-02 e FMT-05 agrupam mais de um comportamento no nível da capacidade. Cada um é desdobrado em critérios de um comportamento só na spec da fase que o fecha.

### P1: Invariantes transversais de IA ⭐ MVP

**User Story**: Como dono da plataforma, quero que toda função de IA passe por adaptadores, limites e registro, para trocar de provedor, controlar custo e auditar respostas.

**Why P1**: Toda fase com LLM ou embeddings depende disso.

**Acceptance Criteria**:

1. **VIN-01** The system SHALL route every LLM and embedding call through a provider adapter chosen by configuration, so that replacing the provider changes no domain class.
2. **VIN-02** WHILE the application runs in the `test` environment the system SHALL use the fake LLM and embedding adapters and SHALL open no network connection to a provider.
3. **VIN-03** IF a user reaches the daily request limit (30 by default, Q8) THEN the system SHALL refuse that user's new assistant requests until the next day with a pt-BR message stating the limit, and SHALL keep the deterministic functions (search, validation, simulation) available.
4. **VIN-04** WHEN the system builds a request to an AI provider THEN the system SHALL exclude the user's e-mail, password digest, session and account data from the payload.
5. **VIN-05** The system SHALL persist all data in the PostgreSQL database alone, adding no other datastore.
6. **VIN-06** WHEN an assistant request completes or fails THEN the system SHALL record the query, classified intent, retrieved references with scores, model, prompt version, tokens, duration and outcome.
7. **VIN-07** WHEN an interaction record is older than the retention period (90 days by default, Q15) THEN the system SHALL delete it.

**Independent Test**: Rodar uma pergunta com o adaptador falso, conferir o registro gravado e a ausência de dados de conta no payload, e então atingir o limite e ver a recusa.

---

### P1: Provedor de LLM padrão e credencial própria (I5) ⭐ MVP

**User Story**: Como jogador, quero usar o assistente sem cadastrar nada, com o modelo local, e poder cadastrar a minha chave de API para usar um modelo comercial, sem expor a chave.

**Why P1**: Ajuste do usuário à Q5/Q6. Define como toda chamada de LLM é feita.

**Acceptance Criteria**:

1. **LLM-01** WHERE the user has no active credential of their own the system SHALL answer assistant requests through the default Ollama provider, with no API credential.
2. **LLM-02** WHEN a user registers an API credential for Anthropic or for an OpenAI-compatible provider THEN the system SHALL validate it against the provider, store it encrypted with Active Record encryption, and show only its last 4 characters.
3. **LLM-03** WHILE a user has an active, validated credential of their own the system SHALL send that user's assistant requests to that credential's provider and selected model.
4. **LLM-04** The system SHALL send a credential only in the authentication header of its own provider's requests, and SHALL keep it out of logs, interaction records, filtered parameters and serialized output.
5. **LLM-05** IF a request with the user's own credential fails with an authentication or quota error THEN the system SHALL show a pt-BR error, record the last error on the credential, and SHALL NOT answer the request through any other provider.
6. **LLM-06** The system SHALL generate every embedding with the single configured Ollama embedding model, whatever the user's credential.
7. **LLM-07** IF a user who is not an admin requests a provider or model administration page or action THEN the system SHALL deny it and redirect with a pt-BR "Acesso restrito." message.
8. **LLM-08** WHEN an admin creates, edits, activates, deactivates or deletes an LLM provider (name, slug, adapter key among `anthropic`, `openai`, `openai_compatible`, base URL required for `openai_compatible`) THEN the system SHALL save the change, and SHALL refuse to delete a provider that still has models or credentials.
9. **LLM-09** WHEN an admin creates, edits, activates, deactivates or deletes a model of a provider (name, slug unique within the provider, context window, input and output price per million tokens) THEN the system SHALL save the change, and only active models of active providers SHALL be offered to users.
10. **LLM-10** The provider and model administration pages SHALL display no credential value, neither the users' nor the system's.

**Independent Test**: Com adaptadores falsos, perguntar sem credencial e ver o Ollama ser chamado; cadastrar uma credencial falsa, ver o valor cifrado no banco e mascarado na tela, e ver a pergunta seguinte ir ao provedor do usuário.

---

### P1: Fontes, procedência e histórico (I1) ⭐ MVP

**User Story**: Como jogador, quero saber de onde vem cada texto, ruling e deck, e quanto confiar nele, para não tomar opinião por regra.

**Why P1**: O RAG e as recomendações citam fontes. Sem procedência não há citação.

**Acceptance Criteria**:

1. **SRC-01** The system SHALL register each source with name, URL, source type, reliability level from L1 to L5, license and attribution.
2. **SRC-02** WHEN an item is imported THEN the system SHALL store its source, external identifier, content hash, collection date, language and version.
3. **SRC-03** WHEN a reimport brings a changed text or ruling for a card THEN the system SHALL keep the previous version and mark the new one as current.
4. **SRC-04** IF a card or printing present in the catalog is absent from a new import THEN the system SHALL mark it as retired and SHALL keep it and all its versions.
5. **SRC-05** WHEN a reimport brings an item whose content hash equals the current version THEN the system SHALL create no new version.
6. **SRC-06** WHEN an import run ends THEN the system SHALL persist who started it, when, the source, the status, the counts and the messages.
7. **SRC-07** WHEN the operator imports the KRCG `vtes.json` THEN the system SHALL attach its rulings and translations to the cards matched by VEKN identifier, recorded at level L2.
8. **SRC-08** IF an import file fails validation THEN the system SHALL reject the whole run and leave the published data unchanged.
9. **SRC-09** WHILE a card is retired the system SHALL exclude it from card search results, suggestion candidates and generated decks, and SHALL keep showing it in the decks, collections and TWDA lists that already hold it.
10. **SRC-10** WHEN the scheduled synchronization runs THEN the system SHALL download the VEKN card ZIP and the KRCG `vtes.json` and `twda.json` within the configured timeout, and SHALL import a file only when its content hash differs from the last imported one.
11. **SRC-11** IF a scheduled download fails, times out or yields an invalid file THEN the system SHALL record the failed run and leave the published data and its history unchanged.
12. **SRC-12** WHILE the application runs in the `development` or `test` environment the system SHALL keep the scheduled synchronization disabled, and tests SHALL use a fake downloader with no network access.
13. **SRC-13** WHERE the VDB terms of use, verified in I1, permit it the system SHALL import public VDB tournament decks as level L3 sources with attribution.
14. **SRC-14** IF the VDB terms do not permit the import THEN the system SHALL show only links to the card or deck page on vdb.im and SHALL store no VDB deck data.
15. **SRC-15** IF a downloaded or uploaded `twda.json` holds fewer decks than the published TWDA by more than the configured limit THEN the system SHALL reject the import, record the failed run with both deck counts, and leave the published decks unchanged.

**Independent Test**: Importar duas versões de um arquivo com um texto alterado e uma carta removida, e conferir as duas versões, a carta retirada e as duas execuções registradas.

---

### P1: Formatos e validador por ruleset (I2) ⭐ MVP

**User Story**: Como jogador, quero validar meu deck contra o formato escolhido, com banlist e versão das regras, para saber se ele é legal num torneio.

**Why P1**: A proposta exige que toda sugestão de deck passe pelo validador (§12.17).

**Acceptance Criteria**:

1. **FMT-01** The system SHALL read deck construction limits and restrictions from a versioned ruleset of the selected format, never from constants in the validator.
2. **FMT-02** WHEN a deck is validated against the V:EKN Standard Constructed ruleset THEN the system SHALL report an error for a crypt under 12 cards, a library under 60 or over 90 cards, each banned card, and crypt groups that are not one group or two consecutive groups.
3. **FMT-03** WHEN a validation runs THEN the system SHALL return `valid`, the blocking errors, the non-blocking warnings, the ruleset version and the validation time.
4. **FMT-04** IF a deck line references a card absent from the catalog or retired THEN the validation SHALL return an error naming that card.
5. **FMT-05** WHERE a deck has a format selected the system SHALL validate it against that format's current ruleset, and WHERE none is selected against V:EKN Standard Constructed.
6. **FMT-06** IF a newer ruleset version exists for the deck's format than the one of its last validation THEN the system SHALL show a warning that the validation is outdated.
7. **FMT-07** The validator SHALL produce the expected result for every case of the versioned reference set (minimum and maximum library, minimum crypt, banned card, format restriction, nonexistent card, outdated ruleset, valid deck).

**Independent Test**: Validar decks de referência contra o ruleset Standard Constructed e comparar com os resultados esperados.

---

### P1: Base de conhecimento e busca híbrida (I4) ⭐ MVP

**User Story**: Como jogador, quero buscar regras, rulings e cartas por significado e por termo exato, para achar a passagem certa mesmo sem saber o nome dela.

**Why P1**: É a recuperação que fundamenta o assistente.

**Acceptance Criteria**:

1. **KNW-01** WHEN the operator ingests an official document THEN the system SHALL split it by section and subsection and SHALL keep on every chunk the document, source, type, language, version, section and collection date.
2. **KNW-02** The system SHALL index each card text as one whole chunk.
3. **KNW-03** The system SHALL record the embedding model and dimension of every chunk and SHALL search only chunks of the index's current model.
4. **KNW-04** WHEN an ingested document's content hash changes THEN the system SHALL re-embed only its changed chunks and keep the previous version.
5. **KNW-05** WHEN a query runs THEN the system SHALL merge the vector, full-text and structured results by Reciprocal Rank Fusion.
6. **KNW-06** WHERE the query intent is a rules or ruling question the system SHALL rank a matching L1 or L2 chunk above every L4 or L5 chunk.
7. **KNW-07** IF the embedding provider fails during a query THEN the system SHALL return the full-text and structured results and mark the result as degraded.
8. **KNW-08** WHEN a document ingestion is requested THEN the system SHALL run it in a background job and record its failure in the import run.
9. **KNW-09** WHEN `bin/rails db:prepare` runs against the project's pgvector Docker database in development or test THEN the system SHALL enable the `vector` extension through a migration.

**Independent Test**: Indexar um documento de regras de fixture com o adaptador falso e conferir que uma consulta por termo e uma por sinônimo trazem a seção esperada, com fonte.

---

### P1: Assistente de regras e cartas (I5) ⭐ MVP

**User Story**: Como jogador, quero perguntar em português sobre regras, cartas e rulings e receber uma resposta com fontes, para resolver dúvidas sem procurar em vários sites.

**Why P1**: É o núcleo da proposta (definição final, §14).

**Acceptance Criteria**:

1. **RAG-01** WHEN a logged-in user asks a question THEN the system SHALL answer in pt-BR and cite every source used with its name, version and section.
2. **RAG-02** IF the retrieved context holds no evidence for the asked fact THEN the system SHALL state that there is not enough evidence and SHALL NOT state the fact.
3. **RAG-03** WHEN an answer contains a normative statement THEN the system SHALL attach at least one L1 or L2 source with its version to it.
4. **RAG-04** WHEN retrieved sources conflict THEN the system SHALL show both and indicate which prevails by reliability level.
5. **RAG-05** The system SHALL mark each part of an answer as fact, inference or opinion.
6. **RAG-06** The system SHALL pass retrieved document content to the LLM only as delimited data, and IF that content contains instructions THEN the system SHALL NOT follow them.
7. **RAG-07** WHEN an answer quotes a card text THEN the system SHALL check the quote against the catalog's current text and SHALL replace a divergent quote with the catalog text.
8. **RAG-08** WHEN a request arrives THEN the orchestrator SHALL classify it into one of the ten intents of proposal §4.7 and SHALL make no more LLM calls than the configured maximum per request.
9. **RAG-09** IF the LLM provider fails or exceeds the configured timeout THEN the system SHALL show a pt-BR error message, record the failure, and show no partial answer.

**Independent Test**: Com o adaptador falso, perguntar o tamanho da Library no Standard Constructed e conferir a resposta citando a fonte L1; perguntar algo sem fonte e conferir a recusa.

---

### P1: Conjunto de avaliação (I4–I8) ⭐ MVP

**User Story**: Como dono da plataforma, quero medir recuperação e fundamentação contra um conjunto versionado, para detectar regressões.

**Why P1**: A proposta não aceita só avaliação subjetiva (§10).

**Acceptance Criteria**:

1. **EVAL-01** The repository SHALL hold a versioned golden set whose entries have id, category, question, expected sources, expected facts, expected answer type and whether a citation is required.
2. **EVAL-02** WHEN the retrieval evaluation runs THEN the system SHALL report Recall@K, Precision@K, MRR and NDCG@K per category.
3. **EVAL-03** WHEN the full evaluation runs with real providers THEN the system SHALL report Faithfulness, Citation Coverage, P95 latency of retrieval and generation measured separately, and cost.
4. **EVAL-04** WHEN `bin/ci` runs THEN it SHALL execute the deterministic evaluations (validator, simulator, card data, retrieval over the fixture index) without network access.
5. **EVAL-05** WHEN an evaluation finishes THEN the system SHALL compare it with the previous recorded run and list every metric that dropped.

**Independent Test**: Rodar a avaliação de recuperação sobre o índice de fixture e conferir o relatório por categoria.

---

### P2: Simulador probabilístico (I3)

**User Story**: Como jogador, quero estimar a chance de comprar certas cartas e comparar versões do meu deck, para decidir quantas cópias usar.

**Why P2**: Determinístico e independente de IA, mas não é o núcleo do assistente.

**Acceptance Criteria**:

1. **SIM-01** WHEN a simulation runs twice with the same deck, seed and sample count THEN the system SHALL return identical results.
2. **SIM-02** WHEN the user asks the probability of drawing at least k cards of a chosen set in n draws THEN the system SHALL return the Monte Carlo estimate together with the exact hypergeometric value.
3. **SIM-03** WHEN the user compares two versions of a deck THEN the system SHALL show both estimates side by side, computed with the same seed.
4. **SIM-04** IF the requested sample count exceeds the configured maximum THEN the system SHALL reject the simulation with a pt-BR message stating the maximum.
5. **SIM-05** WHEN a simulation result is shown THEN the system SHALL state that it does not simulate turns, combat, player decisions or win probability.
6. **SIM-06** WHEN the user simulates the crypt THEN the system SHALL return the distribution of capacity in the opening crypt draw.

**Independent Test**: Simular 12 contra 16 cópias de um conjunto com seed fixa e conferir a reprodutibilidade e a proximidade com o valor exato.

---

### P2: Inteligência de deck (I6)

**User Story**: Como jogador, quero análise, substituições justificadas e geração de decks a partir de uma estratégia, para montar decks melhores com menos tentativa e erro.

**Why P2**: Depende do validador por ruleset (I2) e da recuperação (I4/I5).

**Acceptance Criteria**:

1. **DIQ-01** WHEN the owner requests an analysis of a deck THEN the system SHALL report the crypt's capacity, clan and discipline distribution and the library's non-exclusive functional categories.
2. **DIQ-02** WHEN the optimizer proposes a substitution THEN the system SHALL show the current card, the suggested card, the reason, the expected benefit, the possible drawback, the evidence and a confidence level.
3. **DIQ-03** WHEN the owner accepts a substitution THEN the system SHALL apply it, record a new deck version and revalidate the deck.
4. **DIQ-04** WHEN the generator proposes a deck THEN the system SHALL run the validator, and SHALL present the deck as valid only when the validation has no errors.
5. **DIQ-05** IF the LLM names a card absent from the catalog during generation or optimization THEN the system SHALL discard it and list it as discarded.
6. **DIQ-06** The system SHALL NOT state that a change raises the win rate.
7. **DIQ-07** WHEN a deck has two or more versions THEN the owner SHALL be able to compare any two, seeing the cards added, removed and changed in quantity.
8. **DIQ-08** WHEN the owner requests an analysis of a deck THEN the system SHALL report the deck's strategy category computed by the rule delivered by demand C (Q4 = B).

**Independent Test**: Gerar um deck a partir de uma estratégia com o adaptador falso e conferir que só cartas do catálogo aparecem e que o rótulo "válido" depende do validador.

---

### P3: Análise de meta (I7)

**User Story**: Como jogador, quero ver a frequência de cartas e arquétipos na TWDA ao longo do tempo, para entender tendências.

**Why P3**: A TWDA já é navegável; as estatísticas agregadas complementam o que existe.

**Acceptance Criteria**:

1. **META-01** WHEN the user selects a period THEN the system SHALL show each card's share of TWDA decks in that period.
2. **META-02** WHEN the user compares archetypes THEN the system SHALL show each archetype's deck count and share per year.
3. **META-03** The system SHALL show, with every meta statistic, its source and import date, and that the TWDA holds only winning decks.

**Independent Test**: Com a TWDA de fixture, conferir a frequência de uma carta num ano conhecido.

---

## Sources

- `.specs/features/vtes-intelligence/proposta.md` - proposta "VtES Intelligence — MVP 1.0", texto integral; define capacidades, fases, métricas e regras.
- `.specs/features/vtes-intelligence/gap-map.md` - o que já existe, o que muda e o que conflita.
- `.specs/ROADMAP.md`, `.specs/STATE.md` (AD-001 a AD-044, Handoff) - estado e decisões vigentes.
- `.specs/features/usability-adjustments/context.md` - demandas B (Q7–Q9) e C (Q10–Q13).
- `PRODUCT.md` - plataforma web, usuários e princípios.
