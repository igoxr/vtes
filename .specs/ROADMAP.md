# Roadmap — Plataforma VTES

## Visão

Plataforma para jogadores de Vampire: The Eternal Struggle, na linha do VDB e do
vtesdecks: catálogo de cartas, coleção pessoal e deckbuilder. O diferencial é um
**deckbuilder inteligente** que sugere cartas por sinergia e por uso em decks
vencedores de torneio (TWDA), ajustado ao estilo de cada jogador.

Futuramente: jogos online com motor de regras e estatísticas no estilo dotabuff.

## Fontes de dados

| Dado | Fonte | Papel |
| ---- | ----- | ----- |
| Cartas, expansões, impressões | CSV oficial VEKN (`vtescsv_utf8.zip`) | Fonte canônica do catálogo |
| Decks vencedores de torneio | TWDA via KRCG (`static.krcg.org/data/twda.json`) | Base de sinergia e popularidade |
| Regras | Rulebook V5 1.1 (out/2023) | Validação de deck e, no futuro, motor |
| Rulings e traduções por carta | KRCG `static.krcg.org/data/vtes.json` | Fonte L2 da I1 (só `fr` e `es`) |
| Documentos oficiais | Rulebook, Tournament Rules e Judges' Guide da VEKN | Fonte L1 da base de conhecimento (I4) |
| Decks públicos de torneio | VDB (`vdb.im`) | Fonte L3 só se os termos permitirem (I1, AD-041); senão, só links |

## Fases

Cada fase é uma feature com spec própria em `.specs/features/<feature>/`,
especificada só quando chegar a vez dela.

| # | Feature | Entrega | Depende de |
| - | ------- | ------- | ---------- |
| F0 | `foundation` | Troca SQLite → PostgreSQL, contas de usuário (cadastro/login), suíte de testes e CI | — |
| F1 | `card-catalog` | Importação do CSV VEKN; busca e filtros de cripta e biblioteca (nome, texto, clã, disciplina e nível, tipo, custos, capacidade, grupo, seita, título, traits, expansão); página da carta com impressões | F0 |
| F2 | `collection` | Coleção por impressão (quantidade, condição, idioma); importação/exportação | F1 |
| F3 | `deck-builder` | CRUD de decks; validação de legalidade (cripta ≥ 12, biblioteca 60–90, grupos consecutivos); estatísticas do deck; importação/exportação em texto; decks públicos; "tenho × falta" com a coleção | F1, F2 |
| F4 | `twda-ingest` | Importação da TWDA ligada ao catálogo; navegação e busca nos decks vencedores; arquétipos | F1 |
| F5 | `suggestions` | Sugestões por coocorrência e sinergia na TWDA, condicionadas ao deck em edição | F3, F4 |
| F6 | `player-style` | Perfil de estilo do jogador derivado dos seus decks; sugestões ponderadas por esse perfil | F5 |

### VtES Intelligence (I1–I8)

Proposta "VtES Intelligence — MVP 1.0", especificada como feature guarda-chuva em
`.specs/features/vtes-intelligence/` (spec aprovada em 2026-12-15, `design.md`,
`tasks.md`). Prefixo `I` para não colidir com F7–F9 (AD-039). Ordem sequencial
(Q1 = A, Q4 = B): B → C → I1 → … → I8, salvo autorização explícita de paralelismo.
Cada fase vira feature própria, com spec, design e tasks, quando chegar a vez dela,
e herda os IDs da spec guarda-chuva.

**Pré-requisitos (demandas próprias, AD-040):**

| Demanda | Entrega | Libera |
| ------- | ------- | ------ |
| B | Tela administrativa de importação da TWDA: papel admin, upload, execução em segundo plano e histórico (UA-Q7–UA-Q9) | I1 (registro de execuções e papel admin) e I5 (telas admin) |
| C | Categoria de estratégia somada ao arquétipo TWDA (UA-Q10–UA-Q13) | I6 (DIQ-08) e I7 (META-02) |

