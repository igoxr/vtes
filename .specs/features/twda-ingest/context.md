# TWDA Ingest Context

**Gathered:** 2026-11-24  
**Spec:** `.specs/features/twda-ingest/spec.md`  
**Status:** Discuss fechado em 2026-11-24 (modo autônomo): usuário ausente, sem resposta ao quadro em ~5 min; adotada a opção A (recomendada) em Q1–Q7. Spec considerada aprovada por autorização antecipada do usuário (validate_spec --strict: 0 erros).

## Feature Boundary

Importar a exportação JSON da KRCG, ligar linhas ao catálogo VEKN sem perder referências não resolvidas, oferecer navegação/busca pública de decks vencedores, atribuir arquétipo determinístico e permitir copiar linhas resolvidas para um deck privado da F3. A F4 não altera o parser textual da F3 nem baixa a fonte pela rede.

## Research Findings

### Amostra real examinada

Fonte já presente no ambiente: `/tmp/claude-1831212669/twda/twda.json`, 30.592.406 bytes (~29,2 MiB / 30,6 MB decimal), JSON UTF-8. Inspeção feita com `python3 -I` sem imprimir o arquivo inteiro. Top-level é um objeto de 4.709 entradas indexado por ID externo. Todos os 4.709 IDs são únicos; os IDs são strings UUID (um exemplo é `0bbf344e-f63e-41bf-9b74-0fc82e91ae61`, outros são numéricos em forma de string como `10008`). Cada deck tem lista de cartas; 174.112 linhas no total, 3.743 IDs distintos de carta, nenhuma repetição do mesmo ID dentro de um deck. Tamanhos de lista mais comuns: 37 linhas (318 decks), 36 (310), 38 (272), 35 (268), 39 (267); uma linha do JSON representa carta com quantidade própria.

Chaves completas no nível deck: `author`, `cards`, `comment`, `event`, `id`, `name`, `player`, `raven`, `score`. Os oito campos estão presentes em todos os registros e têm respectivamente tipos string, lista, string, objeto, string, string, string, inteiro e objeto ou `null`. `author` e `comment` são strings vazias quando não preenchidos; não são nulos.

Chaves completas de `event`: `country`, `date`, `end_date`, `finals`, `format`, `name`, `online`, `place`, `players_count`, `rounds`, `url`. Todas estão presentes; `country` é objeto ou nulo (132 nulos), `end_date` string ou nulo (4.657 nulos), as demais têm tipo estável: data/nome/formato/local/url strings, `finals` e `online` booleanos, jogadores e rounds inteiros. País tem chaves `code`, `continent`, `flag`, `name`; países são objetos ou nulo. `score` é objeto ou nulo (1.757 nulos); objeto tem `finals_vp`, `round_gw`, `round_vp`, `win`, com valores float, int, float e bool. Não há subchaves ausentes nos eventos ou scores que existem.

Chaves completas em cada linha de `cards`: `comment`, `count`, `id`, `kind`, `printed_name`, `suffix`, `types`, `unicity_suffix`; nenhuma chave ausente ou nula na amostra completa. Tipos: string, inteiro, inteiro, string, string, lista de strings, string, string. Os tipos observados em `kind` são `Crypt` e `Library`; `types` é lista, e `count` inteiro. Há comentário no deck em 2.407 decks e comentário de linha em 1.072 linhas. O formato, portanto, não exige separar comentários inline de nomes: já são campos JSON independentes.

### Relação com o catálogo

`Card.id` é a chave primária VEKN, sem sequência gerada, e o importador F1 carrega diretamente a coluna `Id` dos CSVs. As fixtures VEKN mostram biblioteca 100001–100006 e cripta 200001–200006; a amostra TWDA traz esses mesmos IDs e os mesmos nomes (por exemplo, 100001 `.44 Magnum`). O contrato esperado é ligar `cards[].id` a `Card.id`, conferindo tipo `Library` → `library` ou `Crypt` → `crypt`. `printed_name`/`suffix` não devem substituir o ID como identidade: podem representar rótulo e variante textual recebidos da fonte.

