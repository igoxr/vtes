# Usability Adjustments Context

**Gathered:** 2026-11-29
**Spec:** `.specs/features/usability-adjustments/spec.md`
**Status:** Q1–Q6, Q14–Q19 (2026-11-29) e Q20 (2026-11-30) respondidas. Spec aprovada em 2026-11-30. Q7–Q13 ficam abertas para as demandas B e C.

Pesquisa feita na branch `feature/usability-adjustments` (base `154209b`). As contagens de banco são um retrato de `vtes_development` tirado só com SELECT em 2026-11-29, enquanto outro processo importava a TWDA. Podem mudar quando essa importação terminar.

---

## Feature Boundary

Ajustes de usabilidade em F3–F6, decididos pelo usuário na revisão de 2026-11-29. São oito itens:

1. F6: lembrar a opção "Priorizar meu estilo" por usuário, ligada por padrão.
2. F4: copiar um deck TWDA com o registro de origem e a contagem de cartas não reconhecidas, e mostrar um selo com tooltip em "Meus decks".
3. F4: tela administrativa para importar a TWDA.
4. F4: categoria de estratégia somada ao arquétipo clã+disciplinas.
5. F5: carta-semente principal e abertura dos demais pares.
6. F5: filtro de grupos legais da cripta ligado por padrão.
7. F5: filtro opcional "só as que tenho", desligado por padrão.
8. F3 G-04: comentário inline na importação de texto.

As demais decisões de F3–F6 seguem ratificadas, inclusive AD-012 e AD-013. Não haverá teste de sistema em navegador (AD-014).

**Fronteira após a Q1 = A:** esta feature (demanda A) cobre só os itens 1, 2, 5, 6, 7 e 8. Os itens 3 (demanda B) e 4 (demanda C) estão em "Deferred Ideas", com as palavras originais do usuário e a pesquisa abaixo preservadas.

---

## Decisões do usuário (2026-11-29, questionário dirigido)

| Pergunta | Escolha | Decisão |
| -------- | ------- | ------- |
| Q1 | A | Três demandas. Esta spec cobre só a A (itens 1, 2, 5, 6, 7, 8). B e C viram Deferred. |
| Q2 | A | Controle dedicado que grava a preferência ao mudar. O parâmetro `style=` da URL deixa de valer. |
| Q3 | A | Na cópia, gravar as duas contagens (cartas distintas e cópias faltantes), ambas no tooltip. |
| Q4 | A | Contagem congelada na cópia, sem ação de dispensar. |
| Q5 | A | O registro de origem sobrevive à remoção do deck TWDA, com nome e ID guardados. O selo continua; só o link some. |
| Q6 | **B** (não era a recomendada) | Só ícone, com tooltip. O usuário aceita que o tooltip não aparece no toque. O ícone ainda precisa de nome acessível e foco por teclado. |
| Q7–Q13 | — | Ficam abertas para as demandas B e C. Não se aplicam a esta spec. |
| Q14 | A | Carta-semente principal como link em negrito. |
| Q15 | A | Seção expansível renderizada no servidor. |
| Q16 | A | Todos os pares. |
| Q17 | A | Aviso em pt-BR explicando a cripta vazia. |
| Q18 | A | Checkbox novo "só as que tenho" (desligado por padrão) que também mostra a coluna da coleção. |
| Q19 | A | Cortar a partir de `\s+--` nas duas seções, antes de resolver o nome. Atualizar a ajuda da tela e documentar o limite restante. |
| Q20 (2026-11-30) | **B** (não era a recomendada) | O ícone do selo é link para o deck TWDA de origem, só nas cópias com faltantes. Sem a origem, o selo fica sem link, mas focável, com tooltip e nome acessível. Sem linha "Copiado de" na página do deck. |

### Nova lacuna encontrada ao fechar a spec

**Q20. Onde aparece o link para o deck TWDA de origem?** A Q5 = A diz "só o link some", mas nenhum item pedido define onde esse link existe. A opção da Q5 foi redigida por mim supondo um link. Não decidi.
- **A (recomendada):** na página do deck copiado, só para o dono, uma linha "Copiado de <nome do deck TWDA>". O nome vira link enquanto o deck TWDA existir e fica como texto guardado depois da remoção. Consequência: dá sentido à Q5 com uma linha de interface e um teste de integração.
- **B:** o ícone do selo em "Meus decks" leva ao deck TWDA de origem enquanto ele existir. Consequência: o link só existe para cópias com faltantes, e o ícone passa a ser link e tooltip ao mesmo tempo.
- **C:** nenhum link nesta feature. O registro guarda a referência para uso futuro. Consequência: o "só o link some" da Q5 fica sem efeito visível.

---

## Achados por item (evidência `file:line`)

### Item 1. F6, preferência "Priorizar meu estilo"

