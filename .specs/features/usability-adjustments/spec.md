# Usability Adjustments Specification

**Status:** Approved (2026-11-30, questionário dirigido), inclusive o envio automático sem teste em navegador.
- Escopo: demanda A (itens 1, 2, 5, 6, 7 e 8), conforme a Q1 = A de 2026-11-29.
- Decisões aplicadas: Q2–Q6, Q14–Q19 e Q20 (`context.md`, "Decisões do usuário").
- Os IDs USA-22..37 pertenciam às histórias movidas para as demandas B e C e ficam vagos de propósito.

## Problem Statement

Ao usar o app com o catálogo e a TWDA importados, o usuário encontrou seis atritos em F3, F4, F5 e F6:

- A preferência de estilo não é lembrada.
- A cópia de deck TWDA não deixa rastro de origem nem das cartas que faltaram.
- O par semente-candidata é único e fechado.
- O filtro de grupos legais começa desligado.
- Não há como ver só as cartas que o usuário tem.
- Um comentário inline numa lista colada derruba a linha (F3 G-04).

O objetivo é ajustar fluxo e interface sem reabrir as decisões ratificadas, inclusive AD-012, AD-013 e AD-014.

## Goals

- [ ] O painel de sugestões abre com o estilo salvo do usuário, grupos legais ligado e "só as que tenho" desligado.
- [ ] Toda cópia de deck TWDA criada depois desta feature tem registro de origem, e a listagem sinaliza as cartas não reconhecidas com as duas contagens.
- [ ] Cada sugestão mostra a carta-semente principal como link e permite abrir todos os demais pares.
- [ ] As três linhas com comentário inline da reprodução do G-04 resolvem a carta.

## Out of Scope

| Feature | Reason |
| ------- | ------ |
| Tela administrativa de importação da TWDA (item 3) | Q1 = A: demanda B. Ver Deferred Ideas em `context.md` (Q7–Q9 abertas lá). |
| Categoria de estratégia no arquétipo (item 4) | Q1 = A: demanda C. Ver Deferred Ideas em `context.md` (Q10–Q13 abertas lá). |
| Testes de sistema em navegador | AD-014 (decisão do usuário em 2026-11-29). |
| Ação "dispensar selo" | Q4 = A. |
| Recalcular a contagem de faltantes depois da cópia | Q4 = A: congelada. Recalcular também contraria a decisão 2. |
| Parâmetro de URL `style=` | Q2 = A: deixa de valer. |
| Registro de origem para cópias anteriores a esta feature | Não há dado de origem a recuperar; em desenvolvimento há 0 decks. |
| Copiar linhas TWDA não resolvidas para o deck | `deck_cards.card_id` é NOT NULL/RESTRICT (AD-010). |
| Comentário marcado por `//`, `*`, parênteses ou colchetes | Q19 = A corta só `\s+--`. Parênteses fazem parte de nomes do catálogo. |
| Alterar `STATE.md` ou specs de outras features | Fora da autorização desta fase. |
| Push, MR, merge ou deploy | Exigem autorização explícita separada. |

---

## Assumptions & Open Questions

