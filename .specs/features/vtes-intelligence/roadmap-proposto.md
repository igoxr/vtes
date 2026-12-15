# Roadmap proposto — VtES Intelligence

**Status:** ordem decidida pelo usuário (Q1 = A, determinístico primeiro; Q4 = B, demandas B e C antes). Ainda não foi aplicado ao `.specs/ROADMAP.md`. O Lote 6 (Q18–Q21) foi respondido e ampliou a I5 com as telas admin de provedores e modelos (Q19).
**Fonte:** `proposta.md` §9, cruzada com `gap-map.md`. Os IDs citados estão em `spec.md`.

## Por que não F7+

O `ROADMAP.md` já reserva F7 `stats`, F8 `online-play` e F9 `rules-engine`, e a AD-003 ("até F7") e a AD-006 ("F9") apontam para elas. As fases novas usam o prefixo `I` (A-01, AD-039).

## Equivalência com as 7 fases da proposta

| Fase da proposta | Situação | Onde fica |
| --- | --- | --- |
| 1 Fundação | Quase toda entregue por F0 | O resto (pgvector, adaptadores, jobs) vai para I4 e I5 |
| 2 Ingestão de dados | Cartas e TWDA entregues por F1 e F4 | O delta é a I1 |
| 3 Knowledge Engine | Nova | I4 (recuperação) e I5 (respostas) |
| 4 Deck Builder | Entregue por F3 | O delta é a I2; as versões de deck ficam na I6 |
| 5 Deck Intelligence | Nova, sobre F5/F6 | I6 |
| 6 Simulador e meta | Nova | I3 e I7 |
| 7 Avaliação | Nova | Contínua a partir da I4, fechada na I8 |

## Pré-requisitos externos (Q4 = B, AD-040)

| Demanda | Entrega | Spec | Critério de entrada que satisfaz |
| --- | --- | --- | --- |
| **B** | Tela administrativa de importação da TWDA: papel admin, upload seguro, execução em segundo plano e histórico de execuções | Própria, com UA-Q7–UA-Q9 (`usability-adjustments/context.md`) | A I1 só começa com o papel admin e o registro de execuções de B em `main`. |
| **C** | Categoria de estratégia somada ao arquétipo TWDA | Própria, com UA-Q10–UA-Q13 | A I6 só começa com a categoria de estratégia de C em `main` (DIQ-08). |

## Fases

Ordem: B → C → I1 → I2 → I3 → I4 → I5 → I6 → I7 → I8, sequencial, salvo autorização explícita de paralelismo. Cada fase ganha spec própria quando chegar a vez dela e herda os IDs de `vtes-intelligence/spec.md`.

