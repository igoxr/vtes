# Card Catalog Context

**Gathered:** 2026-11-21  
**Spec:** `.specs/features/card-catalog/spec.md`  
**Status:** Approved.

---

## Feature Boundary

Importar e manter o catálogo oficial VEKN, oferecer busca e filtros públicos para cartas de cripta e biblioteca e exibir os dados e as impressões de cada carta. Coleção, decks, TWDA, sugestões e regras permanecem nas fases do roadmap correspondentes.

---

## Implementation Decisions

### Q1 — Arquivo oficial e validação (A — Approved)

- Tratar o ZIP oficial como conjunto relacionado, validar os arquivos e cabeçalhos esperados e falhar antes de publicar se houver arquivo obrigatório ausente, estrutura incompatível ou referência inválida.
- Incluir os arquivos separados de cripta/biblioteca e os metadados/relações de impressão aplicáveis à versão do ZIP.

### Q2 — Identidade e reimportação (A — Approved)

- Usar IDs VEKN como chaves canônicas.
- Reimportação é atômica e reexecutável: atualiza o mesmo catálogo, não duplica registros, e falha sem substituir o catálogo válido anterior.

### Q3 — Busca, filtros e inspiração VDB (A — Approved)

- Busca por trecho sem distinção de caixa ou acentos; AND entre categorias diferentes e OR entre valores dentro da mesma categoria.
- A spec preserva o conjunto mínimo de filtros do roadmap: cripta (clã, disciplina/nível, capacidade, grupo, seita, título, traits e expansão); biblioteca (tipo, custos, traits e expansão). A página do VDB consultada apresenta ainda disciplina, clã/path, seita e título na biblioteca.
- A busca pode ser limitada a nome ou texto, além do escopo combinado; esse controle foi incorporado à spec como refinamento direto do requisito de procurar por nome e texto.
- O VDB documenta correspondência por substring, sem distinção de caixa, tratamento de caracteres latinos com/sem diacríticos, busca em nome/texto, controles “Only in Name” e “Only in Text”, modo Regex, traits selecionáveis, filtros de título/grupo e campos de impressão. A regra aprovada para valores múltiplos da aplicação é OR dentro da categoria; não copiar a regra AND de traits do VDB.
- Filtros de traits limitam-se aos dados estruturados disponíveis; não inferir tags a partir do texto das cartas (Q7 — Approved).

### Q4 — Acesso, navegação, detalhe e idioma (A + A — Approved)

- O catálogo é público, ordenado por nome, paginado e mantém busca/filtros durante a navegação.
- A carta é aberta por ID VEKN; nome legível na URL é opcional.
- Preservar conteúdo oficial das cartas. Apenas interface e navegação da aplicação são localizadas em pt-BR conforme AD-007.

### Q5 — Modo Regex (A — Approved)

- Oferecer modo Regex sobre o escopo de nome/texto selecionado, preservando as regras aprovadas de caixa e acentos.
- Para padrão inválido, informar erro em pt-BR, não executar a busca por esse padrão e manter os demais filtros disponíveis.

### Q6 — Filtros de impressão (A — Approved)

- Além da expansão, oferecer filtros por artista, precon, primeira impressão/reimpressão e opções relativas ao set: qualquer, somente neste set, sets mais novos, mais antigos, não mais novos ou não mais antigos.
- Valores múltiplos mantêm a semântica Q3: OR dentro da mesma categoria e AND entre categorias.

### Agent's Discretion

- Definir tamanho exato da página, layout e controles de seleção no Design, mantendo os comportamentos aprovados.
- Mapear os cabeçalhos do ZIP vigente no Design/Execute e validar as referências sem assumir um esquema imutável.
- Definir apresentação acessível dos estados vazios e valores indisponíveis, mantendo as respostas da spec.

---

## Specific References

- [VDB Crypt](https://vdb.im/crypt) e [VDB Library](https://vdb.im/library): controles visíveis e filtros disponíveis em cada tipo.
- [VDB Documentation](https://vdb.im/documentation): descreve busca parcial sem distinção de caixa, normalização de diacríticos, modo Regex, escopo por nome/texto, semântica AND/OR de traits/títulos/grupos e detalhe de carta. Fonte consultada em 2026-11-21.
- [Anúncio VEKN do CSV UTF-8](https://www.vekn.net/forum-es/generic-v-tes-discussion/66286-vtes-utilities-the-unaligned?start=24) e [mudança oficial do formato CSV](https://www.vekn.net/forum/v-tes-inventory-deckbuilding-programs/78781-official-csv-file-format-change?start=6).
- Roadmap define `vtescsv_utf8.zip` como fonte canônica e filtros mínimos da F1; AD-003 define PostgreSQL relacional, AD-004 a fonte VEKN e AD-007 inglês interno/interface em pt-BR.

## Deferred Ideas

- Importação automática via rede, histórico/versionamento de mudanças e atualização incremental por API.
- Traduções, rulings, hospedagem de imagens e taxonomia editorial não fornecida pela fonte oficial, caso não sejam aprovadas como parte desta fase.
- Coleção por impressão pertence à F2; deckbuilder e legalidade pertencem à F3.
