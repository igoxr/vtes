# Layout Adjustments screens

**Verifier**: independent sub-agent (author != verifier)
**Round**: 2

Contagem (AD-060): as rodadas contam por incremento. As fotos e os vereditos abaixo são da primeira passada do incremento S19–S34, a terceira deste arquivo, por isso o texto diz “Rodada 3”. Os desvios foram ao usuário, que mandou corrigi-los (Q20); a passada depois de S40–S43 e S35–S38 é a segunda e última e substitui este conteúdo.

Rodada 3 (incremento S19–S34), no HEAD `8a50228`: este subagente refez as oito fotos anteriores e tirou a nova `deck.running.png`. Chrome headless (DevTools, `deviceScaleFactor` 1) sobre um banco descartável próprio (`vtes_walk_scr3`, cópia de `vtes_walk_aly3`), servidor na porta 3997, com os usuários do `**Walked:**` de tasks.md e um terceiro usuário, dono do deck “~Nosferatu Primogens”, o mesmo da captura. Tamanhos: `precons`, `twda`, `twda-admin`, `collection`, `collection-empty` e `deck` a 1024px de largura, com a janela na altura da página; `menu` em 1280×900 em `/collection`; `decks-header` em 1239×900 e `decks-new` em 1249×900, recortadas na coluna principal no tamanho exato da captura (999×354 e 1009×572).

Sem overflow horizontal a 320, 768 e 1024px em `/decks/8`, `/decks/8/edit`, `/style_profile`, `/precons/sw-pb`, `/twda/10109`, `/collection`, `/decks` e `/decks/new`; sem erro de console e sem requisição externa.

Aplicado: todas as linhas de `## Differences from the source` (AD-053, AD-056, AD-057, AD-058, AD-059). O contorno que virou preenchimento é `same` em todas as telas (LAY-46 a LAY-55); uma mudança de papel ou de cor que nenhuma linha cobre é `differs`.

| Screen | Compared with | Verdict | Finding |
| --- | --- | --- | --- |
| `captures/menu.running.png` | `captures/menu.html` | matches | |
| `captures/precons.running.png` | `captures/precons.html` | diverges | 1 linha: campo de busca |
| `captures/twda.running.png` | `captures/twda.html` | diverges | 2 linhas: campo de busca; botão de prévia sobre o tipo |
| `captures/twda-admin.running.png` | `captures/twda.html` | diverges | 1 linha própria (“Salvar correção” neutro) e as 2 de `twda` |
| `captures/collection.running.png` | `captures/collection.html` (Coleção Preenchida) | matches | |
| `captures/collection-empty.running.png` | `captures/collection.html` (Estado Vazio) | matches | |
| `captures/decks-header.running.png` | `captures/decks-header.png` | matches | |
| `captures/decks-new.running.png` | `captures/decks-new.png` | matches | |
| `captures/deck.running.png` | `captures/deck.html` | diverges | 9 linhas |

### `captures/menu.running.png`

| Element | Result | Picture draws |
| --- | --- | --- |
| grupos na ordem Cartas, Decks, Inventário, Administração, num só `nav` | same | |
| cabeçalho do grupo: ícone 18px à esquerda, título, fio à direita, flex centralizado, gap 10px | same | |
| ícone: caixa/arquivo em Inventário (livro, camadas, engrenagem nos outros), cor secundária, opacidade 0,85 | same | |
| título: maiúsculas, 0,75rem, espaçamento 0,14em, cor esmaecida, sem quebra | same | peso 700 (LAY-01) |
| fio: 1px em degradê até transparente, ocupando o resto da linha | same | |
| links recuados 36px, padding 10px 14px, 4px entre itens, raio 12px | same | |
| link comum: texto claro esmaecido, sem sublinhado | same | |
| item atual: fundo `--selected-bg`, texto primário, peso 600 | same | |
| item atual: só a linha de destaque de 2,5px, arredondada, 4px abaixo do rótulo | same | uma só linha rosa de 2,5px sob “Minha coleção” (página exata, `aria-current="page"`) |
| nomes inteiros, sem corte nem sobreposição | same | |

### `captures/precons.running.png`