| Assumption / decision | Chosen default | Rationale | Confirmed? |
| --------------------- | -------------- | --------- | ---------- |
| Divisão (Q1) | Só a demanda A nesta spec | Decisão do usuário em 2026-11-29 | y |
| Gravação do estilo (Q2) | Controle dedicado que grava ao mudar; `style=` ignorado | Decisão do usuário | y |
| Contagens (Q3) | Cartas distintas e cópias, ambas no tooltip | Decisão do usuário | y |
| Contagem congelada (Q4) | Congelada na cópia, sem dispensar | Decisão do usuário | y |
| Origem removida (Q5) | O registro sobrevive com nome e ID guardados; o selo continua | Decisão do usuário | y |
| Forma do selo (Q6) | Só ícone com tooltip, nome acessível e foco por teclado | Decisão do usuário (opção B). Risco aceito: o tooltip não aparece no toque | y |
| Semente, pares e quantidade (Q14–Q16) | Link em negrito; seção expansível no servidor; todos os pares | Decisão do usuário | y |
| Cripta ilegal com filtro (Q17) | Aviso em pt-BR | Decisão do usuário | y |
| "Só as que tenho" (Q18) | Checkbox novo, desligado, que mostra a coluna da coleção | Decisão do usuário | y |
| Comentário inline (Q19) | Cortar a partir de `\s+--` nas duas seções; atualizar a ajuda; documentar o limite | Decisão do usuário | y |
| Link para a origem (Q20) | O próprio ícone do selo é link para o deck TWDA de origem; sem origem, fica sem link, mas focável, com tooltip e nome acessível; sem linha "Copiado de" | Decisão do usuário (opção B) | y |
| "Ao mudar" no controle de estilo | O controle envia sozinho ao ser alterado (Stimulus) e tem um botão de envio de reserva sem JavaScript; a gravação é testada por integração | Sem teste em navegador (AD-014), o envio automático fica sem cobertura automatizada | n |
| Demais filtros ao gravar o estilo | O painel recarrega com os mesmos seção, filtros e página que estavam na tela | Trocar o estilo não deve desfazer os outros filtros | n |
| Usuários existentes e novos | Começam com estilo ligado | Decisão 1: "começando LIGADA" | n |
| "Cartas distintas" faltantes | Número de linhas TWDA não resolvidas; cada linha já é uma carta distinta por `UNIQUE (twda_deck_id, external_card_id)` (`schema.rb:272`) | Evita contar duas vezes | n |
| Texto do tooltip | "%{copies} cópias de %{cards} cartas não reconhecidas no catálogo", com singular e plural | As duas contagens da Q3 | n |
| Ícone do selo | Caractere "⚠" num elemento com `title`, `aria-label` com o mesmo texto e `tabindex="0"` | Q6 = B, mais nome acessível e foco | n |
| Quando o aviso da Q17 aparece | Com o filtro ligado, a cripta do deck já ilegal e a seção "Todas" ou "Cripta" | Na seção "Biblioteca", o filtro não afeta nada | n |
| Rótulo do resumo dos pares | "Ver outros pares (N)", com N = pares além do principal; sem seção quando N = 0 | Evita uma seção vazia | n |
| Resposta a deck alheio | 404, como hoje (`deck_suggestions_controller.rb:2-4`; `decks_controller.rb:49-53`) | Padrão do projeto | n |
| Frequência com "só as que tenho" | Denominador `base_total` inalterado; só o total e a paginação mudam | `suggestions.rb:43-45` | n |
| Grupos `ANY` com filtro ligado | Continuam passando | `suggestions.rb:130`; SUG-07 | n |

**Open questions:** none. Todas as perguntas da demanda A foram resolvidas; Q7–Q13 pertencem às demandas B e C.

---

## User Stories

### P1: Painel de sugestões com padrões úteis ⭐ MVP

**User Story**: Como dono de um deck, quero que o painel abra com meu estilo lembrado e só com cripta compatível, para não reconfigurar filtros a cada deck.

**Why P1**: Decisões 1, 6 e 7 do usuário; afetam toda abertura do painel.

**Acceptance Criteria**:

1. The system SHALL armazenar, por usuário, um valor booleano "priorizar meu estilo" que vale para todos os decks desse usuário (USA-01).
2. WHEN uma conta é criada, ou já existia antes desta feature, THEN the system SHALL tratar "priorizar meu estilo" como ligado até o usuário desligá-lo (USA-02).
3. WHEN o painel de sugestões é exibido THEN the system SHALL ponderar e marcar "Priorizar meu estilo" conforme o valor salvo do usuário (USA-03).
4. WHEN o dono altera o controle "Priorizar meu estilo" no painel THEN the system SHALL gravar o novo valor por uma requisição não-GET protegida por CSRF e reexibir o painel com o valor gravado (USA-04).
5. IF a URL do painel traz o parâmetro `style` THEN the system SHALL ignorá-lo e usar o valor salvo do usuário (USA-50).
6. WHEN o painel é reexibido após gravar o estilo THEN the system SHALL manter a seção, os filtros e a página que estavam aplicados (USA-51).
7. The system SHALL gerar os links de paginação do painel sem o parâmetro `style` (USA-52).
8. WHEN o painel de sugestões é aberto sem o parâmetro `legal_groups` THEN the system SHALL aplicar o filtro de grupos legais da cripta (USA-05).
9. WHEN o dono envia o filtro com `legal_groups=0` THEN the system SHALL listar as candidatas de cripta sem o filtro de grupos (USA-06).
10. IF o filtro de grupos legais está ligado, a seção é "Todas" ou "Cripta" e a cripta atual do deck já é ilegal THEN the system SHALL exibir o aviso em pt-BR "A cripta do deck já combina grupos ilegais; nenhuma carta de cripta com grupo passa neste filtro. Desmarque-o para ver todas." (USA-07).
11. WHEN o painel de sugestões é aberto sem o parâmetro do filtro "só as que tenho" THEN the system SHALL listar candidatas sem restringir pela coleção (USA-08).
12. WHERE o filtro "só as que tenho" está ligado, the system SHALL listar apenas candidatas das quais o dono possui pelo menos 1 cópia, em qualquer impressão, condição ou idioma (USA-09).
13. WHERE o filtro "só as que tenho" está ligado, the system SHALL manter suporte e frequência calculados sobre o mesmo `base_total` do painel sem o filtro (USA-10).
14. WHERE o filtro "só as que tenho" está ligado, the system SHALL exibir a coluna "Coleção" com as cópias possuídas, mesmo com o destaque de coleção desligado (USA-11).
15. The system SHALL oferecer "Somente cartas que tenho" como checkbox próprio, independente do destaque "Destacar cartas da minha coleção", que continua sem alterar resultados (SUG-08) (USA-53).

