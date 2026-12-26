# Layout Adjustments screens

**Verifier**: independent sub-agent (author != verifier)
**Round**: 2

Contagem (AD-060): as rodadas contam por incremento. No incremento S19–S56 houve cinco passadas: no HEAD `8a50228`; no `031a44c`, depois de S35–S38 e S40–S43; no `d73e30e`, depois de S44–S48; no `1b53c21`, depois de S49 e S50; e esta, no `ef7b35b`, depois da Fase 12 (S52–S56, LAY-125 a LAY-134).

Passadas extras (AD-060 emendada): o usuário autorizou a terceira com “R1. A, R2. A, R3. A”, a quarta com “1. C” e esta, a quinta, com “U4 A”, só para `deck`, `precons`, `twda` e `twda-admin`. `**Round**` fica em 2 porque `validate_verification.py` recusa número maior; as três são a exceção declarada. O que está em `differs` espera a decisão do usuário.

Este subagente refez as fotos `deck`, `precons`, `twda` e `twda-admin`. Chrome headless (DevTools, `deviceScaleFactor` 1) sobre o banco descartável `vtes_walk_aly7` (cópia de `vtes_walk_aly3`), servidor na porta 3997, com os usuários do `**Walked:**` de tasks.md, mais `walk-owner@example.test`, dono do deck “~Nosferatu Primogens”, e `walk-adv@example.test`, dono de um deck público com vampiros “Avançada”, oito cartas de dois tipos, nomes longos e doze tipos de biblioteca. Tamanhos: 1024px de largura, com a janela na altura da página, salvo `menu` em 1280×900 em `/collection`, `decks-header` em 1239×900 e `decks-new` em 1249×900, recortadas na coluna principal no tamanho da captura (999×354 e 1009×572); `estatisticas` é o recorte da caixa em `/decks/8` a 1024px. As outras sete ficam como estavam: refeitas à parte, `menu`, `collection`, `collection-empty`, `decks-header`, `decks-new` e `meu-estilo` saíram iguais pixel a pixel, e `estatisticas` só muda por um deslocamento menor que 1px na página.

Sem overflow horizontal, palavra partida, sobreposição nem conteúdo fora da borda a 320, 768, 1024 e 1440px, nos três modos, em `/decks/8` e no deck de `walk-adv` como dono, neste como visitante e como outro usuário, em `/precons/sw-pb` e em `/twda/10109`; sem requisição externa e sem erro de console, salvo o 422 esperado da quantidade inválida. As abas, o modal, a prévia por toque e por foco e as telas sem foto nova valem pelas passadas anteriores.

Aplicado: todas as linhas de `## Differences from the source` (AD-053, AD-056, AD-057, AD-058, AD-059, AD-060). O contorno que virou preenchimento é `same` em todas as telas (LAY-46 a LAY-55); uma mudança de papel ou de cor que nenhuma linha cobre é `differs`.