| Element | Result | Picture draws |
| --- | --- | --- |
| cabeçalho em painel com borda e raio próprios | same | |
| selo “Deck Pré-Construído” + “Lançamento em 31/10/2000” acima do título | same | selo carmim com texto rosa |
| título “Sabbat War · PB” grande e em negrito (~30px), clã ao lado em chip monoespaçado com borda | same | “BRUJAH ANTITRIBU” em chip monoespaçado |
| badges “Expansão Sabbat War”, “Código PB”, “Cripta 12”, “Biblioteca 77” em chips retos com rótulo claro e valor em negrito, numa linha | same | |
| à direita: busca compacta com lupa dentro do campo | differs | o botão da lupa, agora preenchido (`rgb(42, 20, 24)`, cerca de 42px), cobre a borda esquerda e parte das bordas de cima e de baixo do campo; a captura desenha a borda inteira e só o ícone dentro (LAY-57 mantém a borda dos campos) |
| atalhos “Ir para Cripta [12]” / “Ir para Biblioteca [77]” | same | modos e atalhos empilhados na coluna estreitada pela sidebar e atalhos com seta: diferença aceita em `## Differences from the source` (AD-056) |
| seção “Cripta [12]” em painel, com ícone em ladrilho e “[12]” em destaque carmim | same | ícone do app no ladrilho: diferença aceita em `## Differences from the source` (AD-056) |
| descrição “12 vampiros únicos · Grupos … · Brujah antitribu” | same | valores do sistema (G2) |
| três resumos “Total”, “Capacidade Média”, “Disciplinas Base”, cada um com valor e chip de detalhe à direita | same | detalhe em linha abaixo do valor; ícones KRCG nas disciplinas |
| linhas da cripta em duas colunas, cada linha em caixa com borda: chip “1x”, círculo de capacidade, nome, chips de disciplina (superior em destaque), chip de grupo | same | disciplinas em chips com SVG KRCG e, em nomes longos, grupo ou disciplinas numa segunda linha: diferença aceita em `## Differences from the source` (AD-056) |
| seção “Biblioteca [77]” em painel com ícone e “[77]” em destaque; três resumos | same | |
| faixa “Distribuição por Tipo de Carta” em caixa, barra com uma cor por tipo e pílulas com ícone colorido, quantidade e percentual | same | pílula “Todos 77” por LAY-23 (Q11 = A) |
| grupos da biblioteca em grade de duas colunas, cada grupo em painel com cabeçalho (ícone do tipo, nome, “[N]” em destaque, “N% da biblioteca”) | same | |
| linha da biblioteca em caixa: chip “Nx” (destacado se >1), ícone do tipo, nome, código “PB” à direita | same | |
| ordem dos grupos: Master, Action, Political Action, Action Modifier, Combat, Reaction, Equipment, Retainer, Ally | same | |

### `captures/twda.running.png`

