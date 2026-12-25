# Layout Adjustments screens

**Verifier**: independent sub-agent (author != verifier)
**Round**: 2

Contagem (AD-060): as rodadas contam por incremento. A primeira passada do incremento S19–S34 (a terceira deste arquivo, no HEAD `8a50228`) achou os desvios que o usuário mandou corrigir (Q20). Esta é a segunda e última do incremento, depois de S35–S38 e S40–S43, no HEAD `031a44c`, e substitui aquele conteúdo; não há outra. O que está em `differs` espera a decisão do usuário.

Emenda (2026-12-25, AD-060): o usuário decidiu (“R1. A, R2. A, R3. A”) corrigir as divergências abaixo em S44–S48 e autorizou mais uma passada de fotos depois delas, a terceira do incremento e a última. `**Round**` fica em 2 porque `validate_verification.py` recusa número maior; a passada extra é esta exceção declarada, e o que divergir nela vai ao usuário.

Este subagente refez as nove fotos anteriores e tirou as novas `meu-estilo.running.png` e `estatisticas.running.png`. Chrome headless (DevTools, `deviceScaleFactor` 1) sobre o banco descartável `vtes_walk_aly4` (cópia de `vtes_walk_aly3`), servidor na porta 3998, com os usuários do `**Walked:**` de tasks.md e um terceiro, `walk-owner@example.test`, dono do deck “~Nosferatu Primogens” e dos outros seis decks que dão os números de `captures/meu-estilo.html`. Tamanhos: 1024px de largura, com a janela na altura da página, salvo `menu` em 1280×900 em `/collection`, `decks-header` em 1239×900 e `decks-new` em 1249×900, recortadas na coluna principal no tamanho da captura (999×354 e 1009×572); `estatisticas` é o recorte da caixa em `/decks/8` a 1024px.

Sem overflow horizontal a 320, 768 e 1024px em `/decks/8`, `/decks/8/edit`, `/decks/18` (dono e visitante), `/style_profile`, `/precons/sw-pb`, `/twda/10109` (visitante e admin), `/collection`, `/decks` e `/decks/new`; sem erro de console e sem requisição externa.

Aplicado: todas as linhas de `## Differences from the source` (AD-053, AD-056, AD-057, AD-058, AD-059, AD-060). O contorno que virou preenchimento é `same` em todas as telas (LAY-46 a LAY-55); uma mudança de papel ou de cor que nenhuma linha cobre é `differs`.

