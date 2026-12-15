# VtES Intelligence — MVP

Especificação funcional e técnica | Fonte da verdade para implementação

Projeto: VtES Intelligence
Domínio: Vampire: The Eternal Struggle (VtES)
Versão: MVP 1.0
Status: Especificação inicial para implementação
Backend: Ruby on Rails 8
Banco de dados: PostgreSQL + pgvector
Arquitetura: Monólito modular
Idioma principal: Português (pt-BR), com suporte a conteúdo em inglês
Público-alvo: Jogadores de VtES interessados em construção, análise e otimização de decks.

---

## 0. Visão do produto

### 0.1. Objetivo

Construir uma plataforma de inteligência especializada em Vampire: The Eternal Struggle, utilizando Retrieval-Augmented Generation (RAG), dados estruturados e mecanismos determinísticos de validação e análise de decks.

O sistema deverá atuar como um assistente especializado, capaz de:

1. Consultar regras, cartas, efeitos, rulings e estratégias.
2. Pesquisar informações em diferentes fontes, distinguindo sua confiabilidade.
3. Construir decks a partir de objetivos e estratégias informados pelo usuário.
4. Analisar decks existentes, identificando pontos fortes, fraquezas e oportunidades de melhoria.
5. Recomendar cartas e substituições justificadas por evidências.
6. Analisar decks competitivos e identificar tendências do metagame.
7. Explicar suas recomendações, indicando as fontes utilizadas.

### 0.2. Diretrizes fundamentais

* O banco relacional será a fonte de verdade dos dados estruturados.
* O RAG será responsável pela recuperação de conhecimento contextual.
* O LLM não será responsável por validar regras de construção de decks.
* Regras oficiais e rulings deverão prevalecer sobre opiniões e conteúdos comunitários.
* Toda recomendação deverá distinguir fatos, inferências e opiniões.
* Os dados deverão preservar suas fontes, datas e versões.
* O sistema deverá suportar Crypt e Library conjuntamente.
* A arquitetura deverá permitir diferentes formatos e regras de jogo.
* Os componentes deverão possuir baixo acoplamento.
* A implementação inicial deverá evitar infraestrutura distribuída desnecessária.

### 0.3. Escopo do MVP

Incluído

* Catálogo estruturado de cartas.
* Importação de dados VEKN e KRCG.
* Importação de decks do TWDA.
* Integração complementar com VDB.
* Ingestão de documentos e conteúdos textuais.
* Busca lexical e vetorial.
* RAG com referências.
* Construção interativa de decks.
* Validação de decks.
* Análise de Crypt e Library.
* Recomendações de cartas.
* Otimização heurística.
* Simulação probabilística básica.
* Avaliação automatizada do RAG.

Fora do escopo inicial

* Simulador completo de partidas de VtES.
* Resolução automática de todas as interações possíveis entre cartas.
* Predição de resultados de torneios.
* Treinamento de LLM próprio.
* Agentes autônomos executando tarefas sem supervisão.
* Infraestrutura distribuída de bancos de dados.
* Reconhecimento automático de partidas em vídeos.

---

## 1. Arquitetura geral

### 1.1. Arquitetura proposta

Adotar um monólito modular em Ruby on Rails, organizado por domínios e serviços especializados.

O sistema deverá possuir quatro mecanismos principais:

1. Knowledge Engine: recuperação e interpretação de conhecimento.
2. Card Engine: gerenciamento e consulta das cartas.
3. Deck Engine: construção, validação e otimização de decks.
4. Meta Engine: análise de decks competitivos e tendências.

Um orquestrador será responsável por coordenar esses mecanismos e utilizar o LLM quando necessário.

```mermaid
flowchart TD
    USER["Usuário / Interface TUI ou Web"]
    USER --> APP["Rails Application"]
    APP --> ORCH["AI Orchestrator"]
    ORCH --> KNOW["Knowledge Engine"]
    ORCH --> CARD["Card Engine"]
    ORCH --> DECK["Deck Engine"]
    ORCH --> META["Meta Engine"]
    KNOW --> RET["Hybrid Retrieval"]
    RET --> VECTOR["Vector Search"]
    RET --> LEX["Lexical Search"]
    RET --> STRUCT["Structured Search"]
    DECK --> GEN["Deck Generator"]
    DECK --> VAL["Deck Validator"]
    DECK --> OPT["Deck Optimizer"]
    DECK --> SIM["Deck Simulator"]
    META --> TWDA["Tournament Analysis"]
    VECTOR --> DB["PostgreSQL + pgvector"]
    LEX --> DB
    STRUCT --> DB
    CARD --> DB
    GEN --> DB
    VAL --> DB
    OPT --> DB
    SIM --> DB
    TWDA --> DB
    ING["Ingestion Pipeline"] --> DB
    VEKN["VEKN"]
    KRCG["KRCG"]
    VDB["VDB"]
    COMMUNITY["Community Sources"]
    VEKN --> ING
    KRCG --> ING
    VDB --> ING
    COMMUNITY --> ING
    ORCH --> LLM["LLM Provider"]
```

### 1.2. Responsabilidades dos componentes