| Screen | Compared with | Verdict | Finding |
| --- | --- | --- | --- |
| `captures/menu.running.png` | `captures/menu.html` | matches | |
| `captures/precons.running.png` | `captures/precons.html` | matches | |
| `captures/twda.running.png` | `captures/twda.html` | matches | |
| `captures/twda-admin.running.png` | `captures/twda.html` | matches | |
| `captures/collection.running.png` | `captures/collection.html` (Coleção Preenchida) | matches | |
| `captures/collection-empty.running.png` | `captures/collection.html` (Estado Vazio) | matches | |
| `captures/decks-header.running.png` | `captures/decks-header.png` | matches | |
| `captures/decks-new.running.png` | `captures/decks-new.png` | matches | |
| `captures/deck.running.png` | `captures/deck.html` | diverges | 2 linhas: linha da biblioteca com 46px e conteúdo fora do centro; seletor de modos encostado na Cripta. Aceito pelo usuário (opção A), user: "Siga com a opção recomendada"; corrigido em 8edc706 (S57), não refotografado |
| `captures/meu-estilo.running.png` | `captures/meu-estilo.html` | matches | |
| `captures/estatisticas.running.png` | `captures/estatisticas.html` | matches | |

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
| à direita: busca compacta com lupa dentro do campo | same | o botão da lupa (40×37px) fica dentro do campo; ele acaba 8px antes do começo do texto a 320, 768, 1024 e 1440px (a 1024: 760 e 768), e “Filtrar carta no deck...” aparece inteiro (LAY-110) |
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
| à direita do cabeçalho: busca, modos “Lista Tática (VDB)”/“Faixas Ilustradas (VTES)”, atalhos “Ir para …”; link “Evento” em “Evento & Data” | same | “Agrupada por Tipo”, “Lista Única Original” e “Faixas Ilustradas (VTES)”: diferença aceita em `## Differences from the source` (AD-061, LAY-131); “Evento” por LAY-24 |
| busca compacta, lupa dentro do campo | same | o botão da lupa (40×37px) fica dentro do campo; ele acaba 8px antes do começo do texto a 320, 768, 1024 e 1440px (a 1024: 760 e 768), e “Filtrar carta no deck...” aparece inteiro (LAY-110) |
| cinco cartões de resumo numa linha a 1024px, compactos (rótulo, valor em negrito, detalhe), “Desempenho” em dourado | same | “Desempenho” com borda e título dourados; os valores rotulados em duas colunas: diferença aceita em `## Differences from the source` (AD-056) |
| seção “Cripta [12]” em painel com ícone e “[12]” em destaque; três resumos | same | |
| linhas da cripta em duas colunas, uma linha por carta: chip “Nx”, círculo de capacidade, nome, chips de disciplina, chip de grupo | same | clã e tipo numa segunda linha da mesma caixa: diferença aceita em `## Differences from the source` (AD-056) |
| seção “Biblioteca” em painel; resumos; faixa de distribuição em caixa com barra colorida por tipo | same | |
| linhas da biblioteca sem sobreposição | same | o botão de prévia tem espaço próprio e não cobre texto a 320, 768 e 1024px (LAY-100) |
| grupos da biblioteca em duas colunas, painéis com cabeçalho e “% da biblioteca”; carta híbrida com os dois badges | same | duas colunas de 337px; híbrida com os badges numa segunda linha (AD-056); ordem fixa do precon e linha sem o tipo em texto: diferenças aceitas (AD-061, LAY-129, LAY-130) |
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
| seletor de modos (sem par na captura; AD-061), com o espaço de 16px que separa as caixas | differs | os três modos ficam entre o cabeçalho e a Cripta: 16px acima e 0px abaixo, encostados na borda da caixa “Cripta”; igual a 320, 768, 1024 e 1440px, para dono e visitante; aceito pelo usuário em 2026-12-26 (opção A), user: "Siga com a opção recomendada"; corrigido em 8edc706 (S57), não refotografado |
| cabeçalho da Cripta: ladrilho, “Cripta [12]”, descrição e três resumos | same | resumos de precon/TWDA (AD-058) |
| linha da cripta: capacidade, nome, e logo abaixo grupo, clã e disciplinas; à direita stepper e lixeira, com a linha ocupando a largura da caixa | same | 686px numa caixa de 686px, 0px de vazio à direita (LAY-121) |
| altura da linha da cripta ~50px | same | 51px nas quatro linhas, em uma coluna a 1024px; 51px também a 768px (uma coluna) e a 1440px (duas) (LAY-111) |
| cartões de uma mesma fileira alinhados no topo | same | na Cripta, na Biblioteca e nas Sugestões (LAY-102) |
| stepper compacto numa pílula única “− 4 +” (~74px) | same | 80×26px, com “−” e “+” de 24×24px: diferença aceita em `## Differences from the source` (AD-060, R1 = A) |
| contorno do stepper: 1px quase invisível, cantos de 7px | same | 1px `rgb(56, 8, 15)` (token de borda sutil), cantos de 8px (LAY-112) |
| disciplinas e botão de prévia | same | SVGs KRCG (AD-058); botão de prévia (LAY-39) |
| cabeçalho da Biblioteca: ladrilho, “Biblioteca [90]”, descrição e três resumos | same | resumos de precon/TWDA (AD-058) |
| barra de distribuição e pílulas “Todos” e uma por tipo | same | “Combat 34” e grupo “Combat [27]” (AD-060) |
| grupos por tipo em duas colunas, com ícone, nome e “[N]” | same | duas colunas de 337px (LAY-125); na ordem do precon (AD-061); “N% da biblioteca” no lugar de “N únicas” (AD-060) |
| linha da biblioteca numa só linha: nome à esquerda, stepper e lixeira à direita, ~41px de altura | differs | nome e controles na mesma fileira, mas 46px de altura (42px na passada anterior; a captura mede 42px e LAY-127 pede cerca de 41px), com 8px acima dos controles e 12px abaixo: o bloco de tipos, vazio e com altura 0, ocupa uma segunda fileira e soma os 4px de `row-gap`. Vale para toda carta de um tipo, também a 768 e 1440px. 62px com o nome em duas linhas; aceito pelo usuário em 2026-12-26 (opção A), user: "Siga com a opção recomendada"; corrigido em 8edc706 (S57), não refotografado |
| linha sem elementos esticados nem encostados | same | badges de dois tipos na largura do texto, lado a lado em fileira própria, 4px abaixo dos controles; 68px de altura (LAY-127) |
| cabeçalho das Sugestões: ladrilho com troféu, “Sugestões da TWDA [N]”, abas à direita, a ativa em carmim escuro | same | ativa em `rgb(58, 11, 18)` com texto `rgb(255, 94, 111)`, sem o carmim de ação (LAY-101) |
| desenho das abas: grupo numa caixa com borda, a ativa sem sublinhado | same | caixa com borda de 1px e cantos de 10px; a ativa preenchida, em peso 600, sem sublinhado (LAY-115) |
| cartão de sugestão: ícone ou capacidade, tipo ou clã em chip, “em N% dos TWDA”, “+ Adicionar” com espaço entre ícone e texto | same | sem disciplinas (AD-060); 101px de altura contra 82px, pela quebra na coluna estreitada (AD-056) |
| nome da carta sugerida sem sublinhado | same | sublinhado só ao passar o ponteiro (LAY-116) |
| seis sugestões em grade | same | duas colunas em vez de três, pela coluna estreitada (AD-056) |
| “Ver todas as sugestões” | same | AD-058 |