| Element | Result | Picture draws |
| --- | --- | --- |
| cabeçalho em painel com borda, contendo também os cartões de resumo | same | |
| badges: resultado (dourado, troféu), “TWDA · evento” (carmim), estratégia (neutro com ponto) | same | resultado com fundo, borda e texto dourados e troféu; “TWDA · evento” carmim com texto rosa; estratégia cinza neutra com ponto (reavaliado no HEAD `24db1ba`) |
| título grande em negrito; “Pilotado por … · Cripta N · Biblioteca N” | same | |
| linha de arquétipo, clã e disciplinas em chips (“Arquétipo: …”, clã com sigla, disciplinas em chips) | same | chips; quebram em três linhas na coluna estreitada: diferença aceita em `## Differences from the source` (AD-056) |
| à direita do cabeçalho: busca, modos “Lista Tática (VDB)”/“Faixas Ilustradas (VTES)”, atalhos “Ir para …”; link “Evento” em “Evento & Data” | same | aprovados pela linha “Precon/TWDA: busca geral, alternador…” de `## Differences from the source` (LAY-22/23/25) e por LAY-24 |
| busca compacta, lupa dentro do campo | differs | o botão da lupa, agora preenchido (`rgb(42, 20, 24)`, cerca de 42px), cobre a borda esquerda e parte das bordas de cima e de baixo do campo; a captura desenha a borda inteira e só o ícone dentro (LAY-57 mantém a borda dos campos) |
| cinco cartões de resumo numa linha a 1024px, compactos (rótulo, valor em negrito, detalhe), “Desempenho” em dourado | same | “Desempenho” com borda e título dourados; os valores rotulados em duas colunas: diferença aceita em `## Differences from the source` (AD-056) |
| seção “Cripta [12]” em painel com ícone e “[12]” em destaque; três resumos | same | |
| linhas da cripta em duas colunas, uma linha por carta: chip “Nx”, círculo de capacidade, nome, chips de disciplina, chip de grupo | same | clã e tipo numa segunda linha da mesma caixa: diferença aceita em `## Differences from the source` (AD-056) |
| seção “Biblioteca” em painel; resumos; faixa de distribuição em caixa com barra colorida por tipo | same | |
| linhas da biblioteca sem sobreposição | differs | em “Consanguineous Boon” (Political Action), o botão de prévia preenchido cobre 9px do texto “Political Action” |
| grupos da biblioteca em duas colunas, painéis com cabeçalho e “% da biblioteca”; carta híbrida com os dois badges | same | híbrida com os badges numa segunda linha; grupos por quantidade: diferença aceita em `## Differences from the source` (AD-056) |
| comentário do deck depois das listas | same | |

### `captures/twda-admin.running.png`

Mesmo layout de `twda.running.png` (as linhas acima valem aqui), com o painel administrativo entre o resumo e a Cripta, na ordem da captura.

| Element | Result | Picture draws |
| --- | --- | --- |
| painel “Correção da estratégia” com borda, ícone em ladrilho e subtítulo “Classificação tática do arquétipo e registro de auditoria” | same | |
| controles numa linha: select, “Identificar estratégia”; abaixo, “Histórico [0]” recolhido | same | “Histórico” preenchido, sem borda, com contagem e seta (AD-057) |
| “Salvar correção” em carmim, a única ação destacada do painel | differs | preenchimento neutro `rgb(42, 20, 24)`, igual ao de “Identificar estratégia”; vem de LAY-49 (DSY-16), mas nenhuma linha de `## Differences from the source` o registra |

### `captures/collection.running.png`

| Element | Result | Picture draws |
| --- | --- | --- |
| cabeçalho em painel: “Minha coleção” grande em negrito, badge carmim “N cartas”, descrição em uma linha, “Importar CSV”/“Exportar CSV” à direita | same | descrição em duas linhas: diferença aceita em `## Differences from the source` (AD-056) |
| seção “Inventário [18]” em painel único que contém ícone, título, subtítulo, KPIs e a grade de cartões, com divisória | same | |
| KPIs “Total de cópias”, “Cripta / Biblioteca”, “Edições”: valor em negrito e chip à direita (“6 únicas”, “17% / 83%”, “SW · KoT · V5”), o primeiro destacado | same | chip de “Edições” abaixo do valor: diferença aceita em `## Differences from the source` (AD-056) |
| grade de cartões em duas colunas a 1024px | same | |
| cartão compacto (~57px): nome em negrito + chip da expansão na mesma linha, linha “Cripta · Vampire”/“Biblioteca · Action”, stepper à direita | same | chip da expansão sob o nome; cartão mais alto com condição, idioma, Editar e Remover: diferença aceita em `## Differences from the source` (AD-056) |
| stepper numa pílula única “− 2x +” | same | |
| condição, idioma, Editar, Remover e paginação visíveis | same | exigidos por LAY-27/34 |
| ações “Editar”/“Remover” (não desenhadas na captura) | same | LAY-27 |
| “6 itens na coleção (Página 1 de 1)” | same | LAY-27 |

### `captures/collection-empty.running.png`