| Componente | Responsabilidade |
| --- | --- |
| Rails Application | API, domínio e coordenação |
| AI Orchestrator | Interpretação de solicitações e coordenação |
| Knowledge Engine | Recuperação contextual |
| Card Engine | Consulta e gerenciamento de cartas |
| Deck Engine | Construção e análise de decks |
| Meta Engine | Estatísticas e metagame |
| Ingestion Pipeline | Importação e atualização de fontes |
| PostgreSQL | Persistência principal |
| pgvector | Pesquisa por similaridade |
| LLM Provider | Geração e interpretação de linguagem |

### 1.3. Princípios arquiteturais

* Monólito modular inicialmente.
* Separação entre domínio, infraestrutura e aplicação.
* Serviços com responsabilidades específicas.
* Interfaces de integração para fontes externas.
* Adaptadores para provedores de LLM e embeddings.
* Processamento assíncrono para ingestão.
* Versionamento de documentos e regras.
* Persistência independente da camada de IA.
* Possibilidade de substituir o mecanismo vetorial futuramente.

Decisão: não implementar microserviços no MVP.

---

## 2. Fontes de dados

A plataforma deverá utilizar fontes oficiais, estruturadas, competitivas e comunitárias.

Todas as fontes deverão possuir classificação de confiabilidade.

### 2.1. Fontes prioritárias

#### 2.1.1. VEKN

Site: https://www.vekn.net/

Fonte oficial prioritária para:

* Lista de cartas.
* Textos oficiais das cartas.
* Regras do jogo.
* Tournament Rules.
* Judges' Guide.
* Rulings e erratas.
* Informações sobre formatos.

Recursos:

* Listas oficiais em CSV.
* Listas em HTML.
* Listas em texto.
* Documentos oficiais em PDF.

Prioridade de confiabilidade: máxima para regras e textos oficiais.

#### 2.1.2. KRCG

Site: https://api.krcg.org/

Arquivos estáticos: https://static.krcg.org/data/

Documentação da API: https://api.krcg.org/

Fonte técnica prioritária para integração de dados.

Recursos disponíveis:

* Catálogo de cartas.
* Informações e identificadores das cartas.
* Textos e traduções.
* Rulings.
* Impressões.
* Pesquisa de cartas.
* TWDA.
* Pesquisa e recuperação de decks.
* Conversão de formatos de decklist.
* Sugestões de cartas candidatas.

Arquivos importantes:

* vtes.json: cartas, rulings e traduções.
* twda.json: Tournament Winning Deck Archive.

Prioridade de confiabilidade: alta, considerando sua derivação de fontes VEKN e a necessidade de preservar a procedência original.

#### 2.1.3. TWDA

Tournament Winning Deck Archive.

Utilização:

* Identificação de arquétipos.
* Análise de composição.
* Identificação de cartas recorrentes.
* Estudo de estratégias.
* Comparação de decks.
* Análise histórica.

Importante: o TWDA contém decks vencedores e não representa sozinho todo o metagame ou a distribuição real de desempenho dos decks.

#### 2.1.4. VDB

Site: https://vdb.im/

Utilização:

* Pesquisa de cartas.
* Construção de decks.
* Arquivos de decks públicos.
* Decks de torneios.
* Formatos limitados.
* Referência de funcionalidades de deck building.

A integração deverá respeitar as interfaces e condições de utilização disponíveis.

#### 2.1.5. Fontes comunitárias

Exemplos:

* Artigos especializados.
* Fóruns.
* Blogs.
* Discussões de jogadores.
* Guias de arquétipos.
* Vídeos e transcrições.
* Análises de torneios.
* Conteúdo estratégico publicado por jogadores.

Essas fontes serão utilizadas para conhecimento estratégico, não para estabelecer regras oficiais.

### 2.2. Classificação de confiabilidade

Cada fonte deverá possuir um nível de confiabilidade.

| Nível | Classificação | Utilização |
| --- | --- | --- |
| L1 | Oficial | Regras, textos, erratas e formatos |
| L2 | Estruturada derivada de fonte oficial | Dados de cartas e rulings |
| L3 | Competitiva documentada | Decklists e resultados |
| L4 | Especializada/comunitária | Estratégias e análises |
| L5 | Não verificada | Conteúdo com procedência incerta |

A classificação não deverá ser confundida com relevância.

Uma discussão comunitária pode ser muito relevante para uma estratégia, mas não poderá substituir uma regra oficial.

### 2.3. Metadados obrigatórios das fontes

Toda informação importada deverá preservar:

* Identificador da fonte.
* Nome da fonte.
* URL original, quando disponível.
* Categoria.
* Nível de confiabilidade.
* Data de publicação, quando conhecida.
* Data de coleta.
* Data de atualização.
* Idioma.
* Versão.
* Identificador externo.
* Hash do conteúdo.
* Situação de processamento.

### 2.4. Atualização das fontes

Implementar importações incrementais.

Prioridades:

1. Verificar alterações nas fontes.
2. Identificar documentos modificados.
3. Importar somente o conteúdo necessário.
4. Identificar alterações de cartas e rulings.
5. Atualizar embeddings quando o conteúdo mudar.
6. Preservar versões anteriores.
7. Registrar falhas e histórico das importações.

A atualização de uma fonte não deverá apagar informações históricas.

### 2.5. Política de ingestão

* Não presumir que todo conteúdo público pode ser redistribuído.
* Preservar atribuição e origem.
* Respeitar termos de uso, licenças e permissões.
* Não coletar informações pessoais desnecessárias.
* Não tratar conteúdo não verificado como informação oficial.

