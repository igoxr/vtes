# Layout Adjustments Specification

**Approved**: 2026-12-20 - user: "Q27. B; Q28. B e Aprovo a spec"

## Problem Statement

As páginas de navegação, precons, TWDA, coleção e decks precisam de uma apresentação mais clara, guiada pelas capturas entregues. A revisão deve respeitar o Bootstrap 5.3, o design system existente e os comportamentos já disponíveis, sem introduzir dependências.

## Goals

- [ ] Melhorar a hierarquia visual dos grupos da sidebar em todas as larguras suportadas.
- [ ] Aproximar as telas `/precons/sw-pb`, `/twda/10109`, `/collection`, `/decks` e `/decks/new` às respectivas capturas, preservando seus dados e ações existentes.

## Out of Scope

| Feature | Reason |
| --- | --- |
| “Meu Estilo” na tela `/decks` | Excluído explicitamente pelo pedido. |
| Imagens de cartas fora da prévia aprovada | Permanecem fora do escopo exceto a imagem exibida na prévia de carta aprovada em Q19 e copiada para o repositório (B1 = B); nenhuma outra imagem de carta será adicionada às telas. |
| Requisição de imagem de carta à KRCG em runtime (hotlink) | B1 = B: as imagens são copiadas para o repositório; só a tarefa de download (LAY-44) fala com a KRCG. |
| Atualização automática das imagens na sincronização agendada do catálogo | A tarefa de download é rodada à mão pelo mantenedor; ligá-la a `catalog:import` ou à sincronização (AD-035) seria pedido novo. |
| Novos formatos de importação CSV ou compatibilidade VDB/LackeyCCG | A captura sugere esses contratos, mas o código não os suporta e a demanda pede melhoria visual. |
| Testes de sistema em navegador | Proibidos pela decisão AD-014 em `.specs/STATE.md`; risco visual permanece para verificações manuais. |
| Nova gem ou adoção do framework CSS das capturas via CDN | O projeto fixa Bootstrap 5.3, ViewComponent e `app/shared` na AD-028. |
| “Meu Estilo” no cabeçalho de `/decks` | A captura o mostra, mas foi excluído explicitamente desta demanda; o restante da tela não altera o acesso existente ao perfil. |
| Ferramentas de protótipo nas capturas | Os controles “Protótipo Interativo”, “Copiar ERB + CSS”, alternadores de estado/fundo e dados de exemplo são ferramentas de autoria da captura, não controles do produto. |
| Compatibilidade CSV anunciada pela captura da coleção | O texto “Compatível com exportações CSV do VDB, LackeyCCG e planilhas padrão (quantidade,nome,edicao)” e as colunas “Count, Name, Set” não substituem o contrato CSV verificado do produto. |
| Ferramentas de cópia de markup/CSS e amostras estáticas | Não passam para o produto; são controles da captura usados para demonstrar ou copiar o protótipo. |
| Migração da navegação para um `<nav>` por grupo com `ul/li` | O usuário limitou a mudança a visual (“Só visual”); permanece a estrutura atual de um `nav` com grupos `role="group"`. |
| Destaque da fatia e do item ao passar o ponteiro nas distribuições (LAY-97 do rascunho) | E5 = B: o destaque desenhado nas propostas de “Meu estilo” e “Estatísticas” não entra; o ID LAY-97 fica sem uso. |

---

## Must never

| # | Must never | Criterion |
| --- | --- | --- |
| N1 | A apresentação da coleção perder ou alterar os dados de posse existentes. | LAY-12 |
| N2 | Um usuário ganhar acesso a deck privado por causa do formulário de criação. | LAY-20 |
| N3 | A apresentação esconder a correção de estratégia disponível ao administrador na TWDA. | LAY-08 |
| N4 | Retirar o contorno dos botões levar junto o contorno de foco de teclado ou o limite visível em `forced-colors`. | LAY-52 |
| N5 | Um visitante de deck público ver controles do dono, sugestões ou o perfil de estilo, ou alterar cartas de deck alheio. | LAY-60, LAY-64, LAY-73 |
| N6 | Um deck ser removido sem a confirmação do dono no modal. | LAY-61 |

## External behavior

| Behavior relied on | Verified by | Evidence |
| --- | --- | --- |
| `https://static.krcg.org/card/<nome>.jpg` serve a imagem JPEG de cada carta, com o nome derivado do catálogo (artigo final “, The/An/A” para a frente, transliteração ł/ø/æ/ß/đ/œ, NFKD sem acento, minúsculas, só `[a-z0-9]`; cripta + `g<grupo>` quando o grupo não é ANY, + `adv` quando avançada); usado só pela tarefa de download (LAY-44), nunca em runtime. | sandbox | 2026-12-20: a regra aplicada às 4.212 cartas de `vtes_development` acertou 4.212 de 4.212 URLs de `https://static.krcg.org/data/vtes.json` (campo `url`); `curl -I` em `alastor.jpg` → 200 `image/jpeg`, `theodorebelmont.jpg` → 404. |
| Os arquivos de `static.krcg.org` são compartilhados sob o acordo Dark Pack e podem ser usados nas mesmas condições; o servidor tem `Cache-Control` de 1 hora e `Last-Modified`. | doc | Página inicial `https://static.krcg.org/` (lida em 2026-12-20): “The files available here are shared under the conditions of the Dark Pack agreement. They are free to use under the same conditions.” |
| `https://static.krcg.org/svg/disc/inf/`, `svg/disc/sup/` e `svg/icon/` listam os SVGs copiados por LAY-38, todos de disciplina e os 13 de tipo com `currentColor` e sem a palavra `none`. | sandbox | 2026-12-20: listagem das três pastas (104 arquivos) e `grep` em cada arquivo. |

## Assumptions & Open Questions

| Assumption / decision | Chosen default | Rationale | Confirmed? |
| --- | --- | --- | --- |
| Framework e design system | Adaptar as referências ao Bootstrap 5.3, ViewComponent e design system em `app/shared`, sem dependências novas. | AD-028. | y |
| Grupos de menu abrangidos | Aplicar a apresentação a todos os grupos existentes da sidebar, inclusive os que dependem de autenticação e permissão. | Resposta do usuário à pergunta de abrangência. | y - Q1 |
| Ícones dos grupos | Escolher ícones adequados ao nome de cada grupo. | Resposta do usuário. | y - Q2 |
| Estado ativo do menu | Mudança apenas visual, mantendo `aria-current` existente. | Resposta do usuário. | y - Q3 |
| Tipografia dos títulos | Seguir LRF-21, mantendo o valor final dentro da escala/tokens do design system. | Resposta do usuário. | y - Q4 |
| Linha decorativa dos grupos | Substituir o `hr` por linha ao lado do título em todos os grupos. | Resposta do usuário. | y - Q5 |
| Item ativo | Preservar `aria-current` e alterar apenas o sublinhado visual. | Resposta do usuário. | y - Q6 |
| Layout das telas | Usar a proposta visual como referência para redesenho das telas indicadas. | Interpretação informada e não contestada. | y |
| Dados da captura de `/precons/sw-pb` | Corrigir visualmente números divergentes usando dados persistidos: capacidade média 5,08; cripta G2; Action & Master 15 + 12. | Verificado na base de catálogo descrita no handoff; não é decisão visual. | verified |
| Dados da captura `/twda/10109` | Exibir os dados persistidos; para Master & Reaction o total correto é 18 + 15. Cartas de tipo duplo preservam os dois tipos. | Handoff e fonte TWDA; não adotar números/associações inventados da captura. | verified |
| Contagens nas duas telas de detalhe | Derivar somas, cartas únicas, categorias, grupos, capacidades e percentuais de dados persistidos; não transcrever os valores de exemplo. | Verificável no código e registros atuais. | verified |
| Métricas do cabeçalho `/decks` | Usar os quatro indicadores da captura: total, média de cripta, média de biblioteca e legalidade; calcular a partir dos decks existentes. | Correspondem a dados de deck e cálculos de domínio existentes. | y |
| CSV da coleção | Preservar contrato real: `set_abbrev, card_name, quantity, condition, language`, com `card_id` opcional. | `Collection::CsvImport::HEADERS`. | y |
| Estratégia visual compartilhada | Manter os dados, links e controles atuais de precons e TWDA ao ajustar o componente compartilhado. | `Components::DeckDetailComponent` serve às duas telas; detalhe TWDA inclui ação administrativa. | y |
| Cancelamento de `/decks/new` | “Cancelar” retorna a `/decks`, igual à navegação atual “Voltar aos decks”, sem criar deck. | Rota e link atual verificados no código; a captura altera só o rótulo. | verified |
| Chips de sugestão de `/decks/new` | Reproduzir os quatro nomes literais da captura como opções fixas que preenchem o campo Nome sem salvar. | A captura define nomes e a ação convencional do controle; não exige novas fontes de dados. | y |
| Retorno de “Cancelar” em `/decks/new` | Retornar para `/decks`, como o atual “Voltar aos decks”. | A rota e o link atual definem o mesmo destino; a captura muda o rótulo, não o resultado. | verified |
| Média na lista de decks | Calcular a média entre decks que têm ao menos uma carta na seção correspondente. | Resposta Q25 = A; decks sem cartas naquela seção não entram no denominador. | y - Q25 |
| Indicador ao lado do total de decks | Mostrar “Públicos” e a contagem de decks públicos. | Resposta Q9 = A; o modelo não tem estado ativo/inativo. | y - Q9 |
| Referência “/ 12” | Mostrar “Mín. 12” junto à “Cripta média”. | A regra de legalidade confirma que 12 é o mínimo e não um denominador de total fixo. | verified |
| Resumo de legalidade | Mostrar “N de M legais” e “Nenhum deck” quando não houver decks. | Resposta Q11 = A. | y - Q11 |
| Visibilidade de deck na criação | Oferecer rádio “Privado”/“Público”, com Privado marcado por padrão. | Resposta Q12 = A; aplicação do estado exige preservar autorização e validação. | y - Q12 |
| Chips de sugestão | Quatro chips clicáveis preenchem o campo Nome sem salvar. | Resposta Q13 = A. | y - Q13 |
| Busca nas listas de detalhe | Filtrar por nome e tipo nas listas de cripta e biblioteca. | Resposta Q16 = A. | y - Q16 |
| Alocação de cartas multitype nos gráficos | Contar cada cópia em cada tipo para distribuição e filtros, mantendo uma única linha por carta. | Resposta Q17 = A; soma percentual pode refletir mais de 100% quando há tipos múltiplos. | y - Q17 |
| Modos de apresentação das listas | Alternadores operam somente na página atual, sem preferência persistida. | Resposta Q18 = A. | y - Q18 |
| Prévia de carta | Abrir prévia com imagem em hover/foco no desktop e por acionamento acessível em toque. | Resposta Q19 = A; imagem fica autorizada apenas neste componente; origem local por B1 = B. | y - Q19, B1 |
| Histórico de correções TWDA | Começar recolhido e abrir ao acionar “Histórico”. | Resposta Q26 = A; auditoria completa continua disponível a administrador. | y - Q26 |
| Link externo TWDA | Usar `event.url` existente, com rótulo “Evento”. | Resposta Q20 = A; não gerar endereço Archon. | y - Q20 |
| Entrada de importação da coleção | Conservar rota própria e fluxo de envio, prévia e confirmação, aplicando o visual aprovado. | Resposta Q21 = A; contrato CSV real mantido. | y - Q21 |
| Resumos agregados da coleção | Incluir total de cópias, divisão cripta/biblioteca e edições/cartas únicas sobre toda a coleção. | Resposta Q22 = A. | y - Q22 |
| Edição rápida de quantidade | Incluir controles −/+ com mínimo de 1, mantendo edição e remoção existentes. | Resposta Q24 = B; steppers “−”/“+” com mínimo 1, mantendo editar/remover; persistência, autorização, validação e falhas ficam definidos em LAY-37/41. | y - Q24 |
| Limites invioláveis da demanda | Conservar dados persistidos, privacidade, destinos das ações atuais e controles administrativos TWDA. | Resposta Q15 = A, também registrada em Must never. | y - Q15 |
| Ícones de disciplinas e tipos | SVGs KRCG copiados localmente para todas as páginas listadas em LAY-38; sem hotlink ou fontes para disciplinas/tipos. | Resposta Q27 B e Q28 B; ícones de clã continuam inalterados. | y - Q27/Q28 |
| Ícones de clã | Manter o mapa, fonte e exibição KRCG atuais. | Não fazem parte da mudança de disciplina/tipo. | verified |
| Lista da coleção em cartões | Usar cartões responsivos, em duas colunas quando houver espaço, como na captura, levando a cada cartão os dados/ações atuais. | A captura vinculante fixa esta composição; os campos e operações são preservados em LAY-27. | verified |

**Open questions: none**.

## Answers