### `captures/meu-estilo.running.png`

`/style_profile` a 1024px, com os sete decks da captura. Sem a barra de protótipo (AD-060) e na moldura com sidebar (AD-049).

| Element | Result | Picture draws |
| --- | --- | --- |
| trilha “Perfil › Meu estilo” | same | LAY-90 |
| painel único com borda e fundo escuro em volta de toda a página | same | fundo `rgb(10, 7, 8)`, borda de 1px (LAY-119) |
| título “Meu estilo” ~30px em negrito | same | 30px, peso 700 |
| texto “Calculado com as cartas de todos os seus decks.” legível, em cinza claro | same | `rgb(205, 188, 165)` sobre `rgb(10, 7, 8)`: contraste de 10,83:1 (LAY-109) |
| pílulas “Total de cartas 695”, “Cripta 84”, “Biblioteca 611”, “Cap. média 6,70”, a última em destaque | same | “6,71” pelo cálculo do sistema (AD-053) |
| pílulas à direita do título, alinhadas entre si | same | alinhadas pelo centro; abaixo do texto de escopo a 1024px, porque título e pílulas pedem mais que os 686px da coluna estreitada (AD-056); à direita do título a 1440px |
| faixa “Assinatura do jogador” com “Clã principal”, “Foco tático” e “Disciplinas-chave” e valores em negrito | same | mesmos valores da captura; “Disciplinas-chave” na segunda linha, pela coluna estreitada (AD-056) |
| desenho da faixa: título em maiúsculas, “•” entre as partes, itens na mesma linha de base | same | “Disciplinas-chave” na segunda linha pela coluna estreitada (AD-056), o que deixa o segundo “•” no fim da primeira; tudo numa linha a 1440px |
| fio separando cabeçalho e caixas, e fio acima da nota final | same | os dois de borda a borda, 686px (LAY-121) |
| caixa “Cripta”: ladrilho, título, badges “Cripta: 84” e “Capacidade média” à direita, fio abaixo | same | sem “Mid-Cap” (AD-060); badges em minúsculas, como LAY-92 escreve |
| “Cartas por clã” com nota à direita | same | “84 ocorrências · 100%” (AD-060) |
| barra segmentada fina (8px) com pontas arredondadas | same | 8px, pontas arredondadas (LAY-117) |
| legenda: cada item num chip com borda e fundo, percentual sem parênteses | same | chips de 28px de altura, borda de 1px `rgb(56, 8, 15)`, alinhados entre si |
| glifos de clã, ícones de tipo e de disciplina | same | SVGs KRCG no lugar das siglas (AD-056) |
| caixa “Biblioteca”: ladrilho, badges “Biblioteca: 611” e “Top tipo Combat · 29,8%”, tipos e disciplinas lado a lado | same | |
| nota “Uma carta com mais de um clã, tipo ou disciplina conta em cada um; a soma pode passar de 100%.” | same | cinza `rgb(154, 138, 121)` dentro do painel, contraste de 6,00:1 |