| Screen | Compared with | Verdict | Finding |
| --- | --- | --- | --- |
| `captures/menu.running.png` | `captures/menu.html` | matches | |
| `captures/precons.running.png` | `captures/precons.html` | diverges | 1 linha: texto do campo de busca sob a lupa |
| `captures/twda.running.png` | `captures/twda.html` | diverges | 1 linha: texto do campo de busca sob a lupa |
| `captures/twda-admin.running.png` | `captures/twda.html` | diverges | a linha de `twda` (campo de busca) |
| `captures/collection.running.png` | `captures/collection.html` (Coleção Preenchida) | matches | |
| `captures/collection-empty.running.png` | `captures/collection.html` (Estado Vazio) | matches | |
| `captures/decks-header.running.png` | `captures/decks-header.png` | matches | |
| `captures/decks-new.running.png` | `captures/decks-new.png` | matches | |
| `captures/deck.running.png` | `captures/deck.html` | diverges | 5 linhas: altura da cripta, contorno do stepper, badges de tipo duplo, abas e nomes das sugestões |
| `captures/meu-estilo.running.png` | `captures/meu-estilo.html` | diverges | 9 linhas; a mais grave: texto de escopo ilegível |
| `captures/estatisticas.running.png` | `captures/estatisticas.html` | diverges | 7 linhas; a mais grave: descrição ilegível |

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
| à direita: busca compacta com lupa dentro do campo | differs | o botão da lupa (42×37px) fica dentro do campo e não cobre mais nenhuma borda (LAY-99), mas cobre 2px do início do texto: o texto começa em x=760 e o botão vai até x=762, e o “F” de “Filtrar carta no deck…” aparece cortado; igual a 320 e 768px |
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
| busca compacta, lupa dentro do campo | differs | o botão da lupa (42×37px) fica dentro do campo e não cobre mais nenhuma borda (LAY-99), mas cobre 2px do início do texto: o texto começa em x=760 e o botão vai até x=762, e o “F” de “Filtrar carta no deck…” aparece cortado; igual a 320 e 768px |
| cinco cartões de resumo numa linha a 1024px, compactos (rótulo, valor em negrito, detalhe), “Desempenho” em dourado | same | “Desempenho” com borda e título dourados; os valores rotulados em duas colunas: diferença aceita em `## Differences from the source` (AD-056) |
| seção “Cripta [12]” em painel com ícone e “[12]” em destaque; três resumos | same | |
| linhas da cripta em duas colunas, uma linha por carta: chip “Nx”, círculo de capacidade, nome, chips de disciplina, chip de grupo | same | clã e tipo numa segunda linha da mesma caixa: diferença aceita em `## Differences from the source` (AD-056) |
| seção “Biblioteca” em painel; resumos; faixa de distribuição em caixa com barra colorida por tipo | same | |
| linhas da biblioteca sem sobreposição | same | o botão de prévia tem espaço próprio e não cobre texto a 320, 768 e 1024px (LAY-100) |
| grupos da biblioteca em duas colunas, painéis com cabeçalho e “% da biblioteca”; carta híbrida com os dois badges | same | híbrida com os badges numa segunda linha; grupos por quantidade: diferença aceita em `## Differences from the source` (AD-056) |
| comentário do deck depois das listas | same | |

### `captures/twda-admin.running.png`

Mesmo layout de `twda.running.png` (as linhas acima valem aqui), com o painel administrativo entre o resumo e a Cripta, na ordem da captura.

| Element | Result | Picture draws |
| --- | --- | --- |
| painel “Correção da estratégia” com borda, ícone em ladrilho e subtítulo “Classificação tática do arquétipo e registro de auditoria” | same | |
| controles numa linha: select, “Identificar estratégia”; abaixo, “Histórico [0]” recolhido | same | “Histórico” preenchido, sem borda, com contagem e seta (AD-057) |
| “Salvar correção” em carmim, a única ação destacada do painel | same | preenchimento neutro: diferença aceita em `## Differences from the source` (AD-060) |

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

`/decks/8` como dono, deck privado, a 1024px, com as sugestões carregadas.