---

## 3. Modelagem do banco de dados

### 3.1. Banco principal

PostgreSQL com extensão pgvector.

O PostgreSQL será a fonte de verdade dos dados estruturados e dos documentos indexados.

Utilizar:

* Active Record.
* Foreign Keys.
* Índices B-tree.
* Índices GIN.
* JSONB quando necessário.
* Full Text Search.
* pgvector com HNSW.

Não utilizar MongoDB, Cassandra ou outro banco independente no MVP.

### 3.2. Domínios

Organizar a modelagem nos seguintes domínios:

1. Cards.
2. Archetypes.
3. Decks.
4. Formats.
5. Rules.
6. Sources.
7. Knowledge.
8. Tournaments.
9. AI.
10. Evaluations.

### 3.3. Entidades principais

**Cards** — Identidade canônica da carta. Atributos sugeridos: id, external_id, canonical_name, card_type, card_category, created_at, updated_at.

**CardPrintings** — Representa diferentes impressões da mesma carta. Atributos: card_id, expansion, release_date, image_url, printing_reference, source_id. A impressão física não deverá ser tratada como uma carta lógica independente.

**CardTexts** — Textos de cartas por idioma e versão. Atributos: card_id, language, card_text, version, source_id, effective_at.

**CryptCards** — Dados específicos de cartas Crypt. Atributos: card_id, capacity, clan_id, group, sect, blood, title, disciplines. A modelagem deverá preservar a estrutura de disciplinas e níveis, preferencialmente em relacionamento próprio.

**LibraryCards** — Dados específicos de cartas Library. Atributos: card_id, library_type, discipline_id, discipline_level, cost_type, cost_value, card_text_id. Não pressupor que todas as cartas Library tenham disciplina ou custo.

**Disciplines** — name, abbreviation, description.

**Clans** — name, description.

**Archetypes** — name, description, strategic_profile.

**CardRelations** — Relacionamentos entre cartas. Atributos: source_card_id, target_card_id, relation_type, confidence, explanation, source_id. Tipos sugeridos: synergy, combo, support, counter, prerequisite, alternative. Relações inferidas pela IA deverão ser diferenciadas de relações documentadas.

**Decks** — name, description, format_id, archetype_id, strategy, status, owner_id, source_id, version.

**DeckCards** — deck_id, card_id, section, quantity. Seções: crypt, library. A quantidade e a identidade das cartas deverão ser validadas pelo Deck Validator.

**Formats** — name, description, ruleset_version, status. Exemplos: Standard Constructed, V5, Two-player, Limited, Custom. Os formatos deverão ser configuráveis. Não codificar suas regras diretamente nos modelos.

**Banlists e Rulesets** — Armazenar regras de construção, restrições e versões aplicáveis a cada formato. Atributos: format_id, version, source_id, effective_from, effective_until, rules_data, status.

**BanlistEntries** — ruleset_id, card_id, restriction_type, restriction_value. O sistema deverá distinguir cartas proibidas, restrições de quantidade e outras limitações específicas. Não presumir que todos os formatos utilizam o mesmo conjunto de restrições.

**Tournaments** — name, date, location, format_id, source_id.

**DeckResults** — tournament_id, deck_id, placement, result_type, source_id.

**Sources** — name, url, source_type, reliability_level, license, attribution, last_checked_at.

**KnowledgeDocuments** — source_id, title, document_type, language, published_at, collected_at, content_hash, version, processing_status.

**KnowledgeChunks** — knowledge_document_id, content, chunk_index, metadata, embedding. O embedding deverá utilizar uma dimensão configurável e consistente com o modelo selecionado.

**AI Interactions** — Armazenar: user query, query classification, retrieved references, selected model, response, execution metadata, evaluation status. Evitar armazenar dados pessoais ou informações sensíveis sem necessidade.

### 3.4. Relacionamentos principais

```mermaid
erDiagram
    CARD ||--o| CRYPT_CARD : specializes
    CARD ||--o| LIBRARY_CARD : specializes
    CARD ||--o{ CARD_TEXT : has
    CARD ||--o{ CARD_PRINTING : has
    CARD ||--o{ CARD_RELATION : participates
    CLAN ||--o{ CRYPT_CARD : identifies
    DECK ||--o{ DECK_CARD : contains
    CARD ||--o{ DECK_CARD : included
    FORMAT ||--o{ RULESET : defines
    RULESET ||--o{ BANLIST_ENTRY : contains
    CARD ||--o{ BANLIST_ENTRY : restricts
    SOURCE ||--o{ KNOWLEDGE_DOCUMENT : provides
    KNOWLEDGE_DOCUMENT ||--o{ KNOWLEDGE_CHUNK : splits
    TOURNAMENT ||--o{ DECK_RESULT : produces
    DECK ||--o{ DECK_RESULT : participates
```

### 3.5. Decisões de modelagem

* Utilizar identificadores internos estáveis.
* Preservar identificadores externos das fontes.
* Não duplicar cartas por impressão ou idioma.
* Separar Crypt e Library.
* Modelar disciplinas e clãs de forma estruturada.
* Preservar versões dos textos.
* Preservar procedência das relações estratégicas.
* Versionar rulesets e banlists.
* Não utilizar embeddings como substitutos de atributos estruturados.