### `captures/estatisticas.running.png`

Caixa “Estatísticas” de `/decks/8` a 1024px, com 720px de largura ao lado da sidebar; a 1440px as badges, a faixa legal e os quadros cabem numa linha. Sem a barra de protótipo (AD-060); os números são os do deck real (AD-053).

| Element | Result | Picture draws |
| --- | --- | --- |
| caixa única com borda; título, descrição e duas caixas “Cripta” e “Biblioteca” lado a lado | same | |
| título “Estatísticas” ~24px em negrito | same | 22px (`--text-xl`), peso 700, sem vazio acima (LAY-118) |
| descrição “Distribuição calculada a partir das cartas atuais do deck” legível, em cinza claro | same | `rgb(205, 188, 165)` sobre `rgb(10, 7, 8)`: contraste de 10,83:1, para o dono e para o visitante (LAY-109) |
| fio entre o cabeçalho e as caixas, e fio com espaço acima da nota | same | os dois de borda a borda, 686px (LAY-121) |
| cabeçalho de cada caixa: ladrilho, título, total em badge | same | badge “Cripta: 12” e “Biblioteca: 90”, sem colchetes, pílula nem quadro “Total” (AD-060); a badge da Biblioteca desce de linha a 1024px (AD-056) |
| “Grupos 6–7” esmaecido à direita | same | |
| “Faixa legal 60–90” em verde | same | `rgb(74, 222, 128)` (LAY-118) |
| quadros “Mín / Máx” e “Média” (destacado, valor em pílula carmim) | same | lado a lado; sem “Mid-Cap” (AD-060) |
| quadros “Tipo dominante” (destacado) e “Disciplina líder” com cópias e percentual | same | “Combat 34 · 37,8%” e “Animalism 45 · 50%”, inteiros, em duas linhas pela coluna estreitada (AD-056) |
| quatro distribuições: clã e grupo na Cripta, tipo e disciplina na Biblioteca, com nota “N ocorrências · P%” | same | AD-060 |
| barra segmentada fina (8px) com pontas arredondadas | same | 8px, pontas arredondadas (LAY-117) |
| legenda: cada item num chip com borda e fundo, percentual sem parênteses | same | chips de 28px de altura, borda de 1px `rgb(56, 8, 15)`, alinhados entre si |
| nota “… a soma pode passar de 100%.” | same | |