| Element | Result | Picture draws |
| --- | --- | --- |
| cabeçalho: título grande em negrito, badge carmim “0 cartas”, descrição em uma linha | same | descrição em duas linhas: diferença aceita em `## Differences from the source` (AD-056) |
| “Importar CSV” e “Exportar CSV” à direita | same | “Exportar CSV” ativo (LAY-10) |
| bloco vazio em painel, centralizado | same | |
| ícone em ladrilho 76px com fundo carmim em degradê e borda | same | ícone de caixa do app: diferença aceita em `## Differences from the source` (AD-056) |
| “Sua coleção está vazia” e o texto explicativo | same | |
| “Explorar catálogo de cartas” primário carmim com brilho; “Importar arquivo CSV” em contorno | same | “Explorar” sem primário (DSY-16): diferença aceita em `## Differences from the source` (AD-056) |
| texto de compatibilidade CSV | same | omitido (LAY-28) |

### `captures/decks-header.running.png`

| Element | Result | Picture draws |
| --- | --- | --- |
| painel do cabeçalho com borda e raio | same | |
| título “Meus decks” ~30px em negrito | same | |
| badge “7 decks” carmim com texto rosa | same | borda carmim (LAY-56) |
| descrição “Gerencie suas listas pessoais…” | same | |
| “Novo deck” primário preenchido carmim com ícone + | same | preenchimento neutro (DSY-16): diferença aceita em `## Differences from the source` (AD-056) |
| “Meu estilo” | same | preenchimento neutro (LAY-55, AD-057) |
| métricas em 2×2: “Total de decks”, “Cripta média”, “Biblioteca média”, “Legalidade”, rótulo em maiúsculas, valor em negrito, detalhe à direita | same | “Públicos 2”, “Mín. 12”, “60–90”, “7 de 7 legais” (LAY-15) |
| “Total de decks” destacado (fundo e borda carmim, detalhe rosa); valor de legalidade em verde | same | “Standard” à direita de “Legalidade” (LAY-15, Q12 = A) |

### `captures/decks-new.running.png`

| Element | Result | Picture draws |
| --- | --- | --- |
| painel do cabeçalho e painel do formulário separados | same | |
| “‹ Voltar aos decks” pequeno, rosa, sem sublinhado | same | |
| título “Novo deck” ~30px em negrito; descrição | same | |
| rótulo “NOME” em negrito claro | same | |
| campo de nome alto (~52px), placeholder “Ex.: Tzimisce Wall Bleed” | same | |
| “Sugestões:” e quatro chips retangulares pequenos (raio ~6px, fundo carmim escuro) | same | sem borda (LAY-48) |
| “VISIBILIDADE” e dois cartões lado a lado, Privado marcado, descrições da captura | same | |
| rádio de “Público” desmarcado visível (círculo branco) | same | |
| divisória, “Salvar” primário com ✓ e “Cancelar” em contorno | same | “Cancelar” com × e preenchimento neutro (AD-056, AD-057) |

### `captures/deck.running.png`

`/decks/8` como dono, deck privado, a 1024px.