Comparação com as fixtures CSV locais: elas contêm só 12 cartas. Todas as 12 aparecem entre os 3.743 IDs distintos usados na amostra; 3.731 IDs distintos não estão nessas fixtures. Essa diferença **não prova** ausência no catálogo completo: as fixtures são pequenas e não foi possível consultar uma carga integral em `db/`. A taxa real de não resolvidas deve ser medida na importação integral. Não foi baixado outro arquivo.

### Amostra versionada

`test/fixtures/files/twda_sample.json` contém oito registros completos extraídos da amostra original (sem sintetizar metadados), 312 linhas de carta e cerca de 95 KB. Inclui ID conhecido no catálogo de fixture, IDs não cobertos por essas fixtures, comentário de deck, comentários por carta, país nulo, score nulo, evento online e nome com diacrítico. O fixture serve para parser e reconciliação sem incorporar os ~30 MB da fonte.

### Padrões encontrados no projeto

- AD-002/003: Rails 8.1, PostgreSQL e domínio relacional; não há uso de `jsonb` no domínio.
- F1: `Card.id` contém o ID VEKN; `Card.kind` usa `crypt`/`library`; `Card.clans` e `Card.disciplines` são relações estruturadas; `Catalog::CardReference` resolve nomes e variantes textuais sem escolher ambiguidades.
- `Catalog::ImportResult` define o padrão `success`, `counts`, `errors`, `warnings`, método `success?` e mensagens traduzidas.
- `Catalog::Importer` valida todo o dataset antes de aplicar em transação; usa advisory transaction lock e captura FK RESTRICT em podas.
- F3: `Deck` pertence a `User`; `DeckCard` referencia `Card` e usa FK RESTRICT (AD-010); método `Deck#replace_lines!` substitui linhas sob lock. Copiar deve criar outro deck por fluxo de domínio, não reaproveitar ou tornar público o registro TWDA.
- Não existe papel de administrador no código atual. Operação segura observada é tarefa local, não endpoint público mutável.
- i18n `pt-BR` obrigatório (AD-007); deck TWDA é dado externo e deve ser somente leitura.

## Áreas cinzentas

Cada pergunta é dirigida ao orquestrador. A primeira opção é a recomendada; suas consequências estão explicitadas. A spec usa os padrões recomendados até haver resposta.

### Q1 — Quais metadados persistir?

**Pergunta:** Como representar os campos do objeto deck e evento da KRCG no banco?

- **A — Recomendada (assumida):** tabelas relacionais para evento, deck, linhas, placar e país, com colunas tipadas para cada campo conhecido e valores opcionais nulos. Consequência: filtros e integridade SQL claros, com migrações explícitas se a fonte evoluir.
- **B:** persistir só os campos usados pela listagem/detalhe e descartar os demais (`author`, `raven`, score detalhado etc.). Consequência: esquema menor, mas perde informação disponível e pode exigir nova importação para recuperá-la.
- **C:** guardar objeto bruto inteiro em `jsonb`. Consequência: acompanha mudanças da fonte com menos migrações, mas contraria AD-003 e piora integridade/consulta relacional.

### Q2 — Como ligar cartas?

**Pergunta:** Qual referência define a identidade da carta na TWDA?

- **A — Recomendada (assumida):** `cards[].id` liga a `Card.id`, validando o tipo, enquanto a linha preserva ID externo, nome impresso, sufixos e comentário. Consequência: precisão estável mesmo com nomes variantes; linhas não resolvidas continuam legíveis.
- **B:** resolver pelo `printed_name` via `Catalog::CardReference`. Consequência: tolera IDs de fonte divergentes, mas nomes ausentes/ambíguos exigem decisão e podem deixar resolução manual extensa.
- **C:** ligar pelo ID quando possível e fallback automático por nome. Consequência: maximiza associações, porém um fallback pode escolher incorretamente homônimo/variante sem revisão.