- **Hoje a opção não é persistida.** É um parâmetro de URL com padrão `"1"`: `app/models/deck/suggestions.rb:10-11` (`FLAGS`, `DEFAULTS["style"] = "1"`), normalizado em `suggestions.rb:244-248`. Só pondera quando `style == "1"` e o perfil tem dimensão (`suggestions.rb:152-154`).
- O painel é um formulário **GET** (`app/views/deck_suggestions/show.html.erb:10`). Cada flag tem um `hidden_field_tag flag, "0"` mais um checkbox (`show.html.erb:15-21`), por isso "desligado" chega explícito como `0`.
- O frame é carregado sem parâmetros (`app/views/decks/show.html.erb:37`), então sempre abre com os `DEFAULTS`.
- `users` não tem coluna de preferência (`db/schema.rb:322-331`), e não existe tela de preferências: `AccountsController#show` é só leitura (`config/routes.rb:5`).
- **Consequência técnica:** guardar a escolha exige uma ação não-GET. Gravar dentro de um GET quebraria a semântica HTTP e a proteção CSRF. Isso gera a Q2.
- Requisitos existentes afetados: STY-09, a desativação devolve a ordem da F5 (`.specs/features/player-style/spec.md:70`), e STY-04, o perfil vazio é neutro (`player-style/spec.md:54`).

### Item 2. F4, cópia de deck TWDA, registro de origem e selo

- **A cópia existe.** `Twda::DeckCopy` copia só as linhas resolvidas (`app/models/twda/deck_copy.rb:11-15`) e cria um deck privado numa transação (`deck_copy.rb:23-31`). As linhas não resolvidas são listadas antes da confirmação (`app/views/twda_deck_copies/new.html.erb:12-33`). O aviso pós-cópia informa as linhas omitidas (`app/controllers/twda_deck_copies_controller.rb:16`). Requisitos: TWDA-22..24 (`.specs/features/twda-ingest/spec.md:95-97`).
- **Não existe registro que associe a cópia à origem.** `decks` só tem `user_id`, `name` e `public` (`db/schema.rb:191-199`), e não há outra tabela de associação no schema. Depois de criada, a cópia é indistinguível de um deck comum.
- **Linhas com `card_id` NULL:**
  - `twda_deck_cards.card_id` é anulável, com FK `ON DELETE SET NULL` (`schema.rb:259`, `:357`; AD-012).
  - O importador só associa quando o ID VEKN existe e o tipo confere (`app/models/twda/importer.rb:63-73`).
  - `resolved?` deriva de `card_id` (`app/models/twda/deck_card.rb:9`).
  - As não resolvidas viram avisos agregados por carta (`importer.rb:126-133`).
  - A cópia não pode levar uma linha sem carta, porque `deck_cards.card_id` é NOT NULL e RESTRICT (`schema.rb:182`, `:349`; AD-010). Então "copia tudo" só pode significar todas as cartas **reconhecidas**.
- **Dado real hoje:** 174.112 linhas TWDA, **0** com `card_id` NULL, 0 decks TWDA com linha não resolvida (SELECT em `twda_deck_cards`). Com o catálogo atual, o selo não apareceria em nenhuma cópia. Ele só aparece quando a TWDA traz uma carta ausente do catálogo ou de tipo divergente, ou depois de uma poda do catálogo. Os testes terão de montar esses dados em fixtures.
- **A origem pode sumir.** A reimportação apaga com `delete_all` os decks TWDA que saíram da fonte (`importer.rb:103`) e recria todas as linhas (`importer.rb:107`). O `id` interno do deck TWDA se mantém entre reimportações (upsert por `external_id`, `importer.rb:102`), mas o deck pode deixar de existir. O registro de origem precisa de uma regra explícita de `ON DELETE` e, para o tooltip sobreviver, de um retrato (`external_id` e nome). Isso gera a Q5.
- **Listagem "Meus decks":** `DecksController#index` (`app/controllers/decks_controller.rb:7`) e a tabela em `app/views/decks/index.html.erb:7-29` (nome, visibilidade, cripta, biblioteca, legalidade). Não há coluna nem selo hoje.
- **Autorização da listagem:** `Current.user.decks`. Um deck de outro usuário responde 404 (`decks_controller.rb:49-53`).

### Item 3. F4, tela administrativa de importação da TWDA

- **Não existe papel nem admin.**
  - `users` não tem coluna de papel (`schema.rb:322-331`; `app/models/user.rb:1-23`).
  - Um grep por `admin` ou `role` em `app`, `config/routes.rb`, `db/migrate`, `lib` e `test` só encontra atributos HTML `role="alert"`.
  - A F4 já havia excluído a tela "até existir papel/admin no projeto" (`.specs/features/twda-ingest/spec.md:34`; `twda-ingest/context.md:40`, `:75-76`).