- Q1 Abrangência dos grupos: "Todos" - critérios LAY-01.
- Q2 Ícones dos grupos: "Identifique icones adequanto do nome do agrupamento" - critérios LAY-01.
- Q3 Marcação do grupo atual: "Só visual" - critérios LAY-02.
- Q4 Peso/tamanho do título: "siga o LRF-21" - critérios LAY-01.
- Q5 Linha do título: "Sim, substitui o hr" - critérios LAY-01.
- Q6 Item ativo: "concordo" (manter aria-current, ajustar só o sublinhado) - critérios LAY-02.
- Respostas: "Q9 A, Q11 A, Q12 A, Q13 A, Q15 A, Q16 A, Q17 A, Q18 A, Q19 A, Q20 A, Q21 A, Q22 A, Q24 B (steppers −/+ mínimo 1, mantendo editar/remover), Q25 A, Q26 A." - critérios LAY-15, LAY-18, LAY-22–29, LAY-37–41.
- Q9: "Q9 A"; Q11: "Q11 A"; Q12: "Q12 A"; Q13: "Q13 A"; Q15: "Q15 A"; Q16: "Q16 A"; Q17: "Q17 A"; Q18: "Q18 A"; Q19: "Q19 A"; Q20: "Q20 A"; Q21: "Q21 A"; Q22: "Q22 A"; Q24: "Q24 B (steppers −/+ mínimo 1, mantendo editar/remover)"; Q25: "Q25 A"; Q26: "Q26 A". Critérios LAY-15, LAY-18, LAY-22–29, LAY-37–41.
- Q19: "o Orquestrador avisou que a prévia usa a imagem da carta, antes excluída; o usuário aceitou a recomendada" - critério LAY-39.
- Resposta integral verbatim: "Q2: recomendadas, exceto Q24 B. De acordo quanto aos itens que ficam fora da spec. Quanto aos 13 erros em relacionados às capturas, considere que os prototipos são referências de design e que a fonte da verdade é o sistema, adequar ou respeitar os dados existentes no sistema. NOTA: onde for indicado os elementos das disciplina (pot ofb pre ...) apresente os icones da mesma conforme fonte da KRCG. Bem como os icones relacionado ao tipo das cartas (Master, Ação, Reação ...)." - critérios LAY-01–LAY-42 e AD-053.
- Resposta verbatim: "Q27. B; Q28. B e Aprovo a spec" - critérios LAY-38/42 e aprovação da spec.
- Resposta verbatim às perguntas do design (2026-12-20): "B1. B; Q3. C; Q4. B; Q5. A; Q6. A; Q7. A; Q8. A; Q9. A" - interpretação relayed pelo Orquestrador: B1 B = copiar as imagens das cartas (~340 MB, ~4200 JPG) para o repositório, prévia sem hotlink (LAY-39, LAY-44, LAY-45); Q3 C = listar todos os clãs, por cópias (LAY-04, LAY-22); Q4 B = as três disciplinas mais frequentes (LAY-22, LAY-43); Q5 A = select em texto, SVGs na coluna Arquétipo (LAY-38); Q6 A = três fases, mesma spec/tasks (tasks.md); Q7 A = omitir expansão na TWDA (LAY-25); Q8 A = resumos de cripta e biblioteca na TWDA como no precon (LAY-43); Q9 A = LAY-38 com o mapa explícito fli/jud/viz -> flight/jus/vin (LAY-38). Interpretação indicada pelo usuário: Q27 B = "trocar tudo por SVGs copiados para o repositório" (sem hotlink, sem usar as fontes para disciplina e tipo); Q28 B = "todas as páginas do app que mostram disciplina ou tipo".
- Respostas às verificações (2026-12-20, apresentadas como Q11–Q13 e relayed pelo Orquestrador), verbatim: "Q11. A; Q12. A; Q13. A" - Q11 A = manter a pílula “Todos” (LAY-23, AD-056); Q12 A = exibir o formato no cartão “Legalidade” (LAY-15, AD-056); Q13 A = aceitar as diferenças restantes das telas, listadas em `## Differences from the source` (AD-056).
- Resposta à segunda rodada das telas (2026-12-21, Q14, relayed pelo Orquestrador), verbatim: "Q14. A" - corrigir as cores dos três selos do cabeçalho da TWDA (LAY-24) e o “Histórico” como botão com borda e seta para baixo, ainda recolhido e sem JS (LAY-26).
- Ajuste 7 (2026-12-21, relayed pelo Orquestrador), pedido verbatim: "Todos os botões devem ser filled (retire o outline dos atuais)" - vale para o app inteiro; critérios LAY-46–LAY-57 e AD-057.
- Q29 (F1) O que conta como botão - botões, links com cara de botão, chips e filtros, seletores de modo, steppers −/+ e paginação; links de texto, navbar e sidebar continuam links. Resposta verbatim: "recomendadas" - critérios LAY-46, LAY-48, LAY-54.
- Q30 (F2) Ghosts que são ações ganham preenchimento neutro. Resposta verbatim: "recomendadas" - critérios LAY-47, LAY-50.
- Q31 (F3) Carmim só na ação principal (uma por página, DSY-16); demais cinza preenchido. Resposta verbatim: "recomendadas" - critério LAY-49; “cinza” é o preenchimento neutro do `.btn-secondary` do design system (AD-057).
- Q32 (F4) Destrutivas com preenchimento de perigo próprio, contraste testado. Resposta verbatim: "recomendadas" - critério LAY-51.
- Q33 (F5) Manter o contorno de foco de teclado (2px e forced-colors); sai só o contorno em repouso. Resposta verbatim: "recomendadas" - critérios LAY-48, LAY-52 e Must never N4.
- Q34 (F6) Chips/filtros/modos preenchidos, selecionado claramente diferente; bordas de caixas e campos permanecem. Resposta verbatim: "recomendadas" - critérios LAY-53, LAY-57.
- Q35 (F7) Botões que as capturas mostram com contorno (Cancelar, Meu estilo) preenchidos mesmo assim. Resposta verbatim: "recomendadas" - critério LAY-55 e AD-057.
- Q36 (F8) Selos "N cartas" (/collection) e "N decks" (/decks) com texto rosa e borda carmim da captura. Resposta verbatim: "recomendadas" - critério LAY-56 e AD-057.
- Ajuste 8 (2026-12-21, relayed pelo Orquestrador), pedido verbatim: "Melhore também o layout da página de visualização do deck a exemplo, /decks/8-nosferatu-primogens" - proposta `captures/deck.html`; critérios LAY-58–LAY-78 e AD-058.
- Respostas às perguntas D1–D5 do ajuste 8, verbatim: "D1. A; D2. B; D3. B; D4. B; D5. B" - D1 A = steppers −/+ que salvam pela rota atual e recarregam, mínimo 1 (LAY-63, LAY-64); D2 B = lista compacta da proposta com abas Todas/Cripta/Biblioteca e “+ Adicionar”, no lugar do painel atual (LAY-68–LAY-72, AD-058); D3 B = resumos iguais aos do precon/TWDA, LAY-22/23 (LAY-65, LAY-66); D4 B = modal de remoção como na proposta (LAY-61); D5 B = `/decks/:id/edit` com o visual de `/decks/new` (LAY-76–LAY-78).
- Respostas às perguntas D6–D9 do design e aprovação dos critérios LAY-46–LAY-78 e das fatias S19–S29 (2026-12-24, relayed pelo Orquestrador), verbatim: "D6 B (extrair subcomponentes do componente do deck e reutilizar nas páginas), D7 A (a lista compacta inclui as cartas já presentes), D8 B (o N é o total de candidatas), D9 A (falha do + Adicionar na página da carta). Critérios e tarefas APROVADOS." - D6 B = subcomponentes extraídos de `DeckDetailComponent` e reutilizados em precon, TWDA e página do deck (LAY-58); D7 A = a lista compacta inclui cartas já presentes no deck (LAY-68); D8 B = o `[N]` é o total de candidatas da aba, não as 6 mostradas (LAY-68, LAY-69); D9 A = o erro da adição aparece na página da carta (LAY-70); AD-058.
- Ajustes 9 e 10 (2026-12-24, relayed pelo Orquestrador), pedidos verbatim: "Pode colocar a seção 'Biblioteca' abaixo da seção 'Cripta' - lado a lado não está sendo uma boa experiência. Centralize o conteúdo no centro da main, assim como é TWDA e Precons."; "Aproveite e incorpore o conteúdo de 'Meu Estilo' (...), juntamente com a Box 'Estatísticas' - estilizando conforme layout utilizado na box 'Distribuição por Tipo de Carta'"; "o icone de remover deve ser uma lixeira." - critérios LAY-79–LAY-89 e AD-059. O pedido da alternância imagem/texto da prévia (botão no canto inferior direito, ícone `arrow-repeat`, modo texto inspirado no vdb.im, só texto) chegou descrito pelo Orquestrador, sem palavras literais - critérios LAY-85–LAY-89.
- M1 Meu estilo e estatísticas na página do deck, verbatim: "C: Atualizar o layout da box de Estatisticas, conforme padrão visual das barras de 'Distribuição por Tipo de Carta'. E não apresente o frame de meu estilo na página do Meu deck." - critérios LAY-80, LAY-81.
- M2 Página `/style_profile`, verbatim: "A, com layout atualizado, conforme padrão visual das barras de 'Distribuição por Tipo de Carta'." - a página e a rota ficam, com as barras; critério LAY-82.
- M3–M5 (relayed pelo Orquestrador): "M3 A", mesmo formato das barras, ícones KRCG de tipo e disciplina e fonte de clã (LAY-83); "M4 A", Estatísticas do deck para todos (LAY-80); a parte de M4 que mostrava “Meu estilo” ao dono na página do deck perde efeito pelo M1 C (LAY-81); "M5 A", Estatísticas depois da Biblioteca e antes das sugestões (LAY-79).
- P1–P5 (relayed pelo Orquestrador): "P1 A" imagem primeiro (LAY-85); "P2 B" não lembrar o modo (LAY-87); "P3 A" todas as telas com a prévia (LAY-85); "P4 A" conteúdo do modo texto (LAY-86); "P5 A" lixeira no remover deck e na linha (LAY-84).
- Aprovação da spec e das fatias dos ajustes 9 e 10 (2026-12-24, relayed pelo Orquestrador), verbatim: "spec aprovada pode implementar." - critérios LAY-79–LAY-89 e fatias S30–S34.
- Ajuste 11 e correção das telas (2026-12-25, Q20 e Q21, relayed pelo Orquestrador), verbatim: "aprovado, seguir com as recomendações." - aprova LAY-90–LAY-96, LAY-98 e LAY-99–LAY-108 e as fatias S35–S38 e S40–S43. Interpretação relayed pelo Orquestrador: Q21 = E1 A, badge só na caixa “Estatísticas” (LAY-94); E2 A, a badge substitui colchete, pílula do topo e quadro “Total” (LAY-94, LAY-95); E3 A, clã com mais cópias e empates, dois tipos, três disciplinas (LAY-93); E4 A, sem “Mid-Cap” (LAY-98); E5 B, o destaque ao passar o ponteiro não entra (LAY-97 retirado). Q20 = N1 A, corrigir todos os desvios da página do deck contra `captures/deck.html`, mantendo dados e regras do sistema (LAY-99–LAY-108); N2 A, “Salvar correção” fica neutro e a diferença é registrada (LAY-49). AD-060.
- Pedidos do ajuste 11, verbatim: "Melhore o layout da Página Meu Estilo conforme proposta"; "E atualize o breadcrumb da página /style_profile de Perfil de estilo para Meu estilo"; "Melhore o layout da box Estatisticas conforme proposta (considere retirar os valores entre cochetes e utilizar as badges conforme proposta de Meu Estilo" - critérios LAY-90–LAY-96 e LAY-98.
- Correção final das telas (2026-12-25, relayed pelo Orquestrador), verbatim: "R1. A, R2. A, R3. A" - aprova LAY-109–LAY-120 e as fatias S44–S48. Interpretação relayed pelo Orquestrador: R1 A, campo −/+ com botões de 24px e cerca de 78px de largura, e correção dos defeitos (LAY-105, LAY-109–LAY-114); R2 A, corrigir todas as divergências de estilo (LAY-112, LAY-115–LAY-120); R3 A, mais uma rodada final de fotos, e o que ainda divergir vai ao usuário (AD-060).
- Rodada final das telas (2026-12-25, Q23), verbatim: "Q23, S1 - A" - corrigir D1–D3 agora, com testes de CSS, e entregar sem nova rodada de fotos; o `screens.md` registra que estas correções não foram refotografadas. Aprova LAY-121–LAY-123 e a fatia S49.
- Telas após a S49 (2026-12-25), verbatim: "1. C; 2. corrija. Assim que finalizado commit e faça push" - 1 C: mais uma rodada de fotos (AD-060 emendada de novo; `**Round**` fica em 2 com nota); 2: corrigir a nota “Avançada” da cripta do dono (LAY-124, S50). O push exige confirmar o destino, por causa do commit de imagens `246f8ed`.
- Biblioteca padronizada (2026-12-26, Q25, relayed pelo Orquestrador), verbatim: "Biblioteca em 2 colunas como é em Meus Decks (/decks/:deckname). Padronize também a exibição da biblioteca em Vencedores (/twda/:tdwdaid) e Precons (/precons/:preconname). Inclusive entendo que deveria ser o mesmo componente/partial." - critérios LAY-125–LAY-128 e AD-061. Era pedido de escopo; as respostas U1–U4 e a aprovação estão no item seguinte.
- Respostas U1–U4 e aprovação (2026-12-26, relayed pelo Orquestrador), verbatim: "U1 B, U2 A, U3 C, U4 A, aprovo" - aprova LAY-122 (ajustado), LAY-125–LAY-132, AD-061 e as fatias S52–S55. Interpretação relayed pelo Orquestrador: U1 B, ordem fixa do precon nas três telas (LAY-129); U2 A, sem o tipo repetido na linha da TWDA, mantendo o que só uma página tem (LAY-130); U3 C, os mesmos modos nas três telas (LAY-131, LAY-132; a parte do dono está no item seguinte); U4 A, mais uma passada de fotos só de `deck`, `precons`, `twda` e `twda-admin` (AD-060).
- Respostas W1 e W2 (2026-12-26, relayed pelo Orquestrador), verbatim: "W1. A, W2.A" - W1 A, o dono edita a lista em todos os modos (LAY-133); W2 A, depois de mudar a quantidade ou remover uma carta a página volta no modo e no tipo em que o dono estava (LAY-134); fatia S56.
- Aceite da tela `deck` e encerramento (2026-12-26), verbatim: "Siga com a opção recomendada. E assim que finailizado a demanda pode commit, merge na main, push e encerrar esta branck+worktree" - interpretado como a opção A (a primeira oferecida; a última pergunta não marcou a recomendada): aceitar as duas linhas `differs` de `deck` com a correção S57 não refotografada; e aprovar merge em `main`, push para `origin`, e remoção da branch e da worktree.

## User Stories

### P1: Grupos da navegação ⭐ MVP

**User Story**: Como pessoa que navega pelo app, quero distinguir os grupos e reconhecer o grupo da página atual.

**Why P1**: A navegação é compartilhada pelas telas da demanda.

**Acceptance Criteria**:

