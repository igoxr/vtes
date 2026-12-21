# Layout Adjustments screens

**Verifier**: independent sub-agent (author != verifier)
**Round**: 2

Rodada 2, no HEAD `0d29700`: este subagente refez as oito fotos e reabriu só as linhas `differs` da rodada 1; as linhas `same` ficaram como estavam e nenhuma linha nova entrou. Chrome headless (DevTools, `deviceScaleFactor` 1) sobre o banco descartável `vtes_walk_aly3`, servidor `bin/rails server -p 3999` depois de `bin/rails dartsass:build`, usuários do `**Walked:**` de tasks.md. Tamanhos: `precons`, `twda`, `twda-admin`, `collection` e `collection-empty` a 1024px de largura, página inteira; `menu` em janela 1280×900 em `/collection`; `decks-header` em janela 1239×900 e `decks-new` em 1249×900, de modo que a coluna principal tenha a largura da captura, recortadas na coluna principal a partir de 12px acima do primeiro painel, no tamanho exato da captura (999×354 e 1009×572). Nas fotos de página inteira o fundo abaixo da primeira dobra fica liso, a sidebar some e o rodapé fixo aparece no meio da página: efeito do `captureBeyondViewport` sobre elementos fixos, não da página. Sem overflow horizontal a 320, 768 e 1024px em `/precons/sw-pb` e `/twda/10109`, e a 320px em `/collection`, `/decks` e `/decks/new`; sem erro de console.

Aplicado de `## Differences from the source` (AD-053 e as linhas AD-056, resposta do usuário “Q11. A; Q12. A; Q13. A” em `## Answers`): dados do sistema no lugar dos números de exemplo; ferramentas de protótipo fora; “Meu estilo” fora; compatibilidade CSV fora; moldura com navbar, sidebar e breadcrumb mantida; mapeamento de cores de LAY-01; rótulos de LAY-15 e “Standard” no cartão “Legalidade”; “Exportar CSV” ativo com coleção vazia (LAY-10); pílula “Todos”; botões sem primário por DSY-16; cartão da coleção mais alto; clã e tipo da cripta TWDA numa segunda linha; resumo TWDA em duas colunas com valores rotulados; quebras de linha pela coluna estreitada; disciplinas em SVG; ícones em “Cancelar” e “Ir para …”; ícones dos ladrilhos; grupos da TWDA por quantidade. Uma linha que só difere por esses itens é `same`.


Reavaliação de `twda` e `twda-admin` no HEAD `24db1ba` (depois de `d1fd830`, resposta do usuário “Q14. A”): refeitas só essas duas fotos, a 1024px, e reabertas só as duas linhas que ainda divergiam; continua a rodada 2, sem linhas novas.

Nota (não reabre linha): os selos “18 cartas” em `/collection` e “7 decks” em `/decks` têm fundo carmim-escuro (`rgb(58, 11, 18)`), mas texto creme (`rgb(243, 232, 212)`) e borda escura (`rgb(42, 20, 24)`); a captura desenha texto rosa e borda carmim. As linhas de cabeçalho dessas telas foram marcadas `same` na rodada 2 e ficam como estão.

| Screen | Compared with | Verdict | Finding |
| --- | --- | --- | --- |
| `captures/menu.running.png` | `captures/menu.html` | matches | |
| `captures/precons.running.png` | `captures/precons.html` | matches | |
| `captures/twda.running.png` | `captures/twda.html` | matches | badges corrigidos em `d1fd830` (Q14 = A), refotografados no HEAD `24db1ba` |
| `captures/twda-admin.running.png` | `captures/twda.html` | matches | “Histórico” corrigido em `d1fd830` (Q14 = A), refotografado no HEAD `24db1ba` |
| `captures/collection.running.png` | `captures/collection.html` (Coleção Preenchida) | matches | |
| `captures/collection-empty.running.png` | `captures/collection.html` (Estado Vazio) | matches | |
| `captures/decks-header.running.png` | `captures/decks-header.png` | matches | |
| `captures/decks-new.running.png` | `captures/decks-new.png` | matches | |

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
| selo “Deck Pré-Construído” + “Lançamento em 31/10/2000” acima do título | same | selo neutro escuro em vez de carmim (estilo menor) |
| título “Sabbat War · PB” grande e em negrito (~30px), clã ao lado em chip monoespaçado com borda | same | “BRUJAH ANTITRIBU” em chip monoespaçado |
| badges “Expansão Sabbat War”, “Código PB”, “Cripta 12”, “Biblioteca 77” em chips retos com rótulo claro e valor em negrito, numa linha | same | |
| à direita: busca compacta com lupa dentro do campo e atalhos “Ir para Cripta [12]” / “Ir para Biblioteca [77]” | same | campo com lupa, sem botão; modos e atalhos empilhados na coluna estreitada pela sidebar e atalhos com seta: diferença aceita em `## Differences from the source` (AD-056) |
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
| busca compacta, lupa dentro do campo | same | |
| cinco cartões de resumo numa linha a 1024px, compactos (rótulo, valor em negrito, detalhe), “Desempenho” em dourado | same | “Desempenho” com borda e título dourados; os valores rotulados em duas colunas: diferença aceita em `## Differences from the source` (AD-056) |
| seção “Cripta [12]” em painel com ícone e “[12]” em destaque; três resumos | same | |
| linhas da cripta em duas colunas, uma linha por carta: chip “Nx”, círculo de capacidade, nome, chips de disciplina, chip de grupo | same | clã e tipo numa segunda linha da mesma caixa: diferença aceita em `## Differences from the source` (AD-056) |
| seção “Biblioteca” em painel; resumos; faixa de distribuição em caixa com barra colorida por tipo | same | |
| grupos da biblioteca em duas colunas, painéis com cabeçalho e “% da biblioteca”; carta híbrida com os dois badges | same | híbrida com os badges numa segunda linha; grupos por quantidade: diferença aceita em `## Differences from the source` (AD-056) |
| comentário do deck depois das listas | same | |

### `captures/twda-admin.running.png`

Mesmo layout de `twda.running.png` (as linhas acima valem aqui), com o painel administrativo entre o resumo e a Cripta, na ordem da captura.

| Element | Result | Picture draws |
| --- | --- | --- |
| painel “Correção da estratégia” com borda, ícone em ladrilho e subtítulo “Classificação tática do arquétipo e registro de auditoria” | same | |
| controles numa linha: select, “Salvar correção” (primário), “Identificar estratégia” (contorno); abaixo, botão “Histórico [0]” recolhido | same | três controles numa linha; “Histórico” como botão com borda, contagem “0” e chevron para baixo, recolhido (reavaliado no HEAD `24db1ba`) |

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
| badge “7 decks” carmim com texto rosa | same | |
| descrição “Gerencie suas listas pessoais…” | same | |
| “Novo deck” primário preenchido carmim com ícone + | same | contorno (DSY-16): diferença aceita em `## Differences from the source` (AD-056) |
| “Meu estilo” | same | fora de escopo |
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
| “Sugestões:” e quatro chips retangulares pequenos (raio ~6px, fundo carmim escuro) | same | |
| “VISIBILIDADE” e dois cartões lado a lado, Privado marcado, descrições da captura | same | |
| rádio de “Público” desmarcado visível (círculo branco) | same | |
| divisória, “Salvar” primário com ✓ e “Cancelar” em contorno | same | “Cancelar” com ícone ×, não desenhado na captura (menor) |