### Q3 — A poda do catálogo deve ser bloqueada por TWDA?

**Pergunta:** O que acontece se a reimportação F1 remover carta usada por uma linha histórica TWDA?

- **A — Recomendada (assumida):** `card_id` anulável com `ON DELETE SET NULL`; manter ID VEKN externo e snapshot do rótulo. Consequência: F1 continua reconciliando a fonte canônica e o histórico TWDA permanece consultável, mas essa linha deixa de abrir a página atual da carta.
- **B:** FK `ON DELETE RESTRICT` como `deck_cards`. Consequência: protege vínculos navegáveis, mas uma única linha TWDA impediria a poda do catálogo e poderia fazer cada carga F1 falhar indefinidamente.
- **C:** `ON DELETE CASCADE` para remover a linha TWDA junto com a carta. Consequência: simplifica a FK, mas uma sincronização de catálogo apagaria parte de decks históricos.

### Q4 — Qual interface operacional importa a fonte?

**Pergunta:** Como o operador inicia e autoriza a importação?

- **A — Recomendada (assumida):** tarefa rake local que recebe caminho de arquivo; sem tela admin enquanto não existir autorização administrativa. Consequência: operação explícita e sem endpoint aberto, mas requer acesso ao ambiente da aplicação.
- **B:** tela admin autenticada, criando papel/permissão administrativa nesta feature. Consequência: operação acessível pelo navegador, ampliando escopo de identidade/autorização.
- **C:** importar automaticamente no deploy/boot ao detectar arquivo. Consequência: reduz ação manual, mas acopla publicação/boot a uma carga pesada e cria risco de reexecução inesperada.

### Q5 — Como definir arquétipo sem taxonomia editorial?

**Pergunta:** Qual critério gera a faceta de arquétipo repetível a partir do catálogo?

- **A — Recomendada (assumida):** maior contagem de cópias de cripta por clã; empate pelo nome normalizado; tags de disciplinas presentes em pelo menos metade das cópias do clã dominante, ordenadas alfabeticamente. Consequência: classificação objetiva e recalculável, embora seja uma aproximação mecânica do arquétipo estratégico.
- **B:** clã mais frequente e disciplinas escolhidas/editoradas por operador. Consequência: rótulos melhores para jogadores, mas requer curadoria e fluxo administrativo que a fonte não fornece.
- **C:** não persistir nem calcular arquétipo nesta fase. Consequência: evita rótulos contestáveis, mas deixa incompleta a entrega de arquétipos da F4 e o filtro do roadmap.

### Q6 — O que “copiar” significa?

**Pergunta:** Como iniciar um deck pessoal a partir de uma lista TWDA?

- **A — Recomendada (assumida):** criar novo deck privado do usuário com linhas resolvidas e mostrar/omitir linhas não resolvidas após informar a contagem. Consequência: cópia editável sem modificar origem; usuário pode completar depois as linhas ausentes.
- **B:** exigir que todas as cartas estejam resolvidas antes de copiar. Consequência: cópia sempre completa, mas uma referência antiga ou ausente bloqueia todo o fluxo.
- **C:** permitir cópia para usuário anônimo como deck público temporário. Consequência: reduz atrito, mas exige novo ciclo de vida/posse e não cabe no modelo de decks pessoais da F3.

### Q7 — O que fazer com G-04 da F3?

**Pergunta:** A F4 deve também alterar o importador de texto existente para cortar comentários `--`/`#` inline?

- **A — Recomendada (assumida):** deixar fora; importar comentário do JSON pelo campo `cards[].comment` como dado próprio. Consequência: escopo F4 fica isolado e G-04 permanece conhecido no parser de texto F3.
- **B:** corrigir o parser F3 junto da F4, definindo sintaxe de comentários. Consequência: melhora importação textual, mas mistura um fluxo anterior e exige regras de escape para nomes/comentários.
- **C:** remover comentários das linhas TWDA. Consequência: modelo menor, mas descarta contexto editorial já estruturado pela KRCG.

