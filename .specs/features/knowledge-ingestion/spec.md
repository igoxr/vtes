# Knowledge Ingestion (I4.1) Specification

**Approved**: 2026-12-28 - user: "Spec I4.1 APROVADA com estas respostas, que valem sobre o texto da spec" (resposta do dono no chat e no item 75, transmitida pelo coordenador)

## Problem Statement

A I4 (0.4.0) indexa só à mão: `knowledge:ingest` e `knowledge:index` com `FILE`, e o índice completo leva cerca de 11 h. Em staging o dono não atua manualmente, e os guias de estratégia que ele reuniu não têm como entrar no índice.

## Goals

- [ ] Um arquivo colocado na pasta de fontes e declarado no manifesto é indexado sem comando.
- [ ] O índice de documentos, cartas, rulings e TWDA é atualizado por job, em janelas que retomam de onde pararam.
- [ ] Guias da comunidade ficam identificados como não oficiais na recuperação e na citação.
- [ ] O dono vê o estado de cada fonte sem shell.

## Out of Scope

| Feature | Reason |
| --- | --- |
| Upload de arquivo pela aplicação | A fonte é a pasta; upload é outra capacidade |
| PDF lido pela rotina ou pela aplicação | Sem gem de PDF; PDF é convertido uma vez, à mão, com o `pdftotext` já instalado |
| OCR | Os PDFs têm camada de texto |
| Download de guias ou documentos oficiais | Q8 da I4: arquivo local |
| Mudança no import KRCG de rulings | Já é automático: `Sources::SyncJob` importa `krcg_vtes` todo dia às 3h em production; falta só indexar depois |
| Busca textual em português | A busca textual usa `english`; nos guias em pt-BR quem encontra é a busca vetorial |
| Chat e uso dos trechos pelo assistente | I5 |
| Rulebook em PDF e em PT-BR | Q3: uma única fonte de rulebook |
| Reconstrução de usuários, decks e coleções | São dados de usuário; dependem de backup, não do código |
| Deploy e servidor | Autorização própria |

## Pasta de fontes e conversões

`resources/knowledge/`, versionada e copiada para a imagem, com `official/` (os três documentos da VEKN em HTML, só o texto), `guides/`, `card_lists/`, `manifest.yml` e `README.md`.

Campos do manifesto por arquivo: `id`, `path`, `title`, `source`, `url`, `author`, `year`, `language`, `category` (`official_rules`, `strategy_guide`, `card_list`), `authority` (`official`, `community`), `note`, `retired`.

| Origem | Destino | Conversão | Risco |
| --- | --- | --- | --- |
| Rulebook, Tournament Rules, Judges' Guide (HTML) | `official/` | só os blocos que o parser lê | página do site muda; a cópia é a da data salva |
| `VTES guia de estratégia.md` | `guides/` | nenhuma | resume textos antigos; o guia avisa de cartas banidas |
| `VTES melhores cartas.md`, `VTES melhores cartas de cripta.md` | `card_lists/` | nenhuma | tabelas longas |
| `basic-concepts-in-deck-construction.pdf`, `strategy-guide-for-n00bs.pdf` | `guides/` (`.md`) | `pdftotext` e revisão dos títulos | títulos marcados à mão; nomes em versalete |

Os PDFs não entram no repositório: só o markdown convertido. O rulebook em PDF e o PT-BR ficam fora. A conversão marca cada página com `<!-- p. N -->`.

---

## Must never

| # | Must never | Criterion |
| --- | --- | --- |
| N1 | Arquivo ausente, pasta vazia ou não montada retirar trechos publicados | ING-09 |
| N2 | Execução que falha ou é interrompida substituir o que está publicado | ING-12 |
| N3 | Guia da comunidade aparecer acima da regra oficial numa pergunta de regra | ING-17 |
| N4 | O manifesto tornar oficial um arquivo da comunidade | ING-04 |
| N6 | Uma reingestão apagar a versão anterior de um trecho | ING-13 |
| N7 | A rotina baixar modelo, imagem ou documento (os dados públicos de cartas, rulings e TWDA continuam vindo do `Sources::SyncJob`) | ING-15 |

