# I1 sources-provenance Specification

**Status:** Aprovada. P1–P17 respondidas pelo dono (`## Answers`).

**Approved**: 2026-12-26 - user: "Q1 a Q9 A, Q10 aprovo"

Spec da fase I1 da guarda-chuva `.specs/features/vtes-intelligence/spec.md`. SRC-01..SRC-15 mantêm os IDs de lá; SRC-16 em diante nascem aqui.

## Problem Statement

O catálogo e a TWDA são importados à mão e sem procedência. A importação apaga o que saiu da fonte e sobrescreve o texto anterior. A I1 registra fonte e versão de cada item, retira em vez de apagar, traz rulings da KRCG e sincroniza as fontes por agendamento.

## Goals

- [ ] Todo item importado tem fonte, nível L1–L3, hash, data, idioma e versão.
- [ ] Nenhuma importação apaga carta, impressão, texto ou ruling já publicado.
- [ ] As fontes VEKN e KRCG se atualizam sozinhas em produção, mantendo os dados quando falham.

## Out of Scope

| Feature | Reason |
| --- | --- |
| Fontes comunitárias (L4, L5) | Q10 da guarda-chuva |
| Banlist e rulesets versionados | I2 |
| Documentos oficiais (rulebook, regras de torneio) e embeddings | I4 |
| Testes de navegador | AD-014 |
| Importar decks públicos do VDB (antigo SRC-13) | SP-2 sem permissão; respostas P1 e Q8 |
| Push, MR, merge, deploy | Exigem autorização do dono por operação |

## Must never

| # | Must never | Criterion |
| --- | --- | --- |
| N5 | Uma reimportação ou sincronização apagar a versão anterior de um texto ou ruling | SRC-03, SRC-04, SRC-11, SRC-15, SRC-16, SRC-17 |

## External behavior

| Behavior relied on | Verified by | Evidence |
| --- | --- | --- |
| A VEKN serve o ZIP de cartas por HTTPS sem autenticação (SP-1) | sandbox | 2026-12-26: GET de `https://www.vekn.net/images/stories/downloads/vtescsv_utf8.zip` respondeu 200, 334.112 B, `Last-Modified` 2026-11-05, SHA-256 `940cd736ad8fe9d6490e1e9f4a735929d62ecba63f9757c4fe0869919270a520`; `Catalog::Archive.read` leu os 4 CSVs sem erro nem aviso |
| A KRCG serve `twda.json` por HTTPS sem autenticação | sandbox | 2026-12-26: HEAD 200, `application/json`, 30.760.358 B |
| O `vtes.json` da KRCG traz rulings e traduções `fr`/`es` por carta, com `id` igual ao ID VEKN | sandbox | 2026-12-15, spec guarda-chuva |
| O VDB não publica termos de uso dos dados (SP-2) | sandbox | 2026-12-26: `LICENSE` MIT cobre o código; `About.jsx`, `Documentation.jsx`, README e `robots.txt` não autorizam nem proíbem terceiros importarem decks; o README e o About creditam a TWDA |

## Assumptions & Open Questions