**Independent Test**:
- Integração em `deck_suggestions`. Abrir sem parâmetros: estilo e grupos aparecem marcados e "só as que tenho" desmarcado.
- Gravar o estilo desligado e abrir outro deck: o estilo está desmarcado e a ordem é a da F5.
- Abrir com `style=1`: o valor salvo continua valendo.
- Ligar "só as que tenho": só cartas da coleção, com a coluna "Coleção".

---

### P1: Cópia TWDA com origem e selo de cartas não reconhecidas ⭐ MVP

**User Story**: Como usuário, quero copiar um deck TWDA com todas as cartas reconhecidas e ver em "Meus decks" quais cópias ficaram incompletas e quantas cartas faltaram.

**Why P1**: É a decisão 2 do usuário. Hoje a cópia não deixa rastro (`schema.rb:191-199`).

**Acceptance Criteria**:

1. WHEN um usuário autenticado confirma a cópia de um deck TWDA THEN the system SHALL criar o deck privado com todas as linhas resolvidas, como no TWDA-22 (USA-12).
2. WHEN a cópia é criada THEN the system SHALL gravar, na mesma transação, um registro de origem que associa o deck novo ao deck TWDA de origem e guarda o `external_id` e o nome exibido do deck TWDA (USA-13).
3. WHEN o registro de origem é gravado THEN the system SHALL guardar nele o número de cartas distintas não reconhecidas (linhas sem `card_id`) e a soma das cópias dessas linhas, apurados no momento da cópia (USA-14).
4. The system SHALL manter as duas contagens do registro de origem inalteradas depois da cópia, mesmo se o deck, o catálogo ou a TWDA mudarem (USA-15).
5. WHEN a contagem de cartas não reconhecidas de um deck é maior que zero THEN the system SHALL exibir na listagem "Meus decks", nesse deck, o ícone de selo com tooltip em pt-BR que informa as cópias e as cartas não reconhecidas, com singular e plural (USA-16).
6. IF a contagem de cartas não reconhecidas é zero ou o deck não tem registro de origem THEN the system SHALL não exibir o selo (USA-17).
7. The system SHALL renderizar o selo como ícone sem texto visível, com nome acessível igual ao texto do tooltip e foco por teclado (USA-18).
8. IF o deck TWDA de origem deixa a fonte numa reimportação THEN the system SHALL manter o registro de origem com o nome, o `external_id` e as contagens guardados, anular só a referência ao deck TWDA e não derrubar a importação (USA-19).
9. IF a gravação do registro de origem falhar THEN the system SHALL desfazer a criação do deck e não deixar deck sem registro (USA-20).
10. The system SHALL exibir o selo e o registro de origem apenas ao dono do deck, como no restante de "Meus decks" (USA-21).
11. WHILE o deck TWDA de origem existe, the system SHALL renderizar o ícone do selo como link para esse deck; IF a origem não existe mais THEN the system SHALL manter o ícone sem link, focável, com tooltip e nome acessível, e não exibir linha "Copiado de" na página do deck (USA-56).

**Independent Test**:
- Fixture de deck TWDA com 2 linhas `card_id` NULL (3 cópias). Copiar: em "Meus decks", o ícone tem `title` e `aria-label` "3 cópias de 2 cartas não reconhecidas no catálogo" e `tabindex="0"`.
- Copiar um deck sem faltantes: não há selo.
- Reimportar sem o deck de origem: o selo continua.