| Element | Result | Picture draws |
| --- | --- | --- |
| ordem das regiões: cabeçalho, Cripta, Biblioteca, Estatísticas, Sugestões | same | coluna única, sem “Meu estilo” (AD-059) |
| “‹ Voltar aos decks” rosa, pequeno, acima do título | same | |
| título ~30px em negrito, selos “Deck privado” e “Deck legal” ao lado | same | |
| ícones dentro dos selos: cadeado em “Deck privado”, ✓ em “Deck legal” | same | |
| linha “Clã Nosferatu · Grupos 6–7 · Cripta 12 · Biblioteca 90”, com o clã em negrito | same | |
| “Ajuste quantidades inline…” no canto superior direito, alinhado à direita | same | alinhado à direita, abaixo da linha do clã por falta de espaço na coluna de 686px; no canto superior direito a 1440px (LAY-107) |
| estratégia no cabeçalho | same | bloco “Estratégia” com “Identificar estratégia” (AD-058) |
| barra de ações: “Exportar texto”, “Comparar com minha coleção”, “Editar”, “Importar texto”, e “Remover deck” com lixeira à direita | same | preenchidos (AD-057); “Remover deck” numa segunda linha à direita, pela coluna estreitada (AD-056) |
| cabeçalho da Cripta: ladrilho, “Cripta [12]”, descrição e três resumos | same | resumos de precon/TWDA (AD-058) |
| linha da cripta: capacidade, nome, e logo abaixo grupo, clã e disciplinas; à direita stepper e lixeira | same | nome antes dos controles também na ordem de leitura |
| altura da linha da cripta ~50px | differs | 77px nas quatro linhas a 1024px, embora os nomes caibam numa linha: as disciplinas descem para uma terceira linha em três das quatro, e a fileira estica a quarta. A 768 e a 1440px mede 51px. LAY-103 pede cerca de 50px a 1024px |
| cartões de uma mesma fileira alinhados no topo | same | na Cripta, na Biblioteca e nas Sugestões (LAY-102) |
| stepper compacto numa pílula única “− 4 +” (~74px) | same | 76×26px |
| contorno do stepper: 1px quase invisível, cantos de 7px | differs | contorno claro `rgb(154, 138, 121)` e pontas em semicírculo; a captura usa `rgba(255, 255, 255, 0.12)` |
| disciplinas e botão de prévia | same | SVGs KRCG (AD-058); botão de prévia (LAY-39) |
| cabeçalho da Biblioteca: ladrilho, “Biblioteca [90]”, descrição e três resumos | same | resumos de precon/TWDA (AD-058) |
| barra de distribuição e pílulas “Todos” e uma por tipo | same | “Combat 34” e grupo “Combat [27]” (AD-060) |
| grupos por tipo em duas colunas, com ícone, nome e “[N]” | same | “N% da biblioteca” no lugar de “N únicas” (AD-060) |
| linha da biblioteca numa só linha: nome à esquerda, stepper e lixeira à direita, ~41px de altura | same | 42px; 58px quando o nome quebra (AD-056) |
| linha sem elementos esticados nem encostados | differs | nas cartas de dois tipos (“Shadow Boxing”, “Swallowed by the Night”), os badges “Action Modifier” e “Combat” viram duas barras com contorno, da largura da linha (~269px), empilhadas e encostadas no stepper; a linha vai a 86 e 102px. Em `/twda/10109` os mesmos badges têm a largura do texto e ficam lado a lado |
| cabeçalho das Sugestões: ladrilho com troféu, “Sugestões da TWDA [N]”, abas à direita, a ativa em carmim escuro | same | ativa em `rgb(58, 11, 18)` com texto `rgb(255, 94, 111)`, sem o carmim de ação (LAY-101) |
| desenho das abas: grupo numa caixa com borda, a ativa sem sublinhado | differs | sem caixa em volta; “Todas” sublinhada em rosa |
| cartão de sugestão: ícone ou capacidade, tipo ou clã em chip, “em N% dos TWDA”, “+ Adicionar” com espaço entre ícone e texto | same | sem disciplinas (AD-060); 101px de altura contra 82px, pela quebra na coluna estreitada (AD-056) |
| nome da carta sugerida sem sublinhado | differs | sublinhado, ao contrário das linhas da Cripta e da Biblioteca na mesma página |
| seis sugestões em grade | same | duas colunas em vez de três, pela coluna estreitada (AD-056) |
| “Ver todas as sugestões” | same | AD-058 |

### `captures/meu-estilo.running.png`

`/style_profile` a 1024px, com os sete decks da captura. Sem a barra de protótipo (AD-060) e na moldura com sidebar (AD-049).