---

## 4. Engenharia do RAG

### 4.1. Objetivo

Construir um mecanismo de recuperação híbrida capaz de responder perguntas sobre regras, cartas, estratégias, arquétipos e construção de decks.

O mecanismo deverá combinar: 1. Busca semântica. 2. Busca lexical. 3. Busca estruturada. 4. Reranking.

### 4.2. Pipeline de ingestão

```mermaid
flowchart TD
    A["Fontes externas"] --> B["Collectors"]
    B --> C["Raw Content"]
    C --> D["Content Normalization"]
    D --> E["Document Classification"]
    E --> F["Semantic Chunking"]
    F --> G["Embedding Generation"]
    G --> H["PostgreSQL + pgvector"]
    D --> I["Structured Extraction"]
    I --> J["Card / Rules / Deck Data"]
    J --> H
    H --> K["Retrieval Index"]
```

### 4.3. Tipos de documentos

official_rules, tournament_rules, judges_guide, card_ruling, card_errata, card_reference, archetype_guide, deck_strategy, combo_guide, tournament_report, deck_analysis, community_discussion, video_transcript.

### 4.4. Chunking

Não fragmentar documentos somente por quantidade fixa de caracteres. Utilizar fragmentação semântica, preservando a unidade de conhecimento.

| Documento | Estratégia |
| --- | --- |
| Manual | Por seção e subseção |
| Ruling | Por esclarecimento |
| Guia de arquétipo | Por estratégia |
| Decklist | Por deck |
| Tutorial | Por tópico |
| Análise de partida | Por situação ou sequência |
| Texto de carta | Manter texto completo |

Cada chunk deverá preservar: documento original, fonte, categoria, idioma, versão, página ou seção, confiabilidade, data de coleta.

### 4.5. Embeddings

Utilizar um modelo multilíngue compatível com português e inglês.

A implementação deverá abstrair o provedor: `EmbeddingProvider.embed(text)`.

Não acoplar o domínio a um fornecedor específico. O modelo e sua dimensão deverão ser registrados para evitar incompatibilidade entre embeddings. Não misturar embeddings gerados por modelos incompatíveis no mesmo índice.

### 4.6. Busca híbrida

Implementar: busca vetorial (pgvector); busca lexical (PostgreSQL Full Text Search); busca estruturada (Active Record); combinação por Reciprocal Rank Fusion (RRF); reranking opcional.

```mermaid
flowchart TD
    A["User Query"] --> B["Query Understanding"]
    B --> C["Query Classification"]
    C --> D["Vector Search"]
    C --> E["Lexical Search"]
    C --> F["Structured Search"]
    D --> G["Candidate Merge"]
    E --> G
    F --> G
    G --> H["RRF"]
    H --> I["Reranking"]
    I --> J["Context Builder"]
    J --> K["LLM"]
    K --> L["Grounded Answer"]
```

### 4.7. Query Understanding

Classificar as solicitações em: card_search, rules_question, ruling_question, archetype_research, deck_building, deck_analysis, card_recommendation, combo_research, tournament_analysis, general_strategy.

Extrair entidades quando aplicável: cartas, clãs, disciplinas, arquétipos, formatos, decks, estratégias.

### 4.8. Regras de recuperação

* Priorizar informações oficiais em questões de regras.
* Priorizar cartas estruturadas em consultas de cartas.
* Priorizar decks competitivos em consultas de metagame.
* Utilizar conteúdo comunitário para estratégias.
* Considerar idioma e formato.
* Não misturar fontes de formatos diferentes sem identificação.
* Recuperar documentos com versão compatível com a pergunta.
* Preservar referências de origem.

### 4.9. Respostas fundamentadas

O LLM deverá: responder somente com base no contexto recuperado quando a pergunta exigir evidência; distinguir informações oficiais de opiniões; informar quando não houver evidência suficiente; não inventar textos de cartas, rulings nem resultados competitivos; indicar as fontes utilizadas; explicitar divergências entre fontes.

### 4.10. Prompt de sistema conceitual

1. Você é um especialista em Vampire: The Eternal Struggle.
2. Utilize as cartas e documentos recuperados como fonte de conhecimento.
3. Regras oficiais possuem precedência sobre conteúdo comunitário.
4. Nunca invente efeitos ou textos de cartas.
5. Diferencie fatos documentados de inferências estratégicas.
6. Considere o formato informado pelo usuário.
7. Quando não houver informação suficiente, declare a limitação.
8. Ao recomendar cartas, explique a função estratégica.
9. Ao analisar decks, considere Crypt e Library conjuntamente.
10. Fundamente recomendações com fontes recuperáveis.

---

## 5. Motor de construção de decks

O Deck Engine deverá ser independente do RAG. O RAG fornece conhecimento e evidências. O Deck Engine manipula dados estruturados, aplica regras e calcula recomendações. O LLM poderá coordenar as operações, mas não será responsável pela validação determinística.

Quatro serviços principais: Deck Generator, Deck Validator, Deck Optimizer, Deck Simulator.

### 5.1. Deck Generator

Objetivo: construir decks a partir de objetivos e estratégias informados pelo usuário.

Entradas: formato; estratégia; arquétipo desejado; clãs; disciplinas; preferências de Crypt; preferências de Library; cartas obrigatórias; cartas proibidas pelo usuário; decks de referência; orçamento opcional.