| # | Feature | Entrega | Depende de | Fecha | Critério de aceite da fase |
| - | ------- | ------- | ---------- | ----- | -------------------------- |
| I1 | `sources-provenance` | Fontes L1–L5 com licença e atribuição; metadados de procedência; versões de texto e ruling; retirada em vez de poda (AD-036); rulings e traduções da KRCG `vtes.json` (só `fr` e `es` existem); sincronização agendada por rede (AD-035); verificação dos termos do VDB e importação condicional (AD-041). | B, F1, F4 | SRC-01..14 | Duas versões preservadas, carta removida fica retirada, reimportação idêntica não cria versão, download falso com hash igual não importa e falha de download mantém os dados. Termos do VDB registrados com a decisão. `bin/ci` verde. |
| I2 | `formats-rulesets` | Formatos e rulesets versionados; banlist; `Deck::Legality` lendo o ruleset; erros e avisos separados; versão do ruleset no resultado; formato no deck. | F3, I1 | FMT-01..07 | 100% dos casos de referência de validação corretos; nenhuma constante de formato no validador. |
| I3 | `deck-simulator` | Monte Carlo com seed, valor hipergeométrico exato, comparação de versões, distribuição de capacidade da cripta. | F3 | SIM-01..06 | Resultados idênticos com a mesma seed; estimativa perto do valor exato (tolerância definida na spec da I3). |
| I4 | `knowledge-base` | PostgreSQL com pgvector em Docker (AD-034) e Ollama no mesmo compose; reimportação de catálogo e TWDA nesse banco; adaptador de embeddings Ollama e falso; ingestão dos documentos oficiais; FTS; busca vetorial; RRF; golden set de recuperação; avaliação de recuperação no `bin/ci`. | I1 | KNW-01..09, EVAL-01, EVAL-02, EVAL-04, VIN-01, VIN-02, VIN-05, LLM-06 | **Entrada:** spike de conexão Rails ↔ banco Docker (porta ou socket, `config/database.yml`), porque o TCP em `localhost:5432` trava no sandbox. **Aceite:** `db:prepare` habilita `vector`; relatório de Recall@K, MRR e NDCG por categoria; metas relatadas sem bloquear (Q14). |
| I5 | `rules-assistant` | Registro de adaptadores no padrão copa26; Ollama como LLM padrão sem credencial (modelo multilíngue de 7–8B em CPU, Q20); credencial própria opcional (Anthropic, OpenAI-compatível) cifrada, com erro e sem fallback silencioso quando falha (Q21); **telas admin de provedores e modelos no padrão copa26** (CRUD, ativar/desativar, preço por milhão de tokens, só admin, sem exibir credenciais; Q19, AD-042); orquestrador com classificação de intenção e limite de chamadas; Rules Specialist e Card Researcher; respostas citadas; proteção contra prompt injection; log de interações (90 dias); limite diário de 30 perguntas por usuário, sem teto mensal (Q18); página Web. | B (papel admin), I4 | RAG-01..09, LLM-01..10, VIN-03, VIN-04, VIN-06, VIN-07, EVAL-03 | Perguntas do golden set respondidas com citação pelo Ollama; recusa sem evidência; credencial nunca aparece em log nem em tela; não admin recebe "Acesso restrito." nas telas de provedor e modelo; só modelos ativos de provedores ativos aparecem ao usuário; limite diário funcionando; `eval:run` relatado. **Tamanho:** a I5 cresceu com a Q19 e pode precisar ser dividida em duas features (assistente e administração de LLM), decisão tomada na spec da I5. |
| I6 | `deck-intelligence` | Analisador (categorias da Library, categoria de estratégia de C); versões de deck e comparação; Optimizer (reaproveita `Deck::Suggestions` e `User::StyleProfile`); Generator; agentes Deck Builder, Deck Optimizer, Archetype Analyst e Combo Analyst. | C, I2, I5 | DIQ-01..08 | Todo deck gerado passa pelo validador antes de ser rotulado válido; nenhuma carta fora do catálogo; substituição aceita gera versão e revalida. |
| I7 | `meta-analysis` | Frequência de cartas por período; comparação de arquétipos e categorias de estratégia por ano; relatórios de torneio; agente Meta Analyst. | F4, C, I6 | META-01..03 | Estatísticas conferidas contra a TWDA de fixture, com fonte e aviso de viés dos vencedores. |
| I8 | `evaluation-hardening` | Golden set completo (cerca de 60 perguntas redigidas pelo agente e revisadas pelo usuário); fundamentação com juiz; latência P95 por etapa; custo por provedor; comparação com a execução anterior. | I5, I6, I7 | EVAL-03, EVAL-05 | Métricas documentadas, regressões listadas e definição de pronto do §14 conferida item a item. |

## Dependências

```mermaid
flowchart LR
  B[Demanda B] --> I1
  C[Demanda C] --> I6
  F1[F1 card-catalog] --> I1
  F4[F4 twda-ingest] --> I1
  F3[F3 deck-builder] --> I2
  I1 --> I2
  F3 --> I3
  I1 --> I4
  I4 --> I5
  I2 --> I6
  I5 --> I6
  I6 --> I7
  C --> I7
  I5 --> I8
  I6 --> I8
  I7 --> I8
```

## Riscos registrados

- **pgvector em Docker (AD-034):** o TCP em `localhost:5432` trava no sandbox, e o catálogo e a TWDA precisam ser reimportados no banco novo. É um spike de entrada da I4.
- **Ollama em CPU (Q20):** respostas lentas podem estourar o timeout. Medir na I5.
- **Escopo da I5 (Q19):** as telas admin de provedores e modelos somam-se ao assistente. A I5 pode passar do tamanho de uma janela de execução e ser dividida em duas features.
- **Sem teto de custo (Q18):** o gasto com credencial própria é do usuário e o app não o limita. O log de chamadas registra o custo estimado pelo preço do modelo.
- **Sincronização por rede (AD-035):** depende da disponibilidade da VEKN e da KRCG. A falha é segura (SRC-11), mas os dados podem ficar defasados sem ninguém notar; o registro de execuções mostra isso.
- **Termos do VDB:** se não permitirem a importação, SRC-13 fica inativo e vale SRC-14.

## Fora de escopo do roadmap

- F7 `stats`, F8 `online-play` e F9 `rules-engine`, que continuam futuras.
- Simulador de partidas, predição de resultados, LLM próprio, agentes autônomos, bancos extras e vídeo (proposta §0.3).
- Fontes comunitárias (Q10 = A), API JSON e TUI (Q2 = A).
