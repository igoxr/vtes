# I1 sources-provenance Specification

**Status:** P1–P13 respondidas pelo dono (`## Answers`). Aguarda a aprovação explícita da spec; nenhuma fatia começa antes disso.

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
| P14 Adição direta de carta retirada a um deck (pela página da carta) | Recusada; só coleção, importação e cópia aceitam (SRC-25) | A resposta P5 não cita a adição direta | n |
| P15 Timeout de regex de sinal na gravação de deck (#29) | Gravar o deck sem o casamento desse sinal e registrar no log (SRC-26) | A resposta P7 cobre só a importação | n |

**Open questions:** P14 e P15, perguntadas junto com a aprovação.

## Answers`). Aguarda a aprovação explícita da spec; nenhuma fatia começa antes disso.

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

Padrões provisórios: a opção A recomendada de cada pergunta (`msg_fc0edeab6f9e`). Nenhum foi respondido pelo dono.

| Assumption / decision | Chosen default | Rationale | Confirmed? |
| --- | --- | --- | --- |
| P1 VDB | Só link para vdb.im (SRC-14); SRC-13 não se aplica | Sem permissão expressa; os decks TWD já vêm da TWDA | n |
| P2 Limite do SRC-15 | Recusar se perder mais de 1% dos decks | Tolera correção pontual na fonte | n |
| P3 Guarda das cartas | Recusar ZIP ou `vtes.json` que perca mais de 1% das cartas | Arquivo parcial retiraria cartas em massa | n |
| P4 Ruling ou tradução ausente | Retirar, mantendo o histórico | Mesma regra das cartas | n |
| P5 Carta retirada em coleção e deck | Coleção e importação/cópia aceitam, com marca de retirada | Posse física continua | n |
| P6 Precon ausente | Continua apagado | Derivado do CSV (AD-046) | n |
| P7 Timeout de regex de sinal (#29) | Isolar o sinal e registrar aviso | Um sinal ruim não derruba a importação | n |
| P8 Imagens de cartas novas | A sincronização copia as que faltam; falha vira aviso | Evita carta sem imagem | n |
| P9 Frequência | Diária, de madrugada | Fontes mudam pouco | n |
| P10 Catálogo mudou e `twda.json` não | Reimportar a TWDA na mesma execução | Senão linhas ficam sem vínculo | n |
| P11 F10 `card-rulings` | Sai do ROADMAP | Coberta por SRC-07 | n |
| P12 Página da carta | Mostra rulings com fonte e nível; traduções só armazenadas | UI em pt-BR, sem tradução pt na fonte | n |
| P13 Bug #34 | Entra como fatia (SRC-24) | Pequeno e já no milestone | n |

**Open questions:** P1–P13, aguardando o dono.

## Answers

Resposta literal do dono em 2026-12-26 (item 65) às 13 perguntas de `msg_fc0edeab6f9e`, cada uma com a opção A abaixo: "Aceito todas as A"

- P1 VDB sem termos de uso (A: só link para vdb.im, nenhum dado de deck armazenado): "Aceito todas as A" - criteria SRC-14; SRC-13 não se aplica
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

Respostas já dadas na spec guarda-chuva:

- Q9 O que fazer com o VDB: "B: verificar termos na I1 e importar decks públicos" - criteria SRC-13, SRC-14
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

14. **SRC-25** IF a user adds a retired card directly to a deck THEN the system SHALL refuse it with a message saying the card is retired.
15. **SRC-27** WHEN a precon is absent from a new VEKN import THEN the system SHALL delete it.

**Independent Test**: Importar o ZIP, alterar um texto e remover uma carta, reimportar e conferir versões, retirada e busca.

### P1: Sincronização agendada ⭐ MVP

**User Story**: Como operador, quero que as fontes se atualizem sozinhas sem risco aos dados publicados.

**Acceptance Criteria**:

1. **SRC-10** WHEN the scheduled synchronization runs THEN the system SHALL download the VEKN card ZIP and the KRCG `vtes.json` and `twda.json` within the configured timeout, and SHALL import a file only when its content hash differs from the last imported one, except as SRC-20 states.
2. **SRC-11** IF a scheduled download fails, times out or yields an invalid file THEN the system SHALL record the failed run and leave the published data and its history unchanged.
3. **SRC-12** WHILE the application runs in the `development` or `test` environment the system SHALL keep the scheduled synchronization disabled, and tests SHALL use a fake downloader with no network access.
4. **SRC-15** IF a downloaded or uploaded `twda.json` holds fewer decks than the published TWDA by more than 1% THEN the system SHALL reject the import, record the failed run with both deck counts, and leave the published decks unchanged.
5. **SRC-20** WHEN a synchronization changes the card catalog THEN the system SHALL reimport the current `twda.json` in the same run even if its hash is unchanged.
6. **SRC-21** WHEN a synchronization adds cards without a local image THEN the system SHALL copy the missing images and SHALL record each failed copy as a warning without failing the run.
7. **SRC-22** The system SHALL schedule the synchronization once a day, in the early morning, in production only.
8. **SRC-23** IF a signal pattern times out on a card during an import THEN the system SHALL finish the import without that signal's match and SHALL record a warning naming the signal.

9. **SRC-26** IF a signal pattern times out while a deck is saved THEN the system SHALL save the deck without that signal's match and SHALL log the signal name.

**Independent Test**: Rodar o job com o downloader falso: hash igual, hash novo, falha, arquivo parcial.

### P2: VDB

**Acceptance Criteria**:

1. **SRC-13** WHERE the VDB terms of use, verified in I1, permit it the system SHALL import public VDB tournament decks as level L3 sources with attribution.
2. **SRC-14** IF the VDB terms do not permit the import THEN the system SHALL show only links to the card or deck page on vdb.im and SHALL store no VDB deck data.

SP-2 não achou permissão: pela resposta P1 só o SRC-14 é construído, e o SRC-13 não se aplica.

### P3: Bug herdado (#34)

**Acceptance Criteria**:

1. **SRC-24** IF a strategy admin form receives an integer outside the 4-byte range THEN the system SHALL answer 422 with a field error, writing nothing and recording no audit entry.