1. **LAY-01** WHEN a sidebar é renderizada THEN the system SHALL manter o único `nav` “Seções” e seus grupos existentes na ordem atual (“Cartas”, “Decks”, “Inventário”, “Administração”), conforme `.specs/features/layout-adjustments/captures/menu.html`, com ícones decorativos inline: `book-half` (cartas abertas) para “Cartas”, `layers` (pilha de cartas) para “Decks”, a caixa/arquivo SVG do handoff para “Inventário”, `gear` (engrenagem) para “Administração”; cada ícone terá 18×18px, `aria-hidden="true"`, `opacity: 0.85` e cor `var(--text-secondary)`. O cabeçalho terá alinhamento flex central, gap 10px, padding `4px 6px 10px 8px`; título em maiúsculas, sem quebra, `font-size: var(--text-sm)` (0,75rem), `font-weight: 700` (LRF-21 exige >600), `letter-spacing: 0.14em`; uma linha de 1px ocupará o espaço restante, `min-width: 24px`, com `linear-gradient(to right, color-mix(in srgb, var(--text-secondary) 32%, transparent) 0%, color-mix(in srgb, var(--text-secondary) 18%, transparent) 65%, transparent 100%)`. Os links começarão no recuo calculado de 36px (`8px + 18px + 10px`), com padding `10px 14px`, gap vertical 4px e raio `var(--radius-lg)` (12px). A linha junto ao título de cada grupo substituirá o `hr` entre grupos. As cores do handoff serão mapeadas aos tokens existentes: `--bg-sidebar` → `--bg-surface`, `--active-bg` → `--selected-bg`, `--text-muted`/`--text-primary` → tokens homônimos, `--accent` → `--accent-primary`, `#c9968e` → `--text-secondary`; o desenho não mudará a marcação de navegação nem cortará/sobreporá nomes nos breakpoints suportados.
2. **LAY-02** WHILE um link da sidebar representa a página atual THEN the system SHALL manter `aria-current`, `background-color: var(--selected-bg)`, texto `var(--text-primary)` e peso 600, substituindo somente a decoração de sublinhado pela linha do handoff de 2,5px, arredondada e deslocada 4px abaixo do rótulo.

**Independent Test**: Renderizar a sidebar autenticada e anônima e conferir todos os grupos, ordem, ícones, item atual e breakpoint mínimo suportado.

### P1: Detalhe do precon

**User Story**: Como visitante, quero consultar `/precons/sw-pb` com resumo e listas legíveis e fiéis ao precon cadastrado.

**Why P1**: O detalhe é o destino direto desta demanda e usa o componente compartilhado.

**Acceptance Criteria**:

1. **LAY-03** WHEN uma pessoa abre `/precons/sw-pb` THEN the system SHALL renderizar, nesta ordem, o cabeçalho, a seção “Cripta” e a seção “Biblioteca”, com os blocos, rótulos literais e ordem definidos em LAY-22; a composição deverá adaptar-se sem overflow a 320px, 768px e à largura de 1024px da captura `.specs/features/layout-adjustments/captures/precons.html`, usando Bootstrap e tokens do app.
2. **LAY-04** WHEN o cabeçalho ou resumo da cripta é exibido THEN the system SHALL mostrar “Deck Pré-Construído”, “Lançamento em”, o título “Sabbat War · PB”, os clãs da cripta (todos, ordenados por cópias; “Brujah antitribu” no `sw-pb`, Q3 = C) e badges em ordem “Expansão”, “Código”, “Cripta”, “Biblioteca”; números serão calculados dos registros e a capacidade média usará vírgula decimal.
3. **LAY-05** WHEN uma pessoa usa links de carta, breadcrumb ou navegação do detalhe THEN the system SHALL manter os destinos existentes e apresentar somente dados persistidos, omitindo valor ou badge sem dado de origem.
4. **LAY-22** WHEN o cabeçalho e a seção “Cripta” do precon são exibidos THEN the system SHALL colocar no cabeçalho o badge do tipo e lançamento acima do título, título e clan label na linha seguinte, depois os quatro badges; à direita (empilhados em viewport estreito), mostrar busca “Filtrar carta no deck...” e atalhos “Ir para Cripta [N]” e “Ir para Biblioteca [N]”. A seção “Cripta [N]” terá descrição de vampiros únicos, grupos e clãs (todos, ordenados por cópias, Q3 = C); seus três resumos terão os títulos “Total”, “Capacidade Média”, “Disciplinas Base”, com soma, cópias únicas/percentual, média, mínimo/máximo, as três disciplinas mais frequentes por cópias em qualquer nível com empate pela abreviação (Q4 = B) e grupos calculados do registro; em viewport largo as linhas usam duas colunas e em estreito uma.
5. **LAY-23** WHEN a seção “Biblioteca [N]” é exibida THEN the system SHALL mostrar descrição com cópias totais, cartas distintas e categorias; três resumos “Composição”, “Foco Principal” e “Suporte & Economia”; e a faixa “Distribuição por Tipo de Carta”, barra proporcional, pílulas “Todos” e uma por tipo, com quantidades/percentuais provenientes do conteúdo do precon, contando cartas multitype em cada tipo nos gráficos/filtros sem duplicar linhas. Incluir “Agrupada por Tipo” e “Lista Única Original” como modos visuais sem persistência, mais “Faixas Ilustradas (VTES)” (LAY-131). Em largura estreita, os resumos e cartões quebram para uma coluna; em largura média ou larga podem usar até três colunas.

**Independent Test**: Abrir o precon, conferir layout contra a captura, valores com os registros e destinos das cartas/retorno.

### P1: Detalhe TWDA

**User Story**: Como visitante ou administrador, quero consultar `/twda/10109` com a lista do deck legível e os controles permitidos preservados.

**Why P1**: A captura é referência para um detalhe TWDA específico.

**Acceptance Criteria**:

1. **LAY-06** WHEN uma pessoa abre `/twda/10109` THEN the system SHALL apresentar, nesta ordem, cabeçalho, painel administrativo quando autorizado, “Cripta” e “Biblioteca”, cada bloco com rótulos e estrutura de LAY-24; a hierarquia adapta-se a 320px, 768px e à largura de 1024px da captura `.specs/features/layout-adjustments/captures/twda.html` sem overflow e usa Bootstrap/tokens.
2. **LAY-07** WHEN os tipos das cartas são apresentados THEN the system SHALL preservar os tipos persistidos, inclusive tipos duplos, sem reduzir a linha ao primeiro tipo.
3. **LAY-08** WHILE um administrador autorizado visualiza a TWDA THEN the system SHALL manter disponível o painel de correção de estratégia; para as demais pessoas SHALL preservar a apresentação pública sem controles administrativos.
4. **LAY-09** WHEN a pessoa usa links de carta, evento, arquétipo ou retorno THEN the system SHALL preservar os destinos atuais e os dados TWDA existentes.
5. **LAY-24** WHEN o cabeçalho TWDA é exibido THEN the system SHALL apresentar badges de resultado, “TWDA · [evento]” e estratégia; depois título, “Pilotado por [jogador] · Cripta N · Biblioteca N”; em seguida links de arquétipo, clã e disciplinas; e um resumo em cartões na ordem “Evento & Data”, “Localização”, “Formato & Modalidade”, “Escala do Torneio”, “Desempenho”, incluindo link externo “Evento” apontado à URL armazenada. Campos ausentes não terão valores inventados; os cartões terão 1 coluna em telas estreitas, 2 em médias e até 5 em largas.
6. **LAY-25** WHEN uma linha de cripta TWDA resolvida é exibida THEN the system SHALL preservar quantidade, link e tipo(s) reais da carta e mostrar capacidade, grupo, clã e disciplinas disponíveis; linhas de biblioteca agrupadas por tipo mostrarão contagem, percentual, nome/link, quantidade, tipo(s) conforme LAY-130, comentário, sem código da expansão (o TWDA não guarda a impressão, Q7 = A), sem duplicar totalizações por carta híbrida; disponibilizar os modos de LAY-131, sem persistência; “Agrupada por Tipo” é o nome comum do que era “Lista Tática (VDB)”.
7. **LAY-26** WHILE um administrador autorizado visualiza o painel “Correção da estratégia” THEN the system SHALL manter formulário “Salvar correção”, ação “Identificar estratégia”, ação “Remover” quando existir correção, botão “Histórico” que expande a tabela de auditoria, recolhida inicialmente; WHILE outra pessoa vê a página, SHALL ocultar o painel e seus dados.
8. **LAY-33** WHEN o resumo TWDA é reorganizado THEN the system SHALL manter todos os valores de origem hoje exibidos: “Evento”, “Data”, “Local”, “País”, “Formato”, “Online”, “Com final”, “Jogadores”, “Rodadas”, “Endereço do evento”, “Jogador”, “Autor”, resultados de rodadas/final, “Arquétipo”, “Estratégia” e “Comentário do deck”; campos ausentes continuam omitidos e o comentário permanece depois das listas.
9. **LAY-35** WHEN uma linha TWDA não resolve para carta do catálogo THEN the system SHALL manter quantidade e nome de origem, não criar link de carta e exibir “não resolvida”; comentários e tipos de origem permanecem quando informados.
10. **LAY-43** WHEN as seções “Cripta” e “Biblioteca” do TWDA são exibidas THEN the system SHALL mostrar os mesmos resumos do precon (Q8 = A): na cripta “Total”, “Capacidade Média”, “Disciplinas Base” e a descrição de vampiros únicos, grupos e clãs como em LAY-22; na biblioteca “Composição”, “Foco Principal”, “Suporte & Economia” e a faixa “Distribuição por Tipo de Carta” como em LAY-23; calculados dos dados do deck TWDA, com linhas não resolvidas contadas nos totais e nos tipos de origem e fora das médias e atributos de carta.

**Independent Test**: Abrir o registro 10109 para visitante e administrador, conferir lista contra os dados persistidos, tipos duplos, links e painel conforme autorização.

### P1: Coleção

**User Story**: Como pessoa autenticada, quero gerenciar minha coleção em cartões mais legíveis sem perder dados nem operações existentes.

**Why P1**: A captura cobre estado vazio, coleção preenchida e importação.

**Acceptance Criteria**:

1. **LAY-10** WHEN `/collection` é exibida THEN the system SHALL mostrar a composição da captura `.specs/features/layout-adjustments/captures/collection.html`: cabeçalho “Minha coleção”, total de cartas, descrição “Gerencie suas cópias físicas, edições e disponibilidade para montagem de decks.” e ações “Importar CSV”/“Exportar CSV”; ambas permanecem disponíveis mesmo com a coleção vazia; em largura estreita conteúdo e ações empilham sem overflow.
2. **LAY-11** IF a coleção não possui itens THEN the system SHALL mostrar o bloco central “Sua coleção está vazia”, texto “Você ainda não registrou nenhuma carta no seu inventário. Adicione impressões diretamente pelo catálogo de cartas ou importe sua planilha em formato CSV.” e ações “Explorar catálogo de cartas” e “Importar arquivo CSV”.
3. **LAY-12** WHEN uma pessoa importa coleção THEN the system SHALL preservar envio de CSV, prévia, confirmação e erros existentes, sem aceitar implicitamente os contratos fictícios da captura; o CSV exportado e importável SHALL respeitar as colunas reais `set_abbrev, card_name, quantity, condition, language` e `card_id` opcional.
4. **LAY-13** WHEN uma pessoa seleciona importar, exportar, editar ou remover THEN the system SHALL executar os destinos e confirmações atuais, inclusive confirmação antes de remover item.
5. **LAY-27** WHEN a coleção contém itens THEN the system SHALL renderizar cartões em grade responsiva (uma coluna estreita, duas quando houver largura), cada um com carta, expansão, quantidade, condição, idioma, grupo/avançada junto ao nome e ações “Editar”/“Remover”; a lista continuará paginada, com total, página atual e navegação “Anterior”/“Próxima”. A captura omite condição, idioma, edição, remoção e paginação; todos continuam visíveis nos cartões/lista.
6. **LAY-28** WHEN o estado vazio é exibido THEN the system SHALL manter “Importar arquivo CSV” ligado ao fluxo real de importação e não exibir o texto de compatibilidade CSV incompatível com o contrato real.
7. **LAY-34** WHEN uma pessoa aciona “Editar” em um cartão da coleção THEN the system SHALL abrir `/collection/items/:id/edit` com expansão e carta identificadas, campos “Quantidade”, “Condição” e “Idioma”, botões “Salvar” e “Cancelar” e erros de validação atuais; esses controles não aparecem na captura da lista, mas continuam disponíveis.
8. **LAY-40** WHEN `/collection` mostra os resumos da coleção THEN the system SHALL exibir “Total de Cópias”, “Cripta / Biblioteca” com contagem e percentuais, e “Edições”/cartas únicas calculados sobre todos os itens da coleção, não apenas a página atual; contagens e percentuais virão das cartas e impressões persistidas, sem números de exemplo da captura.
9. **LAY-37** WHEN uma pessoa autenticada aciona “Diminuir quantidade” ou “Aumentar quantidade” em um item da coleção THEN the system SHALL aplicar −1 ou +1 respectivamente, persistir a quantidade para aquele item autorizado e nunca gravar valor inferior a 1; manter as ações “Editar”/“Remover” e a confirmação atual para remover; em falha de validação ou persistência SHALL conservar a quantidade anterior e exibir erro associado, sem indicar sucesso. A captura `.specs/features/layout-adjustments/captures/collection.html` mostra os steppers, cuja alteração direta foi escolhida em Q24 = B, conforme esclarecimento explícito do usuário: steppers “−”/“+” com mínimo 1, mantendo editar/remover.

**Independent Test**: Conferir estado vazio e preenchido, navegar páginas, editar/remover com confirmação e completar prévia/confirmar importação com o formato vigente.

### P1: Cabeçalho da listagem de decks

**User Story**: Como pessoa autenticada, quero entender rapidamente a composição e legalidade dos meus decks.

**Why P1**: O cabeçalho da listagem precisa resumir a coleção de decks sem retirar a tabela existente.

**Acceptance Criteria**:

1. **LAY-14** WHEN a pessoa abre `/decks` THEN the system SHALL exibir a composição de `.specs/features/layout-adjustments/captures/decks-header.png`, com título “Meus decks”, badge do total, descrição “Gerencie suas listas pessoais, visibilidade e legalidade no formato padrão.”, botão “Novo deck” e cartões de métrica na ordem “Total de decks”, “Cripta média”, “Biblioteca média”, “Legalidade”; as métricas ocupam duas colunas por duas linhas na largura da captura e uma coluna em viewport estreito. “Meu estilo” permanece sem alteração e a tabela atual segue abaixo do cabeçalho.
2. **LAY-15** WHEN o cabeçalho resume os decks THEN the system SHALL exibir total, média da cripta, média da biblioteca e legalidade com base nos decks atuais; o indicador de visibilidade mostra “Públicos” e sua contagem, a referência à cripta mostra “Mín. 12”, e resumo de legalidade mostra “N de M legais” ou “Nenhum deck”; o cartão “Legalidade” SHALL mostrar à direita o nome do formato, “Standard” (Q12 = A, AD-056); cada média usa somente decks com ao menos uma carta naquela seção.
3. **LAY-16** IF a pessoa não possui decks THEN the system SHALL apresentar o estado vazio com ação para criar o primeiro deck, sem indicadores numéricos enganosos.
4. **LAY-36** WHEN a tabela de `/decks` é exibida THEN the system SHALL manter as colunas “Nome”, “Visibilidade”, “Cripta”, “Biblioteca” e “Legalidade”, incluindo o badge de origem TWDA junto ao nome quando aplicável; a captura mostra somente o cabeçalho e não substitui a tabela.

**Independent Test**: Comparar indicadores com os decks atuais e abrir o estado vazio com usuário sem decks.

### P1: Criação de deck

**User Story**: Como pessoa autenticada, quero criar um deck informando nome e visibilidade com opções úteis.

**Why P1**: A captura mostra campos e ações ausentes do formulário atual.

**Acceptance Criteria**:

1. **LAY-17** WHEN a pessoa abre `/decks/new` THEN the system SHALL exibir a composição de `.specs/features/layout-adjustments/captures/decks-new.png`: “Voltar aos decks”, título “Novo deck”, descrição “Crie um rascunho de deck para montar cripta e biblioteca no editor.” e formulário em painel separado; o painel empilha seus conteúdos em viewport estreito e mantém as opções lado a lado quando houver espaço.
2. **LAY-18** WHEN o formulário aparece THEN the system SHALL mostrar o label “NOME”, campo com placeholder “Ex.: Tzimisce Wall Bleed”, label “Sugestões:” e chips “Brujah Rush V5”, “Toreador Bleed”, “Malkavian Stealth & Bleed”, “Ventrue Lawfirm Vote”, seguidos de “VISIBILIDADE” e opções “Privado”/“Público” com as descrições da captura, Privado marcado por padrão, e ações “Salvar”/“Cancelar”; ao salvar, SHALL persistir a escolha para o deck do usuário autenticado, preservar autorização e validações e, em erro, reapresentar seleção e valores sem criar ou publicar deck.
3. **LAY-19** WHEN a pessoa cancela a criação THEN the system SHALL retornar à listagem de decks sem criar registro.
4. **LAY-20** WHEN um deck é criado sem escolha explícita de visibilidade THEN the system SHALL preservar o padrão privado atual.
5. **LAY-21** IF o envio do formulário falha na validação THEN the system SHALL reapresentar os valores informados e erros associados sem criar deck.
6. **LAY-29** WHEN a pessoa escolhe um chip de sugestão THEN the system SHALL preencher o campo Nome com o texto do chip sem submeter o formulário.

**Independent Test**: Selecionar uma sugestão, alternar visibilidade, salvar, cancelar e submeter nome inválido.

### P1: Casca e importação da coleção

**User Story**: Como pessoa que consulta as telas afetadas, quero manter a navegação global e completar a importação de coleção pelo fluxo real.

**Why P1**: As capturas isolam o conteúdo, enquanto o produto tem navegação e etapas essenciais ausentes nessas referências.

**Acceptance Criteria**:

1. **LAY-30** WHEN qualquer uma das seis telas é renderizada THEN the system SHALL conservar navbar, sidebar e breadcrumb da moldura atual, com seus links e estados acessíveis; as capturas definem o conteúdo central e não removem a casca do app.
2. **LAY-31** WHEN a pessoa abre `/collection/import/new` THEN the system SHALL mostrar “Importar coleção”, instrução de CSV UTF-8, “Colunas obrigatórias”, “Coluna opcional”, códigos de condição/idioma, limites de tamanho/linhas, aviso de substituição, campo “Arquivo CSV”, botão “Enviar e ver prévia” e “Voltar à coleção”, mantendo o contrato `set_abbrev, card_name, quantity, condition, language` e `card_id` opcional.
3. **LAY-32** WHEN a pessoa vê a prévia de importação THEN the system SHALL mostrar nome do arquivo, quantidades importáveis/rejeitadas, total atual, aviso de substituição, filtros “Todas”, “Importáveis”, “Rejeitadas”, colunas “Linha”, “Expansão”, “Carta”, “Quantidade”, “Condição”, “Idioma”, “ID da carta”, “Resultado”, ações “Confirmar importação” e “Cancelar importação”, e paginação quando houver várias páginas; se a importação já foi aplicada, SHALL mostrar relatório, contagens e download de linhas rejeitadas quando houver rejeições.
4. **LAY-38** WHEN qualquer uma das páginas ou componentes que exibem disciplina ou tipo é renderizada THEN the system SHALL usar SVGs KRCG copiados para assets locais, sem hotlink e sem usar fontes para ícones de disciplina/tipo, em: `cards/show.html.erb`, `cards/_search_form.html.erb`, `cards/_results.html.erb`, `precons/show.html.erb`, `twda_decks/show.html.erb`, `twda_decks/index.html.erb`, `decks/_statistics.html.erb`, `style_profiles/show.html.erb`, `style_profiles/_buckets.html.erb`, `deck_suggestions/show.html.erb`, `Components::DeckDetailComponent`, `Components::DisciplineChipComponent`, `CardsHelper` e `discipline_chip_controller.js`. Disciplina inferior usa SVG de `disc/inf/<abbrev>.svg`; superior usa `disc/sup/<abbrev>.svg`; requisito de biblioteca sem nível usa símbolo inferior. Tipos de carta usam SVGs KRCG correspondentes (`svg/icon/master.svg`, `action.svg`, `modifier.svg`, `political.svg`, `ally.svg`, `combat.svg`, `equipment.svg`, `reaction.svg`, `reflex.svg`, `retainer.svg`, `power.svg`, `conviction.svg`, `event.svg`); tipos duplos mostram todos os ícones e nomes sem duplicar linha ou quantidade. Com texto visível, SVG terá `aria-hidden="true"` e o texto mantém nome acessível; sem rótulo visível, o SVG terá nome acessível com disciplina e nível/tipo. O arquivo KRCG tem o nome da abreviação do catálogo, exceto pelo mapa explícito `fli` → `flight`, `jud` → `jus`, `viz` → `vin` (Q9 = A). Em `twda_decks/index.html.erb` o filtro de disciplina continua um `<select>` em texto e os SVGs aparecem na coluna “Arquétipo”, um por disciplina do arquétipo, em nível inferior (Q5 = A). Sem SVG mapeado, manter o texto sem ícone. Ícones de clã permanecem inalterados conforme AD-054.
5. **LAY-39** WHEN a pessoa passa o ponteiro ou foco por uma carta THEN the system SHALL abrir a prévia com tipo, nome, capacidade, metadados, cópias e a imagem correspondente servida do próprio app (`/card-images/<nome>.jpg`, sem requisição à KRCG em runtime, B1 = B); em toque SHALL disponibilizar ação acessível para abrir/fechar a mesma prévia, e a imagem SHALL ter texto alternativo com o nome da carta sem substituir os rótulos dos atributos; IF não houver arquivo local para a carta THEN a prévia SHALL mostrar os atributos sem `<img>`; imagens ficam limitadas à prévia nesta demanda. A imagem e os atributos aparecem em modos alternáveis, imagem primeiro (LAY-85–LAY-88, ajuste 10).
6. **LAY-42** WHEN a aplicação mostra os créditos legais THEN the system SHALL atribuir os SVGs de disciplina/tipo à KRCG sob o acordo Dark Pack, manter o link Dark Pack e o texto copyright obrigatório já exibidos em `app/shared/partials/_legal.html.erb`, e atualizar o aviso de ícones para identificar os SVGs KRCG; manter os ícones de clã/fontes e seus créditos atuais.
7. **LAY-41** IF uma requisição de alteração de quantidade não pertence ao usuário autenticado THEN the system SHALL rejeitá-la sem alterar o item nem revelar seus dados.
8. **LAY-44** WHEN o mantenedor roda a tarefa de download das imagens de carta THEN the system SHALL baixar de `https://static.krcg.org/card/<nome>.jpg` (nome pela regra de `## External behavior`) para `public/card-images/` apenas os arquivos que ainda não existem, a menos que a reposição seja pedida; SHALL gravar cada arquivo por inteiro ou nenhum (sem JPEG truncado); IF uma carta falhar THEN SHALL seguir com as demais, listar as falhas e terminar com status de erro; SHALL nunca apagar nem alterar arquivo fora dessa pasta; a tarefa é o único ponto do app que acessa a KRCG para imagens.
9. **LAY-45** WHEN as imagens estão no repositório THEN the system SHALL ter em `public/card-images/` somente JPEGs nomeados pela regra KRCG e um `NOTICE.md` com origem (`static.krcg.org`), data do download e o acordo Dark Pack; e os créditos legais (LAY-42) SHALL informar que as imagens das cartas vêm da KRCG e são servidas localmente.

**Independent Test**: Navegar à tela de envio, inspecionar a prévia nos filtros e páginas e conferir os controles de confirmação/cancelamento/relatório.

### P1: Botões preenchidos (ajuste 7)

**User Story**: Como pessoa que usa qualquer tela do app, quero que todo botão tenha preenchimento, sem contorno em repouso, para reconhecer controles de um jeito só.

**Why P1**: Pedido do usuário para o app inteiro (“Todos os botões devem ser filled”), com as escolhas Q29–Q36.

**Acceptance Criteria**:

1. **LAY-46** The system SHALL não renderizar nenhuma classe `btn-outline-*` no markup de `app/views`, `app/shared`, `app/helpers` e `app/javascript`, e usar `btn-link` somente no gatilho do menu de conta da navbar (`btn btn-link nav-link` de `_account_menu.html.erb`), que continua link (Q29).
2. **LAY-47** WHEN `Components::ButtonComponent` é renderizado THEN the system SHALL emitir `btn-primary` para `primary`, `btn-danger` para `destructive` e o botão neutro preenchido `btn-secondary` para `secondary`, `outline` e `ghost`, mantendo `size`, `icon` e a exigência de `aria-label`/`title` do botão só com ícone (TAI-29).
3. **LAY-48** WHEN um controle com cara de botão é renderizado — `.btn` de qualquer variante, inclusive o `label.btn` depois de `.btn-check`; `.page-link` de `PaginationComponent`; os `.nav-link` de `NavTabsComponent` no filtro “Todas/Importáveis/Rejeitadas” da prévia de importação; os chips `button.name-suggestion` de `/decks/new`; os steppers −/+ da coleção; o `summary` “Histórico” da TWDA; o gatilho da sidebar na navbar, o “Fechar menu” da sidebar e o “Sair” do cartão de conta — THEN the system SHALL dar-lhe em repouso um preenchimento opaco e uma borda de 1px cuja cor é `transparent` ou igual ao preenchimento, sem contorno visível; isto substitui a borda do “Histórico” (Q14, LAY-26) e o fundo transparente em repouso do “Sair” (TAI-30), e mantém a seta, o recolhimento e o nome acessível de cada um.
4. **LAY-49** The system SHALL pintar com o carmim de ação (`.btn-primary`) só a ação principal da página, no máximo um por página e nenhum em página sem formulário principal (DSY-16), e todo outro botão não destrutivo com o preenchimento neutro do `.btn-secondary` (`--bg-surface-hover` em repouso, texto `--text-primary`), com hover num preenchimento diferente do de repouso e texto com contraste ≥ 4,5:1 sobre os dois, provado no teste de contraste dos tokens.
5. **LAY-50** WHEN um botão antes “ghost” ou transparente é uma ação — “Cancelar” dos formulários admin de estratégia, combos e configurações, “Limpar” de `/cards` e `/twda`, “Meu estilo” de `/decks`, “Cancelar” de `/collection/items/:id/edit`, “Voltar à coleção” da importação, os botões só com ícone da busca, da prévia e do fechar prévia em `DeckDetailComponent`, “Fechar menu” e “Sair” — THEN the system SHALL renderizá-lo com o preenchimento neutro de LAY-49, preservando destino, ícone e nome acessível (Q30).
6. **LAY-51** WHEN uma ação destrutiva é renderizada (`.btn-danger`: “Remover” de deck, de linha de deck e de item da coleção, “Cancelar importação”, “Remover” da correção de estratégia em `decks/_strategy` e `twda_decks/_strategy_admin`, antes `btn-outline-danger`) THEN the system SHALL preenchê-la com um fundo de perigo próprio, diferente do neutro e do carmim de ação, sem contorno em repouso, com texto ≥ 4,5:1 sobre o fundo em repouso e no hover, provado no teste de contraste dos tokens, e manter a confirmação `turbo_confirm` atual (Q32).
7. **LAY-52** WHILE um controle de LAY-48 tem foco de teclado the system SHALL mostrar o contorno de 2px `--border-focus` com afastamento de 2px, o halo `--bg-canvas` dentro de `main` e `Highlight` sob `forced-colors: active`; sob `forced-colors: active` cada botão SHALL manter um limite visível (a borda de 1px de LAY-48), e o chip marcado a borda `Highlight` de 2px (Q33).
8. **LAY-53** WHEN um chip, filtro ou seletor de modo é renderizado (`ToggleChipComponent`, `DisciplineChipComponent`, pílulas de tipo e alternadores de modo de `DeckDetailComponent`, `NavTabsComponent`) THEN the system SHALL preencher o não selecionado com o neutro de LAY-49 e o selecionado com `--selected-bg`, texto `--accent-primary` e peso 600 (ou a cor do lado em `[data-kind]`), nunca com o carmim de ação, ambos sem contorno em repouso (Q34).
9. **LAY-54** The system SHALL manter sem preenchimento os links de texto, os links da navbar (inclusive o gatilho do menu de conta) e os links de navegação da sidebar, com o estado `aria-current` atual (Q29).
10. **LAY-55** WHEN `/decks` e `/decks/new` são exibidas THEN the system SHALL mostrar “Meu estilo” e “Cancelar” com o preenchimento neutro de LAY-49, embora `.specs/features/layout-adjustments/captures/decks-header.png` e `.specs/features/layout-adjustments/captures/decks-new.png` os desenhem com contorno (Q35, AD-057).
11. **LAY-56** WHEN `/collection` e `/decks` mostram os selos “N cartas” e “N decks” THEN the system SHALL renderizá-los sem as utilidades `border-secondary` e `text-body`, com fundo `--selected-bg`, texto rosa `--accent-primary` e borda carmim `--selected-border` de 1px, tokens mapeados das cores da captura `.specs/features/layout-adjustments/captures/collection.html` e de `decks-header.png` (AD-053), com texto ≥ 4,5:1 sobre o fundo, provado no teste de contraste dos tokens (Q36).
12. **LAY-57** The system SHALL manter as bordas das caixas e dos campos — `.card`, `.filter-group`, `.form-control`, `.form-select`, `.form-check-input` e cabeçalhos de tabela — como estão; a retirada do contorno vale só para controles com cara de botão (Q34).

