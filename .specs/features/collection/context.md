# Collection Context

**Gathered:** 2026-11-22  
**Spec:** `.specs/features/collection/spec.md`  
**Status:** Q1–Q9 approved; Q4 amended by D1:B and Q5/COL-10 by D2:A (2026-11-22)

## Feature Boundary

Coleção privada vinculada às impressões de F1, registrando quantidade, condição e idioma por item, com manutenção manual e importação/exportação CSV. Não inclui compartilhamento, preços, scanner ou integração com decks nesta fase.

## Research Findings

- O VDB descreve inventário que reaproveita a busca de cripta/biblioteca, permite adicionar cartas individualmente ou por deck e mostra total possuído e quantidade usada em decks. A F2 só precisa do inventário por enquanto; a relação com decks permanece F3. Fonte: [documentação do VDB](https://vdb.im/documentation).
- A página pública do Amaranth descreve busca de cartas e criação/compartilhamento/impressão de decks. Não encontrei documentação pública de coleção própria nem de CSV; isso não prova ausência de funções fora da página consultada. Fontes: [Amaranth](https://amaranth.vtes.co.nz/) e [Help (indisponível na consulta)](https://amaranth.vtes.co.nz/help).
- O Deckbox permite importar e exportar coleções em CSV e recomenda UTF-8 para preservar caracteres especiais. Fonte: [Exporting and Importing Data](https://deckbox.org/help/exports_and_imports).
- Formatos de inventário de outros jogos incluem quantidade, edição/impressão, condição e idioma, mas os nomes de colunas e vocabulários variam entre ferramentas. A especificação do CSV próprio evita prometer compatibilidade automática com qualquer fornecedor. Fonte: [formatos de importação do MTGGoldfish](https://www.mtggoldfish.com/help/import_formats).
- O schema de F1 representa `printings` como relação única `(card_id, card_set_id)` e já contém `users` e `sessions`. `Printing` pertence a `Card` e `CardSet`; `Current.user` deriva da sessão. F2 deve manter a posse do usuário e a referência por impressão (AD-005).
- Decisões de projeto aplicáveis: PostgreSQL relacional (AD-002), sem `jsonb` (AD-003), impressão como identidade do item (AD-005) e código em inglês/UI em pt-BR (AD-007).

## Questions

Q1–Q9 foram respondidas e estão aprovadas conforme as opções escolhidas. As consequências abaixo registram os trade-offs considerados.

### Q1 — Quais condições de carta aceitar? — Approved: A

- **A (aprovada):** Near Mint, Lightly Played, Moderately Played, Heavily Played e Damaged, além de condição vazia. Escala curta, conhecida em inventários de jogos de cartas.
- **B:** Mint, Near Mint, Excellent, Good, Played, Poor e Damaged, além de vazia. Preserva gradações mais finas, mas aumenta diferenças de interpretação entre usuários.
- **C:** texto livre além de vazio. Mais flexível, porém dificulta filtros e consolidação de itens.

### Q2 — Qual conjunto de idiomas oferecer? — Approved: A

- **A (aprovada):** lista fechada inicial de inglês, português, espanhol, francês, alemão e italiano, com idioma vazio permitido. Evita digitação inconsistente; idiomas adicionais não fazem parte da lista aprovada nesta decisão.
- **B:** qualquer idioma ISO 639-1, com nomes localizados em pt-BR. Amplo e padronizado, mas inclui idiomas sem impressão conhecida no catálogo.
- **C:** texto livre. Aceita qualquer rótulo, mas causa variantes como `Português`, `Portuguese` e `PT`.

### Q3 — Como combinar exemplares iguais? — Approved: A

- **A (aprovada):** uma linha agregada por impressão + condição + idioma, com quantidade positiva. Facilita totais e reduz linhas; exemplares individualmente identificáveis não são representados.
- **B:** uma linha por exemplar com quantidade implícita 1. Permite observações futuras por cópia, mas aumenta volume e complexidade sem campo solicitado.
- **C:** uma linha agregada por impressão, sem separar condição ou idioma. Mais simples, porém perde os atributos pedidos quando os exemplares diferem.

### Q4 — Qual contrato de CSV adotar? — Approved: A (emendada por D1:B)

- **A (aprovada):** CSV próprio UTF-8 com cabeçalho obrigatório e colunas `set_abbrev`, `card_name`, `quantity`, `condition`, `language`; `set_abbrev` + `card_name` identifica a impressão, e o exportador produz o mesmo formato. É explícito e permite round-trip por impressão.
- **Emenda D1:B (aprovada em 2026-11-22, fase de design):** acrescenta a 6ª coluna opcional `card_id` (ID VEKN da carta, estável por AD-004). A exportação sempre a preenche; na importação, `card_id` + `set_abbrev` identifica a impressão quando presente, e `set_abbrev` + `card_name` continua valendo quando ausente. Motivo: no catálogo real, 26 pares nome × expansão (52 impressões de cripta, base/avançada ou grupos diferentes) não se distinguem pelo nome, o que quebraria o round-trip da COL-09. Alternativas descartadas: sufixo `(G<n> ADV)` no `card_name` (D1:A) e aceitar a perda (D1:C).
- **B:** aceitar somente a saída nativa da própria aplicação e não documentar colunas para edição manual. Minimiza ambiguidade, mas dificulta migração e construção de CSVs externos.
- **C:** compatibilidade com um formato externo específico (indique qual). Facilita migração dessa ferramenta, mas acopla regras às suas variações.

### Q5 — Como a importação afeta itens existentes e duplicatas? — Approved: A (detalhamento em Q9)

- **A (aprovada):** depois da prévia e confirmação, substituir a coleção pelas linhas válidas; somar quantidades de linhas com a mesma chave (impressão + condição + idioma). Cancelar preserva a coleção anterior. Q9 especifica como a prévia e o relatório tratam linhas rejeitadas.
- **B:** mesclar com a coleção existente somando quantidades de chaves iguais; ignorar ou rejeitar duplicatas dentro do arquivo. Preserva itens anteriores, mas repetir o mesmo arquivo duplica quantidades.
- **C:** prévia com escolha por linha entre substituir, somar ou ignorar. Mais controle, com fluxo e interface maiores.

### Q6 — Quem pode acessar e ver uma coleção? — Approved: A

- **A (aprovada):** somente o proprietário autenticado; nenhuma URL pública. Protege informação de posse e mantém escopo pessoal.
- **B:** proprietário e qualquer pessoa com link não listado. Permite compartilhamento simples, mas o link vira credencial de acesso.
- **C:** coleção pública no perfil, com opção de ocultar. Dá visibilidade comunitária, mas amplia privacidade e controle de acesso.

### Q7 — Quais limites iniciais aplicar? — Approved: A

- **A (aprovada):** até 9.999 cópias por linha, arquivo de 5 MiB e 10.000 linhas de dados; rejeitar o arquivo todo ao exceder. Limites explícitos e suficientes para uso pessoal comum.
- **B:** quantidade até 999 por linha, arquivo de 1 MiB e 2.000 linhas. Reduz processamento e cobre coleções menores.
- **C:** quantidade e linhas limitadas apenas pelo tipo numérico/banco, com limite de arquivo de 20 MiB. Menos fricção, mas pode exigir processamento mais pesado.

### Q8 — O que fazer quando uma linha não identifica exatamente a impressão? — Approved: C

- **A (recomendada):** exigir expansão e nome; rejeitar referências desconhecidas ou ambíguas, mantendo a coleção atual intacta. Não associa cópias à impressão errada.
- **B:** tentar expansão + nome e, se houver ambiguidade, escolher a impressão mais recente. Reduz rejeições, mas pode atribuir posse à edição errada.
- **C (aprovada):** importar linhas resolvidas e entregar as restantes num relatório para correção posterior. A prévia e a confirmação de Q9 conciliam a importação parcial com a substituição integral aprovada em Q5.

### Q9 — Como conciliar importação parcial (Q8:C) com substituição integral (Q5:A)? — Approved: A

- **A (aprovada):** mostrar uma prévia das linhas válidas e rejeitadas; após confirmação, substituir a coleção pelas linhas válidas, somando duplicatas, e disponibilizar relatório das rejeitadas para revisão. Cancelar ou não confirmar preserva a coleção anterior. Mantém a semântica de substituição da Q5 e evita aplicar um arquivo parcial sem revisão, mas exige etapa de prévia e significa que itens existentes ausentes das linhas importáveis serão removidos ao confirmar.
- **B:** substituir imediatamente a coleção pelas linhas válidas e disponibilizar um relatório das rejeitadas. Menos etapas, mas a coleção pode mudar antes de a pessoa revisar os erros.
- **C:** mesclar as linhas válidas com a coleção existente, somando duplicatas, e disponibilizar relatório das rejeitadas. Preserva itens existentes, mas repetir a importação aumenta quantidades e diverge da substituição aprovada em Q5.

**Emenda D2:A (aprovada em 2026-11-22, fase de design):** quando linhas duplicadas da mesma chave somam mais de 9.999, todas as linhas dessa chave são rejeitadas com `quantity_total_exceeded`; a adição manual que passaria de 9.999 também é rejeitada. Alternativas descartadas: limitar a 9.999 com aviso (D2:B) e rejeitar só as linhas que ultrapassam o total (D2:C).

**Decisão aprovada:** Q9:A. A prévia e a confirmação mantêm Q5:A, com decisão humana explícita antes de aplicar as linhas válidas. COL-12 e COL-13 em `spec.md` definem este comportamento.

## Dependencies Between Questions

- Q4 e Q8 definem a chave de identificação de cada linha importada e a resolução de linhas inválidas; Q9 define o momento e o efeito da aplicação parcial.
- Q3 e Q5 definem a chave de consolidação e o significado de duplicatas; Q9 concilia substituição com rejeições por linha.
- Q1 e Q2 definem os valores válidos aceitos no CSV e na edição manual.
- Q6 aplica-se igualmente à consulta, importação e exportação.

## Deferred to Design

- Estratégia relacional e restrições para impedir duplicatas e entradas órfãs, considerando o aviso R7 de F1 sobre exclusão de impressões usadas.
- Forma de carregar o CSV, validar limites e apresentar prévia/relatório conforme a resposta a Q9.
- Como a coleção se integra à busca existente sem antecipar o cálculo “tenho × falta” da F3.