| Element | Result | Picture draws |
| --- | --- | --- |
| trilha “Perfil › Meu estilo” | same | LAY-90 |
| painel único com borda e fundo escuro em volta de toda a página | differs | sem painel: título, texto de escopo, pílulas e nota ficam direto sobre o gradiente do fundo |
| título “Meu estilo” ~30px em negrito | differs | 18px, peso 600; “Meus decks” e “Novo deck” usam ~30px |
| texto “Calculado com as cartas de todos os seus decks.” legível, em cinza claro | differs | `rgb(42, 20, 24)` sobre o gradiente: contraste de 2,28:1 no começo e 1,44:1 no meio da linha, quase invisível; vem da classe `text-secondary` |
| pílulas “Total de cartas 695”, “Cripta 84”, “Biblioteca 611”, “Cap. média 6,70”, a última em destaque | same | “6,71” pelo cálculo do sistema (AD-053) |
| pílulas à direita do título, alinhadas entre si | differs | abaixo do texto de escopo; a primeira começa 4px acima das outras (`margin-top` 0 contra 4px) |
| faixa “Assinatura do jogador” com “Clã principal”, “Foco tático” e “Disciplinas-chave” e valores em negrito | same | mesmos valores da captura; “Disciplinas-chave” na segunda linha, pela coluna estreitada (AD-056) |
| desenho da faixa: título em maiúsculas, “•” entre as partes, itens na mesma linha de base | differs | título em minúsculas, sem “•”; “Foco tático” 4px abaixo de “Clã principal” |
| fio separando cabeçalho e caixas, e fio acima da nota final | differs | sem os dois fios |
| caixa “Cripta”: ladrilho, título, badges “Cripta: 84” e “Capacidade média” à direita, fio abaixo | same | sem “Mid-Cap” (AD-060); badges em minúsculas, como LAY-92 escreve |
| “Cartas por clã” com nota à direita | same | “84 ocorrências · 100%” (AD-060) |
| barra segmentada fina (8px) com pontas arredondadas | differs | 12px, pontas retas |
| legenda: cada item num chip com borda e fundo, percentual sem parênteses | differs | texto solto, sem chip, percentual entre parênteses; o primeiro item de cada legenda fica 2px acima dos vizinhos |
| glifos de clã, ícones de tipo e de disciplina | same | SVGs KRCG no lugar das siglas (AD-056) |
| caixa “Biblioteca”: ladrilho, badges “Biblioteca: 611” e “Top tipo Combat · 29,8%”, tipos e disciplinas lado a lado | same | |
| nota “Uma carta com mais de um clã, tipo ou disciplina conta em cada um; a soma pode passar de 100%.” | differs | mesmo texto, em branco sobre o gradiente; a captura usa cinza esmaecido dentro do painel |

### `captures/estatisticas.running.png`

Caixa “Estatísticas” de `/decks/8` a 1024px, com 720px de largura ao lado da sidebar; a 1440px as badges e os quadros cabem numa linha. Sem a barra de protótipo (AD-060); os números são os do deck real (AD-053).

| Element | Result | Picture draws |
| --- | --- | --- |
| caixa única com borda; título, descrição e duas caixas “Cripta” e “Biblioteca” lado a lado | same | |
| título “Estatísticas” ~24px em negrito | differs | 18px, peso 600, com 57px de vazio entre a borda da caixa e o título |
| descrição “Distribuição calculada a partir das cartas atuais do deck” legível, em cinza claro | differs | `rgb(42, 20, 24)` sobre `rgb(10, 7, 8)`: contraste de 1,16:1, invisível na prática; vem da classe `text-secondary` |
| fio entre o cabeçalho e as caixas, e fio com espaço acima da nota | differs | sem os dois fios; a nota encosta nas caixas (0px) |
| cabeçalho de cada caixa: ladrilho, título, total em badge | same | badge “Cripta: 12” e “Biblioteca: 90”, sem colchetes, pílula nem quadro “Total” (AD-060); a badge da Biblioteca desce de linha a 1024px (AD-056) |
| “Grupos 6–7” esmaecido à direita | same | |
| “Faixa legal 60–90” em verde | differs | cinza `rgb(154, 138, 121)` |
| quadros “Mín / Máx” e “Média” (destacado, valor em pílula carmim) | same | empilhados na coluna estreitada (AD-056); sem “Mid-Cap” (AD-060) |
| quadros “Tipo dominante” (destacado) e “Disciplina líder” com cópias e percentual | same | “Combat 34 · 37,8%” e “Animalism 45 · 50%”, sem corte |
| quatro distribuições: clã e grupo na Cripta, tipo e disciplina na Biblioteca, com nota “N ocorrências · P%” | same | AD-060 |
| barra segmentada fina (8px) com pontas arredondadas | differs | 12px, pontas retas |
| legenda: cada item num chip com borda e fundo, percentual sem parênteses | differs | texto solto, sem chip, percentual entre parênteses; o primeiro item fica 2px acima dos vizinhos |
| nota “… a soma pode passar de 100%.” | differs | “… a soma pode passar do total.” |