**Testes cujas expectativas mudam por estes critérios** (são reescritos para LAY-46–LAY-57, não enfraquecidos): `test/components/button_component_test.rb` (variantes `outline`/`ghost`), `test/components/toggle_chip_component_test.rb` (classe do `label.btn`), `test/integration/design_system_markup_test.rb` (seletores `btn-outline-secondary`/`btn-link` de `/cards`, `/twda`, `/decks/:id`, coleção, importação de deck, sugestões e impressões), `test/integration/account_nav_test.rb` (botões do menu de conta e do cartão), `test/integration/bootstrap_integration_test.rb` (“the outline button reads in --text-secondary” e `main .btn-link`) e `test/integration/design_tokens_contrast_test.rb` (texto de outline/chip, BSD-23).

**Independent Test**: Renderizar as páginas do app e os componentes, conferir que nenhum botão tem `btn-outline-*`, que repouso tem fundo opaco e borda transparente no CSS compilado, que o foco continua com 2px e `Highlight`, e que os contrastes neutro, perigo e selo passam.

### P1: Página do deck e edição (ajuste 8)

**User Story**: Como dono de um deck, quero ler e ajustar meu deck numa página organizada em cripta, biblioteca e sugestões; como visitante de um deck público, quero lê-lo sem controles que não posso usar.

**Why P1**: Pedido do usuário com a proposta `captures/deck.html` e as escolhas D1–D5.

**Acceptance Criteria**:

1. **LAY-58** WHEN uma pessoa abre `/decks/:id` que pode ver THEN the system SHALL exibir a composição de `.specs/features/layout-adjustments/captures/deck.html`: cabeçalho com título, selos e barra de ações; depois “Cripta [N]” e “Biblioteca [N]” empilhadas em toda largura (LAY-79, ajuste 9, no lugar do lado a lado); depois “Estatísticas” (LAY-80) e, para o dono, “Sugestões da TWDA”, sem “Meu estilo” (LAY-81); sem overflow a 320px, 768px e 1024px, com Bootstrap e tokens do app e a moldura de LAY-30; as seções e a prévia SHALL vir dos mesmos subcomponentes extraídos do detalhe de precon/TWDA, que mantém a apresentação e as ações atuais nas duas páginas (D6 = B).
2. **LAY-59** WHEN o cabeçalho do deck é exibido THEN the system SHALL mostrar o nome, o selo “Deck privado” ou “Deck público”, o selo “Deck legal” ou “Fora da faixa legal” e a linha “Clã <clãs da cripta, por cópias> · Grupos <mín>–<máx> (ou “Grupo N”) · Cripta N · Biblioteca N” calculada das linhas do deck, omitindo a parte sem dado; IF o deck é ilegal THEN SHALL listar as mensagens atuais de `Deck::Legality`; para o dono, SHALL mostrar “Voltar aos decks” e o texto “Ajuste quantidades inline ou adicione cartas sugeridas pela TWDA”.
3. **LAY-60** WHEN a barra de ações é exibida THEN the system SHALL mostrar “Exportar texto” a quem vê o deck, “Comparar com minha coleção” só a pessoa autenticada, e “Editar”, “Importar texto” e “Remover deck” (este separado à direita) só ao dono, com os destinos atuais; um visitante SHALL não ver nenhum controle do dono.
4. **LAY-61** WHEN o dono aciona “Remover deck” THEN the system SHALL abrir o modal “Remover este deck?” com o texto “A ação excluirá permanentemente <nome do deck> e todas as suas cartas vinculadas.” e os botões “Cancelar”, que fecha o modal sem remover nada, e “Confirmar remoção”, que envia o `DELETE /decks/:id` atual e leva a `/decks` com o aviso atual; o modal SHALL receber o foco ao abrir, fechar com Esc e devolver o foco ao botão que o abriu.
5. **LAY-62** WHEN as linhas de “Cripta” e “Biblioteca” são exibidas THEN the system SHALL mostrar em cada uma a quantidade, o link da carta com a marca de avançada e, na cripta, a capacidade em selo, grupo, clã e disciplinas com os SVGs de LAY-38; a biblioteca SHALL agrupar as linhas por tipo com contagem e percentual do grupo, contando cartas de tipo múltiplo em cada tipo sem duplicar a linha (LAY-23); ao visitante a quantidade aparece como selo “Nx”, sem controles.
6. **LAY-63** WHILE o dono vê uma linha do deck the system SHALL mostrar “−” (`aria-label` “Diminuir quantidade”), o campo “Quantidade” (1–999, enviado com Enter), “+” (`aria-label` “Aumentar quantidade”) e o botão de remover, com ícone de lixeira (LAY-84) e `aria-label` e `title` “Remover <nome da carta>”; WHEN o dono aciona “−” ou “+” THEN the system SHALL gravar a quantidade −1 ou +1 pela rota atual `PATCH /decks/:deck_id/cards/:id` e recarregar a página com “Quantidade atualizada.”; “−” SHALL ficar desabilitado em 1 e “+” em 999; o botão de remover mantém a confirmação atual; IF a gravação falha THEN SHALL manter a quantidade anterior e mostrar o erro da linha (D1 = A).
7. **LAY-64** IF uma alteração, remoção ou adição de carta visa deck de outra pessoa THEN the system SHALL responder “não encontrado” sem alterar o deck nem revelar seus dados (DECK-06).
8. **LAY-65** WHEN a seção “Cripta” do deck é exibida THEN the system SHALL mostrar a descrição de vampiros únicos, grupos e clãs e os resumos “Total”, “Capacidade Média” e “Disciplinas Base” como em LAY-22, calculados das linhas do deck (D3 = B).
9. **LAY-66** WHEN a seção “Biblioteca” do deck é exibida THEN the system SHALL mostrar a descrição de cópias, cartas distintas e categorias, os resumos “Composição”, “Foco Principal” e “Suporte & Economia” e a faixa “Distribuição por Tipo de Carta” com barra proporcional e pílulas “Todos” e uma por tipo que filtram os grupos na página, sem persistência, como em LAY-23, calculados das linhas do deck (D3 = B).
10. **LAY-67** WHEN a página do deck é exibida THEN the system SHALL manter visíveis todos os valores hoje em `decks/_statistics.html.erb` — total, capacidade mínima, máxima e média, clãs e grupos com contagem, total da biblioteca, tipos e disciplinas com contagem e a nota de sobreposição — no bloco “Estatísticas”, com a apresentação de LAY-80.
11. **LAY-68** WHILE o dono vê um deck com cartas the system SHALL mostrar “Sugestões da TWDA [N]”, em que N é o total de candidatas da aba e não as mostradas (D8 = B), com o texto de contexto atual (decks da TWDA que têm cartas do deck), as abas “Todas”, “Cripta” e “Biblioteca” e as 6 primeiras candidatas da ordem atual de `Deck::Suggestions` (apoio, ponderado pela preferência salva de estilo, AD-016) na seção da aba, incluídas as cartas já presentes no deck (D7 = A); cada linha SHALL mostrar a capacidade (cripta) ou o ícone do tipo (biblioteca), o link da carta, “Nx no deck” quando a carta já está no deck, tipo ou clã · grupo, “em N% dos TWDA” (frequência atual arredondada) e “+ Adicionar” (D2 = B).
12. **LAY-69** WHEN o dono escolhe uma aba das sugestões THEN the system SHALL mostrar as 6 primeiras candidatas daquela seção (“Todas” = ambas) e atualizar o número entre colchetes para o total de candidatas daquela seção, sem gravar a escolha.
13. **LAY-70** WHEN o dono aciona “+ Adicionar” numa sugestão THEN the system SHALL adicionar 1 cópia pela rota atual de criação de linha (somando à linha existente) e recarregar a página do deck com “Carta adicionada ao deck.”; IF a adição falha THEN SHALL não alterar o deck e mostrar o erro na página da carta, como a rota atual (D9 = A).
14. **LAY-71** WHILE o dono vê as sugestões the system SHALL mostrar o link “Ver todas as sugestões” para `/decks/:id/suggestions`, que mantém filtros, paginação, “Priorizar meu estilo”, pares, afinidade e cópias possuídas (AD-058).
15. **LAY-72** IF o deck não tem cartas THEN the system SHALL mostrar na seção de sugestões o texto atual “Adicione cartas ao deck para ver sugestões baseadas nos decks vencedores.”; IF nenhuma candidata existe para a aba THEN SHALL mostrar “Nenhuma sugestão disponível ainda.”.
16. **LAY-73** WHILE quem vê o deck não é o dono the system SHALL omitir as sugestões e os controles das linhas (SUG-11); “Meu estilo” não aparece a ninguém nesta página (LAY-81).
17. **LAY-74** WHEN a pessoa passa o ponteiro ou foca uma carta das linhas do deck ou das sugestões THEN the system SHALL abrir a prévia de LAY-39 com a imagem local, com o rodapé “Cópias no deck” e a quantidade nas linhas do deck, e “Presença TWDA” e a frequência nas sugestões.
18. **LAY-75** WHEN o bloco de estratégia do deck é exibido THEN the system SHALL mostrar a estratégia como pílula no cabeçalho e manter ao dono “Identificar estratégia”, o formulário de correção com “Salvar”, “Remover” quando há correção e o selo “corrigida”, e ao visitante só a estratégia visível, como hoje (STRAT-28..32, AD-053).
19. **LAY-76** WHEN o dono abre `/decks/:id/edit` THEN the system SHALL exibir a composição de `.specs/features/layout-adjustments/captures/decks-new.png` adaptada à edição: “Voltar ao deck”, título “Editar deck”, painel com “NOME” preenchido com o nome atual, “VISIBILIDADE” com “Privado”/“Público” e suas descrições, marcada a visibilidade atual, e ações “Salvar”/“Cancelar”, sem os chips de sugestão de nome (D5 = B).
20. **LAY-77** WHEN o dono aciona “Cancelar” na edição THEN the system SHALL voltar a `/decks/:id` sem gravar nada.
21. **LAY-78** IF o envio da edição falha na validação THEN the system SHALL reapresentar o painel com os valores informados, a visibilidade escolhida e os erros, sem gravar.

**Independent Test**: Abrir um deck como dono e como visitante, usar −/+ e a lixeira, adicionar uma sugestão, trocar abas, abrir e cancelar o modal de remoção, e editar nome e visibilidade com e sem erro.

### P1: Deck em coluna única, barras de composição e prévia em texto (ajustes 9 e 10)

**User Story**: Como pessoa que lê um deck, quero as listas uma abaixo da outra no centro da página, a composição em barras e a prévia da carta em imagem ou em texto, para ler tudo sem apertar os olhos nem sair da página.

**Why P1**: Pedido do usuário depois de usar a página do deck, com as escolhas M1–M5 e P1–P5.

**Acceptance Criteria**:

1. **LAY-79** WHEN uma pessoa abre `/decks/:id` que pode ver THEN the system SHALL exibir o conteúdo numa coluna única centralizada na área principal, com a mesma moldura e largura máxima de `/twda/:id` e `/precons/:id` (66rem), nesta ordem: cabeçalho, “Cripta [N]”, “Biblioteca [N]” abaixo da cripta em toda largura, “Estatísticas” e, para o dono, “Sugestões da TWDA”; sem overflow a 320px, 768px e 1024px (M5 = A).
2. **LAY-80** WHEN a página do deck é exibida a quem pode vê-la THEN the system SHALL mostrar a caixa “Estatísticas” com os totais da cripta e da biblioteca, a capacidade mínima, máxima e média, e uma distribuição em barra (LAY-83) para cada dimensão: clãs, grupos, tipos e disciplinas; SHALL manter os textos “Não informado”, “Sem disciplina” e a nota de sobreposição, e o texto de vazio na dimensão sem cartas (M1 = C, M3 = A).
3. **LAY-81** The system SHALL não exibir nem carregar o perfil “Meu estilo” em `/decks/:id`, para dono, outro usuário ou visitante; o dono continua a abri-lo por “Meu estilo” em `/decks` (M1 = C).
4. **LAY-82** WHEN a pessoa autenticada abre `/style_profile` THEN the system SHALL mostrar os valores atuais do próprio perfil — total e capacidade média da cripta, total da biblioteca, clãs, tipos e disciplinas — com as distribuições em barra de LAY-83, o texto de escopo, a nota de sobreposição e o estado vazio atuais, na mesma rota e com a mesma autorização (M2 = A).
5. **LAY-83** WHEN uma distribuição em barra é exibida THEN the system SHALL seguir a caixa “Distribuição por Tipo de Carta”: título, barra segmentada proporcional às cópias e, para cada item na ordem atual (cópias, depois nome), o nome, as cópias e o percentual sobre o total da seção (cripta ou biblioteca), que pode somar mais de 100%; com o SVG KRCG em tipo e disciplina e o glifo da fonte em clã, quando existirem; SHALL dizer todo valor em texto, sem depender da cor; nas estatísticas e no perfil os itens não são controles, e só a caixa da “Biblioteca” continua a filtrar (LAY-66).
6. **LAY-84** WHEN o dono vê “Remover deck” e o botão de remover de cada linha do deck THEN the system SHALL mostrar neles o ícone de lixeira, mantendo nome acessível, `title`, preenchimento de perigo e confirmação atuais (P5 = A).
7. **LAY-85** WHEN a prévia de uma carta com imagem local abre, em `/decks/:id`, nas sugestões, em `/precons/:id` ou em `/twda/:id`, THEN the system SHALL mostrar a imagem e o rodapé de LAY-74, com um botão só de ícone (`arrow-repeat`) no canto inferior direito, com `aria-label` e `title` “Mostrar texto da carta” e `aria-pressed` falso (P1 = A, P3 = A).
8. **LAY-86** WHEN a pessoa aciona esse botão THEN the system SHALL trocar a imagem pelo modo texto, e de volta ao acioná-lo outra vez, com `aria-pressed` acompanhando; o modo texto SHALL mostrar, omitindo o que a carta não tem: tipo, ícone e nome de cada clã, nome da carta, grupo (“G7”), capacidade, disciplinas com ícones KRCG no nível da carta, texto da carta e o rodapé de LAY-74; SHALL não mostrar edições, artista, inventário, link nem outro botão (P4 = A).
9. **LAY-87** WHEN uma prévia abre THEN the system SHALL começar pela imagem, qualquer que tenha sido o modo da prévia anterior, da mesma carta ou de outra, sem gravar o modo no navegador nem no servidor (P2 = B).
10. **LAY-88** IF não há arquivo local para a carta THEN the system SHALL abrir a prévia no modo texto, sem `<img>` e sem o botão de alternância.
11. **LAY-89** WHILE a prévia está aberta por ponteiro ou foco the system SHALL mantê-la aberta quando o ponteiro ou o foco passa da carta para o painel, para que o botão seja alcançável, e fechá-la quando sai dos dois ou com Esc; a prévia aberta pelo botão “Prévia” continua aberta até ser fechada (LAY-39).

