# Layout Adjustments screens

**Verifier**: independent sub-agent (author != verifier)
**Round**: 1

Fotos retiradas por este subagente em 2026-12-20, no HEAD `04d2364`, Chrome headless (DevTools, `deviceScaleFactor` 1) sobre o banco descartável `vtes_walk_aly3`, servidor `bin/rails server -p 3999` depois de `bin/rails dartsass:build`, usuários do `**Walked:**` de tasks.md. Tamanhos: `precons`, `twda`, `twda-admin`, `collection` e `collection-empty` a 1024px de largura, página inteira; `menu` em janela 1280×900 em `/collection` (a captura marca “Minha coleção” como atual); `decks-header` e `decks-new` em janela 1239×900, com a coluna principal de 999px (a largura de `decks-header.png`; `decks-new.png` tem 1009px, diferença que não cruza breakpoint), recortadas na coluna principal da borda do primeiro painel à do último, com 12px de folga. As capturas HTML foram abertas a 1024px (a de `menu` é um trecho de handoff e foi aberta isolada; a de `collection` nos estados “Estado Vazio” e “Coleção Preenchida”). Nas fotos de página inteira o fundo abaixo da primeira dobra fica liso e a sidebar some: efeito do `captureBeyondViewport` sobre elementos fixos, não da página. Sem overflow horizontal a 320, 768 e 1024px em `/precons/sw-pb` e `/twda/10109`, e a 320px em `/collection`, `/decks` e `/decks/new`; sem erro de console.

Aplicado de `## Differences from the source` e da AD-053: dados do sistema no lugar dos números de exemplo; ferramentas de protótipo fora; “Meu estilo” fora; compatibilidade CSV fora; moldura com navbar, sidebar e breadcrumb mantida; mapeamento de cores de LAY-01; rótulos de LAY-15 (“Públicos”, “Mín. 12”, “N de M legais”); “Exportar CSV” ativo com coleção vazia (LAY-10); condição, idioma, Editar/Remover e paginação nos cartões (LAY-27); link “Evento” no lugar de “Archon VEKN” (LAY-24); TWDA sem código de expansão (LAY-25); SVGs KRCG locais (LAY-38).

| Screen | Compared with | Verdict | Finding |
| --- | --- | --- | --- |
| `captures/menu.running.png` | `captures/menu.html` | diverges | 1 row differs: item atual com dois sublinhados |
| `captures/precons.running.png` | `captures/precons.html` | diverges | 11 rows differ |
| `captures/twda.running.png` | `captures/twda.html` | diverges | 10 rows differ |
| `captures/twda-admin.running.png` | `captures/twda.html` | diverges | 2 rows differ (painel administrativo), mais as linhas de `twda.running.png` |
| `captures/collection.running.png` | `captures/collection.html` (Coleção Preenchida) | diverges | 5 rows differ |
| `captures/collection-empty.running.png` | `captures/collection.html` (Estado Vazio) | diverges | 3 rows differ |
| `captures/decks-header.running.png` | `captures/decks-header.png` | diverges | 4 rows differ |
| `captures/decks-new.running.png` | `captures/decks-new.png` | diverges | 6 rows differ |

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
| item atual: só a linha de destaque de 2,5px, arredondada, 4px abaixo do rótulo | differs | duas linhas sob “Minha coleção”: o sublinhado de texto creme e, abaixo, a linha rosa de 2,5px. A regra global `.nav-link[aria-current="page"] { text-decoration: underline }` (`app/assets/stylesheets/_bootstrap_theme.scss:135`) não é anulada na sidebar; acontece em toda página exata (`/collection`, `/decks`), não em página-filha (`aria-current="true"`, ex. `/precons/sw-pb`) |
| nomes inteiros, sem corte nem sobreposição | same | |

### `captures/precons.running.png`