---

### P2: Pares semente-candidata navegáveis

**User Story**: Como dono de um deck, quero ver a carta-semente principal de cada sugestão e abrir os demais pares, para entender de onde vem a sugestão.

**Why P2**: Decisão 5 do usuário. Melhora a explicação sem mudar a ordem.

**Acceptance Criteria**:

1. WHEN uma candidata coocorre com pelo menos uma semente THEN the system SHALL continuar exibindo o par de maior suporte, com o desempate do SUG-14 (USA-38).
2. The system SHALL exibir o nome da carta-semente principal em negrito, como link para a página da carta fora do frame do painel (USA-39).
3. WHEN uma candidata tem mais de um par THEN the system SHALL renderizar no servidor uma seção expansível "Ver outros pares (N)", fechada por padrão, com os demais pares (USA-40).
4. The system SHALL listar na seção expansível todos os demais pares da candidata, cada um com semente, decks em comum e decks da semente, ordenados por decks em comum decrescente, depois pelo nome normalizado da semente e depois pelo id (USA-41).
5. The system SHALL calcular os pares de uma página com número fixo de queries, independente do tamanho da página (USA-42).
6. IF uma candidata tem só um par THEN the system SHALL não exibir a seção expansível (USA-54).

**Independent Test**: Integração. Uma candidata com 3 sementes mostra a principal em negrito e como link, mais um `<details>` "Ver outros pares (2)" com as outras duas na ordem definida.

---

### P3: Comentário inline na importação de texto (F3 G-04)

**User Story**: Como usuário, quero colar uma lista TWDA com comentários na linha da carta sem ter de limpá-la à mão.

**Why P3**: Achado Baixo da F3. A cópia direta da TWDA já cobre o caso principal.

**Acceptance Criteria**:

1. WHEN uma linha de carta, na cripta ou na biblioteca, contém espaço seguido de `--` THEN the system SHALL descartar tudo a partir desse espaço antes de resolver o nome da carta (USA-43).
2. The system SHALL continuar resolvendo nomes com parênteses do catálogo, como `Khazar's Diary (Endless Night)`, e o qualificador de cripta `(G<n> ADV)` (USA-44).
3. WHEN a tela de importação de texto é exibida THEN the system SHALL informar em pt-BR que comentários iniciados por " --" na linha da carta são ignorados (USA-45).
4. WHEN a tela de importação de texto é exibida THEN the system SHALL informar em pt-BR que outros comentários na linha (como `//` ou entre parênteses) continuam sendo apontados como erro (USA-55).

**Independent Test**: Modelo `Deck::TextImport` com as três linhas da reprodução de `context.md` (`Alamut          -- ...`, `Govern the Unaligned  -- great`, `Govern the Unaligned -- single space`), todas resolvidas, mais a regressão de nomes com parênteses e de qualificador de cripta.

---

## Edge Cases

- IF um deck TWDA tem todas as linhas não resolvidas THEN the system SHALL manter o TWDA-23 (não cria deck nem registro de origem) (USA-46).
- IF o dono apaga um deck copiado THEN the system SHALL apagar junto o registro de origem desse deck (USA-47).
- WHEN o perfil de estilo está vazio e a preferência está ligada THEN the system SHALL manter a ordem neutra do STY-04 (USA-48).
- IF parâmetros de filtro desconhecidos ou inválidos chegam ao painel THEN the system SHALL voltar aos padrões desta spec (USA-49).

## Implicit-Requirement Dimensions

| Dimension | Coverage |
| --------- | -------- |
| Input validation & bounds | USA-49 (filtros), USA-50 (`style` ignorado), USA-43/44 (texto). |
| Failure / partial-failure states | USA-20 (cópia atômica), USA-07 (vazio por cripta ilegal), USA-19 (importação TWDA não falha). |
| Idempotency / retry / duplicate handling | Gravar o mesmo valor de estilo de novo não muda nada. Uma cópia repetida cria outro deck, como hoje (TWDA-22). |
| Auth boundaries & rate limits | USA-04 (CSRF, só o próprio usuário), USA-21 (dono). Rate limit: N/A porque são ações de baixa frequência do próprio usuário. |
| Concurrency / ordering | A preferência é escrita por um único usuário; a última escrita vale. A cópia usa uma transação (USA-20). |
| Data lifecycle / expiry | USA-19 (origem removida), USA-47 (cascata no deck), USA-15 (contagem congelada). |
| Observability | N/A porque são ajustes de interface sem processo de fundo. |
| External-dependency failure | N/A porque não há chamada externa. |
| State-transition integrity | USA-04 (troca de preferência), USA-15 (contagem imutável). |

