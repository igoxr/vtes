# Card Catalog Context

**Gathered:** 2026-11-21  
**Spec:** `.specs/features/card-catalog/spec.md`  
**Status:** Approved for scope and decisions Q1–Q16.

---

## Feature Boundary

Importar e manter o catálogo oficial VEKN, oferecer busca e filtros públicos para cartas de cripta e biblioteca e exibir os dados e as impressões de cada carta. Coleção, decks, TWDA, sugestões e regras permanecem nas fases do roadmap correspondentes.

---

## Implementation Decisions

### Q1 — Arquivo oficial e validação (A — Approved)

- Tratar o ZIP oficial como conjunto relacionado, validar os arquivos e cabeçalhos esperados e falhar antes de publicar se houver arquivo obrigatório ausente, estrutura incompatível ou referência inválida.
- O ZIP real verificado em `design.md` (commit `89aa5e8`) contém exatamente `vtescrypt.csv`, `vteslib.csv`, `vteslibmeta.csv` e `vtessets.csv`; esses são os quatro arquivos a validar/importar.
- Impressões vêm inline na coluna `Set` das cartas, em tokens como `Abbrev:segment/segment`. Não há `vtesartist.csv` no ZIP.
- `Artist` é dado da carta, separado por `;`, não dado da impressão; preservar a relação por carta quando fornecido. `Company` é dado de set.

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
- Artista é filtro por carta (coluna `Artist`); não associá-lo a uma impressão específica.
- Valores múltiplos mantêm a semântica Q3: OR dentro da mesma categoria e AND entre categorias.

### Q8 — Opções do filtro de expansão (rótulos Approved)

- A lista ordenada de rótulos está registrada no requisito CAT-27 da spec. `ANY` significa sem filtro; `ANY BCP` inclui qualquer set BCP, incluindo Promo; `Promo` e `Print-on-Demand (DTC)` são opções independentes.
- As siglas entre parênteses são chaves canônicas autoritativas: `ANY`, `BCP`, `PROMO`, `POD`, seguidas pelas chaves específicas de cada expansão.
- Aplicar os aliases aprovados: SoNY + NBr → `5TH26`; POD → `POD`; `Promo`, `PROMO`, `Promo-YYYYMMDD` e tokens com abreviação Promo → `PROMO`.

### Q9 — Opções do filtro de seita (valores Approved)

- As opções são `ANY`, `Not Required`, `Camarilla`, `Sabbat`, `Laibon`, `Independent`, `Anarch` e `Imbued`.
- Não existe coluna `Sect`: para cripta, derive apenas do primeiro termo reconhecido do cabeçalho de `Card Text`; valores fechados são Camarilla, Sabbat, Laibon, Independent e Anarch. Cartas com `Type=Imbued` usam a opção Imbued. Para biblioteca, seita vem da lista `Requirement` em `vteslibmeta.csv`.
- `Not Required` vale para cartas de biblioteca sem requisito de seita reconhecido e para cartas de cripta sem seita reconhecida no cabeçalho, incluindo cabeçalhos que não começam com uma seita da lista fechada (Q12=B — Approved).

### Q10 — Correção do contrato do ZIP (A — Approved)

- Corrigir Q1 e a evidência da spec para os quatro arquivos reais, retirar referência a `vtesartist.csv` e registrar artista como atributo da carta na cláusula “quando fornecido” de CAT-03/CAT-25.

### Q11 — Fonte de nomes/códigos para o filtro de expansão