| Element | Result | Picture draws |
| --- | --- | --- |
| cabeçalho em painel com borda e raio próprios | differs | sem painel: o cabeçalho fica solto sobre o fundo da página |
| selo “Deck Pré-Construído” + “Lançamento em 31/10/2000” acima do título | same | selo neutro escuro em vez de carmim (estilo menor) |
| título “Sabbat War · PB” grande e em negrito (~30px), clã ao lado em chip monoespaçado com borda | differs | título ~22px; “Brujah antitribu” em texto corrido, sem chip |
| badges “Expansão Sabbat War”, “Código PB”, “Cripta 12”, “Biblioteca 77” em chips retos com rótulo claro e valor em negrito, numa linha | differs | pílulas em maiúsculas (“EXPANSÃO Sabbat War”…), quebradas em duas linhas |
| à direita: busca compacta com lupa dentro do campo e atalhos “Ir para Cripta [12]” / “Ir para Biblioteca [77]” | differs | campo alto (~60px) com botão “Filtrar” separado, sem lupa no campo; atalhos com seta. Os modos “Agrupada por Tipo”/“Lista Única Original” ao lado são exigidos por LAY-23 (na captura ficam na barra de protótipo) e não são a diferença |
| seção “Cripta [12]” em painel, com ícone em ladrilho e “[12]” em destaque carmim | differs | sem painel e sem ícone; “[12]” na cor do título |
| descrição “12 vampiros únicos · Grupos … · Brujah antitribu” | same | valores do sistema (G2) |
| três resumos “Total”, “Capacidade Média”, “Disciplinas Base”, cada um com valor e chip de detalhe à direita | same | detalhe em linha abaixo do valor; ícones KRCG nas disciplinas |
| linhas da cripta em duas colunas, cada linha em caixa com borda: chip “1x”, círculo de capacidade, nome, chips de disciplina (superior em destaque), chip de grupo | differs | duas colunas, mas cada linha é só “1x Nome 👁 [Vampire]”: sem caixa, sem capacidade, sem disciplinas, sem grupo |
| seção “Biblioteca [77]” em painel com ícone e “[77]” em destaque; três resumos | differs | sem painel nem ícone; os três resumos estão lá |
| faixa “Distribuição por Tipo de Carta” em caixa, barra com uma cor por tipo e pílulas com ícone colorido, quantidade e percentual | differs | sem caixa; barra em tons de vermelho, sem uma cor por tipo; ícones das pílulas sem cor. A pílula “Todos 77” é exigida por LAY-23 e não é a diferença |
| grupos da biblioteca em grade de duas colunas, cada grupo em painel com cabeçalho (ícone do tipo, nome, “[N]” em destaque, “N% da biblioteca”) | differs | uma coluna; cada grupo é um título em linha “Combat 27 cartas · 35,1%”, sem painel |
| linha da biblioteca em caixa: chip “Nx” (destacado se >1), ícone do tipo, nome, código “PB” à direita | differs | “1x Nome 👁 [ícone Tipo]” sem caixa, sem o código “PB” (só a TWDA o omite, Q7 = A) |
| ordem dos grupos: Master, Action, Political Action, Action Modifier, Combat, Reaction, Equipment, Retainer, Ally | differs | ordenados por quantidade: Combat, Action, Master, Equipment, Reaction, Political Action, Action Modifier, Ally, Retainer |

### `captures/twda.running.png`

| Element | Result | Picture draws |
| --- | --- | --- |
| cabeçalho em painel com borda, contendo também os cartões de resumo | differs | sem painel |
| badges: resultado (dourado, troféu), “TWDA · evento” (carmim), estratégia (neutro com ponto) | differs | três badges neutros escuros, em duas linhas |
| título grande em negrito; “Pilotado por … · Cripta N · Biblioteca N” | differs | título ~22px; linha de piloto igual |
| linha de arquétipo, clã e disciplinas em chips (“Arquétipo: …”, clã com sigla, disciplinas em chips) | differs | “ARQUÉTIPO” como rótulo e links sublinhados com ícones KRCG, sem chips |
| à direita do cabeçalho: busca, modos “Lista Tática (VDB)”/“Faixas Ilustradas (VTES)”, atalhos “Ir para …”; link “Evento” em “Evento & Data” | same | aprovados pela linha “Precon/TWDA: busca geral, alternador…” de `## Differences from the source` (LAY-22/23/25) e por LAY-24 |
| busca compacta, lupa dentro do campo | differs | campo alto (~60px) com botão “Filtrar” separado |
| cinco cartões de resumo numa linha a 1024px, compactos (rótulo, valor em negrito, detalhe), “Desempenho” em dourado | differs | cartões altos, cada um com faixa de cabeçalho e os campos em lista rotulada, em vez de rótulo/valor em negrito/detalhe; “Desempenho” sem destaque dourado. As duas colunas a 1024px são permitidas por LAY-24 com a sidebar (coluna de ~720px) e não são a diferença |
| seção “Cripta [12]” em painel com ícone e “[12]” em destaque; três resumos | differs | sem painel nem ícone; resumos presentes |
| linhas da cripta em duas colunas, uma linha por carta: chip “Nx”, círculo de capacidade, nome, chips de disciplina, chip de grupo | differs | atributos em segunda linha (“Cap. 6 G6 Assamite” + ícones) e o tipo “Vampire” às vezes numa terceira; sem caixa |
| seção “Biblioteca” em painel; resumos; faixa de distribuição em caixa com barra colorida por tipo | differs | sem painel nem caixa; barra em tons de vermelho |
| grupos da biblioteca em duas colunas, painéis com cabeçalho e “% da biblioteca”; carta híbrida com os dois badges | differs | uma coluna de títulos em linha, linhas soltas “Nx Nome 👁 [Tipo]” |
| comentário do deck depois das listas | same | |

### `captures/twda-admin.running.png`

Mesmo layout de `twda.running.png` (as linhas acima valem aqui), com o painel administrativo entre o resumo e a Cripta, na ordem da captura.

| Element | Result | Picture draws |
| --- | --- | --- |
| painel “Correção da estratégia” com borda, ícone em ladrilho e subtítulo “Classificação tática do arquétipo e registro de auditoria” | differs | título solto, sem painel, ícone nem subtítulo |
| controles numa linha: select, “Salvar correção” (primário), “Identificar estratégia” (contorno); abaixo, botão “Histórico [0]” recolhido | differs | “Identificar estratégia” desce para a segunda linha; “Histórico” é um `details` com triângulo, sem contagem; recolhido como pede LAY-26 |