**Independent Test**: Abrir um deck como dono e como visitante, conferir a coluna única e as barras, remover uma linha pela lixeira, abrir `/style_profile`, e alternar a prévia para texto numa carta de cripta e numa de biblioteca nas quatro telas, reabrindo para ver a imagem.

### P1: “Meu estilo” e “Estatísticas” conforme as propostas (ajuste 11)

**User Story**: Como jogador, quero ver meu estilo e as estatísticas do deck em caixas com os números principais à vista, para entender a composição num relance.

**Why P1**: Pedidos do usuário (relayed pelo Orquestrador), verbatim: "Melhore o layout da Página Meu Estilo conforme proposta"; "E atualize o breadcrumb da página /style_profile de Perfil de estilo para Meu estilo"; "Melhore o layout da box Estatisticas conforme proposta (considere retirar os valores entre cochetes e utilizar as badges conforme proposta de Meu Estilo".

**Acceptance Criteria**:

1. **LAY-90** WHEN `/style_profile` é exibida THEN the system SHALL mostrar a trilha “Perfil › Meu estilo”, com “Meu estilo” como página atual.
2. **LAY-91** WHEN a pessoa autenticada abre `/style_profile` com cartas em decks THEN the system SHALL exibir a composição de `.specs/features/layout-adjustments/captures/meu-estilo.html` na moldura centralizada de `/decks/:id`: título e texto de escopo, com as pílulas “Total de cartas”, “Cripta”, “Biblioteca” e “Cap. média”; depois a caixa “Cripta”, com clãs, e a caixa “Biblioteca”, com tipos e disciplinas lado a lado quando houver espaço; sem overflow a 320px, 768px e 1024px.
3. **LAY-92** WHEN as caixas de `/style_profile` são exibidas THEN the system SHALL mostrar no cabeçalho de cada uma o ladrilho com ícone, o título e badges: “Cripta: N” e “Capacidade média” na cripta, “Biblioteca: N” e “Top tipo <tipo> · P%” na biblioteca, omitindo a badge sem dado.
4. **LAY-93** WHEN o perfil tem cartas THEN the system SHALL mostrar a faixa “Assinatura do jogador” com “Clã principal” (o clã com mais cópias, e todos os empatados nesse total), “Foco tático” (os dois tipos com mais cópias) e “Disciplinas-chave” (as três disciplinas com mais cópias, sem contar “Sem disciplina”), na ordem atual das distribuições, omitindo a parte sem dado (E3 = A).
5. **LAY-94** WHEN a caixa “Estatísticas” de `/decks/:id` é exibida THEN the system SHALL seguir a composição de `.specs/features/layout-adjustments/captures/estatisticas.html`: título, a descrição “Distribuição calculada a partir das cartas atuais do deck” e duas caixas, “Cripta” e “Biblioteca”, lado a lado quando houver espaço e empilhadas em estreito, cada uma com o ladrilho, o título e a badge “Cripta: N” ou “Biblioteca: N” no lugar do número entre colchetes, da pílula do topo e do quadro “Total”; os outros números ficam em quadros, e os títulos “Cripta [N]”, “Biblioteca [N]” e “Sugestões da TWDA [N]” da página não mudam (E1 = A, E2 = A).
6. **LAY-95** WHEN essas duas caixas são exibidas THEN the system SHALL mostrar na cripta “Grupos <mín>–<máx>” (ou “Grupo N”), “Mín / Máx” e “Média” da capacidade; e na biblioteca “Faixa legal 60–90”, lida de `Deck::Legality`, “Tipo dominante” e “Disciplina líder” com cópias e percentual, sendo o primeiro de cada distribuição e nunca “Sem disciplina”; SHALL omitir o indicador sem dado, salvo a capacidade, que diz “Não informada”.
7. **LAY-96** WHEN uma distribuição de “Meu estilo” ou de “Estatísticas” tem linhas THEN the system SHALL mostrar junto do título “<ocorrências> ocorrências · P%”, em que ocorrências é a soma das cópias das linhas e P é essa soma sobre o total da seção, de modo que passar de 100% fique visível; a distribuição da caixa “Biblioteca” que filtra (LAY-66) não muda.
8. **LAY-98** The system SHALL manter nas duas telas todos os valores de LAY-80 e LAY-82, os percentuais e a ordem de LAY-83, a nota de sobreposição, os estados vazios, a autorização e a rota atuais; e SHALL não mostrar “Mid-Cap” nem outro rótulo de faixa de capacidade (E4 = A).

**Independent Test**: Abrir `/style_profile` com e sem cartas e um deck com carta de dois tipos, como dono e como visitante; conferir trilha, badges, assinatura e percentuais.

### P1: Correção das telas da página do deck e dos detalhes (Q20)

**User Story**: Como pessoa que usa a página do deck, precons e TWDA, quero as linhas compactas e nada coberto por botão, para ler a lista como a captura a desenha.

**Why P1**: Desvios achados na conferência das telas (`screens.md`); o usuário mandou corrigir todos, mantendo dados e regras do sistema (N1 = A).

**Acceptance Criteria**:

1. **LAY-99** WHEN o campo de busca de `/precons/:id` e `/twda/:id` é exibido THEN the system SHALL mostrar o botão da lupa preenchido dentro do campo, sem cobrir nenhuma borda dele, mantendo nome acessível e envio (LAY-48, LAY-57).
2. **LAY-100** WHEN uma linha de carta tem o botão “Prévia” THEN the system SHALL reservar espaço próprio para ele, sem cobrir nome, tipo ou código, em `/precons/:id`, `/twda/:id` e `/decks/:id`, a 320px, 768px e 1024px.
3. **LAY-101** WHEN uma aba das sugestões está ativa THEN the system SHALL pintá-la com `--selected-bg` e texto `--accent-primary`, nunca com o carmim de ação (LAY-53).
4. **LAY-102** WHEN cartões da cripta, da biblioteca ou das sugestões dividem uma fileira THEN the system SHALL alinhá-los pelo topo, sem margem própria no primeiro.
5. **LAY-103** WHEN uma linha da cripta de `/decks/:id` é exibida ao dono THEN the system SHALL seguir `.specs/features/layout-adjustments/captures/deck.html`: capacidade, nome com o grupo e, logo abaixo, clã e disciplinas; os controles à direita, com cerca de 50px de altura a 1024px quando o nome cabe numa linha; em viewport estreito e na ordem de leitura o nome SHALL vir antes dos controles.
6. **LAY-104** WHEN uma linha da biblioteca de `/decks/:id` é exibida ao dono THEN the system SHALL mostrar nome à esquerda e controles à direita numa só linha, com cerca de 41px de altura a 1024px quando o nome cabe, e o nome antes dos controles na ordem de leitura.
7. **LAY-105** WHEN o dono vê o ajuste de quantidade THEN the system SHALL desenhar “−”, o campo e “+” como um controle único de cerca de 78px de largura, com “−” e “+” de 24px (R1 = A), contorno e cantos de LAY-112, mantendo o campo editável, os rótulos, os limites e o foco visível de cada parte (LAY-52, LAY-63).
8. **LAY-106** WHEN a seção “Sugestões da TWDA” é exibida THEN the system SHALL mostrar o ladrilho com troféu ao lado do título, as abas à direita dele quando houver espaço, o tipo ou o clã em chip e um espaço entre o ícone e o texto de “+ Adicionar”.
9. **LAY-107** WHEN o cabeçalho do deck é exibido THEN the system SHALL mostrar o cadeado em “Deck privado”, o ✓ em “Deck legal” e os clãs em negrito e, para o dono, a nota “Ajuste quantidades inline…” no canto superior direito quando houver espaço; “Deck público” e “Fora da faixa legal” ficam sem ícone, porque a captura não os desenha.
10. **LAY-108** WHEN o modal “Remover este deck?” abre THEN the system SHALL mostrar o ladrilho com a lixeira à esquerda do título, com textos, botões e confirmação atuais (LAY-61).

**Independent Test**: Abrir `/decks/:id` como dono e como visitante, `/precons/sw-pb` e `/twda/10109` a 320, 768 e 1024px, e comparar com as capturas.

### P1: Correção final das telas (R1, R2)

**User Story**: Como pessoa que usa a página do deck, “Meu estilo”, precons e TWDA, quero textos legíveis e o desenho das propostas, para ler sem esforço e sem palavras partidas.

**Why P1**: Divergências da rodada final de fotos (`screens.md`, commit `ae31f9c`); o usuário mandou corrigir os defeitos e todas as divergências de estilo (R1 = A, R2 = A).

**Acceptance Criteria**:

1. **LAY-109** WHEN a descrição de “Estatísticas” e o texto de escopo de “Meu estilo” são exibidos THEN the system SHALL pintá-los com o token de texto secundário do contexto, com contraste ≥ 4,5:1 sobre o fundo, e nenhuma view SHALL usar a utilidade `text-secondary` do Bootstrap, que aqui resolve para o preenchimento neutro.
2. **LAY-110** WHEN o campo de busca de `/precons/:id` e `/twda/:id` é exibido THEN the system SHALL começar o texto depois do fim do botão da lupa, sem cobrir nenhuma letra, a 320px, 768px e 1024px.
3. **LAY-111** WHEN a cripta de `/decks/:id` é exibida THEN the system SHALL usar duas colunas só quando cada linha couber com nome e atributos em duas linhas de texto, e uma coluna nos demais casos, mantendo a altura de LAY-103 a 1024px.
4. **LAY-112** WHEN o dono vê o ajuste de quantidade THEN the system SHALL desenhá-lo com contorno discreto de 1px no token de borda sutil e cantos de raio pequeno, sem pontas em semicírculo, com “−” e “+” de pelo menos 24px de lado, mantendo o foco visível e o limite em `forced-colors` (LAY-52).
5. **LAY-113** WHEN uma carta de dois ou mais tipos aparece numa linha do dono THEN the system SHALL mostrar as badges dos tipos na largura do texto, lado a lado sob o nome, sem esticar nem encostar nos controles; precon e TWDA não mudam.
6. **LAY-114** WHILE a largura não comporta nome e controles na mesma linha the system SHALL levar os controles para baixo do nome nas linhas do dono, sem partir uma palavra que caiba na linha.
7. **LAY-115** WHEN as abas das sugestões são exibidas THEN the system SHALL agrupá-las numa caixa com borda, com a ativa preenchida (LAY-101) e em peso 600, sem sublinhado; sob `forced-colors: active` a ativa SHALL manter marca própria.
8. **LAY-116** WHEN o nome de uma carta sugerida é exibido THEN the system SHALL mostrá-lo sem sublinhado em repouso, como nas linhas da cripta e da biblioteca, com sublinhado ao passar o ponteiro.
9. **LAY-117** WHEN uma distribuição de “Meu estilo” ou “Estatísticas” é exibida THEN the system SHALL desenhar a barra com 8px de altura e pontas arredondadas, e cada item da legenda num chip com borda e fundo, percentual sem parênteses e todos alinhados entre si; os chips não são controles (LAY-83), e a distribuição que filtra não muda.
10. **LAY-118** WHEN a caixa “Estatísticas” é exibida THEN the system SHALL mostrar o título em `--text-xl` e negrito, sem vazio acima dele, um fio entre o cabeçalho e as caixas, a nota de sobreposição em cinza com fio e espaço acima, terminando em “a soma pode passar de 100%.”, e “Faixa legal 60–90” em `--success`.
11. **LAY-119** WHEN “Meu estilo” é exibida com cartas THEN the system SHALL envolver a página num painel único com borda e fundo escuro, com título de página (`--text-2xl`, negrito), as pílulas à direita do título quando houver espaço e alinhadas entre si, um fio entre o cabeçalho e as caixas e a nota em cinza com fio acima.
12. **LAY-120** WHEN a faixa “Assinatura do jogador” é exibida THEN the system SHALL mostrar o título em maiúsculas por estilo, as partes na mesma linha de base e um “•” decorativo entre elas, oculto a leitores de tela.
13. **LAY-121** WHEN uma linha de carta, uma nota ou um fio de “Estatísticas”, de “Meu estilo” ou da cripta é exibido dentro da caixa da seção THEN the system SHALL ocupar a largura inteira da caixa, sem o limite de `72ch` de `p`, `li` e `dd` herdado da base, que deixava vazio à direita (cripta a 1024px: 577px numa caixa de 686px); o limite continua nos parágrafos de texto corrido fora dessas caixas.
14. **LAY-122** WHEN uma carta de dois ou mais tipos aparece numa linha do dono THEN the system SHALL manter as badges de tipo lado a lado a 320px, 1024px e 1440px, dando-lhes a largura que pedem (cerca de 192px) em vez de empilhá-las; na biblioteca elas têm uma fileira própria sob o nome e os controles (LAY-127, no lugar do mínimo na coluna do nome); reforça LAY-113.
15. **LAY-123** WHEN o nome de uma carta ou um texto de linha é exibido em `/twda/:id` ou `/precons/:id`, em qualquer largura a partir de 320px THEN the system SHALL quebrar a linha só entre palavras e usar `overflow-wrap: anywhere` apenas como último recurso para um termo maior que a caixa, de modo que “Consanguineous”, “Groundskeepers”, “Intervention” e “Excommunication” não sejam partidos quando cabem inteiros.
16. **LAY-124** WHEN a linha da cripta do dono mostra a nota “Avançada” de um vampiro THEN the system SHALL manter os controles dentro da borda da linha em qualquer largura de 320px a 1920px, com ou sem barra de rolagem clássica, usando `auto minmax(0, 1fr) auto auto` só nessa linha, sem mudar as outras linhas.