Processo: 1. Interpretar o objetivo. 2. Identificar o arquétipo ou estratégia. 3. Recuperar cartas relevantes. 4. Consultar decks de referência. 5. Identificar sinergias. 6. Propor uma composição de Crypt. 7. Propor uma composição de Library. 8. Validar o resultado. 9. Apresentar justificativas. 10. Permitir ajustes interativos.

Saída: Crypt proposta; Library proposta; quantidades; estratégia geral; justificativa das cartas; fontes utilizadas; resultado da validação; pontos fortes e limitações.

Requisitos: não gerar cartas inexistentes; não ignorar o formato selecionado; não assumir compatibilidade de disciplinas sem verificar os requisitos; não apresentar sugestões como garantidamente competitivas; permitir edição incremental.

### 5.2. Deck Validator

Objetivo: validar a legalidade e a estrutura de um deck de acordo com o ruleset selecionado.

Responsabilidades: verificar existência das cartas; Crypt; Library; quantidade mínima e máxima de Library; quantidade mínima de Crypt; cartas proibidas; restrições específicas do formato; regras especiais de construção; disponibilidade no card pool; incompatibilidades; relatório de validação.

Regras: carregadas a partir de rulesets versionados. Não codificar regras de um formato diretamente no serviço.

O primeiro perfil implementado deverá ser o V:EKN Standard Constructed. Referência inicial: Library mínimo 60 e máximo 90 cartas; Crypt mínimo 12 cartas; aplicação da lista oficial de cartas proibidas; aplicação das demais regras oficiais de construção. Fonte: https://www.vekn.net/tournament-rules

Outros formatos deverão possuir perfis próprios, incluindo suas respectivas regras e card pools.

Resultado: valid (true/false); errors (violações impeditivas); warnings (alertas não impeditivos); ruleset_version; validated_at.

A validação deverá ser determinística e possuir testes automatizados.

### 5.3. Deck Optimizer

Objetivo: analisar decks existentes e propor melhorias.

Dimensões — Crypt: distribuição de capacidades, clãs e disciplinas; compatibilidade estratégica; concentração de capacidades; diversidade e redundância; coerência com a estratégia.

Library: distribuição de tipos de cartas; cartas por disciplina; cartas de ação; modificadores; combate; defesa; políticas; suporte; recursos de recuperação; sinergias e redundâncias. As categorias deverão ser flexíveis e não mutuamente exclusivas.

Estratégias de otimização: aumentar consistência; melhorar bleed; defesa; combate; controle político; gerenciamento de recursos; reduzir dependência de cartas específicas; melhorar a sinergia entre Crypt e Library.

Processo: 1. Receber um deck. 2. Executar validação. 3. Analisar composição. 4. Identificar pontos fracos. 5. Recuperar estratégias e decks semelhantes. 6. Gerar candidatos a substituição. 7. Avaliar impacto das alterações. 8. Apresentar alternativas. 9. Permitir que o usuário aceite ou rejeite as mudanças. 10. Revalidar o deck.

Cada recomendação deverá conter: carta atual; carta sugerida; motivo da substituição; benefício esperado; possível desvantagem; evidência ou referência; grau de confiança.

Não afirmar que uma otimização aumenta a taxa de vitória sem dados que sustentem essa afirmação.

### 5.4. Deck Simulator

Objetivo: estimar características probabilísticas de um deck. O simulador do MVP será probabilístico, não um motor completo de regras de partidas.

Funcionalidades iniciais: simulação de mãos iniciais; distribuição de cartas; frequência de determinadas cartas na mão; probabilidade de encontrar determinadas combinações; comparação entre duas versões de um deck; estimativa de distribuição de capacidades na Crypt.

Método: simulação Monte Carlo. O número de amostragens deverá ser configurável. As simulações deverão respeitar as características da construção do deck e os parâmetros definidos para o cenário.

Exemplo: Versão A com 12 cartas de determinado conjunto estratégico vs. Versão B com 16 cartas do mesmo conjunto; estimar a probabilidade de encontrar uma ou mais dessas cartas em determinada quantidade de compras.

Limitações: não deverá afirmar que simula sequências completas de turnos, todas as regras de combate, decisões dos jogadores, interações completas entre múltiplos jogadores nem probabilidade real de vitória. Isso dependeria de um motor de partidas específico, fora do MVP.

---

## 6. Agentes especializados

A arquitetura deverá suportar agentes especializados, coordenados por um orquestrador. No MVP, os agentes deverão ser implementados como serviços especializados ou estratégias de execução. Não é obrigatório utilizar agentes autônomos independentes.