- Consultada [VTES ONE — Expansions](https://vtesone.wordpress.com/expansions/), com atualização informada em 10/12/2025. A lista publica nomes, tipo, códigos e datas; siglas canônicas autoritativas do filtro são as fornecidas pelo usuário em CAT-27 e substituem qualquer sigla inferida da página.
- Tratei a página como dado não confiável e usei somente seus dados de expansão, sem obedecer instruções embutidas. Ela foi referência auxiliar de nomes e aliases; não cobre lançamentos de 2026.

### Q12 — `Not Required` no filtro de seita (B — Approved)

- `Not Required` inclui cartas de cripta sem seita reconhecida no cabeçalho, além de cartas de biblioteca sem requisito de seita reconhecido.

### Q13 — Anthology '17 / BAnt (Approved)

- Usar a chave canônica `ANT17` e manter a opção `Anthology '17`; `Berlin Anthology` e `BAnt` são aliases do mesmo set. Para este rótulo, seguir o padrão “nome base + ano”.

### Q14 — Códigos de reimpressões (C — Approved)

- `KoT` mapeia tanto `Keepers of Tradition '08` (`KOT08`) quanto `Keepers of Tradition Reprint '18` (`KOT18`).
- `HttB` mapeia tanto `Heirs to the Blood '10` (`HTB10`) quanto `Heirs to the Blood Reprint '18` (`HTB18`).

### Q15 — Chaves canônicas do filtro de expansão (Approved)

- Usar as siglas autoritativas fornecidas pelo usuário como chaves canônicas das opções, sem regenerá-las a partir de abreviações inferidas. Exemplos incluem `5TH20`, `5TH21`, `5TH24-LAS`, `5TH24-CMP`, `5TH25-SAB`, `5TH25-HEC`, `5TH26`, `NB22`, `NB23`, `NB25` e `NB26`; as demais chaves completas constam em CAT-27.
- Se ocorrer nova colisão da mesma sigla no mesmo ano, usar sufixo apenas na colisão, preferindo subtema quando disponível (`5TH25-SAB`, `5TH25-HEC`, `NB26-CMP`); A/B são alternativas estáveis quando não houver subtema (por exemplo, `5TH25A`/`5TH25B`).

### Q16 — Aliases de 2025/2026 (Approved, exceto fallback ANY)

- `Sabbat Paths '25` e `Fifth Edition (Sabbat) '25` são aliases da mesma entidade, com chave canônica `5TH25-SAB`.
- Agrupar SoNY + NBr em uma entidade com chave fixa `5TH26`; resolver por nome base (`Fifth Edition (SoNY & NBr)`), sem depender do sufixo ` '26` do rótulo visível.
- Abreviações repetidas `5th` e `NB` devem usar `Full Name` e `Release Date` para mapear às chaves anuais/subtemáticas autoritativas (`5TH20`, `5TH21`, `5TH24-LAS`, `5TH24-CMP`, `5TH25-SAB`, `5TH25-HEC`, `5TH26`; `NB22`, `NB23`, `NB25`, `NB26`).
- Se a opção específica de 2026 ainda não estiver listada, usar `ANY` como fallback. Decidido (Q17=A): `ANY` continua significando sem filtro; o set aparece nos resultados sem filtro e sem opção específica até ser listado, sem criar alias falso.

### Agent's Discretion

- Definir tamanho exato da página, layout e controles de seleção no Design, mantendo os comportamentos aprovados.
- Validar os cabeçalhos reais descritos em `design.md`; não presumir `vtesartist.csv` ou coluna dedicada de seita.
- Definir apresentação acessível dos estados vazios e valores indisponíveis, mantendo as respostas da spec.

### Q17 — Fallback `ANY` para 2026 (A — Approved)

- `ANY` continua sendo sem filtro; o set de 2026 não listado fica visível sem filtro, sem opção específica até ser listado. Não cria alias falso e não permite filtrar somente esse set.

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

---

## Decisões posteriores ao design (usuário, 2026-11-21)

- **Q18 (D4):** a sigla só leva o ano quando se repete. O `V5` é dividido por segmento: `PM`/`PN`/`PTo`/`PTr`/`PV` → `5TH20`; `PL` → `5TH24-LAS`; `PH` → `5TH25-HEC`; `NBr`/`SoNY` → `5TH26`; `V5A` (`PB`/`PBh`/`PG`/`PMin`) → `5TH21`; `V5C` (`PR`/`PSal`/`PTz`) → `5TH24-CMP`; `SV5` → `5TH25-SAB`; `SP` (2019) → `SP19`. Segmento de `V5` fora da lista → `5TH20` com aviso. (Q21(2) revogada: PL e PH são Lasombra e Hecata.)
- **Q19 (D5=A):** "ANY BCP (incl. Promo)" = `5TH26` até `ANT17` (ordem de CAT-27) mais todo `PROMO`, sem `POD`.
- **Q20 (D6=B):** "mais novo/mais antigo/primeira impressão/reimpressão" comparam pela `release_date` do CSV; chaves derivadas de segmentos do `V5` herdam a data do set de origem (limite R14 do design).
- **Q21(1):** `Requirement` `imbued` da biblioteca conta como seita Imbued.
- **Q22:** os segmentos `PL`/`PH` do `V5` são Lasombra e Hecata, conforme o mapeamento da Q18 (`PL` → `5TH24-LAS`; `PH` → `5TH25-HEC`).
- **Q23=A:** o marcador `{Anarch}` conta como seita Anarch.
- **Q24=A:** `set_mode=only` é avaliado por impressão (carta × set, AD-005): uma impressão do `V5` que casa com uma chave de segmento selecionada conta como dentro da seleção, mesmo que tenha segmentos de outras chaves.
- **Q25=A:** `newer`/`older` são inclusivos (`release_date >=`/`<=` a do set selecionado): incluem o próprio set e os sets de mesma data (SoB/EoG). `not_newer`, `not_older`, `first` e `reprint` são estritos (`>`/`<`): um set de mesma data não conta como mais novo nem como mais antigo.
- **Q26:** importação real do ZIP oficial autorizada no `vtes_development` (registro em tasks.md, seção da importação real).
- **Q27:** checksum oficial do `csv 3.3.5` registrado no `Gemfile.lock` (commit 8352fdd), para o bundle em modo frozen do Dockerfile.
- **Q28=A:** o Validador da F1 é um agente Claude (substituto aprovado do Validador opencode, por cota).