## Implementation Decisions

### Padrões adotados para especificar

- As escolhas recomendadas Q1–Q7 são pressupostos operacionais para fechar a spec; o orquestrador pode substituí-las antes de Design/Tasks.
- Relacionar carta pelo ID VEKN e preservar a apresentação original da fonte. `Catalog::CardReference` é reutilizado para resolução textual apenas se houver uma decisão futura de fallback, não como autoridade da ligação atual.
- Tratar o catálogo como fonte canônica e a TWDA como arquivo histórico: vínculo interno anulável para poda, snapshot da linha mantido.
- Arquétipo é classificação mecânica, não promessa de taxonomia editorial oficial. Derivar ou recalcular com a mesma regra e apresentar como aproximação.
- A página TWDA é pública e somente leitura; cópia cria `Deck` privado no escopo de `Current.user`, com as regras de propriedade da F3.
- A carga é local, atômica e idempotente, com resultado no formato `ImportResult`.
- G-04 não altera a F4: comentários estruturados não passam pelo parser textual F3.

### Agent's Discretion

O Design define limites práticos de tamanho/lote e paginação, índices, estratégia de lock, detalhes de reconciliação de eventos, associação de linhas duplicadas da fonte e apresentação visual. Deve preservar o contrato de campos e as consequências registradas nas opções assumidas.

## Specific References

- `.specs/ROADMAP.md` — objetivo F4 e dependências F1/F3.
- `.specs/STATE.md` — AD-003, AD-004, AD-007, AD-009, AD-010, AD-011; Handoff e G-04.
- `app/models/catalog/card_reference.rb`, `app/models/catalog/import_result.rb`, `app/models/catalog/importer.rb` — padrões F1.
- `app/models/card.rb`, `app/models/deck.rb`, `app/models/deck_card.rb`, `db/schema.rb` — IDs e relações F1/F3.
- `test/fixtures/files/twda_sample.json` — amostra representativa sem conexão de rede.
- Fonte já baixada examinada: `/tmp/claude-1831212669/twda/twda.json` (KRCG, caminho de ambiente, não versionar a fonte completa).

## Deferred Ideas

- Sincronização periódica automática e download HTTP da KRCG.
- Curadoria manual, múltiplos arquétipos editoriais e histórico de versões de classificação.
- Corrigir G-04 no parser textual da F3 em demanda própria.
- Estatísticas, coocorrência e sugestões personalizadas de F5/F6.
## Decisões do Arquiteto (2026-11-24, modo autônomo)
- **D1 — A (adotada):** nome de deck vazio é válido (670 decks reais); só chave ausente ou valor não textual rejeita a carga (ajusta a leitura da TWDA-02). A tela mostra "Deck sem nome de %{player}".
- **D2 — A (adotada, AD-013 na T16):** o evento é identificado pela combinação normalizada de URL, nome, data, local e país, nunca só pela URL (9 URLs reais compartilhadas por eventos distintos).

## Ratificação na revisão (2026-11-29)

Resposta do usuário em questionário no Orquestrador principal. Demanda das mudanças: `.specs/features/usability-adjustments/`.

- Ratificadas sem mudança: as demais decisões, inclusive D1, D2, AD-012 e AD-013.
- Mudança: a cópia de deck TWDA registra a origem e as cartas faltantes, com selo em "Meus decks" (demanda `usability-adjustments`).
- Mudança adiada para demanda futura: tela de administração para importar a TWDA (exige papel admin e upload seguro).
- Mudança adiada para demanda futura: categoria de estratégia somada ao arquétipo (regras exigem spec e aprovação).
- O G-04 da F3, antes fora desta fase, é tratado em `usability-adjustments`.