* 6.1 Rules Specialist: consultar regras; recuperar rulings; interpretar esclarecimentos; identificar divergências; informar fontes oficiais.
* 6.2 Card Researcher: pesquisar cartas; consultar efeitos; identificar disciplinas e clãs; identificar relações entre cartas; localizar alternativas.
* 6.3 Archetype Analyst: pesquisar arquétipos; identificar características; analisar estratégias; recuperar decks de referência; identificar cartas recorrentes.
* 6.4 Combo Analyst: identificar combinações; analisar requisitos; identificar pré-condições; explicar sequências estratégicas; diferenciar combos documentados de inferências.
* 6.5 Deck Builder: interpretar objetivos; construir Crypt e Library; coordenar o Deck Generator; apresentar alternativas.
* 6.6 Deck Validator: executar o serviço determinístico de validação. Não deverá delegar decisões de legalidade ao LLM.
* 6.7 Deck Optimizer: avaliar composição; identificar problemas; propor substituições; comparar versões; explicar recomendações.
* 6.8 Meta Analyst: consultar TWDA; analisar decks competitivos; identificar tendências; avaliar frequência de cartas; comparar arquétipos; tendências históricas.
* 6.9 AI Orchestrator: classificar a intenção; selecionar serviços; coordenar chamadas; controlar o contexto; consolidar resultados; produzir a resposta final. A execução deverá ser rastreável e possuir limites de chamadas e processamento.

---

## 7. Stack tecnológica recomendada

### 7.1. Backend

| Componente | Tecnologia |
| --- | --- |
| Framework | Ruby on Rails 8 |
| Linguagem | Ruby |
| ORM | Active Record |
| API | Rails API / REST |
| Validação de contratos | ActiveModel / validações específicas |
| Processamento assíncrono | Solid Queue |
| Cache | Redis, quando necessário |

### 7.2. Banco de dados

| Componente | Tecnologia |
| --- | --- |
| Banco principal | PostgreSQL |
| Vetores | pgvector |
| Busca lexical | PostgreSQL Full Text Search |
| Dados flexíveis | JSONB |
| Índices vetoriais | HNSW |
| Integração Rails | Neighbor / pgvector-ruby |

O banco deverá ser o único componente de persistência obrigatório no MVP.

### 7.3. Inteligência artificial

LLM por API ou modelo local; embeddings multilíngues; reranking opcional; adaptadores independentes de fornecedores; prompts versionados; logs de execução; avaliação de respostas. A aplicação deverá permitir trocar o provedor sem alterar os serviços de domínio.

### 7.4. Bibliotecas e ferramentas

neighbor; pgvector; ruby-openai ou cliente equivalente; faraday; nokogiri; pdf-reader; solid_queue; rspec-rails; factory_bot_rails. A seleção final das versões deverá respeitar a compatibilidade com Rails 8 e Ruby adotados no projeto.

### 7.5. Infraestrutura

Docker; PostgreSQL com pgvector; Redis opcional; workers; ambiente de desenvolvimento local; logs estruturados; monitoramento de jobs e erros. Não introduzir Elasticsearch, MongoDB, Cassandra ou Qdrant na primeira versão.

---

## 8. Organização do projeto

### 8.1. Estrutura proposta

```
vtes-intelligence/
├── app/
│   ├── controllers/api/
│   ├── models/ (card, crypt_card, library_card, card_text, card_printing, discipline, clan, archetype, deck, deck_card, format, ruleset, banlist_entry, source, knowledge_document, knowledge_chunk, tournament, deck_result)
│   ├── services/
│   │   ├── ingestion/ (collectors, parsers, normalizers, importers)
│   │   ├── knowledge/ (document_classifier, chunker, embedding_generator, indexer)
│   │   ├── retrieval/ (query_classifier, vector_search, lexical_search, structured_search, hybrid_search, reranker, context_builder)
│   │   ├── cards/ (search, resolver)
│   │   ├── decks/ (generator, validator, optimizer, simulator, analyzer)
│   │   ├── meta/ (tournament_analyzer, archetype_analyzer)
│   │   └── ai/ (orchestrator, llm_provider, agents/{rules_specialist, card_researcher, archetype_analyst, combo_analyst, deck_builder, deck_validator, deck_optimizer, meta_analyst})
│   └── jobs/ (import_cards_job, import_decks_job, import_documents_job, generate_embeddings_job, refresh_sources_job)
├── config/ (initializers, prompts)
├── db/ (migrate, seeds)
├── spec/ (models, services, requests, jobs, fixtures, factories, evaluations)
├── docs/ (architecture, domain, sources, decisions)
└── docker/
```

### 8.2. Organização e acoplamento

* Models: entidades e relacionamentos.
* Services: operações de domínio e integração.
* Jobs: processamento assíncrono.
* Controllers finos.
* Integrações externas isoladas em adapters.
* O LLM não deverá acessar diretamente o banco.
* Os agentes deverão utilizar serviços autorizados.
* Os serviços deverão receber dependências explicitamente quando necessário.

Evitar classes genéricas com responsabilidades excessivas.

---

## 9. Plano de implementação

A implementação deverá ser incremental, com entregas funcionais e critérios de aceite.

**Fase 1 — Fundação.** Criar a aplicação Rails e estabelecer a infraestrutura. Atividades: criar projeto Rails 8; configurar PostgreSQL; habilitar pgvector; configurar testes; criar domínios iniciais; implementar modelos principais; criar adaptadores de fontes; configurar processamento assíncrono. Aceite: aplicação inicializável; banco migrado; extensão vetorial funcional; testes executáveis; estrutura modular criada.

**Fase 2 — Ingestão de dados.** Catálogo estruturado de cartas. Atividades: importar VEKN; integrar KRCG; importar Crypt, Library, disciplinas e clãs, impressões, textos e traduções, TWDA; sincronização incremental. Aceite: cartas consultáveis por nome; identificáveis por categoria; Crypt e Library separadas; textos e fontes preservados; importações idempotentes; alterações rastreáveis.