## Defeitos da rodada anterior

| Defeito | Resultado | Medida |
| --- | --- | --- |
| lupa cobria a borda do campo (LAY-99) | corrigido | botão 1px para dentro nas três larguras; sobra o texto coberto em 2px, registrado em `precons` e `twda` |
| prévia cobria texto: `/twda/10109` a 1024px, `/precons/sw-pb` a 320px (LAY-100) | corrigido | nenhuma interseção entre botão e texto de linha em precon, TWDA e deck a 320, 768 e 1024px |
| aba ativa das sugestões em carmim de ação (LAY-101) | corrigido | `rgb(58, 11, 18)` e texto `rgb(255, 94, 111)` |
| cartões desalinhados na fileira (LAY-102) | corrigido | diferença de topo 0px nas listas; o mesmo defeito existe nas legendas, nas pílulas e na assinatura de `/style_profile` e “Estatísticas” |

Linhas compactas do dono em `/decks/8`, em px:

| Largura | Cripta | Biblioteca | Pílula | Alvos “−” / campo / “+” / lixeira / prévia |
| --- | --- | --- | --- | --- |
| 1024 | 77 | 42 (58 com nome em duas linhas; 86 e 102 com dois tipos) | 76×26 | 22×24 / 28×24 / 22×24 / 26×26 / 26×21 |
| 768 | 51 | 42 (86 com dois tipos) | 76×26 | iguais |
| 320 | 98–140 | 58–186 | 76×26 | iguais |

## Telas e estados sem foto própria

Não entram na tabela de veredito.

| Estado | Resultado | Observação |
| --- | --- | --- |
| `/decks/:id/edit` contra `captures/decks-new.png` | matches | dois painéis, “Voltar ao deck”, nome preenchido, visibilidade atual marcada, “Salvar” carmim, “Cancelar” neutro, sem chips (LAY-76) |
| prévia por ponteiro a 1024px em `/decks/8` (cripta, biblioteca e sugestões), `/precons/sw-pb` e `/twda/10109` (cripta e biblioteca) | matches | abre na imagem local; o ponteiro chega ao botão sem ela fechar; o botão alterna para o texto com `aria-pressed` verdadeiro; Esc fecha; cabe na janela; rodapé “Cópias no deck” ou “Presença TWDA” |
| modal “Remover este deck?” a 1024px contra o de `captures/deck.html` | matches | ladrilho com a lixeira à esquerda do título (LAY-108); recebe o foco, fecha com Esc e devolve o foco a “Remover deck” |
| `/decks/18` como visitante | conforme LAY-60 e LAY-73 | sem controles do dono nem sugestões; quantidades em selo “Nx”; a descrição de “Estatísticas” também é ilegível |
| alvo de toque do stepper a 320px | differs de C26 | “−” e “+” têm 22px de largura, e C26 pede 24px ou mais; a captura desenha 22×24px |
| nomes nas linhas do deck do dono a 320px | differs | a coluna do nome fica com cerca de 50px e parte palavras no meio: “Dowag/er, The”, “Lariss/a Moreir/a”, “O Encour/ado” |

Nota, sem mudar veredito: em `/twda/10109` a 1024px, os chips do arquétipo encostam na borda do primeiro cartão de resumo.