## External behavior

| Behavior relied on | Verified by | Evidence |
| --- | --- | --- |
| `pdftotext` sem `-layout` lê o rulebook na ordem das colunas | sandbox | 2026-12-28: página 8 extraída nas duas formas |
| Os três PDFs têm camada de texto | sandbox | 2026-12-28: 11.493, 10.308 e 23.058 palavras extraídas |
| Solid Queue processa ERB no `config/recurring.yml` | doc | `solid_queue-1.7.0/lib/solid_queue/configuration.rb:286` (`ActiveSupport::ConfigurationFile.parse`) |
| Ollama parado gera `Ai::Embeddings::Error` e o run falha sem publicar | test | `test/models/knowledge/ingestion_test.rb:153` (mensagem `knowledge_embedding_failed`) |
| `COPY . .` do `Dockerfile` leva `resources/` para a imagem | doc | `.dockerignore` não a exclui; https://docs.docker.com/reference/dockerfile/#copy |
| As fontes VEKN e KRCG respondem ao `Sources::SyncJob` num banco vazio | production | o job já roda todo dia; a reconstrução é validada num banco descartável |

## Assumptions & Open Questions

| Assumption / decision | Chosen default | Rationale | Confirmed? |
| --- | --- | --- | --- |

**Open questions:** none - all resolved or logged above.

## Answers

Respostas do dono (chat e item 75), transmitidas pelo coordenador em 2026-12-28.

- Q1 Arquivos de terceiros: "pode colocar os arquivos em resources/knowledge/ e commitar, esses arquivos devem subir para o servidor e fazer parte da base de conhecimento do assistente. os documentos são publicos, se oportuno apenas citar a fonte original, obtive de links de sites da comunidade na internet." - criteria ING-22, ING-37, ING-36; AD-076
- Q2 Staging e reconstrução: "será um servidor que irei providenciar para subir a aplicação db, ollama e demais serviços, assim que o MVP estiver localmente funcional, mas o objetivo é já estruturar a aplicação para destruir tudo e reconstruir a partir do código versionado da aplicação." - criteria ING-38, ING-39, ING-35; AD-078
- Q3 e Q4 Rulebook e guias: "não carregar o rulebook pdf, utilizar uma única fonte rulebook, ok indexar os 5 guias." - criteria ING-36; Out of Scope
- Q6, Q7 e Q11 Autoridade, manifesto e retirada: "guia nível L4, entrada no manifest, retired:true só ignora a fonte durante a pesquisa/sessão. autor dos .md Codex of the Damned" - criteria ING-17, ING-25, ING-02, ING-10, ING-36; AD-077
- Q5, Q8, Q9, Q10, Q12 e Q13: "recomendações aceitas" (relato do coordenador: hora em hora; janelas de 50 min por variável; /admin/knowledge; proibições com N5 removida e a de retirada ajustada; versão 0.5.0, CHANGELOG sem data, texto neutro) - criteria ING-14, ING-18, ING-28, ING-29, ING-09, ING-10; AD-078

## User Stories

### P1: Pasta de fontes ⭐ MVP

**User Story**: As a dono, I want colocar um guia numa pasta so that ele entre no índice sem comando.

**Why P1**: é o pedido.

**Acceptance Criteria**:

1. **ING-01** WHEN the routine runs THEN the system SHALL read `manifest.yml` from `KNOWLEDGE_SOURCES_DIR` and ingest each listed file whose content hash or manifest entry differs from that of its last succeeded run, embedding no chunk when only metadata changed.
2. **ING-02** WHEN a `.md` or `.html` file under `official/`, `guides/` or `card_lists/` has no manifest entry THEN the system SHALL leave it unindexed and report it as "sem manifesto".
3. **ING-03** IF a manifest entry lacks `id`, `path`, `title`, `author`, `language`, `category` or `authority`, repeats an `id`, or has a `path` outside `KNOWLEDGE_SOURCES_DIR` THEN the system SHALL refuse that entry with a pt-BR message and process the others.
4. **ING-04** IF an entry declares `authority: official` and is not one of `rulebook`, `tournament_rules` or `judges_guide` in HTML, or declares `community` with one of those ids, or has the id `corpus` or an id with characters other than letters, digits, `_` and `-`, THEN the system SHALL refuse it.
5. **ING-05** IF a listed file is larger than `KNOWLEDGE_SYNC_MAX_FILE_BYTES` or is not valid UTF-8 text THEN the system SHALL refuse it and keep its published chunks.
6. **ING-06** WHEN a markdown file is ingested THEN the system SHALL split it by heading and keep on each chunk the heading path, title, author, year, language, category, authority, note, the page of the last `<!-- p. N -->` marker before it and the source marks such as `[Codex]`, dropping HTML tags and keeping their content.
7. **ING-07** WHEN a table is split between chunks THEN the system SHALL repeat its header row in each part.
8. **ING-08** WHEN a section holds only links to other sections THEN the system SHALL create no chunk for it.
9. **ING-09** IF a published file is missing, the folder is empty or the manifest is missing or invalid THEN the system SHALL keep the published chunks and report the source as "ausente".
10. **ING-10** WHILE an entry has `retired: true` the system SHALL keep its source indexed and SHALL return none of its chunks in a search, even when its file is missing or refused.
11. **ING-11** IF a changed file yields no section or fewer than `KNOWLEDGE_MIN_SECTION_RATIO` of its published sections THEN the system SHALL keep the published chunks.
12. **ING-36** The repository SHALL hold in `resources/knowledge/` the three official documents, the three markdown guides and card lists of the owner, with author Codex of the Damned, and the two PDF guides converted to markdown, each declared in the manifest, accepted by it and yielding at least one section.
13. **ING-37** WHEN a manifest entry has a `url` THEN the system SHALL keep it on its chunks, and WHEN it has none the status page SHALL warn "sem link da fonte original".

**Independent Test**: com fixtures sintéticas numa pasta temporária, rodar a rotina duas vezes e conferir trechos e estados.

### P1: Rotina automática e retomável ⭐ MVP

**User Story**: As a dono, I want que o índice se atualize sozinho em staging so that eu não precise de terminal.

**Why P1**: é o motivo da demanda.

**Acceptance Criteria**:

1. **ING-12** IF an execution fails or is interrupted THEN the system SHALL keep the published set of each file and kind as it was.
2. **ING-13** WHEN a source is ingested again with changed content THEN the system SHALL keep the previous version of each changed chunk.
3. **ING-14** WHEN the schedule `KNOWLEDGE_SYNC_SCHEDULE` fires or `bin/rails knowledge:sync` runs THEN the system SHALL process the changed files first and then the card, ruling and TWDA kinds.
4. **ING-15** The system SHALL open network connections only to `KNOWLEDGE_OLLAMA_URL` during the routine.
5. **ING-16** WHEN `Sources::SyncJob` finishes THEN the system SHALL enqueue the routine.
6. **ING-18** WHEN an execution has run for `KNOWLEDGE_SYNC_BUDGET_MINUTES` THEN the system SHALL stop after the current batch, keep the embedded chunks as pending and close the run as `skipped` with the message "pausado, continua na próxima execução", which the status page shows as "pendente".
7. **ING-19** WHEN an execution follows one that stopped or failed THEN the system SHALL embed only the chunks not already pending.
8. **ING-20** IF Ollama does not answer THEN the system SHALL record the run as failed with a pt-BR message and try again at the next execution.
9. **ING-21** WHILE an execution is running the system SHALL refuse a second one.
10. **ING-23** WHEN an execution finds no changed source THEN the system SHALL create no import run.
11. **ING-24** WHEN the embedding model changes THEN the system SHALL embed again every published document, including the community files.
12. **ING-38** IF a scheduled execution finds that `vekn_cards`, `krcg_vtes` or `krcg_twda` never had a succeeded run THEN the system SHALL enqueue `Sources::SyncJob`, and an execution chained by that job SHALL NOT enqueue it again.
13. **ING-39** WHEN the sources are synchronized and the routine runs against an empty database THEN the system SHALL index the documents of the folder, the cards, the rulings and the TWDA decks with no manual command.

**Independent Test**: com o provedor falso, interromper no meio, rodar de novo e contar as chamadas.