**Independent Test**: Abrir `/decks/:id` como dono, `/style_profile`, `/precons/sw-pb` e `/twda/10109` a 320, 768, 1024 e 1440px e comparar com as capturas.

### P1: Biblioteca padronizada em duas colunas (Q25)

**User Story**: Como pessoa que lê um deck meu, um deck vencedor ou um precon, quero a biblioteca do mesmo jeito nas três páginas, em duas colunas, para achar as cartas sem reaprender a tela.

**Why P1**: Resposta do usuário à Q25. A 1024px a biblioteca do dono está em uma coluna desde `37fbae0`, e `.specs/features/layout-adjustments/captures/deck.html` desenha duas.

**Acceptance Criteria**:

1. **LAY-125** WHEN a biblioteca agrupada por tipo é exibida em `/decks/:id` (dono, outro usuário e visitante), `/twda/:id` e `/precons/:id` THEN the system SHALL dispor os grupos em exatamente duas colunas de mesma largura a 1024px e a 1440px, como em `.specs/features/layout-adjustments/captures/deck.html`, nunca em três; em uma coluna só quando a seção não comporta duas de 19rem; e o grupo único, por filtro ou por deck, na largura inteira.
2. **LAY-126** The system SHALL renderizar a biblioteca das três páginas pelo mesmo componente, com a mesma marcação de grupo e de linha e as mesmas regras de colunas, sem regra de colunas própria de página; a única diferença de arranjo da linha SHALL ser a presença dos controles do dono.
3. **LAY-127** WHEN uma linha da biblioteca é exibida ao dono numa coluna de duas THEN the system SHALL mostrar nome à esquerda e controles à direita na mesma fileira, com cerca de 41px de altura quando o nome cabe e com o nome quebrando entre palavras quando não cabe; as badges de carta com dois tipos SHALL ficar lado a lado numa fileira própria abaixo, sem encostar nos controles.
4. **LAY-128** IF a palavra mais longa do nome não cabe ao lado dos controles THEN the system SHALL levar os controles para a fileira de baixo naquela linha, em qualquer largura a partir de 320px, sem partir a palavra, sem sobrepor nada e sem ultrapassar a borda da linha.

5. **LAY-129** WHEN a biblioteca de `/decks/:id`, `/twda/:id` ou `/precons/:id` é exibida THEN the system SHALL usar nas pílulas, na barra e nos grupos a ordem fixa do precon — Master, Action, Political Action, Action Modifier, Combat, Reaction, Equipment, Retainer, Ally — com os outros tipos depois, por cópias; “Estatísticas” e “Meu estilo” continuam por cópias (LAY-83) (U1 = B).
6. **LAY-130** WHEN uma linha de biblioteca de `/twda/:id` tem um só tipo com ícone THEN the system SHALL mostrá-lo só pelo ícone, com o nome para leitor de tela, como nas outras duas páginas; SHALL manter as badges de carta com dois ou mais tipos, o texto do tipo sem ícone, o tipo na linha da cripta (LAY-25), o código da expansão no precon e o comentário e “não resolvida” na TWDA (U2 = A).
7. **LAY-131** WHEN `/precons/:id`, `/twda/:id` ou `/decks/:id` visto por quem não é o dono é exibido THEN the system SHALL oferecer os mesmos três modos: “Agrupada por Tipo”, o padrão; “Lista Única Original”, a biblioteca numa só lista, na ordem de linhas que a página já usa; e “Faixas Ilustradas (VTES)”, os mesmos grupos com as linhas em faixa, na cripta e na biblioteca (U3 = C).
8. **LAY-132** WHEN a pessoa escolhe um modo THEN the system SHALL aplicá-lo pelo endereço (`view=grouped|flat|banner`), mantendo a busca e o tipo escolhidos e sem gravar preferência; valor ausente ou desconhecido, inclusive o antigo `tactical`, SHALL cair no padrão; e em todo modo SHALL manter o filtro por tipo, os totais e a prévia da carta (LAY-85).

9. **LAY-133** WHEN o dono abre `/decks/:id` THEN the system SHALL oferecer-lhe os três modos de LAY-131, com as regras de endereço de LAY-132, e mostrar “−”, o campo, “+” e a lixeira em cada linha da cripta e da biblioteca em todos eles, com os rótulos, limites e confirmação de LAY-63, sem controle repetido para a mesma carta (W1 = A).
10. **LAY-134** WHEN o dono muda a quantidade ou remove uma carta THEN the system SHALL recarregar a página no modo e no tipo em que ele estava, com o aviso atual; IF a gravação falha THEN SHALL reapresentar a página nesse mesmo modo e tipo, com o erro e a quantidade anterior; um modo desconhecido SHALL cair no padrão, e o destino SHALL ser sempre a página do próprio deck (W2 = A).

**Independent Test**: Abrir a mesma lista nas três páginas, nos três modos, a 320, 768, 1024 e 1440px, como dono e como visitante, com carta de dois tipos e com nome de palavra longa.

### Inventário de atributos visuais existentes

As disciplinas e os tipos aparecem em `app/views/cards/show.html.erb`, `app/views/cards/_search_form.html.erb`, `app/views/cards/_results.html.erb`, `app/views/precons/show.html.erb`, `app/views/twda_decks/show.html.erb`, `app/views/twda_decks/index.html.erb`, `app/views/decks/_statistics.html.erb`, `app/views/style_profiles/show.html.erb`, `app/views/style_profiles/_buckets.html.erb` e `app/views/deck_suggestions/show.html.erb`. A apresentação compartilhada passa por `app/shared/components/deck_detail_component.html.erb` e `app/shared/components/discipline_chip_component.html.erb`; os mapas/métodos atuais estão em `app/helpers/cards_helper.rb`, e o ciclo do filtro de nível usa `app/javascript/controllers/discipline_chip_controller.js`. LAY-38 cobre todos esses pontos.

O catálogo armazena níveis `inferior`/`superior` em `card_discipline.level`; requisitos de disciplinas da biblioteca são registros de `card_discipline_requirements` com grupos, sem nível. A KRCG publica SVGs em `https://static.krcg.org/svg/disc/inf/`, `https://static.krcg.org/svg/disc/sup/` e `https://static.krcg.org/svg/icon/`. Os SVGs serão copiados para assets do repositório, sem chamada externa em runtime. Os ícones de clã permanecem como estão, pois não foram pedidos.

---

---

## Differences from the source