| # | Feature | Entrega | Depende de | Critério de aceite da fase |
| - | ------- | ------- | ---------- | -------------------------- |
| I1 | `sources-provenance` | Fontes L1–L5; procedência e versões de texto e ruling; retirada em vez de poda (AD-036); guarda de encolhimento da TWDA; rulings e traduções da KRCG; sincronização agendada (AD-035); VDB conforme os termos (AD-041) | B, F1, F4 | Duas versões preservadas; carta removida fica retirada; reimportação idêntica não cria versão; download com hash igual não importa; falha de download mantém os dados; `twda.json` com encolhimento acima do limite recusado sem podar (SRC-15); decisão do VDB registrada; `bin/ci` verde |
| I2 | `formats-rulesets` | Formatos, rulesets versionados e banlist; validação com erros, avisos e versão do ruleset; formato no deck | F3, I1 | 100% dos casos de referência corretos; nenhuma constante de formato no validador |
| I3 | `deck-simulator` | Monte Carlo com seed, valor hipergeométrico exato, comparação de versões, capacidade da cripta | F3 | Mesma seed, mesmo resultado; estimativa dentro da tolerância da spec da I3 |
| I4 | `knowledge-base` | PostgreSQL com pgvector e Ollama em Docker (AD-034), reimportação nesse banco, embeddings, ingestão dos documentos oficiais, busca textual, vetorial e híbrida (RRF), golden set de recuperação no `bin/ci` | I1 | `db:prepare` habilita `vector`; Recall@K, MRR e NDCG relatados por categoria, sem bloquear (Q14) |
| I5 | `rules-assistant` | Adaptadores de LLM, Ollama padrão sem credencial, credencial própria cifrada, telas admin de provedores e modelos (AD-038, AD-042), orquestrador com Rules Specialist e Card Researcher, respostas citadas, limite diário de 30 perguntas, log de 90 dias | B, I4 | Respostas do golden set com citação; recusa sem evidência; credencial nunca em log nem em tela; telas admin só para admin; limite diário funcionando. Pode ser dividida em duas features na spec da I5 |
| I6 | `deck-intelligence` | Análise, versões e comparação de deck, otimizador e gerador com validador obrigatório, agentes de deck | C, I2, I5 | Deck gerado só é "válido" pelo validador; nenhuma carta fora do catálogo; substituição aceita gera versão e revalida |
| I7 | `meta-analysis` | Frequência de cartas por período, arquétipos e categorias de estratégia por ano, agente Meta Analyst | F4, C, I6 | Estatísticas conferidas contra a TWDA de fixture, com fonte e aviso de viés dos vencedores |
| I8 | `evaluation-hardening` | Golden set completo (~60 perguntas revisadas pelo usuário), juiz de fundamentação, P95 por etapa, custo por provedor, comparação com a execução anterior | I5, I6, I7 | Métricas documentadas, regressões listadas, definição de pronto da proposta conferida |

Spikes de entrada (sem instalação global): I1 roda SP-1 (ZIP VEKN) e SP-2 (termos
do VDB); I4 roda SP-3 (documentos oficiais), SP-4 (embeddings Ollama) e SP-7
(pgvector em Docker); I5 roda SP-5 (chat Ollama) e SP-6 (API Anthropic). Detalhe
em `vtes-intelligence/design.md`.

```mermaid
flowchart LR
  B[Demanda B] --> I1
  B --> I5
  C[Demanda C] --> I6
  C --> I7
  F1 --> I1
  F4 --> I1
  F3 --> I2
  I1 --> I2
  F3 --> I3
  I1 --> I4
  I4 --> I5
  I2 --> I6
  I5 --> I6
  I6 --> I7
  I5 --> I8
  I6 --> I8
  I7 --> I8
```

**Fora do escopo do VtES Intelligence:** simulador de partidas e resolução de
interações (segue em F9), predição de resultados e de taxa de vitória, LLM
próprio, agentes autônomos sem supervisão, bancos além do PostgreSQL, vídeo,
fontes comunitárias (Q10), API JSON e TUI (Q2), estatísticas de partidas (F7) e
jogo online (F8).

### Futuro (fora do escopo atual)

| # | Feature | Observação |
| - | ------- | ---------- |
| F7 | `stats` | Estatísticas estilo dotabuff; depende de uma fonte de resultados de partidas |
| F8 | `online-play` | Lobby, mesa e partidas em tempo real |
| F9 | `rules-engine` | Motor que aplica as regras do rulebook e o texto das cartas |
| F10 | `card-rulings` | Importar e apresentar rulings por carta (fonte e modelo a definir) |
| F11 | `card-attribute-icons` | Ícones para Tipo, Seita, Título, Capacidade e Caminho na página da carta (mapeamento a confirmar; o DESIGN.md proíbe ícones sem significado verificado) |

O modelo de mesa (Game, GamePlayer, GameCard, GameEvent) levantado na análise do
rulebook fica reservado para F8/F9.