### P1: Autoridade e citação ⭐ MVP

**User Story**: As a assistente (I5), I want saber que um trecho é de um guia so that a resposta não o apresente como regra.

**Why P1**: proibição da I4.

**Acceptance Criteria**:

1. **ING-17** WHERE the query intent is a rules or ruling question the system SHALL rank a matching official chunk above every community chunk.
2. **ING-25** The system SHALL return with each community chunk its title, author, year, note and the flag "não oficial".
3. **ING-26** WHEN a query names a section number THEN the system SHALL apply the structured section match only to official documents.

**Independent Test**: indexar um guia e um documento oficial sintéticos e consultar com as duas intenções.

### P1: Configuração e arquivos versionados ⭐ MVP

**User Story**: As a dono, I want reconstruir o servidor a partir do repositório so that eu possa destruir e subir tudo de novo.

**Why P1**: é a resposta à Q2.

**Acceptance Criteria**:

1. **ING-22** The system SHALL keep `resources/knowledge/` versioned in git and inside the Docker image, and SHALL serve none of its files by a route or public directory.
2. **ING-27** WHEN `bin/stack up` runs THEN it SHALL not forward the host's `KNOWLEDGE_SOURCES_DIR` to the application.
3. **ING-28** The system SHALL read from the environment, with a default used when the variable is absent or invalid: `KNOWLEDGE_SOURCES_DIR` (`resources/knowledge`), `KNOWLEDGE_SYNC_SCHEDULE` (`every hour at minute 30`), `KNOWLEDGE_SYNC_BUDGET_MINUTES` (50) and `KNOWLEDGE_SYNC_MAX_FILE_BYTES` (5242880).
4. **ING-35** The repository SHALL document in `docs/knowledge-base.md` the folder, the manifest fields, each variable of ING-28 and the steps that rebuild a server from an empty database, with the model download as an explicit provisioning step.

**Independent Test**: conferir o git, o `.dockerignore`, os argumentos do `bin/stack`, os padrões e o roteiro.

### P2: Status

**User Story**: As a dono, I want ver o estado de cada fonte so that eu saiba o que falta sem shell.

**Why P2**: a rotina funciona sem a tela.

**Acceptance Criteria**:

1. **ING-29** WHEN an admin or moderator opens `/admin/knowledge` THEN the system SHALL list each source and kind with its state (indexado, pendente, falhou, ausente, sem manifesto, retirado), chunk count and last run message.
2. **ING-30** IF a person without the admin or moderator role requests `/admin/knowledge` THEN the system SHALL answer 404.
3. **ING-31** WHEN an admin uses "Sincronizar agora" THEN the system SHALL enqueue the routine and show a pt-BR notice, or say that one is already running without enqueuing another.
4. **ING-32** IF the folder has no manifest THEN the page SHALL say so and name the folder.

**Independent Test**: acessar com cada papel.

### P2: Avaliação

**User Story**: As a dono, I want perguntas sobre os guias no golden set so that eu meça o efeito deles.

**Why P2**: mede qualidade, não bloqueia a ingestão.

**Acceptance Criteria**:

1. **ING-33** The repository SHALL hold at least 10 golden set entries of category `strategy` whose expected sources are the new guides and card lists.
2. **ING-34** WHEN `bin/ci` runs THEN it SHALL exercise the routine with synthetic fixtures and no network.

**Independent Test**: `knowledge:evaluate` mostra a categoria `strategy`.

## Checks

- ING-36: a fidelidade da conversão é conferida comparando páginas amostradas com o PDF.

## Comandos existentes

`knowledge:ingest` e `knowledge:index` continuam.

## Implicit requirements

Entrada: ING-03, 04, 05, 11. Falha parcial: ING-12, 20. Repetição: ING-01, 19, 23. Acesso: ING-30. Concorrência: ING-21. Ciclo de vida: ING-09, 10, 13. Observabilidade: ING-29. Dependência externa: ING-20. Transições: ING-12, 18.

## Sources

- Tarefa I4.1 do coordenador - pedido do dono e respostas.
- `.specs/features/knowledge-base/spec.md` - proibições e variáveis da I4.