### `captures/collection.running.png`

| Element | Result | Picture draws |
| --- | --- | --- |
| cabeçalho em painel: “Minha coleção” grande em negrito, badge carmim “N cartas”, descrição em uma linha, “Importar CSV”/“Exportar CSV” à direita | differs | título ~22px; badge neutro; descrição em duas linhas (coluna mais estreita pela sidebar) |
| seção “Inventário [18]” em painel único que contém ícone, título, subtítulo, KPIs e a grade de cartões, com divisória | differs | sem painel; título e subtítulo à esquerda e KPIs à direita na mesma faixa; “[18]” sem destaque |
| KPIs “Total de cópias”, “Cripta / Biblioteca”, “Edições”: valor em negrito e chip à direita (“6 únicas”, “17% / 83%”, “SW · KoT · V5”), o primeiro destacado | differs | detalhe em texto corrido após o valor; “Edições” quebra em três linhas; nenhum destacado |
| grade de cartões em duas colunas a 1024px | same | |
| cartão compacto (~57px): nome em negrito + chip da expansão na mesma linha, linha “Cripta · Vampire”/“Biblioteca · Action”, stepper à direita | differs | cartão alto (~310px): nome, depois quatro caixas empilhadas (Expansão, Quantidade, Condição, Idioma) e Editar/Remover; expansão em caixa e não em chip; sem a linha de categoria/tipo |
| stepper numa pílula única “− 2x +” | differs | dois botões quadrados separados com o número entre eles; “−” em 1 quase invisível |
| condição, idioma, Editar, Remover e paginação visíveis | same | exigidos por LAY-27/34 |
| ações “Editar”/“Remover” (não desenhadas na captura) | same | LAY-27 |
| “6 itens na coleção (Página 1 de 1)” | same | LAY-27 |

### `captures/collection-empty.running.png`

| Element | Result | Picture draws |
| --- | --- | --- |
| cabeçalho: título grande em negrito, badge carmim “0 cartas”, descrição em uma linha | differs | título ~22px, badge neutro, descrição em duas linhas |
| “Importar CSV” e “Exportar CSV” à direita | same | “Exportar CSV” ativo (LAY-10) |
| bloco vazio em painel, centralizado | same | |
| ícone em ladrilho 76px com fundo carmim em degradê e borda | differs | ladrilho escuro menor, só com borda, ícone de caixa; espaço maior até o título |
| “Sua coleção está vazia” e o texto explicativo | same | |
| “Explorar catálogo de cartas” primário carmim com brilho; “Importar arquivo CSV” em contorno | differs | “Explorar” em botão escuro neutro |
| texto de compatibilidade CSV | same | omitido (LAY-28) |

### `captures/decks-header.running.png`

| Element | Result | Picture draws |
| --- | --- | --- |
| painel do cabeçalho com borda e raio | same | |
| título “Meus decks” ~30px em negrito | differs | ~22px, peso médio |
| badge “7 decks” carmim com texto rosa | differs | badge neutro escuro com texto branco |
| descrição “Gerencie suas listas pessoais…” | same | |
| “Novo deck” primário preenchido carmim com ícone + | differs | botão de contorno |
| “Meu estilo” | same | fora de escopo |
| métricas em 2×2: “Total de decks”, “Cripta média”, “Biblioteca média”, “Legalidade”, rótulo em maiúsculas, valor em negrito, detalhe à direita | same | “Públicos 2”, “Mín. 12”, “60–90”, “7 de 7 legais” (LAY-15) |
| “Total de decks” destacado (fundo e borda carmim, detalhe rosa); valor de legalidade em verde | differs | os quatro cartões iguais; legalidade em branco |

### `captures/decks-new.running.png`

| Element | Result | Picture draws |
| --- | --- | --- |
| painel do cabeçalho e painel do formulário separados | same | |
| “‹ Voltar aos decks” pequeno, rosa, sem sublinhado | differs | “← Voltar aos decks” claro e sublinhado |
| título “Novo deck” ~30px em negrito; descrição | differs | título ~20px; descrição igual |
| rótulo “NOME” em negrito claro | differs | rótulo esmaecido, peso normal |
| campo de nome alto (~52px), placeholder “Ex.: Tzimisce Wall Bleed” | differs | campo de ~36px |
| “Sugestões:” e quatro chips retangulares pequenos (raio ~6px, fundo carmim escuro) | differs | pílulas maiores, de contorno, texto em negrito |
| “VISIBILIDADE” e dois cartões lado a lado, Privado marcado, descrições da captura | same | |
| rádio de “Público” desmarcado visível (círculo branco) | differs | círculo escuro, quase invisível sobre o fundo; cartão “Privado” todo preenchido de carmim |
| divisória, “Salvar” primário com ✓ e “Cancelar” em contorno | same | “Cancelar” com ícone ×, não desenhado na captura (menor) |