| Element | Result | Picture draws |
| --- | --- | --- |
| ordem das regiões: cabeçalho, Cripta, Biblioteca, Estatísticas, Sugestões | same | coluna única, Estatísticas em barras, sem “Meu estilo” (AD-059) |
| “‹ Voltar aos decks” rosa, pequeno, acima do título | same | |
| título ~30px em negrito, selos “Deck privado” e “Deck legal” ao lado | same | título 30px, peso 700 |
| ícones dentro dos selos: cadeado em “Deck privado”, ✓ em “Deck legal” | differs | selos só com texto |
| linha “Clã Nosferatu · Grupos 6–7 · Cripta 12 · Biblioteca 90”, com o clã em negrito | differs | mesmo texto; “Nosferatu” sem negrito |
| “Ajuste quantidades inline…” no canto superior direito, alinhado à direita | differs | à esquerda, abaixo da linha do clã, em duas linhas |
| estratégia no cabeçalho | same | bloco “Estratégia” com “Identificar estratégia” (AD-058) |
| barra de ações: “Exportar texto”, “Comparar com minha coleção”, “Editar”, “Importar texto”, e “Remover deck” com lixeira à direita | same | preenchidos (AD-057); “Remover deck” numa segunda linha à direita, pela coluna estreitada (AD-056) |
| cabeçalho da Cripta: ladrilho, “Cripta [12]”, descrição e três resumos | same | resumos de precon/TWDA (AD-058) |
| linha da cripta: capacidade, nome com grupo, clã e disciplinas logo abaixo, e à direita stepper e lixeira, com ~50px de altura | differs | capacidade e controles na primeira linha, nome na segunda, clã na terceira, com 105–109px; a 768px, em coluna única, os controles também vêm antes do nome |
| cartões de uma mesma fileira alinhados no topo | differs | na Cripta e nas Sugestões, o primeiro cartão fica 4px acima do vizinho (`margin-top` 0 contra 4px) |
| stepper compacto numa pílula única “− 4 +” (~74px) | differs | dois botões separados de 42×33px e um campo com borda de 80px entre eles |
| disciplinas e botão de prévia | same | SVGs KRCG (AD-058); botão de prévia (LAY-39) |
| cabeçalho da Biblioteca: ladrilho, “Biblioteca [90]”, descrição e três resumos | same | resumos de precon/TWDA (AD-058) |
| barra de distribuição e pílulas “Todos” e uma por tipo | same | |
| grupos por tipo em duas colunas, com ícone, nome e “[N]” | same | “N% da biblioteca” no lugar de “N únicas” (LAY-62) |
| linha da biblioteca numa só linha: nome à esquerda, stepper e lixeira à direita, ~41px de altura | differs | controles na primeira linha e nome na segunda, com 85px |
| cabeçalho das Sugestões: ladrilho com troféu, “Sugestões da TWDA [N]”, e abas à direita com a ativa em carmim escuro | differs | sem ladrilho; abas abaixo do título; aba ativa em `rgb(214, 15, 53)` com texto branco, o carmim de ação que LAY-53 proíbe no selecionado |
| cartão de sugestão: ícone ou capacidade, nome, tipo ou clã em chip, “em N% dos TWDA”, “+ Adicionar” com espaço entre ícone e texto | differs | tipo ou clã em texto corrido; ícone + colado em “Adicionar” |
| seis sugestões em grade | same | duas colunas em vez de três, pela coluna estreitada (AD-056) |
| “Ver todas as sugestões” | same | AD-058 |

## Telas e estados sem foto própria

Julgados nesta rodada a 320, 768 e 1024px, salvo indicação; não entram na tabela de veredito.

| Estado | Resultado | Observação |
| --- | --- | --- |
| `/decks/:id/edit` contra `captures/decks-new.png` | matches | dois painéis, “Voltar ao deck”, nome preenchido, visibilidade atual marcada, “Salvar” carmim, “Cancelar” neutro, sem chips (LAY-76) |
| prévia aberta por ponteiro em `/decks/:id` (cripta, biblioteca e sugestões), `/precons/sw-pb` e `/twda/10109` (cripta) | matches | abre na imagem local; o botão alterna para o texto com `aria-pressed` verdadeiro; o painel fica aberto ao receber o ponteiro; rodapé “Cópias no deck” ou “Presença TWDA”; cabe na janela |
| linhas da biblioteca em `/precons/sw-pb` a 320px | differs | o botão de prévia cobre o código “PB”: 14px em “Excommunication”, 6px em “Legal Manipulations” |
| modal “Remover este deck?” a 1024px contra o modal de `captures/deck.html` | differs | falta o ladrilho com a lixeira à esquerda do título; textos e botões conferem, “Confirmar remoção” no fundo de perigo (LAY-51) |
| `/style_profile` (sem captura) | conforme LAY-82 | barras, percentuais, texto de escopo e nota presentes |
| `/decks/:id` como visitante, a 1024px | conforme LAY-60 e LAY-73 | sem controles do dono, sugestões ou estratégia pendente; quantidades em selo “Nx” |

Notas, sem captura que as decida:

- Em “Estatísticas” e em `/style_profile`, a caixa de barras encosta na caixa de total acima dela, sem espaço.
- No deck, o grupo “Combat” mostra [27] e 30%, e a pílula “Combat” mostra 34 e 37,8%: a pílula conta as cartas de tipo duplo, e o grupo não. `/twda/10109` faz o mesmo (40 e 54).
