# Deck Builder Context

**Gathered:** 2026-11-24  
**Spec:** `.specs/features/deck-builder/spec.md`  
**Status:** Needs input; recomendações adotadas por padrão até revisão.

## Feature Boundary

CRUD de decks VTES pessoais, legalidade estrutural da cripta e biblioteca, estatísticas, importação/exportação de listas em texto, publicação pública opcional e comparação de quantidades do deck com coleção por impressão. Depende do catálogo F1 e da coleção F2. Sugestões, TWDA, motor de jogo, compras e regras de formato de torneio estão fora desta fase.

## Research Findings

- O projeto não possui models, controllers, views, rotas ou testes de deck ainda. Usa Rails, PostgreSQL relacional (AD-002/003), IDs VEKN para cartas, `Card.kind` (`crypt`/`library`), `Card.crypt_group` como string que inclui `1`–`7` e `ANY`, `Card.capacity`, `Card.clans`, `Card.card_types`, disciplinas estruturadas e `Printing` por carta × set. Ver `.specs/features/card-catalog/design.md` e `db/schema.rb`.
- F2 exige autenticação e escopa consultas por `Current.user`; `CollectionItem` aponta para `Printing`, com quantidade, condição e idioma, e F2 preserva a coleção diante de importação inválida. Decks devem manter IDs de carta e consultar impressões/itens da coleção sem apagar nem alterar esses itens. Ver `.specs/features/collection/design.md`, `app/models/collection_item.rb` e AD-005/009.
- O rulebook atual publicado pela VEKN define cripta com pelo menos 12 cartas e sem máximo; biblioteca de 60 a 90; grupos de vampiros em um único grupo ou em dois consecutivos. O catálogo também classifica `ANY`, cuja semântica no validador do deck não é explicitada pelo schema. Fonte: [VEKN Rulebook, Deck Construction](https://www.vekn.net/rulebook).
- O VTES Tournament Archive aceita decklist em texto simples ou URL snapshot VDB e mostra `1x [Card Name]` como formato manual. A documentação do KRCG confirma parser de texto com seções Crypt/Library e serializadores TWDA/TXT/VDB/Lackey; identifica fetch de deck Amaranth. Fontes: [folheto do VTES Tournament Archive](https://static.krcg.org/data/tournament/infoleafletForPlayers01.pdf), [KRCG: TWDA and decks](https://github.com/lionel-panhaleux/krcg#twda-and-decks), [VTES Static Files](https://static.krcg.org/).
- Amaranth e Lackey são formatos reconhecidos na prática; não há no repositório dependência ou contrato de importação para esses formatos. Esta spec recomenda aceitar o núcleo comum texto com cabeçalhos de seção e linhas quantidade/nome; conversão integral de metadados TWDA e arquivos próprios de Lackey não fica prometida.
- O Rulebook também determina que não há limite máximo de cartas por nome em cripta ou biblioteca dentro dos totais aplicáveis; a spec não inventa regra de singleton.

## Áreas cinzentas

Cada pergunta registra a opção recomendada primeiro. Como não há resposta do usuário nesta rodada, a recomendação indicada fica adotada por padrão e foi registrada como premissa em `spec.md`.

### DKB-01 — Identidade de carta no deck e confronto com impressões

**Pergunta:** Como o deck referencia cartas e apresenta o inventário da F2?

- **A — Recomendada, adotada:** Deck guarda a carta lógica (`card_id`); compara o total requerido com cópias da coleção em todas as impressões e apresenta o total disponível discriminado por impressão. Consequência: edições diferentes contam para a necessidade da mesma carta, com rastreabilidade de quais impressões estão na coleção.
- **B:** Deck exige uma impressão escolhida por linha e só essa impressão conta como possuída. Consequência: precisão de edição, mas montar e importar deck exige escolher set para cada carta.
- **C:** Deck guarda carta lógica e exibe apenas o total agregado, sem detalhamento de impressão. Consequência: fluxo simples, mas esconde a origem física da quantidade possuída.

**Padrão adotado:** A.

### DKB-02 — Edição de decks ainda ilegais

**Pergunta:** A legalidade deve impedir salvar uma lista incompleta ou fora dos limites?

- **A — Recomendada, adotada:** Salvar rascunhos ilegais e exibir cada problema; recalcular ao editar. Consequência: permite montar por etapas e mantém a legalidade visível.
- **B:** Bloquear qualquer salvamento até atender a todas as regras. Consequência: impede rascunhos incompletos e dificulta iniciar a montagem.
- **C:** Salvar livremente e mostrar legalidade somente quando solicitado. Consequência: menos interrupção, mas erros podem passar despercebidos durante a edição.

**Padrão adotado:** A.

### DKB-03 — Contrato de importação/exportação textual

**Pergunta:** Qual subconjunto dos formatos usados em TWDA, Lackey e Amaranth é obrigatório na F3?

- **A — Recomendada, adotada:** Importar cabeçalhos Crypt/Library e linhas `quantidade x nome`, tolerando metadados comuns de cabeçalho TWDA; exportar uma lista canônica com seções, linhas e totais. Consequência: cobre colagem e round-trip comum sem prometer reproduzir arquivos específicos de todas as ferramentas.
- **B:** Implementar conversores completos e separados para TWDA, Lackey e Amaranth. Consequência: maior compatibilidade, mas mais formatos e casos de borda para manter.
- **C:** Importar apenas o formato canônico próprio da aplicação. Consequência: parser menor, mas exige conversão manual de listas externas.

**Padrão adotado:** A.

### DKB-04 — Resolução de nomes ambíguos no texto

**Pergunta:** O que fazer quando nome de carta importado não identifica uma carta única?

- **A — Recomendada, adotada:** Não aplicar a prévia enquanto houver linha ambígua; mostrar linha e candidatos para resolução explícita pelo usuário. Consequência: evita atribuir a carta errada, com uma etapa adicional para homônimos.
- **B:** Escolher a primeira correspondência do catálogo. Consequência: importação mais rápida, com risco de erro silencioso em homônimos/variantes.
- **C:** Exigir ID VEKN em cada linha, mantendo o nome apenas para leitura. Consequência: resolução inequívoca, mas deixa de aceitar listas comuns por nome sem conversão.

**Padrão adotado:** A.

### DKB-05 — Cartas do grupo `ANY`

**Pergunta:** Como `ANY` entra na verificação de grupos consecutivos da cripta?

- **A — Recomendada, adotada:** Tratar `ANY` como neutro: não altera a faixa de grupos concretos, que continua limitada a um grupo ou dois consecutivos. Consequência: compatível com cartas antigas sem grupo numérico, sem permitir misturar grupos concretos incompatíveis.
- **B:** Tratar `ANY` como grupo incompatível com qualquer grupo numérico. Consequência: regra conservadora e simples, mas rejeita decks com cartas sem grupo numérico.
- **C:** Ignorar validação de grupos se a cripta tiver ao menos uma carta `ANY`. Consequência: permite essas cartas, porém elimina a proteção contra mistura de grupos incompatíveis.

**Padrão adotado:** A.

### DKB-06 — Visibilidade e permissões

**Pergunta:** Quem pode ver, criar e alterar decks?

- **A — Recomendada, adotada:** Deck privado por padrão; proprietário autenticado controla o CRUD e a visibilidade; qualquer visitante pode ler somente decks marcados como públicos. Consequência: compartilhamento explícito sem expor rascunhos.
- **B:** Todo deck é privado, sem publicação nesta fase. Consequência: proteção simples, mas omite a entrega “decks públicos” do roadmap.
- **C:** Todos os decks são públicos por padrão, com opção de ocultar. Consequência: compartilhamento imediato, mas aumenta o risco de publicação involuntária.

**Padrão adotado:** A.

## Implementation Decisions

### Regras do domínio

- Aplicar mínimos/máximos publicados no rulebook VEKN: cripta >= 12 e sem máximo; biblioteca entre 60 e 90 inclusive.
- Para grupos concretos, permitir um grupo ou dois consecutivos. O grupo `ANY` será neutro conforme DKB-05; nenhum limite de cópias por nome será inventado.
- Os nomes das cartas permanecem os dados oficiais do catálogo em inglês; textos de interface e erros vêm de `pt-BR`, conforme AD-007.

### Importação e coleção

- IDs VEKN distinguem cartas homônimas no catálogo. A prévia precisa resolver nomes de modo inequívoco e não aplicar parcialmente uma lista com linha desconhecida ou ambígua.
- Deck referencia carta lógica; a coleção permanece vinculada a impressões. A comparação agrega quantidades da carta entre impressões e expõe o detalhamento por impressão.

### Acesso

- Operações de edição pertencem ao dono autenticado, como F2. A leitura pública é somente para decks publicados; coleção nunca é exposta na página pública.

### Agent's Discretion

- Layout, paginação, URL legível, mensagens específicas, limites técnicos do texto e apresentação visual de estatísticas ficam para Design, desde que cumpram a spec e AD-007.
- A estratégia de persistência, transações, autorização e concorrência fica para Design e deve seguir o padrão relacional do projeto.

## Specific References

- [VEKN Rulebook](https://www.vekn.net/rulebook) — construção do deck e grupos.
- [VTES Tournament Archive — envio de decklists](https://static.krcg.org/data/tournament/infoleafletForPlayers01.pdf) — texto simples, snapshot VDB e `1x [Card Name]`.
- [KRCG — parser/serializadores de deck](https://github.com/lionel-panhaleux/krcg#twda-and-decks) — texto com seções, TWDA, TXT, VDB, Lackey e Amaranth.
- AD-002, AD-003, AD-005, AD-007 e AD-009 em `.specs/STATE.md`; schema e relações de F1/F2 em `db/schema.rb` e modelos existentes.

## Deferred Ideas

- Conversores de fidelidade integral para formatos proprietários do Lackey ou Amaranth.
- Importar decks a partir de URLs de terceiros, TWDA, arquétipos ou resultados de torneio.
- Sinergia, recomendações, perfil de estilo, proxies, negociação e regras de formatos específicos.

## Decisões adotadas (modo autônomo)

Usuário ausente; sem resposta em ~5 min (2026-11-24). Adotadas as opções recomendadas: DKB-01 A, DKB-02 A, DKB-03 A, DKB-04 A, DKB-05 A, DKB-06 A. Spec considerada aprovada por antecipação (validate_spec --strict sem erros).

## Ratificação na revisão (2026-11-29)

Resposta do usuário em questionário no Orquestrador principal. Demanda das mudanças: `.specs/features/usability-adjustments/`.

- Ratificadas sem mudança: as demais decisões, inclusive DKB-01..06 que estavam adotadas em modo autônomo.
- Mudança (G-04): na importação em texto, o trecho a partir de espaço seguido de `--` passa a ser descartado nas linhas de cripta e biblioteca (Q19-A, 2026-11-29).