| Source shows | Product currently shows | Spec disposition | Confirmation |
| --- | --- | --- | --- |
| Menu: cada grupo com ícone, título, fio em degradê, recuo de 36px e ativo com sublinhado de 2,5px. | “Cartas”, “Decks”, “Inventário” e “Administração” são grupos sem ícones/fio; ativo mantém `aria-current` e sublinhado 2px. | Critérios LAY-01/02 aplicam o tratamento visual; estrutura semântica atual permanece por Q3 (“Só visual”). Decisão sobre autoridade do sistema e diferenças da referência confirmada em AD-053. | yes — usuário confirmou; AD-053. 
| Precon: título com selo “Deck Pré-Construído”, data “Lançamento em”, clã, quatro badges, busca e atalhos “Ir para Cripta [N]”/“Ir para Biblioteca [N]”. | Título e badges compartilhados; expansão, código e totais disponíveis; lançamento aparece no resumo; não há selo, busca ou atalhos. | Cabeçalho, metadados, busca e atalhos especificados em LAY-04/22; dados atuais prevalecem conforme AD-053. | yes — usuário confirmou; AD-053. 
| Precon/Cripta: descrição de grupos/clã e cartões “Total”, “Capacidade Média”, “Disciplinas Base”, média, mín./máx., grupos, disciplinas e cripta em 2 colunas. | A seção mostra título e lista simples; o modelo fornece cartas, capacidade, grupo, clã e disciplinas. | Composição/resumos em LAY-22; atributos e números são derivados dos registros existentes conforme AD-053. | yes — usuário confirmou; AD-053. 
| Precon/Biblioteca: composição, foco principal, “Suporte & Economia”, barra proporcional, pílulas por tipo e conteúdo agrupado/flat. | A seção é uma lista do componente compartilhado, sem resumos nem gráfico; tipos persistem, inclusive tipo duplo. | Resumos/barra em LAY-23; tipos múltiplos preservados conforme LAY-38 e modo escolhido em LAY-23; dados existentes prevalecem conforme AD-053. | yes — usuário confirmou; AD-053. 
| Precon/TWDA: busca geral, alternador de linha, alternador agrupado/flat, prévia flutuante de carta. | Não há busca, alternadores ou prévia; as listas mostram linhas e links. | Busca, alternadores e prévia em LAY-22/23/38/39. | yes — usuário confirmou; AD-053. 
| TWDA: badge “Vencedor”, evento/jogador/resultado/estratégia no topo, filtros de arquétipo/clã/disciplina e link “Archon VEKN”. | Resultado/evento/jogador e filtros já existem em badges/resumo; cópia do deck é a ação da barra; URL VEKN do evento, não mapeamento Archon, é conhecida. | Reordenar e manter ação “Copiar deck” conforme LAY-09/24; URL armazenada e rótulo “Evento” conforme LAY-24. | yes — usuário confirmou; AD-053. 
| TWDA: cinco cartões de metadados, lista de cripta com capacidade/grupo/clã/disciplinas, biblioteca agrupada com contagens e percentuais. | Metadados aparecem em resumo; cripta/biblioteca compartilham lista simples, com tipos/comentários quando informados. | Layout em LAY-24/25/38; totais e atributos vêm dos dados atuais conforme AD-053. | yes — usuário confirmou; AD-053. 
| TWDA admin: “Correção da estratégia”, “Salvar correção”, “Identificar estratégia”, “Histórico” recolhível. | O painel autorizado já oferece seleção, salvar, reclassificar, remover correção e tabela de auditoria aberta. | Preservar capacidades e auditoria real; histórico começa recolhido conforme LAY-26 e AD-053. | yes — usuário confirmou; AD-053. 
| Coleção: cabeçalho com badge total/descrição, CTAs, vazio estruturado, KPIs da coleção, cartões preenchidos em duas colunas, modal CSV e steppers. | Cabeçalho com título/Importar/Exportar; vazio com links; preenchida em tabela de seis colunas, edição/remoção e paginação; importação em página própria com prévia/confirmação. | Cabeçalho/vazio LAY-10/11/28; agregados LAY-40; cartões LAY-27/34 preservam condição, idioma, editar, remover e paginação; steppers de quantidade conforme Q24 = B; rota de importação LAY-31/32. | yes — usuário confirmou; AD-053. 
| Coleção: texto afirma compatibilidade VDB/LackeyCCG e mostra colunas Count, Name, Set; protótipo oferece simulação de 18 cartas. | CSV real usa `set_abbrev, card_name, quantity, condition, language`, `card_id` opcional, envio, prévia, confirmação e relatório. | Compatibilidade e simulação ficam fora de escopo; fluxo/contrato real em LAY-12/13, conforme AD-053. | yes — usuário confirmou; AD-053. 
| `/decks`: título, subtítulo, badge, CTA “Novo deck”, CTA “Meu Estilo”, quatro cartões de métricas. | Título, botões “Novo deck” e “Meu estilo”, estado vazio ou tabela com “Nome”, “Visibilidade”, “Cripta”, “Biblioteca”, “Legalidade”. | Cabeçalho e quatro métricas LAY-14/15; “Públicos”, “Mín. 12”, legalidade e denominador definidos em LAY-15; “Meu estilo” fora de escopo e tabela mantida em LAY-36, conforme AD-053. | yes — usuário confirmou; AD-053. 
| `/decks/new`: “Voltar aos decks”, título, descrição, nome/placeholder, sugestões, visibilidade Privado/Público e “Salvar”/“Cancelar”. | Breadcrumb, h1, link “Voltar aos decks”, campo nome e “Salvar”; visibilidade só existe na edição. | Hierarquia e rótulos em LAY-17/18/29; visibilidade selecionável em LAY-18/20/21; cancelar conforme LAY-19; escolhas confirmadas em AD-053. | yes — usuário confirmou; AD-053. 
| As telas de detalhe usam a área principal sem a sidebar do produto. | Precon/TWDA atuais usam a moldura com sidebar. | AD-049 mantém a moldura; a decisão de referência visual/sistema fonte da verdade é registrada em AD-053. | yes — usuário confirmou; AD-053. 
| Botão primário em “Novo deck” (`/decks`) e “Explorar catálogo de cartas” (coleção vazia). | Os dois são botões sem destaque primário. | Mantidos sem primário pela regra DSY-16 do design system (Q13 = A). | yes — usuário confirmou; AD-056. |
| Biblioteca: controle “Limpar filtro de tipo” ao lado da distribuição, sem pílula “Todos”. | Pílula “Todos” e uma por tipo, sem controle de limpar. | “Todos” é o controle que limpa o filtro, como LAY-23 descreve (Q11 = A). | yes — usuário confirmou; AD-056. |
| Coleção: cartão de cerca de 57px com nome, expansão, categoria e stepper. | Cartão mais alto, também com condição, idioma, “Editar” e “Remover”. | LAY-27 e LAY-34 mantêm os dados e ações (Q13 = A). | yes — usuário confirmou; AD-056. |
| Cripta da TWDA: uma linha por carta, sem clã nem tipo. | Clã e tipo numa segunda linha da mesma caixa. | LAY-07 e LAY-25 mantêm clã e tipos (Q13 = A). | yes — usuário confirmou; AD-056. |
| TWDA: cinco cartões de resumo numa linha, com um valor e um detalhe. | Todos os valores com rótulo, em duas colunas ao lado da sidebar. | LAY-24 e LAY-33 (Q13 = A). | yes — usuário confirmou; AD-056. |
| Textos e linhas sem quebra na largura da captura. | Descrições, nomes longos e chips quebram linha na coluna estreitada pela sidebar. | Moldura mantida por LAY-30 e AD-049 (Q13 = A). | yes — usuário confirmou; AD-056. |
| Disciplinas em chips de texto. | Chips com os SVGs KRCG, sem texto. | LAY-38 e AD-054 (Q13 = A). | yes — usuário confirmou; AD-056. |
| “Cancelar” e atalhos “Ir para …” sem ícone. | “Cancelar” com × e atalhos com seta. | Todo botão de ação leva ícone (TAI-29) (Q13 = A). | yes — usuário confirmou; AD-056. |
| Ícones próprios nos ladrilhos das seções e do estado vazio. | Ícones já existentes no app. | Aceito como diferença visual (Q13 = A). | yes — usuário confirmou; AD-056. |
| TWDA e deck: grupos da biblioteca na ordem de cada captura (no deck, Combat, Action, Reaction, Master). | A ordem fixa do precon nas três páginas. | LAY-129 (U1 = B). | yes — usuário confirmou; AD-061. |
| TWDA: “Lista Tática (VDB)” e “Faixas Ilustradas (VTES)”; precon: “Agrupada por Tipo” e “Lista Única Original”; deck: sem alternador. | Os mesmos três modos; “Lista Tática” passa a “Agrupada por Tipo”, porque as duas desenham a mesma lista. | LAY-131 (U3 = C). | yes — usuário confirmou; AD-061. |
| TWDA: tipo em texto em cada linha da biblioteca. | Só o ícone, porque o grupo já diz o tipo. | LAY-130 (U2 = A). | yes — usuário confirmou; AD-061. |
| `/decks`: “Meu estilo” com contorno carmim e sem preenchimento. | “Meu estilo” com o preenchimento neutro, sem contorno. | LAY-55 (Q35). | yes — usuário confirmou; AD-057. |
| `/decks/new`: “Cancelar” com contorno. | “Cancelar” com o preenchimento neutro, sem contorno. | LAY-55 (Q35). | yes — usuário confirmou; AD-057. |
| TWDA admin: “Histórico” com borda clara. | “Histórico” preenchido, sem borda, com a mesma seta e recolhimento. | LAY-48 substitui a borda pedida em Q14 (Q29/Q33). | yes — usuário confirmou; AD-057. |
| Coleção: “Importar CSV”/“Exportar CSV” e “Importar arquivo CSV” com contorno carmim translúcido. | Os três com o preenchimento neutro, sem contorno. | LAY-49 (Q31). | yes — usuário confirmou; AD-057. |
| Deck: barra do protótipo (“Modo Edição”/“Modo Leitura”, “Fundo Carmesim”/“Gradiente Esmeralda/Vinho”, “Copiar ERB + CSS”) e dados de exemplo. | Nada disso; dono e visitante veem a página pela permissão real e os dados do deck. | Ferramentas de autoria fora de escopo; dados reais por AD-053 (LAY-58, LAY-60). | yes — usuário confirmou; AD-058. |
| Deck: breadcrumb dentro do cabeçalho e “Voltar aos decks” para todos. | Breadcrumb da moldura; “Voltar aos decks” só ao dono. | LAY-30 e LAY-59. | yes — preservação do sistema confirmada pelo usuário em AD-053; AD-058. |
| Deck: “Comparar com minha coleção” para todos. | Só para pessoa autenticada. | LAY-60. | yes — preservação do sistema confirmada pelo usuário em AD-053; AD-058. |
| Deck: botões de ação com borda (`btn-toolbar`, `btn-toolbar--danger`). | Botões preenchidos neutros e “Remover deck” com o fundo de perigo. | LAY-49 e LAY-51. | yes — usuário confirmou; AD-057. |
| Deck: estratégia só com “Identificar estratégia” e “Reclassificar”. | Pílula no cabeçalho mais o formulário de correção, “Remover” e o selo “corrigida”. | LAY-75 (AD-053). | yes — preservação do sistema confirmada pelo usuário em AD-053; AD-058. |
| Deck: legalidade só como selo. | Selo e, se ilegal, a lista de mensagens. | LAY-59 (AD-053). | yes — preservação do sistema confirmada pelo usuário em AD-053; AD-058. |
| Deck: resumos “Total X/12”, “Capacidade média” com faixa “Mid-Cap”, “Grupo”; “Total X/90 · 60–90 legal”, “Foco principal”, “Distribuído em N categorias”. | Os resumos do precon/TWDA: “Total”, “Capacidade Média”, “Disciplinas Base”; “Composição”, “Foco Principal”, “Suporte & Economia”, sem “Mid-Cap”. | LAY-65 e LAY-66 (D3 = B). | yes — usuário confirmou; AD-058. |
| Deck: disciplinas em texto (“ANI OBF POT”) e prévia sem imagem. | SVGs KRCG e prévia com imagem local. | LAY-38, LAY-62, LAY-74. | yes — usuário confirmou; AD-058. |
| Deck: quantidade salva sem recarga, com sinal “Quantidade salva” e toast. | Cada −/+ grava e recarrega a página com o aviso “Quantidade atualizada.”. | LAY-63 (D1 = A). | yes — usuário confirmou; AD-058. |
| Deck: “+ Adicionar” sem recarga, com toast. | Adiciona 1 cópia e recarrega com “Carta adicionada ao deck.”. | LAY-70. | yes — usuário confirmou; AD-058. |
| Deck: `[N]` das sugestões é o número de linhas mostradas na aba. | `[N]` é o total de candidatas da aba, com até 6 mostradas. | LAY-68 e LAY-69 (D8 = B). | yes — usuário confirmou; AD-058. |
| Deck: sugestões sem caminho para a lista completa. | Link “Ver todas as sugestões” para a página atual de sugestões. | LAY-71. | yes — preservação do sistema confirmada pelo usuário em AD-053; AD-058. |
| Deck: estatísticas e “Meu estilo” ausentes. | “Estatísticas” em barras, para todos; “Meu estilo” fora da página. | LAY-80 e LAY-81 (M1 = C, M4 = A). | yes — usuário confirmou; AD-059. |
| Deck: Cripta e Biblioteca lado a lado em viewport largo, na largura toda. | Uma abaixo da outra, em coluna central de 66rem. | LAY-79. | yes — usuário confirmou; AD-059. |
| Precon, TWDA e deck: prévia só com texto e atributos. | Imagem primeiro, com botão que alterna para o texto. | LAY-85 e LAY-86 (P1 = A, P3 = A). | yes — usuário confirmou; AD-059. |
| Meu estilo e Estatísticas: barra de protótipo (tema, modos de layout, “Destacar sobreposição”, “Copiar ERB + CSS”) e destaque ao passar o ponteiro. | Nada disso; vale o modo inicial de cada proposta. | E5 = B; ferramentas de autoria fora de escopo. | yes — usuário confirmou; AD-060. |
| Estatísticas: tipos somando 90, “Soma 100%”. | Contagem real: carta de dois tipos conta nos dois, e a soma passa de 100%. | LAY-83, LAY-96. | yes — usuário confirmou; AD-060. |
| Meu estilo e Estatísticas: notas diferentes por título (“7 clãs · 84 cópias (100%)”, “Soma 100%”, “Barra normalizada · % real”). | Uma só forma: “N ocorrências · P%”. | LAY-96. | yes — usuário confirmou; AD-060. |
| Estatísticas: total na pílula, em `[12]` e no quadro “Total”. | Uma vez por caixa, na badge. | LAY-94 (E1 = A, E2 = A). | yes — usuário confirmou; AD-060. |
| Meu estilo e Estatísticas: “Mid-Cap” junto da média. | Sem o rótulo. | LAY-98 (E4 = A). | yes — usuário confirmou; AD-060. |
| TWDA admin: “Salvar correção” em carmim. | Preenchimento neutro. | LAY-49 (N2 = A): a página não tem formulário principal. | yes — usuário confirmou; AD-060. |
| Deck: “N únicas” em cada grupo de tipo. | “N% da biblioteca”. | LAY-62. | yes — usuário confirmou; AD-060. |
| Deck: disciplinas nas sugestões. | Capacidade ou ícone do tipo, clã · grupo ou tipo e frequência. | LAY-68. | yes — usuário confirmou; AD-060. |
| Deck: o mesmo número na pílula e no grupo de cada tipo. | Podem diferir (por exemplo, pílula “Combat 34” e grupo “Combat [27]”): a pílula conta a carta em cada tipo dela, e o grupo mostra cada carta uma vez. | LAY-62, LAY-66. | yes — usuário confirmou; AD-060. |
| Deck: descrições “4 vampiros únicos · Mínimo 12” e “18 cartas únicas · Faixa legal 60–90”, e contexto “Baseado em decks vencedores…”. | As descrições de precon/TWDA e o texto de contexto atual. | LAY-65, LAY-66, LAY-68. | yes — usuário confirmou; AD-060. |
| Deck: prévia que segue o ponteiro, sem botão na linha. | Prévia no canto fixo e botão “Prévia” em cada linha. | LAY-39. | yes — usuário confirmou; AD-060. |
| Deck: “−” e “+” com 22px e controle de cerca de 74px. | Botões de 24px e controle de cerca de 78px, pelo alvo de toque. | LAY-105 e LAY-112 (R1 = A). | yes — usuário confirmou; AD-060. |
| Selos “N cartas”/“N decks” em `#3b040c`, `#ff758f` e borda `#ff4d6d` a 30%. | Os mesmos papéis nos tokens `--selected-bg`, `--accent-primary` e `--selected-border`. | LAY-56 (Q36, AD-053). | yes — usuário confirmou; AD-057. |

## Sources

- Pedido original do usuário transcrito em `.demand/inputs/` e handoff do Designer incluído nesta demanda - estabelece as seis telas e opções visuais.
- Ajuste 7 (2026-12-21): “Todos os botões devem ser filled (retire o outline dos atuais)” e respostas F1–F8 (Q29–Q36) - estabelece LAY-46–LAY-57 e AD-057; `DESIGN.md` §Buttons/§Chips e `.specs/features/design-system/spec.md` DSY-16 consultados.
- `.specs/STATE.md` AD-014 - proíbe testes de sistema em navegador; AD-028 - fixa Bootstrap 5.3, ViewComponent e `app/shared`.
- `.specs/features/layout-refinements/spec.md` LRF-21 - define aumento tipográfico dos títulos de grupo acima de 600 e `--text-xs`, usando tokens existentes.
- KRCG Static Files: `https://static.krcg.org/` documenta SVGs em `svg/disc/inf`, `svg/disc/sup` e `svg/icon`, inclusive tipos de carta; index de tipos: `https://static.krcg.org/svg/icon/`. O app já vende as fontes localmente conforme AD-022.
- Código consultado: `app/shared/partials/_sidebar.html.erb`, `app/shared/components/deck_detail_component.*`, `app/views/precons/show.html.erb`, `app/views/twda_decks/show.html.erb`, `app/views/collections/show.html.erb`, `app/models/collection/csv_import.rb`, `app/controllers/decks_controller.rb`, `app/views/decks/index.html.erb` e `app/views/decks/_form.html.erb`.
- ![Referência dos grupos de menu](captures/menu.html) - binding - hierarquia e tratamento visual do título, linha, ícone, links e estado ativo.
- ![Referência do detalhe do precon](captures/precons.html) - binding - composição do detalhe `/precons/sw-pb`, resumo e listas de cartas.
- ![Referência do detalhe TWDA](captures/twda.html) - binding - composição do detalhe `/twda/10109`, listas, metadados e controles.
- ![Referência da coleção](captures/collection.html) - binding - cabeçalho, estados vazio/preenchido, ações CSV e tabela.
- ![Referência do cabeçalho de decks](captures/decks-header.png) - binding - título, resumo visual e indicadores da listagem.
- ![Referência da criação de deck](captures/decks-new.png) - binding - formulário, sugestões, visibilidade e ações; também o visual de `/decks/:id/edit` (D5 = B, LAY-76).
- ![Referência da página do deck](captures/deck.html) - binding - cópia de `.demand/inputs/7-deck-show.html`: cabeçalho, barra de ações, cripta e biblioteca com linhas e steppers, sugestões da TWDA com abas e “+ Adicionar”, prévia e modal de remoção.
- ![Proposta de Meu estilo](captures/meu-estilo.html) - binding - cópia de `.demand/inputs/8-meu-estilo.html`: cabeçalho, assinatura, badges e distribuições de `/style_profile`.
- ![Proposta de Estatísticas](captures/estatisticas.html) - binding - cópia de `.demand/inputs/9-estatisticas.html`: caixa “Estatísticas” da página do deck.
- Ajustes 9 e 10: pedidos e respostas do usuário em `## Answers`; o HTML de “Meu estilo” colado pelo usuário é a saída atual de `/style_profile` (conferida contra `style_profiles/show.html.erb`) e não traz desenho novo; o layout do vdb.im é inspiração, sem captura entregue. Código: `card_preview_component`, `deck_section_component`, `decks/{show,_statistics,_line_controls}.html.erb`, `user/style_profile.rb`, `card_preview_controller.js`.
- Código consultado para o ajuste 8: `app/views/decks/{show,edit,_form,_section,_strategy,_legality,_statistics}.html.erb`, `app/controllers/{decks,deck_cards,deck_suggestions}_controller.rb`, `app/controllers/concerns/deck_page.rb`, `app/models/deck/suggestions.rb`, `app/models/deck_card.rb` e `app/views/deck_suggestions/show.html.erb`.