- **Padrão de autorização atual:**
  - Autenticação global por `before_action :require_authentication` (`app/controllers/concerns/authentication.rb:5`), com exceções via `allow_unauthenticated_access` (`authentication.rb:10-11`).
  - A posse é aplicada por escopo `Current.user.<assoc>.find`, e a negação responde 404 sem revelar nada (`decks_controller.rb:49-53`; `app/controllers/deck_suggestions_controller.rb:2-4`).
- **Importação atual:** só pela tarefa rake `twda:import FILE=` (`lib/tasks/twda.rake:3-12`).
  - `Twda::Source` valida o arquivo inteiro antes de qualquer escrita: existência, `MAX_BYTES = 64 MB`, UTF-8 e JSON (`app/models/twda/source.rb:6`, `:41-53`).
  - O importador roda numa transação única, sob o advisory lock do catálogo, e responde `import_in_progress` quando outro import está em curso (`importer.rb:27-30`).
- **Custo medido:** a fonte real tem 30,6 MB e 4.709 decks. A carga leva 28,5 s e a reimportação 31,5 s (`.specs/features/twda-ingest/validation.md:18-20`). A T9 mediu 37,6 s com RSS de 589 MiB (`twda-ingest/validation.md:248`). Numa requisição web, isso é longo demais.
- **Upload no projeto:**
  - O único precedente é a coleção, com `params[:file]` e `respond_to?(:read)` (`app/controllers/collection_imports_controller.rb:9-11`). O arquivo é processado na hora e não é guardado.
  - Active Storage está carregado (`config/application.rb:3`, `rails/all`; `config/storage.yml`; `config/environments/production.rb:25` `:local`), mas **não há tabelas `active_storage_*`** no `db/schema.rb`.
  - Em produção os jobs rodam no Puma via Solid Queue (`config/environments/production.rb:53-54`; `config/deploy.yml:44`).
  - Uma execução em segundo plano precisa guardar o arquivo até o job ler. Isso gera a Q8.
- **Bootstrap:** há 0 usuários em `vtes_development`. O primeiro admin precisa de um caminho fora da interface, como rake ou console. Uma autopromoção pela tela não pode existir.

### Item 4. F4, categoria de estratégia

- **Arquétipo atual:**
  - É determinístico, a partir das linhas resolvidas da cripta: clã dominante por cópias e disciplinas presentes em pelo menos metade das cópias desse clã (`app/models/twda/archetype.rb:12-26`). Requisitos TWDA-19/20 (`twda-ingest/spec.md:92-93`).
  - É calculado na importação (`importer.rb:75-78`) e gravado em `twda_decks.archetype_clan` e `archetype_label` (`importer.rb:96-100`; `schema.rb:289-290`), com as tags em `twda_archetype_disciplines` (`schema.rb:238-245`).
- **O rótulo é chave de filtro e de link.** `Twda::DeckSearch` filtra por `archetype_label` exato (`app/models/twda/deck_search.rb:72`). A listagem e a página do deck linkam para `twda_decks_path(archetype: label)` (`app/views/twda_decks/index.html.erb:73-74`; `app/views/twda_decks/show.html.erb:34-37`). Mudar o texto do rótulo muda os valores de filtro e as URLs. Isso gera a Q13.
- **Dados disponíveis para uma regra:** `cards.text` e `cards.card_type` (`schema.rb:109-110`). Uma viabilidade medida com SELECT sobre 2.390 cartas de biblioteca, usando as regex do vtesdecks citadas abaixo:

  | Critério | Cartas |
  | -------- | ------ |
  | Texto `+N bleed` | 156 |
  | Texto `+N vote` ou título | 151 |
  | Texto `+N intercept` ou `stealth to 0` | 144 |
  | Tipo Political Action | 178 |
  | Tipo Combat | 413 |
  | Texto "enter combat" | 112 |

  Uma regra por contagem é computável com o catálogo local.

#### Pesquisa de regras de classificação (só o que é verificável)