---

## Requirement Traceability

| Requirement ID | Story | Phase | Status |
| -------------- | ----- | ----- | ------ |
| USA-01 | P1: Painel com padrões úteis | Specify | Implemented |
| USA-02 | P1: Painel com padrões úteis | Specify | Implemented |
| USA-03 | P1: Painel com padrões úteis | Specify | Implemented |
| USA-04 | P1: Painel com padrões úteis | Specify | Implemented |
| USA-05 | P1: Painel com padrões úteis | Specify | Implemented |
| USA-06 | P1: Painel com padrões úteis | Specify | Implemented |
| USA-07 | P1: Painel com padrões úteis | Specify | Implemented |
| USA-08 | P1: Painel com padrões úteis | Specify | Implemented |
| USA-09 | P1: Painel com padrões úteis | Specify | Implemented |
| USA-10 | P1: Painel com padrões úteis | Specify | Implemented |
| USA-11 | P1: Painel com padrões úteis | Specify | Implemented |
| USA-12 | P1: Cópia TWDA com origem | Specify | Implemented |
| USA-13 | P1: Cópia TWDA com origem | Specify | Implemented |
| USA-14 | P1: Cópia TWDA com origem | Specify | Implemented |
| USA-15 | P1: Cópia TWDA com origem | Specify | Implemented |
| USA-16 | P1: Cópia TWDA com origem | Specify | Implemented |
| USA-17 | P1: Cópia TWDA com origem | Specify | Implemented |
| USA-18 | P1: Cópia TWDA com origem | Specify | Implemented |
| USA-19 | P1: Cópia TWDA com origem | Specify | Implemented |
| USA-20 | P1: Cópia TWDA com origem | Specify | Implemented |
| USA-21 | P1: Cópia TWDA com origem | Specify | Implemented |
| USA-38 | P2: Pares navegáveis | Specify | Implemented |
| USA-39 | P2: Pares navegáveis | Specify | Implemented |
| USA-40 | P2: Pares navegáveis | Specify | Implemented |
| USA-41 | P2: Pares navegáveis | Specify | Implemented |
| USA-42 | P2: Pares navegáveis | Specify | Implemented |
| USA-43 | P3: Comentário inline | Specify | Implemented |
| USA-44 | P3: Comentário inline | Specify | Implemented |
| USA-45 | P3: Comentário inline | Specify | Implemented |
| USA-46 | Edge cases | Specify | Implemented |
| USA-47 | Edge cases | Specify | Implemented |
| USA-48 | Edge cases | Specify | Implemented |
| USA-49 | Edge cases | Specify | Implemented |
| USA-50 | P1: Painel com padrões úteis | Specify | Implemented |
| USA-51 | P1: Painel com padrões úteis | Specify | Implemented |
| USA-52 | P1: Painel com padrões úteis | Specify | Implemented |
| USA-53 | P1: Painel com padrões úteis | Specify | Implemented |
| USA-54 | P2: Pares navegáveis | Specify | Implemented |
| USA-55 | P3: Comentário inline | Specify | Implemented |
| USA-56 | P1: Cópia TWDA com origem | Specify | Implemented |

**Coverage:** 40 total, 40 mapped to tasks (T1–T11), 40 Implemented, 0 unmapped (USA-22..37 vagos, movidos para as demandas B e C). Validação independente pendente.

---

## Success Criteria

- [ ] Ao abrir o painel, os três padrões aparecem como especificado: estilo salvo, grupos legais ligado e "só as que tenho" desligado.
- [ ] Toda cópia TWDA criada depois da feature tem registro de origem, e as cópias com faltantes mostram o ícone com as duas contagens.
- [ ] As três linhas da reprodução do G-04 resolvem a carta.
- [ ] Nenhum requisito ratificado regride: TWDA-19/20, TWDA-22..24, SUG-04, SUG-07, SUG-08, SUG-14, STY-04 e STY-09. O STY-09 passa a ser acionado pela preferência salva, não pela URL.