| Assumption / decision | Chosen default | Rationale | Confirmed? |
| --- | --- | --- | --- |
| P14 Adição direta de carta retirada a um deck (pela página da carta) | Aceitar, com marca de retirada (SRC-25) | Resposta P14 B do dono | y |
| P15 Timeout de regex de sinal na gravação de deck (#29) | Recusar a gravação do deck com erro (SRC-26) | Resposta P15 B do dono | y |
| P16 Registro da recusa do SRC-26 | Logar o nome do sinal | Resposta P16 A do dono | y |
| P17 Botões "classificar" (deck do usuário e deck da TWDA) com timeout | Erro na tela e classificação anterior mantida (SRC-26) | Resposta P17 A do dono | y |

**Open questions:** none.

## Answers

Resposta literal do dono em 2026-12-26 (item 65) às 13 perguntas de `msg_fc0edeab6f9e`, cada uma com a opção A abaixo: "Aceito todas as A"

- P1 VDB sem termos de uso (A: só link para vdb.im, nenhum dado de deck armazenado): "Aceito todas as A" - criteria SRC-14
- P2 Limite do `twda.json` (A: recusar perda de mais de 1% dos decks): "Aceito todas as A" - criteria SRC-15
- P3 Guarda do ZIP e do `vtes.json` (A: recusar se sumirem mais de 1% das cartas): "Aceito todas as A" - criteria SRC-17
- P4 Ruling ou tradução ausente (A: retirar, mantendo o histórico): "Aceito todas as A" - criteria SRC-16
- P5 Carta retirada (A: entra na coleção e por importação/cópia, marcada; some de busca, sugestões e geração): "Aceito todas as A" - criteria SRC-09, SRC-18
- P6 Precon ausente (A: continua apagado): "Aceito todas as A" - criteria SRC-27; AD-046
- P7 Issue #29 (A: isola o sinal, importação conclui com aviso): "Aceito todas as A" - criteria SRC-23
- P8 Imagens (A: a sincronização copia as que faltam; falha vira aviso): "Aceito todas as A" - criteria SRC-21
- P9 Frequência (A: diária, de madrugada): "Aceito todas as A" - criteria SRC-22
- P10 Catálogo mudou e `twda.json` não (A: reimportar a TWDA na mesma execução): "Aceito todas as A" - criteria SRC-20
- P11 F10 `card-rulings` (A: sai do ROADMAP): "Aceito todas as A" - criteria SRC-07, SRC-19
- P12 Página da carta (A: rulings com fonte e nível; traduções só armazenadas): "Aceito todas as A" - criteria SRC-19, SRC-07
- P13 Bug #34 (A: entra como fatia na I1): "Aceito todas as A" - criteria SRC-24

Resposta literal do dono em 2026-12-27 a P14 e P15, perguntadas depois: "P14. B, P15. B"

- P14 Adição direta de carta retirada pela página da carta (B: aceitar com marca de retirada): "P14. B, P15. B" - criteria SRC-25
- P15 Timeout de regex de sinal na gravação de deck (B: recusar a gravação do deck com erro): "P14. B, P15. B" - criteria SRC-26

Resposta literal do dono em 2026-12-26 (item 65) a P16, P17 e à aprovação: "P16 A, P17 A e aprovo a spec"

- P16 Log na recusa do SRC-26 (A: logar o nome do sinal): "P16 A, P17 A e aprovo a spec" - criteria SRC-26
- P17 Botões "classificar" com timeout (A: erro e classificação anterior mantida): "P16 A, P17 A e aprovo a spec" - criteria SRC-26

Resposta literal do dono em 2026-12-26 (item 65) às perguntas Q1–Q10 de `msg_fce5a7100a56`: "Q1 a Q9 A, Q10 aprovo"

- Q1 Impressão retirada de carta ativa (A: aparece marcada, entra na coleção e no CSV, fora dos filtros de set e impressão; em nome repetido a ativa vence): "Q1 a Q9 A, Q10 aprovo" - criteria SRC-04, SRC-18
- Q2 Deck com carta retirada (A: legalidade e estratégia não mudam): "Q1 a Q9 A, Q10 aprovo" - criteria SRC-09
- Q3 Marca "Retirada" (A: deck, coleção, prévias de importação e página da carta; listas TWDA e precon sem marca): "Q1 a Q9 A, Q10 aprovo" - criteria SRC-18, SRC-25
- Q4 Tela admin de importações (A: todas as execuções com fonte e origem; "Sistema" sem usuário): "Q1 a Q9 A, Q10 aprovo" - criteria SRC-06
- Q5 Catálogo mudou (A: reimportar também o `vtes.json`): "Q1 a Q9 A, Q10 aprovo" - criteria SRC-20
- Q6 Referências de ruling (A: links externos): "Q1 a Q9 A, Q10 aprovo" - criteria SRC-19
- Q7 Licença e atribuição (A: "Dark Pack (Paradox Interactive)" com o aviso Paradox; KRCG com "Compilação: KRCG (static.krcg.org)" e "termos da compilação não verificados"): "Q1 a Q9 A, Q10 aprovo" - criteria SRC-01
- Q8 SRC-13 (A: mover para Out of Scope): "Q1 a Q9 A, Q10 aprovo" - criteria SRC-14
- Q9 Reescrever os 8 testes de poda de `test/models/catalog/importer_test.rb` (A: autorizar): "Q1 a Q9 A, Q10 aprovo" - criteria SRC-04
- Q10 Tasks S1–S8, limites de 1% em 1.0 no ambiente de teste e AD-062 (aprovo): "Q1 a Q9 A, Q10 aprovo" - criteria SRC-15, SRC-17, SRC-21

Respostas já dadas na spec guarda-chuva:

- Q9 O que fazer com o VDB: "B: verificar termos na I1 e importar decks públicos" - criteria SRC-14
- Q11 Histórico e sincronização das fontes: "B: A + sincronização agendada por rede" - criteria SRC-03, SRC-04, SRC-09, SRC-10, SRC-11, SRC-12
- R3 Sincronização do `twda.json` com arquivo parcial: "A: recusar arquivo com menos decks (Recomendada)" - criteria SRC-15

## User Stories

### P1: Procedência e histórico ⭐ MVP

**User Story**: Como dono da plataforma, quero saber de onde veio cada item e o que mudou, para confiar no catálogo.

**Acceptance Criteria**:

1. **SRC-01** The system SHALL register each source with name, URL, source type, reliability level from L1 to L5, license and attribution.
2. **SRC-02** WHEN an item is imported THEN the system SHALL store its source, external identifier, content hash, collection date, language and version.
3. **SRC-03** WHEN a reimport brings a changed text or ruling for a card THEN the system SHALL keep the previous version and mark the new one as current.
4. **SRC-04** IF a card or printing present in the catalog is absent from a new import THEN the system SHALL mark it as retired and SHALL keep it, its printing segments and all its versions.
5. **SRC-05** WHEN a reimport brings an item whose content hash equals the current version THEN the system SHALL create no new version.
6. **SRC-06** WHEN an import run ends THEN the system SHALL persist who started it, when, the source, the status, the counts and the messages.
7. **SRC-07** WHEN the operator imports the KRCG `vtes.json` THEN the system SHALL attach its rulings and translations to the cards matched by VEKN identifier, recorded at level L2.
8. **SRC-08** IF an import file fails validation THEN the system SHALL reject the whole run and leave the published data unchanged.
9. **SRC-09** WHILE a card is retired the system SHALL exclude it from card search results, suggestion candidates and generated decks, and SHALL keep showing it in the decks, collections and TWDA lists that already hold it.
10. **SRC-16** IF a ruling or translation present in the system is absent from a new `vtes.json` import THEN the system SHALL retire it and keep its versions.
11. **SRC-17** IF an imported VEKN ZIP or `vtes.json` lacks more than 1% of the non-retired cards THEN the system SHALL reject the run, record both card counts and leave the published data unchanged.
12. **SRC-18** WHEN a user adds a retired card to a collection, or imports or copies a list that holds it, THEN the system SHALL accept it and show it marked as retired.
13. **SRC-19** WHEN a card page shows a card with current rulings THEN the system SHALL list each ruling with its source and reliability level.

14. **SRC-25** WHEN a user adds a retired card directly to a deck from its card page THEN the system SHALL accept it and show it marked as retired in the deck.
15. **SRC-27** WHEN a precon is absent from a new VEKN import THEN the system SHALL delete it.

**Independent Test**: Importar o ZIP, alterar um texto e remover uma carta, reimportar e conferir versões, retirada e busca.

### P1: Sincronização agendada ⭐ MVP

**User Story**: Como operador, quero que as fontes se atualizem sozinhas sem risco aos dados publicados.

**Acceptance Criteria**:

1. **SRC-10** WHEN the scheduled synchronization runs THEN the system SHALL download the VEKN card ZIP and the KRCG `vtes.json` and `twda.json` within the configured timeout, and SHALL import a file only when its content hash differs from the last imported one, except as SRC-20 states.
2. **SRC-11** IF a scheduled download fails, times out or yields an invalid file THEN the system SHALL record the failed run and leave the published data and its history unchanged.
3. **SRC-12** WHILE the application runs in the `development` or `test` environment the system SHALL keep the scheduled synchronization disabled, and tests SHALL use a fake downloader with no network access.
4. **SRC-15** IF a downloaded or uploaded `twda.json` holds fewer decks than the published TWDA by more than 1% THEN the system SHALL reject the import, record the failed run with both deck counts, and leave the published decks unchanged.
5. **SRC-20** WHEN a synchronization changes the card catalog THEN the system SHALL reimport the current `twda.json` and `vtes.json` in the same run even if their hashes are unchanged.
6. **SRC-21** WHEN a synchronization adds cards without a local image THEN the system SHALL copy the missing images and SHALL record each failed copy as a warning without failing the run.
7. **SRC-22** The system SHALL schedule the synchronization once a day, in the early morning, in production only.
8. **SRC-23** IF a signal pattern times out on a card during a TWDA import, manual or scheduled, THEN the system SHALL finish the import without that signal's match and SHALL record a warning naming the signal.

9. **SRC-26** IF a signal pattern times out while a user deck is written (card added, quantity changed, card removed, text list imported, TWDA deck copied or classification requested) THEN the system SHALL refuse the write with an error message, SHALL leave the stored decks, lines and classification unchanged, and SHALL log the signal name; the TWDA deck classify button SHALL behave the same way.

**Independent Test**: Rodar o job com o downloader falso: hash igual, hash novo, falha, arquivo parcial.

### P2: VDB

**Acceptance Criteria**:

1. **SRC-14** IF the VDB terms do not permit the import THEN the system SHALL show only links to the card or deck page on vdb.im and SHALL store no VDB deck data.

SP-2 não achou permissão: só o SRC-14 é construído. O SRC-13 saiu para Out of Scope (resposta Q8).

### P3: Bug herdado (#34)

**Acceptance Criteria**:

1. **SRC-24** IF a strategy admin form receives an integer outside the 4-byte range THEN the system SHALL answer 422 with a field error, writing nothing and recording no audit entry.