**Fase 3 — Knowledge Engine.** RAG funcional. Atividades: importar manuais, regras, rulings, tutoriais; classificação de documentos; chunking; embeddings; busca vetorial, lexical e estruturada; RRF; montagem de contexto; respostas com referências. Aceite: consultas semânticas e por termos exatos funcionais; fontes identificáveis; respostas com referências; diferenciação entre regras e opiniões; testes de recuperação disponíveis.

**Fase 4 — Deck Builder.** Criação e edição de decks. Atividades: cadastro de decks; gerenciamento de Crypt e Library; adição e remoção de cartas; controle de quantidades; consulta de cartas; importação e exportação de decklists; seleção de formato. Aceite: deck persistido; Crypt e Library manipuláveis; decklist exportável; alterações rastreáveis; cartas inexistentes rejeitadas.

**Fase 5 — Deck Intelligence.** Construção e otimização assistidas. Atividades: Deck Generator, Validator, Analyzer, Optimizer; integrar recuperação contextual; recomendações justificadas; edição interativa. Aceite: geração de composição inicial; validação determinística; identificação de problemas; sugestões justificadas; comparação de versões; recomendações vinculadas a fontes.

**Fase 6 — Deck Simulator e Meta Analysis.** Atividades: simulação Monte Carlo; análise de Crypt; estatísticas de Library; frequência de cartas; comparação de arquétipos; relatórios de torneios. Aceite: simulações reproduzíveis com seed; estatísticas identificáveis; comparações entre versões; dados competitivos com procedência.

**Fase 7 — Avaliação e estabilização.** Atividades: dataset de avaliação; testes de recuperação, fundamentação, validação de decks e regressão; medir latência; avaliar custos; corrigir falhas. Aceite: testes executáveis; métricas documentadas; regressões detectáveis; fontes rastreáveis; critérios mínimos de qualidade atendidos.

---

## 10. Critérios de avaliação automatizada

Conjunto independente de avaliações para medir a qualidade do RAG e dos serviços de construção de decks. Não utilizar apenas avaliações subjetivas.

### 10.1. Retrieval Evaluation

Métricas: Recall@K, Precision@K, MRR, NDCG@K. Casos: pesquisa por nome de carta, efeito, disciplina, clã, ruling, estratégia, arquétipo, combinação de cartas. Critério inicial: Recall@5 ≥ 90% no conjunto de referência; NDCG@5 ≥ 0,80. Metas iniciais, não garantias.

### 10.2. Answer Grounding

Métricas: Faithfulness, Answer Relevance, Context Relevance, Citation Coverage. Casos: regra oficial, texto de carta, ruling, arquétipo, estratégia, pergunta sem informação suficiente. Critérios: Faithfulness ≥ 0,90; Citation Coverage ≥ 95% nas respostas que exigem fontes; nenhuma afirmação de regra oficial sem evidência verificável.

### 10.3. Source Reliability Evaluation

Casos: regra oficial vs opinião comunitária; texto oficial vs tradução não verificada; ruling oficial vs discussão antiga; deck competitivo vs recomendação especulativa; fontes conflitantes. Aceite: em perguntas normativas, fonte oficial válida prevalece sobre fonte comunitária conflitante; divergências identificadas; opiniões nunca apresentadas como regras.

### 10.4. Card Data Evaluation

Testes: identificação da carta, tipo, Crypt ou Library, clã, disciplinas, capacidade, texto, impressão, correspondência entre idiomas. Aceite: campos estruturados importados de fonte oficial correspondem à fonte de referência.

### 10.5. Deck Validation Evaluation

Testes: quantidade mínima e máxima de Library; mínima de Crypt; carta proibida; restrição de formato; card pool; cartas inexistentes; ruleset desatualizado; deck válido. Aceite: 100% de aprovação nos casos de referência; nenhum erro impeditivo conhecido ignorado; cada resultado identifica a versão do ruleset.

### 10.6. Deck Generator Evaluation

Dimensões: legalidade; coerência com a estratégia; compatibilidade Crypt/Library; adequação ao arquétipo; justificativa das cartas; consistência. Critérios: 100% dos decks gerados passam pelo Validator antes de serem apresentados como válidos; todas as cartas existem no catálogo; recomendações com justificativa; limitações de evidência identificadas. Qualidade estratégica avaliada com decks de referência revisados por jogadores experientes.

### 10.7. Deck Optimizer Evaluation

Avaliar: coerência das substituições; impacto esperado; preservação da estratégia; legalidade após alterações; fundamentação. Comparar versões antes e depois. Não exigir que toda alteração melhore todos os indicadores.

### 10.8. Deck Simulator Evaluation

Avaliar: reprodutibilidade; correção da amostragem; distribuição de cartas; probabilidades calculadas; comparação entre resultados teóricos e simulados. Testes estatísticos e seeds fixas.

### 10.9. Performance Evaluation

| Métrica | Objetivo inicial |
| --- | --- |
| Pesquisa estruturada | P95 abaixo de 300 ms |
| Recuperação híbrida | P95 abaixo de 1,5 s |
| Consulta de cartas | P95 abaixo de 300 ms |
| Validação de deck | P95 abaixo de 500 ms |
| Jobs de ingestão | Processamento assíncrono |
| Geração de resposta | Medir separadamente por provedor |