## Conferência de LAY-109 a LAY-134

| Critério | Resultado | Medida |
| --- | --- | --- |
| LAY-109 textos legíveis | conforme | 10,83:1 nas duas descrições, a 320, 768, 1024 e 1440px |
| LAY-110 busca sem cobrir letra | conforme | 8px entre o botão e o texto nas quatro larguras |
| LAY-111 cripta em uma coluna a 1024px | conforme | 51px por linha a 768, 1024 e 1440px |
| LAY-112 stepper | conforme | “−” e “+” de 24×24px, campo de 28×24px, controle de 80×26px, cantos de 8px; borda de 1px visível em `forced-colors` |
| LAY-113 e LAY-122 badges de dois tipos | conforme | lado a lado a 320, 768, 1024 e 1440px, em `/decks/8` e nas oito cartas do outro deck |
| LAY-114 nenhuma palavra partida nas linhas do dono | conforme | nenhuma a 320, 768, 1024 e 1440px; a 320px os controles descem para baixo do nome |
| LAY-115 abas em caixa | conforme | em `forced-colors` a ativa mantém contorno de 2px |
| LAY-116 nomes sugeridos | conforme | sublinhado só com o ponteiro |
| LAY-117 barras e legendas | conforme | 8px, chips alinhados, sem parênteses |
| LAY-118 “Estatísticas” | conforme | |
| LAY-119 painel de “Meu estilo” | conforme | |
| LAY-120 assinatura | conforme | “•” com `aria-hidden` |
| LAY-121 largura inteira nas caixas | conforme | cripta, fio e nota na largura útil da caixa nas quatro larguras; o comentário da TWDA voltou ao limite de `72ch`: 577px a 1024 e a 1440px |
| LAY-123 palavras inteiras | conforme | nenhuma partida em `/twda/10109` e `/precons/sw-pb` nas quatro larguras |
| LAY-124 nota “Avançada” | conforme | de 320 a 1920px, de 20 em 20px, com e sem barra de rolagem clássica de 15px, nos três modos: nenhum controle fora da borda, nada sobreposto |
| LAY-125 colunas da biblioteca | conforme | duas colunas iguais a 1024px (337px) e a 1440px (505px), nunca três até 1920px; uma só quando a seção tem até 607px, duas a partir de 622px (duas de 19rem mais o vão pedem 620px) |
| LAY-126 mesma marcação | conforme | mesmos grupos e linhas nas três páginas; só o dono tem controles |
| LAY-127 linha do dono | parcial | mesma fileira e badges lado a lado em fileira própria; altura de 46px, não cerca de 41px (ver `deck`) |
| LAY-128 descida dos controles | conforme | de 320 a 1920px, com e sem barra de rolagem: descem só quando a palavra mais longa, com o botão “Prévia” ao lado, não cabe; nada vaza, sobrepõe ou parte |
| LAY-129 ordem dos tipos | conforme | pílulas e grupos nas três páginas; Conviction, Event e Power depois de Ally, por cópias |
| LAY-130 linha da TWDA | conforme | sem tipo em texto; badges só nas cartas de dois tipos |
| LAY-131 três modos | conforme | nas três páginas, para dono, visitante e outro usuário |
| LAY-132 modo no endereço | conforme | `view` muda e mantém tipo e busca, a 320 e 1024px; `tactical` e valor desconhecido caem em “Agrupada por Tipo”; a prévia abre na imagem nos três modos |
| LAY-133 controles do dono | conforme | um conjunto “−”, campo, “+” e lixeira em cada linha da cripta e da biblioteca, nos três modos |
| LAY-134 volta ao modo e ao tipo | conforme | “+”, “−”, campo e remoção com `type=Combat`, nos três modos, voltam ao mesmo modo e tipo com o aviso; quantidade 100000 reapresenta a página no mesmo modo e tipo, com “Quantidade deve estar em 1..999” e a quantidade anterior |