- **Codex of the Damned, "Archetype Categories"** (https://www.codex-of-the-damned.org/en/strategy/archetype-categories.html, lido em 2026-11-29). Define seis categorias **apenas de forma qualitativa**, sem limiar nem contagem:
  - **Bleed:** "focused on prey aggression and use bleed actions to inflict heavy pool damages". Variantes: Stealth & Bleed, Powerbleed, Bruise & Bleed, Swarm.
  - **Vote:** "a strong pool damage module" via referendos. Há duas construções: dar votos a todos os vampiros, ou usar vampiros titulados.
  - **Wall:** "maximise their defence, trying to block their prey and predator actions alike". Intercept e wake são centrais, com Auspex e Animalism.
  - **Toolbox:** "balance their offence and defence capabilities", com intercept, combate decente e dano de pool. A chave é a versatilidade.
  - **Rush:** "use combat as their main weapon".
  - **Combo:** "Some decks do not fit into any of the aforementioned categories". É definida **por exclusão** e por exemplos (Cybelotron, Madness Reversal). Não há critério computável.
- **vtesdecks** (código aberto, Apache-2.0; `https://github.com/Zavierazo/vtesdecks-back`, arquivos `src/main/java/com/vtesdecks/model/DeckTag.java` e `cache/factory/DeckFactory.java`, commit de `DeckTag.java` `28fa514`). Tem **tags múltiplas e contáveis**, numa taxonomia diferente da do Codex:
  - `bleed`, `stealth`, `block`, `rush`, `combat`, `ally`, `ramp`, `mmpa`, `swarm` e `vote`, cada uma com limiar (`bleed` 15, `stealth` 15, `block` 12, `rush` 8, `combat` 20, `ally` 8, `swarm` 8, `vote` 8 mais `politicalAction > 5`).
  - Cada carta marcada soma `quantidade × 90/tamanho da biblioteca` (ou `× 12/tamanho da cripta × 1,5` para a cripta), e a tag vale quando a soma chega ao limiar.
  - As marcas de carta são regex sobre o texto (`LibraryTaint.java`; ex.: BLEED `\+\d bleed|to cause your prey to burn \d pool`) e tipos de carta (Political Action, Combat, Reaction, Ally).
  - **Não há Wall, Toolbox nem Combo.**
- **VEKN forum, "Archetype Decks"** (https://www.vekn.net/forum/deck-clinic/77185-archetype-decks, página 1 lida em 2026-11-29). É discussão, não norma.
  - O primeiro post propõe cinco arquétipos por condição de vitória: "Bruise / Bleed" (Combat and Bleed), "Swarm (Allies and/or Weenies)" (Multiple Bleeds), "Power Bleed" (Large Bleeds), "Wall" (Pool Loss from Cards in play) e "Vote" (Political Actions).
  - Uma resposta sugere Combo ("assemble something to 'go off'") e decks de aliado como categorias. Outra resposta descreve Combo como inconsistente.
- **KRCG** (https://github.com/lionel-panhaleux/krcg, MIT): nenhuma classificação de estratégia foi encontrada nos arquivos consultados. Não foi pesquisado exaustivamente.
- **O que NÃO é fato, e sim proposta minha para aprovação:**
  - Qualquer mapeamento das tags vtesdecks para as categorias do Codex. Exemplo: `block` alto e ofensa baixa → Wall; duas ou mais famílias acima do limiar → Toolbox; `combat`/`rush` → Rush.
  - Qualquer limiar adotado aqui.
  - A regra exata precisa de spec e aprovação própria (decisão 4 do usuário).

### Item 5. F5, par semente-candidata

- **Hoje:** um único par por candidata, o de maior suporte, via `DISTINCT ON (c.card_id)` (`app/models/deck/suggestions.rb:96-114`; `Pair` em `:17`). O desempate é o nome normalizado e depois o id (SUG-14). Exibido como texto `"%{seed}: %{together} de %{count} decks"` (`app/views/deck_suggestions/show.html.erb:62-66`; `config/locales/pt-BR.yml:632-634`), sem link para a semente. Requisito SUG-04: "pelo menos o par ... de maior suporte" (`.specs/features/suggestions/spec.md:56`), então mostrar mais pares não viola a F5.
- **A carta-semente principal já é mostrada pelo nome.** Falta definir o que muda: link, destaque ou nada (Q14).
- **Custo dos demais pares:** remover o `DISTINCT ON` devolve todos os pares da página, até 50 candidatas × sementes distintas do deck, numa query. Cabe no padrão "número fixo de queries" (`suggestions.rb:2-6`).
- **Restrição AD-014:** sem teste em navegador. Um `<details>` renderizado no servidor é testável por integração. Um frame lazy por candidata só seria coberto parcialmente.

### Item 6. F5, filtro de grupos legais ligado por padrão

- **Hoje desligado:** `DEFAULTS["legal_groups"] = "0"` (`suggestions.rb:11`), aplicado em `suggestions.rb:129-132`. Rótulo: "Somente grupos de cripta compatíveis com o deck" (`pt-BR.yml:599`). Requisito SUG-07 (`suggestions/spec.md:59`).
- **Efeito colateral do padrão ligado:** quando a cripta do deck **já** é ilegal, `allowed_groups` devolve lista vazia (`suggestions.rb:136-144`, comentário "An already illegal deck allows none"). Com o filtro ligado por padrão, esse deck passa a mostrar **zero** cartas de cripta sem explicação. Os grupos `ANY` continuam passando (`suggestions.rb:130`). Isso gera a Q17.

### Item 7. F5, filtro "só as que tenho"

- **O flag atual `owned` só destaca:** acrescenta a coluna "Coleção" (`show.html.erb:50-52`, `:85-87`; rótulo "Destacar cartas da minha coleção", `pt-BR.yml:600`). A posse é agregada por carta lógica (`suggestions.rb:116-123`). O SUG-08 proíbe esse flag de alterar os resultados (`suggestions/spec.md:60`).
- O novo filtro é um **flag distinto** que restringe a relação (`suggestions.rb:125-134`). O SUG-08 fica intacto. Isso gera a Q18, sobre o tipo de controle.
- O denominador da frequência é `base_total` (`suggestions.rb:43-45`), que independe de filtros. Filtrar por posse muda o total e a paginação, mas não o suporte nem a frequência (registrado como premissa).

### Item 8. F3 G-04, comentário inline na importação de texto

- **Descrição completa** (`.specs/features/deck-builder/validation.md:238-242`):
  - **Achado:** "G-04: Baixo. Comentário inline em linha de carta vira `card_not_found`". Na sonda, `3x Govern the Unaligned  -- great` resultou em `card_not_found`, porque o nome da biblioteca não é cortado em espaços duplos.
  - **Esperado pelo validador:** o design aceitou o limite para texto livre (`.specs/features/deck-builder/design.md:314`), mas não o documentou para comentário na mesma linha. A correção sugerida é registrar como limite conhecido ou cortar ` -- ` no fim da linha.
  - **Risco relacionado, por design (DKB-04):** nome de cripta TWDA sem `(ADV)` ou grupo, com homônimos, sempre pede escolha manual.
  - **Tratamento posterior:** "Não alterado (limite conhecido). Registrado como risco residual no `STATE.md`" (`validation.md:287`). Porém **o `STATE.md` atual não contém esse risco**: o único "G-04" em `.specs/STATE.md:74` é o da F5. O registro foi perdido.
- **Código atual** (`app/models/deck/text_import.rb`):
  - `CARD_LINE = /\A(\d+)\s*x\s+(.+)\z/i` (`:21`).
  - Na cripta, o nome para no primeiro tab ou em 2+ espaços (`CRYPT_COLUMNS`, `:25`, aplicado em `:134`). Na biblioteca, o resto da linha inteiro vira nome (`:134`).
  - `Catalog::CardReference.parse` só retira o qualificador `(G<n> ADV)` do fim (`app/models/catalog/card_reference.rb:10`, `:15-22`).
  - Nome inexistente resulta em `:card_not_found` (`text_import.rb:146`).
  - A ajuda da tela diz que "qualquer outro texto dentro das seções é apontado como erro" (`pt-BR.yml:534`).
- **G-03 já está corrigido.** A linha `-----` hoje é ignorada (`text_import.rb:23`, `:112`; `validation.md:286`). O trecho de G-03 em `validation.md:230-236` está desatualizado.
- **Reprodução** (2026-11-29, `bin/rails runner` em sessão `READ ONLY`, só SELECT): com `Crypt (2 cards)` / `2x Nathan Turner          4  PRO ani             Gangrel:6` / `Library (...)`:

  | Linha | Resultado |
  | ----- | --------- |
  | `1x Alamut          -- never played all day` | `card_not_found` (nome lido: `"Alamut          -- never played all day"`) |
  | `1x Govern the Unaligned  -- great` | `card_not_found` |
  | `1x Govern the Unaligned -- single space` | `card_not_found` |
  | A linha de cripta | resolve (o corte em 2+ espaços já protege a cripta) |

- **Segurança de um corte:**
  - No catálogo, 0 nomes contêm `--` e 0 contêm espaços duplos. 1 nome usa travessão (`Bang Nakh — Tiger's Claws`).
  - Nomes de biblioteca contêm parênteses (`Khazar's Diary (Endless Night)`, `Ohoyo Hopoksia (Bastet)`, `Pentex(TM) Subversion`), então tratar parênteses como comentário é **inseguro**.
  - O KRCG trata `\s+(--*|//*|\**)` como marca de comentário de linha (`krcg/parser.py:427-429`, commit `7c725d3`). Ele registra que listas antigas escrevem `Bang Nakh -- Tiger's Claws` (`parser.py:325-329`). Esse caso falha hoje e continuaria falhando com qualquer opção de corte, porque o nome do catálogo usa travessão.
  - A TWDA da KRCG traz 1.072 linhas com `comment` (1.017 na biblioteca, 55 na cripta), o que indica que comentários inline são comuns em listas TWDA coladas.

---

## Dimensionamento e divisão

**Large.** São 8 itens em 3 features (F3, F4 e F5/F6). Incluem uma migração de preferência, uma tabela de origem de cópia, um **papel administrativo novo** com bootstrap, upload persistido, job em segundo plano e registro de execução, e uma **taxonomia de estratégia** que ainda não tem regra. Os itens 3 e 4 trazem decisões de arquitetura e de produto independentes dos demais e bloqueariam itens prontos para seguir.

Proposta (Q1): três demandas.

- **A:** itens 1, 2, 5, 6, 7 e 8 (ajustes de fluxo e UI).
- **B:** item 3 (admin e importação).
- **C:** item 4 (estratégia, com regra aprovada antes de implementar).

---

## Perguntas ao usuário (Q1–Q19)

A primeira opção de cada pergunta é a recomendada. **Nenhuma foi adotada.**

### Escopo

**Q1. Como dividir a entrega?**
- **A (recomendada):** três demandas. A = itens 1, 2, 5, 6, 7 e 8. B = admin e importação. C = estratégia. Consequência: A segue logo. B e C ganham spec e design próprios. Esta spec passa a cobrir só A, e B e C viram Deferred.
- **B:** duas demandas. A+B juntas (fluxo + admin) e C separada. Consequência: A fica presa às decisões de papel, upload e job.
- **C:** uma única feature com os 8 itens. Consequência: o design e as tarefas ficam grandes (mais de 8 tarefas, orquestração em lotes), e a estratégia sem regra aprovada bloqueia o fechamento.

### Item 1, preferência de estilo

**Q2. Como a escolha "Priorizar meu estilo" é gravada?**
- **A (recomendada):** o checkbox do painel vira um controle próprio que envia PATCH a uma ação de preferência do usuário e recarrega o painel. O formulário GET de filtros deixa de carregar `style`. Consequência: uma escrita por troca. O valor salvo é a única fonte, e a URL `style=` deixa de valer.
- **B:** a configuração fica em "Minha conta". No painel, o checkbox continua só um override da visualização (URL), com padrão igual ao salvo. Consequência: dois lugares para a mesma opção. Mudar no painel não "lembra".
- **C:** o envio do formulário de filtros grava a preferência por uma requisição não-GET (o formulário passa a POST). Consequência: os filtros perdem a URL compartilhável e o histórico GET.

### Item 2, cópia TWDA, origem e selo

**Q3. O que conta como "quantas cartas faltavam"?**
- **A (recomendada):** guardar as duas contagens: linhas (cartas distintas) e cópias (soma das quantidades). O tooltip mostra, por exemplo, "3 cópias de 2 cartas não reconhecidas no catálogo". Consequência: informação completa, custo de duas colunas inteiras.
- **B:** só cópias. Consequência: o número bate com o tamanho do deck, mas não diz quantas cartas distintas faltam.
- **C:** só linhas. Consequência: igual ao aviso atual da cópia (`twda_deck_copies_controller.rb:16`), mas esconde o número de cópias.

**Q4. A contagem é congelada na cópia ou recalculada?**
- **A (recomendada):** congelada no momento da cópia ("faltavam"). Consequência: o selo continua mesmo depois que o usuário adiciona substitutas ou o catálogo passa a ter a carta.
- **B:** congelada, com uma ação "dispensar selo" para o dono. Consequência: mais uma ação e mais um estado.
- (Recalcular ao vivo não é oferecido: contraria a decisão 2, "nessa tabela que indica a associação, indicar quantas cartas faltavam". Só cabe se o usuário revogar essa decisão.)

**Q5. O que acontece com o registro quando o deck TWDA de origem sai da fonte** (`importer.rb:103`)?
- **A (recomendada):** o registro fica, com um retrato do `external_id` e do nome do deck TWDA, e a referência vira NULL (`ON DELETE SET NULL`, como na AD-012). Consequência: o selo e o tooltip sobrevivem, e o link para a origem some.
- **B:** o registro é apagado junto (`ON DELETE CASCADE`). Consequência: o selo desaparece sem ação do usuário.
- **C:** a importação é bloqueada (`RESTRICT`). Consequência: um deck pessoal impede a TWDA de se atualizar, o que contraria a AD-012.

**Q6. Como é o selo em "Meus decks"?**
- **A (recomendada):** um texto curto visível ("Incompleto") com `title` (o tooltip) e o mesmo texto completo acessível a leitor de tela. Consequência: funciona com teclado e toque, onde `title` sozinho não aparece.
- **B:** só um ícone (⚠) com `title`. Consequência: mais compacto, mas o tooltip não aparece em toque ou teclado.
- **C:** um selo com o número visível ("−3") e `title`. Consequência: informa sem passar o mouse, mas o número sem contexto pode confundir.

### Item 3, administração e importação

**Q7. Quem é admin e como alguém vira admin?**
- **A (recomendada):** coluna booleana `users.admin` (padrão falso), concedida e revogada só por tarefa rake (ex.: `bin/rails users:grant_admin EMAIL=...`). Consequência: uma migração. Não há autopromoção pela interface, e o bootstrap funciona com 0 usuários.
- **B:** uma lista de e-mails em variável de ambiente (`ADMIN_EMAILS`). Consequência: sem migração, mas trocar o admin exige mudar o ambiente e reiniciar, e o vínculo é por e-mail.
- **C:** tabela de papéis (`roles` e `user_roles`). Consequência: genérica, mas é estrutura especulativa para um só papel.

**Q8. Como a importação roda depois do upload?**
- **A (recomendada):** em segundo plano (Solid Queue). O arquivo é guardado até o job terminar e apagado depois. Um registro de execução guarda quem, quando, status, contagens e mensagens do `ImportResult`, e a tela mostra o andamento. Consequência: exige armazenamento do arquivo (instalar as tabelas do Active Storage ou usar diretório próprio, a decidir no design) e uma tabela de execuções.
- **B:** síncrona na requisição. Consequência: simples, mas 28–38 s e cerca de 589 MiB por requisição (`twda-ingest/validation.md:20`, `:248`), com risco de timeout do proxy e da conexão.
- (Baixar da KRCG pelo servidor, sem upload, não é oferecido: contraria a decisão 3, que pede tratamento seguro do upload.)

**Q9. Quanto histórico de execuções a tela mantém?** (só se Q8 = A)
- **A (recomendada):** todas as execuções, listando as 20 mais recentes. Consequência: auditoria de quem importou o quê. A tabela cresce pouco (uma linha por importação).
- **B:** só a última execução. Consequência: menos dados, mas sem trilha de auditoria.

### Item 4, categoria de estratégia

**Q10. De onde vem a regra?**
- **A (recomendada):** tags contáveis no estilo vtesdecks (regex de texto e tipo de carta, soma normalizada, limiar), calculadas do catálogo local. As categorias do Codex são derivadas por regras de mapeamento propostas e **aprovadas** numa spec própria. Consequência: reproduzível e explicável. Os limiares são escolha nossa, e há atribuição Apache-2.0 se o código ou as regex forem portados.
- **B:** só contagens por tipo de carta (Political Action → Vote, Combat → Rush, Reaction com intercept → Wall). Consequência: mais simples, mas Bleed, que vive no texto das cartas, fica mal detectado.
- **C:** curadoria manual por admin, deck a deck. Consequência: rótulos fiéis, mas 4.709 decks a curar e dependência da demanda B.
- **D:** adotar a taxonomia vtesdecks como está (bleed, stealth, block, rush, combat, ally, swarm, vote), sem as categorias do Codex. Consequência: sem regra de mapeamento a inventar, mas diverge do que o usuário pediu.

**Q11. Uma categoria por deck ou várias?**
- **A (recomendada):** uma categoria principal (a maior pontuação acima do limiar). Toolbox quando duas ou mais famílias ficam acima do limiar sem dominância. Consequência: um rótulo legível, mas a regra de dominância precisa ser aprovada.
- **B:** várias tags por deck. Consequência: fiel ao fato de que decks misturam estratégias, mas o rótulo fica longo e o Toolbox perde sentido.

**Q12. Como tratar Combo, que o Codex define por exclusão?**
- **A (recomendada):** não classificar Combo automaticamente. O deck sem categoria acima do limiar fica "Sem estratégia definida". Consequência: nenhuma afirmação falsa, mas Combo nunca aparece.
- **B:** uma lista curada de cartas-chave de combo (ex.: os exemplos citados pelo Codex). Consequência: aparece em alguns decks, mas exige manutenção manual.

**Q13. Onde a categoria aparece?**
- **A (recomendada):** um campo e um filtro próprios (`strategy`), sem alterar `archetype_label`. Consequência: os filtros e links atuais (`deck_search.rb:72`; `twda_decks/index.html.erb:73-74`) continuam válidos.
- **B:** concatenada ao rótulo ("Ventrue (dom pre) · Vote"). Consequência: um só texto, mas muda todos os valores de `archetype_label` (a saída exibida do TWDA-19) e quebra os links e filtros já usados.

### Item 5, pares

**Q14. O que muda na carta-semente principal, que hoje já aparece pelo nome?**
- **A (recomendada):** o nome vira link para a página da carta (fora do frame) e fica em destaque (negrito). Consequência: mudança pequena e testável por integração.
- **B:** só o link, sem destaque. Consequência: mínimo.
- **C:** nada muda, só se acrescentam os demais pares. Consequência: zero risco, mas sem navegação para a semente.

**Q15. Como abrir os demais pares?**
- **A (recomendada):** um `<details>` "Ver outros pares (N)" renderizado no servidor junto com a página, com todos os pares da candidata, ordenados por decks em comum. Consequência: uma query a mais por página, sem JavaScript, coberto por integração (AD-014).
- **B:** um frame lazy por candidata, carregado ao abrir. Consequência: menos dados na primeira carga, mas o comportamento em navegador fica sem teste (AD-014) e há uma requisição por clique.
- **C:** uma página separada por candidata. Consequência: sai do painel e quebra o fluxo.

**Q16. Quantos pares listar?**
- **A (recomendada):** todos (limitados às sementes distintas do deck). Consequência: lista completa. Em decks grandes pode passar de 50 linhas dentro do `<details>`.
- **B:** os 10 maiores, com "e mais N". Consequência: compacto, mas esconde parte da evidência.

### Item 6, grupos legais

**Q17. O que mostrar quando o filtro (agora ligado por padrão) esconde toda a cripta porque o deck já é ilegal?**
- **A (recomendada):** um aviso em pt-BR, por exemplo "A cripta do deck já combina grupos ilegais; nenhuma carta de cripta com grupo passa neste filtro. Desmarque-o para ver todas." Consequência: explica o vazio e mantém a regra do SUG-07.
- **B:** nada. Consequência: o painel de cripta fica vazio sem explicação.
- **C (revoga em parte a decisão 6):** desligar o filtro automaticamente para decks já ilegais. Consequência: sem vazio, mas abre uma exceção ao "LIGADO por padrão".

### Item 7, "só as que tenho"

**Q18. Que controle usar?**
- **A (recomendada):** um checkbox novo, "Somente cartas que tenho" (desligado). Ao ligá-lo, a coluna "Coleção" também aparece. O destaque atual continua independente. Consequência: dois checkboxes, e o SUG-08 fica intacto.
- **B:** um seletor único "Coleção: ignorar / destacar / somente as que tenho". Consequência: um controle mais claro, mas muda o parâmetro `owned` existente e os testes da F5.
- **C:** um checkbox novo que não liga a coluna. Consequência: o filtro esconde a carta sem mostrar quantas cópias o usuário tem.

### Item 8, G-04

**Q19. Como tratar comentário inline na linha de carta?**
- **A (recomendada):** cortar a partir de um espaço seguido de `--` (`\s+--`) nas duas seções, antes de resolver o nome, e descartar o comentário. Atualizar a ajuda da tela e registrar o limite restante. Consequência: resolve as três linhas da reprodução. É seguro porque nenhum nome do catálogo contém `--`.
- **B:** A, mais `//` como marca (igual ao KRCG). Consequência: cobre mais listas. Também é seguro: 0 nomes do catálogo contêm `//` ou `*` (SELECT em `cards`).
- **C:** cortar em 2+ espaços também na biblioteca (como a cripta). Consequência: resolve `Alamut          -- ...`, mas não `Govern the Unaligned -- single space`.
- **D:** manter o limite, só documentar na ajuda e restaurar o risco no `STATE.md`. Consequência: sem código, e a colagem TWDA com comentário continua exigindo edição manual.

---

## Agent's Discretion

Nenhuma. Não houve "você decide" nesta rodada.

## Declined / Undiscussed Gray Areas → Assumptions

Registradas em `spec.md`, seção Assumptions:

- Resposta 404 para não-admin.
- Cópias anteriores sem registro de origem.
- Base da frequência inalterada pelo filtro de posse.
- Usuários existentes começam com a preferência de estilo ligada.

---

## Specific References

- Codex of the Damned, Archetype Categories: https://www.codex-of-the-damned.org/en/strategy/archetype-categories.html
- vtesdecks backend (Apache-2.0): https://github.com/Zavierazo/vtesdecks-back
- KRCG parser (MIT): https://github.com/lionel-panhaleux/krcg/blob/master/krcg/parser.py
- VEKN forum, Archetype Decks: https://www.vekn.net/forum/deck-clinic/77185-archetype-decks

## Deferred Ideas

- **Demanda B: tela administrativa de importação da TWDA (item 3).**
  - Palavras do usuário: "F4: tela de administracao para importar a TWDA (exige perfil admin e autorizacao; definir quem e admin e o tratamento seguro do upload)."
  - Pesquisa: "Item 3" acima.
  - Perguntas abertas para essa demanda: Q7 (quem é admin), Q8 (execução; a opção sem upload foi descartada) e Q9 (histórico).
- **Demanda C: categoria de estratégia (item 4).**
  - Palavras do usuário: "F4 arquetipo: somar categoria de estrategia (Bleed, Vote, Wall, Toolbox, Rush, Combo, como no Codex of the Damned) ao arquetipo por cla+disciplinas; regras de classificacao precisam de spec e aprovacao."
  - Pesquisa: "Item 4" acima.
  - Perguntas abertas para essa demanda: Q10–Q13.
- Importação do catálogo VEKN pela tela admin (hoje só por rake).
- Categoria de estratégia também para os decks do usuário (o pedido cobre só o arquétipo TWDA).
- Correção do registro desatualizado de G-03 em `deck-builder/validation.md` e restauração do risco de G-04 no `STATE.md`. Fora do escopo de edição desta demanda: o `STATE.md` não pode ser editado aqui.