Avaliados em ambiente de teste com volume e infraestrutura documentados. Latência de geração do LLM não confundida com latência de recuperação.

### 10.10. Dataset de avaliação

Conjunto versionado de perguntas e resultados esperados. Estrutura sugerida:

```json
{
  "id": "rules_001",
  "category": "official_rules",
  "question": "Qual é o tamanho permitido da Library no Standard Constructed?",
  "expected_sources": ["vekn_tournament_rules"],
  "expected_facts": ["minimum_library_size", "maximum_library_size"],
  "expected_answer_type": "factual",
  "requires_citation": true
}
```

Deve incluir perguntas sobre cartas, regras, rulings, disciplinas, clãs, arquétipos, decks, estratégias, sem resposta disponível e com fontes conflitantes. Versionado junto ao projeto.

---

## 11. Requisitos não funcionais

**11.1 Confiabilidade:** importações idempotentes; jobs com tratamento de falhas; histórico de versões; integridade referencial; logs estruturados.

**11.2 Segurança:** credenciais fora do código; proteção de endpoints; validação de entradas; controle de acesso a dados pessoais; proteção contra prompt injection em documentos importados; nenhum documento recuperado tratado como instrução de sistema.

**11.3 Observabilidade:** registrar consulta recebida; classificação da intenção; fontes recuperadas; scores de recuperação; modelo utilizado; tempo de processamento; tokens consumidos; resultado da validação; erros e exceções.

**11.4 Reprodutibilidade:** preservar versão do modelo, do prompt, dos embeddings, das fontes, do ruleset; parâmetros de recuperação; seed de simulação.

---

## 12. Regras de implementação para o agente de desenvolvimento

1. Implementar incrementalmente, respeitando as fases deste documento.
2. Não implementar funcionalidades futuras antes de concluir os critérios de aceite da fase atual.
3. Não introduzir novos bancos de dados sem justificativa técnica e decisão arquitetural documentada.
4. Não acoplar o domínio a um provedor específico de LLM ou embeddings.
5. Não utilizar o LLM como mecanismo de validação determinística.
6. Não inventar cartas, efeitos, rulings ou informações de torneios.
7. Preservar a procedência de todos os dados importados.
8. Implementar testes automatizados junto com cada serviço.
9. Manter os modelos responsáveis por persistência e relacionamentos, evitando concentrar lógica de negócio excessiva neles.
10. Manter controllers finos e serviços com responsabilidades específicas.
11. Utilizar contratos claros entre os componentes.
12. Documentar decisões arquiteturais relevantes.
13. Preservar compatibilidade com Rails 8.
14. Não substituir estruturas existentes sem necessidade.
15. Priorizar baixo acoplamento e simplicidade operacional.
16. Quando uma fonte não estiver disponível, registrar a limitação em vez de fabricar dados.
17. Toda sugestão de deck deverá passar pelo Validator.
18. Toda resposta normativa deverá indicar a fonte e a versão da informação.
19. Toda alteração de composição deverá ser rastreável.
20. Ao concluir cada fase, executar testes e apresentar os critérios de aceite atendidos e pendentes.

---

## 13. Referências técnicas e fontes

VtES: VEKN https://www.vekn.net/ ; Card Lists https://www.vekn.net/card-lists/162-rules ; Tournament Rules https://www.vekn.net/tournament-rules ; KRCG API https://api.krcg.org/ ; KRCG Static https://static.krcg.org/data/ ; VDB https://vdb.im/ ; TWDA via KRCG.

Tecnologias: Rails https://rubyonrails.org/ ; PostgreSQL https://www.postgresql.org/ ; pgvector https://github.com/pgvector/pgvector ; pgvector Ruby https://github.com/pgvector/pgvector-ruby ; Neighbor https://github.com/ankane/neighbor ; Solid Queue https://github.com/rails/solid_queue ; Redis https://redis.io/

---

## 14. Definição de pronto do MVP

- [ ] Aplicação Rails inicializada e testada.
- [ ] PostgreSQL e pgvector configurados.
- [ ] Catálogo de cartas Crypt e Library importado.
- [ ] Fontes e procedência preservadas.
- [ ] Integração VEKN/KRCG funcional.
- [ ] TWDA importado.
- [ ] Documentos de regras e rulings indexados.
- [ ] Embeddings gerados.
- [ ] Busca lexical implementada.
- [ ] Busca vetorial implementada.
- [ ] Busca híbrida implementada.
- [ ] RAG com referências funcionais.
- [ ] Deck Builder funcional.
- [ ] Deck Validator funcional.
- [ ] Deck Generator funcional.
- [ ] Deck Optimizer funcional.
- [ ] Simulador probabilístico básico funcional.
- [ ] Agentes especializados integrados ao orquestrador.
- [ ] Avaliações automatizadas implementadas.
- [ ] Testes de regressão executáveis.
- [ ] Documentação técnica atualizada.

Definição final: o produto deverá ser capaz de receber uma estratégia ou um deck existente, recuperar informações relevantes de fontes confiáveis, analisar Crypt e Library, construir ou propor melhorias, validar as regras aplicáveis e explicar suas decisões com evidências rastreáveis.

O resultado não será apenas um chatbot sobre VtES, mas uma plataforma de inteligência e assistência estratégica para construção e otimização de decks.