Linhas compactas do dono em `/decks/8`, em px:

| Largura | Cripta | Biblioteca | Controle | Alvos “−” / campo / “+” / lixeira / prévia |
| --- | --- | --- | --- | --- |
| 1440 | 51 | 46 (68 com dois tipos) | 80×26 | 24×24 / 28×24 / 24×24 / 26×26 / 26×21 |
| 1024 | 51 | 46 (62 com nome em duas linhas; 68 e 84 com dois tipos) | 80×26 | iguais |
| 768 | 51 | 46 (68 com dois tipos) | 80×26 | iguais |
| 320 | 81 | 62 a 92 (93 a 125 com dois tipos ou nome em mais linhas) | 80×26 | iguais: alvo de toque de 24×24px em “−” e “+” |

## Telas e estados sem foto própria

Não entram na tabela de veredito.

| Estado | Resultado | Observação |
| --- | --- | --- |
| `/decks/:id/edit` | sem mudança a registrar | sem overflow nem palavra partida nas quatro larguras |
| prévia por ponteiro a 320 e 1024px em `/decks/8` (cripta, biblioteca e sugestões), `/precons/sw-pb` e `/twda/10109` (cripta e biblioteca) | matches | abre na imagem local e cabe na janela; o botão alterna para o texto, com `aria-pressed` verdadeiro, e volta à imagem; Esc fecha |
| prévia por foco (Tab), mesmas telas, cartas e larguras | matches | abre na imagem com contorno de foco de 2px; fecha com Esc e ao perder o foco; reabre na imagem |
| prévia por toque a 320px, mesmas telas e cartas | matches | o botão “Prévia” abre na imagem sem sair da página, alterna para o texto e o × fecha |
| sugestões a 320 e 768px | matches | uma coluna; as três abas carregam (35, 199 e 234 candidatas), a ativa muda; nada cortado, sobreposto ou fora do cartão |
| modal “Remover este deck?” a 1024px | matches | recebe o foco, fecha com Esc e devolve o foco a “Remover deck” |
| `/decks/18` como visitante | conforme LAY-60 e LAY-73 | sem controles do dono nem sugestões; quantidades em selo “Nx”; descrição de “Estatísticas” legível |
| nomes nas linhas de `/twda/10109` e `/precons/sw-pb` (C26) | matches | “Consanguineous”, “Groundskeepers”, “Intervention”, “Connections”, “Manipulations” e “Excommunication” inteiras a 320, 768, 1024 e 1440px; quando falta espaço, o tipo ou o código desce para a segunda linha |
| comentário do deck em `/twda/10109` (LAY-121) | matches | 577px (`72ch`) a 1024 e a 1440px |

## Notas para o usuário, fora do veredito

Já existiam nas passadas anteriores e nenhuma linha do inventário as nomeava; a última rodada não acrescenta linhas.

1. `/twda/10109` a 1024px: os chips do arquétipo encostam no primeiro cartão de resumo; a 320px encostam no campo de busca.
2. `/decks/new`: “VISIBILIDADE” começa 4px à direita de “NOME” e dos cartões.
3. “Meu estilo” e “Estatísticas”: 28px entre caixas de distribuição empilhadas, contra cerca de 16px na captura.
4. Deck visto por quem não é o dono: em algumas larguras, uma badge de tipo duplo fica ao lado do nome e a outra desce. A 1024px são 2 de 8 (“Abandoning the Flesh”: “Combat” em cima, “Reaction” embaixo); a 768px, 6 de 8. LAY-122 e LAY-127 só pedem badges lado a lado na linha do dono; `/twda/10109` não mostra o caso.
