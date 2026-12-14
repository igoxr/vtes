# Design System Validation

O veredito final da feature está na última seção, "Veredito final (Verifier independente)": **PASS** em `af29d3b`, com gaps baixos de registro. As seções da T12, da T13 e do adendo T13b ficam como foram escritas.

---

## T12: verificação visual (DSY-60, DSY-61, DSY-62; lacunas DSY-27/DSY-28)

**Data:** 2026-12-13
**Branch:** `feature/design-system`, HEAD sob teste `76d9f8f10d14a17425a902362daecd8893dd1e53` (árvore limpa durante as capturas)
**Banco usado:** `vtes_design_review`, clone descartável de `vtes_development`. Foi criado e removido nesta tarefa.
**Ferramenta:** Google Chrome local (`/usr/bin/google-chrome --headless=new`), com perfil isolado no scratchpad. Um script Node 24 o conduziu por CDP puro (`WebSocket`/`fetch` nativos), sem nenhum download. O Orca não serviu: o navegador dele não aceita largura arbitrária (só presets de `set device`) nem `forced-colors`. O launcher `impeccable shot` também ficou de fora, porque pode baixar o engine.
**Capturas:** `.impeccable/review/*.png`. O git as ignora (`.impeccable/review/.gitignore`) e elas não são versionadas (P4).

### Desvios do roteiro escrito (decisão P1 do usuário)

- **Origem dos dados.** O roteiro mandava `createdb` vazio, `db:schema:load`, `catalog:import` e `twda:import FILE=…`. A decisão P1 do usuário trocou isso pelo clone `createdb -T vtes_development vtes_design_review`. Assim não houve `db:schema:load` nem importação. O clone já estava na última migração do branch (`20261130121000`), com 4.212 cartas, 4.709 decks TWDA e 174.112 linhas TWDA.
- **DSY-62:** satisfeito via P1. Com o clone, os caminhos do ZIP da VEKN e do `twda.json` deixam de ser necessários. Por isso DSY-60 não ficou pendente.
- **Usuário, coleção e deck** foram criados por `runner` no clone, com a guarda embutida no próprio script (ver Evidence). Os registros: usuário confirmado `revisor`, coleção com 16 itens e deck `Revisão visual — deck copiado de 2k6munduko`, com 79 linhas copiadas do deck TWDA `2k6munduko` mais a carta de nome mais longo.
- **"Link de carta na tabela" do catálogo.** O catálogo lista os resultados em `<ul>`, não em tabela (`app/views/cards/_results.html.erb:16`), então o hover foi capturado no link de carta da lista.

### Evidence (DSY-61)

```text
$ date -Is
2026-12-13T22:21:50-03:00
$ psql -d postgres -Atc "select pid, datname, ... from pg_stat_activity where datname='vtes_development'"
(0 linhas: nenhuma conexão ativa no template)
$ createdb -T vtes_development vtes_design_review
EXIT=0
$ psql -d vtes_design_review -c 'select current_database()'
  current_database
--------------------
 vtes_design_review
(1 row)

# guarda (passo 3), antes de qualquer escrita
$ env DATABASE_URL=postgres:///vtes_design_review PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root bin/rails runner 'db = ActiveRecord::Base.connection.current_database; abort("wrong db: #{db}") unless db == "vtes_design_review"; puts db'
vtes_design_review

# seed: o script começa com a mesma guarda (abort unless current_database == "vtes_design_review")
$ env DATABASE_URL=postgres:///vtes_design_review ... bin/rails runner <scratchpad>/seed.rb
vtes_design_review
longest card: 101151 Malkavian Derangement: Alternate Personality (44)
user=1 deck=1 deck_cards=79 collection_items=16 twda=2k6munduko

# servidor (DATABASE_URL inline, porta livre 3457)
$ env DATABASE_URL=postgres:///vtes_design_review PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root bin/rails server -p 3457 -b 127.0.0.1 -P <scratchpad>/server.pid

# guarda repetida antes da primeira captura (passo 5)
vtes_design_review
$ psql -d postgres -c "select pid, datname, application_name, state from pg_stat_activity where datname like 'vtes%'"
 133007 | vtes_design_review | bin/rails | idle        (1 row; nenhuma em vtes_development)

# ao fim das capturas (22:31:57)
 133007 | vtes_design_review | bin/rails | idle
 137726 | vtes_design_review | bin/rails | idle        (2 rows; nenhuma em vtes_development)
servidor 132746 (puma tcp://127.0.0.1:3457) parado com SIGTERM

# remoção (22:32:05): 0 conexões em vtes_design_review; nome conferido
$ dropdb vtes_design_review
EXIT=0
$ psql ... "select datname from pg_database where datname like 'vtes%' and datname not like 'vtes_test%'"
vtes_development
```

Nenhum comando Rails rodou sem `DATABASE_URL=postgres:///vtes_design_review` inline. O servidor Rails de outro terminal (`term_63547270`, porta 3000) não foi tocado.

### Capturas (DSY-60)

Todas foram tiradas com `deviceScaleFactor: 1`, sobre o banco `vtes_design_review`. Os estados de cada captura:

- **Normal:** página inteira, cortada em 6.000 px de altura. As recapturas do deck foram cortadas em 16.000 px.
- **Foco:** Tabs reais (`Input.dispatchKeyEvent`) até o primeiro controle dentro de `main`. Foco nunca foi dado por clique nem por `el.focus()`.
- **Hover:** `Input.dispatchMouseEvent` sobre o alvo.
- **`forced-colors`:** `Emulation.setEmulatedMedia`.

Login e erro foram capturados deslogados. As demais telas foram capturadas logadas como `revisor`. Cada PNG foi aberto e conferido: nenhum tem região preta ou estado meio carregado.

| Tela (rota) | 1440 normal | 1440 foco | 390 normal | 390 foco | 320 normal | Foco caiu em (Tabs) |
| --- | --- | --- | --- | --- | --- | --- |
| catálogo (`/cards`, 1.822 resultados) | `catalogo-1440-normal.png` | `catalogo-1440-foco.png` | `catalogo-390-normal.png` | `catalogo-390-foco.png` | `catalogo-320-normal.png` | aba "Biblioteca" (7) |
| carta (`/cards/101151`) | `carta-1440-normal.png` | `carta-1440-foco.png` | `carta-390-normal.png` | `carta-390-foco.png` | `carta-320-normal.png` | "Voltar ao catálogo" (7) |
| coleção (`/collection`, 16 itens) | `colecao-1440-normal.png` | `colecao-1440-foco.png` | `colecao-390-normal.png` | `colecao-390-foco.png` | `colecao-320-normal.png` | "Importar CSV" (7) |
| deck (`/decks/1`, frames carregados) | `deck-1440-normal.png` (+ `deck-1440-normal-quadro-sugestoes.png`) | `deck-1440-foco.png` | `deck-390-normal.png` (+ `deck-390-normal-quadro-sugestoes.png`) | `deck-390-foco.png` | `deck-320-normal.png` | "Voltar aos decks" (7) |
| sugestões (`/decks/1/suggestions`) | `sugestoes-1440-normal.png` | `sugestoes-1440-foco.png` | `sugestoes-390-normal.png` | `sugestoes-390-foco.png` | `sugestoes-320-normal.png` | select "Seção" (7) |
| TWDA (`/twda`, 4.709 decks) | `twda-1440-normal.png` | `twda-1440-foco.png` | `twda-390-normal.png` | `twda-390-foco.png` | `twda-320-normal.png` | campo "Texto" (7) |
| login (`/session/new`) | `login-1440-normal.png` | `login-1440-foco.png` | `login-390-normal.png` | `login-390-foco.png` | `login-320-normal.png` | campo "Senha" (1; o e-mail tem `autofocus`) |
| erro (`/404.html`) | `erro-1440-normal.png` | `erro-1440-foco.png` | `erro-390-normal.png` | `erro-390-foco.png` | `erro-320-normal.png` | nenhum: a página não tem elemento focável (ver M4) |

Notas sobre o deck:

- **Frames lazy.** Os frames de estilo e de sugestões do deck usam `loading: :lazy` (`app/views/decks/show.html.erb:33,37`). Por isso o deck foi recapturado: cada frame foi rolado até a vista, com espera por `complete` (`deck_suggestions` com 51 linhas). Na recaptura, a página de 1440 tem 13.864 px e sai inteira. As de 390 e 320 (cerca de 25.600 px) ficam cortadas em 16.000 px, e o frame de sugestões delas aparece em `deck-390-normal-quadro-sugestoes.png`.
- **`deck-*-normal-quadro-sugestoes.png`** são 2 capturas extras, fora das 48.

Capturas de hover e `forced-colors` (1440):

| Captura | Alvo | Antes → hover (computado) |
| --- | --- | --- |
| `login-1440-hover-botao-primario.png` | `.button--primary` | fundo `#ff5a1f` → `#ff6e38` |
| `deck-1440-hover-botao-alterar.png` | `input[type=submit][value=Alterar]` | fundo `#1c1c1f` → `#242428` (ver M5) |
| `catalogo-1440-hover-link-carta.png` | primeiro link de carta da lista | cor `#f4f4f6` → `#ff5a1f`, sublinhado mantido |
| `login-1440-hover-campo-email.png` | `input[type=email]` | borda `#6d6d71` → `#8a8a93` |
| `login-1440-forced-colors-normal.png` | (normal) | `matchMedia('(forced-colors: active)')` = true |
| `login-1440-forced-colors-foco.png` | campo "Senha" (1 Tab) | contorno 2px na cor de sistema `Highlight`, offset 2px |
| `catalogo-1440-forced-colors-normal.png` | (normal) | bordas de controles, fieldsets e botões visíveis |
| `catalogo-1440-forced-colors-foco.png` | campo "Termo" (8 Tabs) | contorno `Highlight` visível |

As duas capturas de hover do login foram refeitas com `blur()` antes do hover. Na primeira tentativa, o `autofocus` do e-mail deixava o anel de foco na imagem e mascarava o hover. Total: 48 capturas da lista, mais as 2 extras do quadro de sugestões. `desktop.png` e `mobile.png` são cópias de `catalogo-1440-normal.png` e `catalogo-390-normal.png`, para a T13.

### DSY-27 e DSY-28 em 320px

Auditoria por `Runtime.evaluate` em cada tela de 320px:

- `documentElement.scrollWidth` deu 320 nas 8 telas, então a página nunca rola na horizontal.
- O único contêiner com `scrollWidth > clientWidth` e `overflow-x: auto` é `main`:
  - carta: 555/320
  - coleção: 661/320
  - deck: 609/320
  - sugestões: 614/320
  - TWDA: 583/320
- Em catálogo, login e erro, nada transborda.
- Nenhum elemento de `main` fora de `table` passa da borda direita: a lista `nonTableOverflowInMain` saiu vazia nas 8 telas.

- **DSY-27: atendido.** Só tabelas transbordam, e a rolagem fica dentro de `main` (`app/assets/stylesheets/base.css:191-195`). Ressalva: quem rola é o `main` inteiro, não só a tabela (ver A1).
- **DSY-28 (caso de borda): atendido.** O nome "Malkavian Derangement: Alternate Personality" quebra dentro da célula, em 4 linhas, em `colecao-320-normal.png`, `colecao-390-normal.png` e `deck-320-normal.png`. A coluna não estoura por causa dele.

### Extra, fora das 48: `prefers-reduced-motion`

Em `/cards`, 68 elementos têm `transition-duration` maior que 0 sem emulação. Com `prefers-reduced-motion: reduce` emulado, são 0 (`matchMedia` = true). A matriz de cobertura (linha 84) registra esse item como risco aceito, sem captura. Esta medição é só uma evidência a mais, não uma captura.

### Achados (para o Designer; o Validador não corrigiu nada)

| ID | Severidade | Onde (arquivo:linha) | Achado | Captura |
| --- | --- | --- | --- | --- |
| A1 | Alta | `app/assets/stylesheets/base.css:124-127,191-201`; `app/views/decks/_section.html.erb:37` | Em 390 e 320px, as tabelas largas jogam para fora da tela as colunas de ação e de formulário: "Ações" (Alterar/Remover) no deck, "Coleção" (adicionar) na carta, "Afinidade" nas sugestões. A coluna fora da tela, estreita e com quebra, deixa cada linha muito alta e vazia na parte visível. Nada indica que existe conteúdo à direita, e a rolagem leva o `main` inteiro (título e formulários juntos). As ações principais do deck não aparecem sem rolar na horizontal. | `deck-390-normal.png`, `deck-390-foco.png`, `carta-390-normal.png`, `sugestoes-390-normal.png`, `deck-320-normal.png` |
| M1 | Média | `app/views/sessions/new.html.erb:4-6` | O login não tem rótulo visível, só placeholder. A senha é muito mais larga que o e-mail: o `maxlength: 72` vira largura intrínseca do campo. Campos e botão ficam colados, separados só por `<br>`. | `login-1440-normal.png`, `login-390-normal.png` |
| M2 | Média | `app/helpers/cards_helper.rb:10`; `app/views/cards/_search_form.html.erb:18` | No catálogo, o checkbox e o texto da opção quebram em linhas diferentes (ex.: caixa no fim de uma linha, "Innocent" no começo da seguinte). Isso deixa ambíguo a que opção cada caixa pertence, e o mesmo vale para "Expressão regular". O `<label>` inline não impede a quebra interna. | `catalogo-1440-normal.png`, `catalogo-390-foco.png`, `catalogo-320-normal.png` |
| M3 | Média | `app/views/twda_decks/index.html.erb:15-30` | No filtro da TWDA, rótulo e campo também se separam na quebra. "Evento" e "Jogador" ficam no fim de uma linha, com o campo na seguinte, ao lado de outro rótulo. "Carta" e "(nome)" se partem em 1440. | `twda-1440-normal.png`, `twda-390-foco.png`, `twda-320-normal.png` |
| M4 | Média | `public/404.html:126-132,201` | A sobreposição de "Not Found" sobre os dígitos "404" vem do SVG padrão do Rails. O problema está no par de preenchimento introduzido pelo tema escuro: `#f4f4f6` (`#error-description`) sobre `#ff5a1f` (`#error-id`) dá contraste de **2,84:1**. É texto grande e em negrito, mas ainda fica abaixo do mínimo de 3:1, e a legibilidade sobre os dígitos é ruim. A página não tem nenhum elemento focável (sem link de volta), então o estado "foco" é idêntico ao normal. O texto está em inglês, com `lang="en"` (herdado do Rails). | `erro-1440-normal.png`, `erro-390-normal.png`, `erro-1440-foco.png` |
| M5 | Média | `app/assets/stylesheets/controls.css:72-74` | O hover do botão secundário (`#1c1c1f` → `#242428`) é quase imperceptível: na captura não dá para distinguir o botão em hover dos outros. O hover da borda do campo (`#6d6d71` → `#8a8a93`, `controls.css:22-25`) também é sutil. | `deck-1440-hover-botao-alterar.png`, `login-1440-hover-campo-email.png` |
| B1 | Baixa | `app/views/collections/show.html.erb:2`; `app/views/decks/show.html.erb:10-14` | Links de ação vizinhos sem separador nem espaço ("Importar CSV Exportar CSV", "Exportar texto Comparar com minha coleção Editar Importar texto"). O anel de foco encosta no link vizinho. | `colecao-1440-foco.png`, `deck-1440-foco.png` |
| B2 | Baixa | `app/views/cards/_search_form.html.erb:55-57` (selects múltiplos) | Os rótulos "Seita", "Expansão", "Precon" e "Artista" se alinham à base dos selects múltiplos, não ao topo. | `catalogo-1440-normal.png` |
| B3 | Baixa | `app/assets/stylesheets/base.css:50-53`; `app/views/deck_suggestions/show.html.erb:45,99-110` | A explicação do estilo e o detalhe da afinidade usam `<small>` (12px, `--text-secondary`), o que é denso para a quantidade de texto da coluna "Afinidade". | `sugestoes-1440-normal.png` |
| B4 | Baixa | `app/views/cards/_printings.html.erb:20-22` | Na linha de impressão da carta, o texto das células fica no topo e o formulário da coluna "Coleção" fica centrado mais abaixo. | `carta-1440-normal.png` |
| B5 | Baixa | `app/assets/stylesheets/base.css` (nav do topo) | Em 320px, a navegação principal ocupa 3 linhas (~130px) antes do conteúdo. O reflow funciona, mas consome bastante altura. | `catalogo-320-normal.png`, `carta-320-normal.png` |

Observação fora do escopo de UI: na TWDA aparece texto com codificação quebrada no dado importado ("S.O.S.: Â¡Anarquistas en el parlamento!", `twda-1440-normal.png`). É problema de dado, não de estilo.

Pontos verificados sem achado:

- **Foco:** em todas as telas com elemento focável, o foco por teclado mostra contorno de 2px `--accent-primary` com offset de 2px. Campos e select também ganham o anel decorativo `--accent-subtle`.
- **Navegação:** a aba atual da navegação fica marcada.
- **`forced-colors`:** o foco usa a cor de sistema e as bordas dos controles continuam visíveis.

### Done when (T12)

- [x] `validation.md` lista cada captura por tela × largura × estado, com o banco usado (DSY-60): tabelas acima.
- [x] Evidência de `current_database()`, da guarda antes de qualquer escrita e antes das capturas, do `DATABASE_URL` inline do servidor e do `dropdb`; nenhuma conexão a `vtes_development` (DSY-61): bloco Evidence. Não houve `schema:load`, porque P1 usa clone.
- [x] DSY-62: os caminhos não foram necessários (P1, clone). DSY-60 não ficou pendente.
- [x] Em 320px, só tabela transborda, e só dentro de `main` (DSY-27). O nome longo quebra na célula (DSY-28).
- [x] Gate Docs: ver o commit da T12 em `tasks.md`.

**PARTIAL / limites:**

- **Motor de captura.** As capturas são do Chromium headless. Firefox e Safari não foram capturados.
- **`forced-colors`.** A emulação do Chrome usa a paleta clara padrão, não um tema real de alto contraste do Windows.
- **Deck em 390 e 320.** As páginas inteiras ficam cortadas em 16.000 px. O frame de sugestões tem captura própria só em 1440 e 390; em 320 ele não foi capturado.
- **Sem cobertura.** DSY-25 (alvo 24×24) e zoom de 400% seguem sem captura, por risco aceito na matriz.
- **Script de captura.** Fica no scratchpad da sessão e não é versionado.

---

## T13: revisão de acabamento (impeccable-finish-reviewer)

**Data:** 2026-12-13
**Quem:** Designer (claude-opus-5-5) aplicou as correções. O `impeccable-finish-reviewer` rodou como subagente novo, sem histórico, só leitura, e deu os dois veredictos. Não houve passe local no lugar do revisor.
**Pacote do revisor:** pedido, Q0–Q9 (`context.md`), direction contract (`.impeccable/surfaces/app-views-layouts-application-html-erb.md`), T11 (detector sem achados), capturas da T12, os 11 achados do Validador, `craft-floor.md` e as duas pendências conhecidas (corpo das estáticas, contraste do 404).
**Commit do lote:** `0f02290` `fix(design-system): aplicar as correções da revisão de acabamento`, sobre `8c009b6`.

### Disposições

| Rodada | Disposição | Resumo do revisor |
| --- | --- | --- |
| 1 (capturas da T12) | **fix** | Confirmou como materiais A1, M1–M5, a tipografia das estáticas e B1 (leve). B2, B4 e B5 são menores. B3 não é defeito. Achado novo N1 |
| 2 (recapturas, 1ª versão do lote) | **fix** | A1 parcial: faltava sinal de rolagem nas tabelas de dados. Regressão R1: deck a 390/320 com o `main` deslocado 16px. B1 com recuo na linha quebrada |
| 3 (recapturas finais) | **ship** | A1, R1 e B1 resolvidos. O ship cobre os achados pontuados, não a superfície inteira |

As rodadas 2 e 3 são a correção dentro do orçamento de duas rodadas da T13.

### Veredito por achado (revisor, rodada final)

| ID | Veredito | Correção e evidência |
| --- | --- | --- |
| A1 | resolvido | Até 40rem, a última coluna de tabela com formulário fica `position: sticky` na borda direita, com fio `--border-strong` (`app/assets/stylesheets/base.css:224-231`). O `main` ganha sombra de rolagem (`base.css:203-212`). Células apertam o recuo (`base.css:219-222`). Formulários em célula ficam lado a lado e a quantidade tem 5rem (`controls.css:27-36`). A tabela segue sem wrapper e sem mudar `display` (DSY-13). Prova em 390 e 320: `.impeccable/review/t13/deck-390-normal.png`, `deck-320-normal.png`, `carta-390-normal.png`, `carta-320-normal.png`, `colecao-390-normal.png`, `colecao-320-normal.png` (ver medição abaixo) |
| M1 | resolvido | Rótulos visíveis com as strings pt-BR existentes (`app/views/sessions/new.html.erb:4,6`; placeholders mantidos). E-mail e senha com 20rem (`controls.css:22-25`). Respiro antes de rótulo e envio (`controls.css:57-61`). `t13/login-1440-normal.png` |
| M2 | resolvido | `label:has(> :is(input, select))` em `inline-flex` (`controls.css:43-55`). `t13/catalogo-1440-normal.png` |
| M3 | resolvido | Campos da TWDA e do catálogo (termo, escopo, edição, status) aninhados no próprio `label`, com `for`/`id` mantidos (`app/views/twda_decks/index.html.erb:15-54`, `app/views/cards/_search_form.html.erb:14-21,59-66`). `t13/twda-1440-normal.png`, `t13/twda-390-foco.png` |
| M4 | resolvido | Halo escuro no `#error-description`: `paint-order: stroke`, traço `--bg-canvas` de 6px (`public/404.html:130-137` e o mesmo bloco nas outras 4 páginas). O texto branco fica cercado de `#0d0d0e`. O fora do `<style>` está igual ao de `main` nas 5 (`diff` com `<style>…</style>` removido: 5/5 idênticos). `t13/erro-1440-normal.png` |
| Tipografia das estáticas | resolvido | Corpo em `--text-base` nas 5 páginas (`public/404.html:97`, idem nas outras 4), igual ao app (DSY-30) |
| M5 | resolvido | O hover do botão secundário ganha a borda `--text-secondary` (`controls.css:113-117`). O hover dos campos troca `--text-muted` por `--text-secondary` (`controls.css:63-67`). Computado: `rgb(109,109,113)` → `rgb(161,161,170)`. `t13/deck-1440-hover-botao-alterar.png` |
| B1 | resolvido | `main p > a:has(+ a) { margin-inline-end: var(--space-3) }` (`base.css:66-69`). `t13/deck-390-foco.png` |
| B2 | resolvido | `select[multiple] { vertical-align: top }` (`controls.css:38-41`). `t13/catalogo-1440-normal.png` |
| B3 | não se aplica | O revisor não o considera defeito: `small` em `#a1a1aa` dá cerca de 7,6:1, e a densidade combina com a bancada. Sem mudança |
| B4 | não resolvido (menor, aceito) | Mudar o alinhamento de toda `td` afetaria todas as tabelas, e `design.md:119` fixa `vertical-align: top` |
| B5 | parcial (menor, aceito) | A nav aperta recuo e espaço até 40rem (`base.css:214-217`), mas segue com 3 linhas em 320px: o texto dos 5 links não cabe em 2 linhas de 288px |
| N1 (novo) | não resolvido (decisão do usuário) | Em `/cards/:id`, `/decks/:id` e `/decks/:id/suggestions` nenhum item da nav fica marcado, porque `current_page?` só casa a rota exata (`app/helpers/application_helper.rb:4`). A correção é em Ruby, fora do escopo CSS/markup da T13. Possível caminho: `aria-current="true"` para a seção |
| R1 (regressão da rodada 2) | resolvido | Medido: numa carga limpa de `/decks/1` a 390, com rolagem natural que carrega os dois frames lazy, o `main.scrollLeft` dá 0. O deslocamento de 16px vinha do `scrollIntoView()` do script de captura, não do CSS. O script foi corrigido e as recapturas registram `mainScrollLeft` 0 em toda entrada de 390/320 |

Residual menor que o revisor apontou: as linhas de sugestões seguem altas (cerca de 250–269px), por causa do texto longo da Afinidade.

### Prova do A1 em 390 e 320 (recaptura final, `Runtime.evaluate`)

| Captura | `main.scrollLeft` | `documentElement.scrollWidth` | Última coluna (esq.–dir.) | Visível | Altura da linha |
| --- | --- | --- | --- | --- | --- |
| `deck-390-normal.png` (Cripta) | 0 | 390 | Ações 280–390 | sim (sticky) | 137 |
| `deck-320-normal.png` (Cripta) | 0 | 320 | Ações 210–320 | sim (sticky) | 137 |
| `carta-390-normal.png` | 0 | 390 | Coleção 174–390 | sim (sticky) | 198 |
| `carta-320-normal.png` | 0 | 320 | Coleção 104–320 | sim (sticky) | 198 |
| `colecao-390-normal.png` | 0 | 390 | Ações 280–390 | sim (sticky) | 78 |
| `colecao-320-normal.png` | 0 | 320 | Ações 210–320 | sim (sticky) | 78 |
| `sugestoes-390/320-normal.png` | 0 | 390 / 320 | Afinidade 484–566 | não (dado; sombra de rolagem) | 269 |
| `twda-390/320-normal.png` | 0 | 390 / 320 | Arquétipo 442–527 | não (dado; sombra de rolagem) | 80 |

- **DSY-27 se mantém:** `nonTableOverflowInMain` vazio nas 8 telas a 320, `pageScrollsX` falso e `docScrollWidth` igual à janela.
- **Foco não encoberto (WCAG 2.4.11):** Tab real a 390 e 320 até o link da carta (deck: 119–185; coleção: 24–90) e até a quantidade (deck: 288–368 a 390, 218–298 a 320). Nada fica sob a coluna fixada (esq. 280 a 390, 210 a 320).
- **Em 1440:** as linhas do deck caem de 97 para 57px, com Alterar e Remover na mesma linha.

### Recapturas

Todas as 48 capturas da tabela da T12, mais as 2 de hover, ficam em `.impeccable/review/t13/`, com os mesmos nomes (fora do git). As capturas da T12 em `.impeccable/review/*.png` não foram sobrescritas.

As recapturas valem para a árvore de `0f02290`. Foram feitas com o mesmo método da T12: Chrome headless local por CDP, sem download, `deviceScaleFactor: 1`, foco por Tab real, hover com `blur()` antes.

Única mudança no script: os frames lazy do deck são carregados por `window.scrollTo`, e o `main.scrollLeft` é zerado. O motivo é o R1.

### Pendências registradas (sem mudança de código)

- **404 em inglês (`lang="en"`, "Not Found", parágrafo).** Fica fora do escopo. A T10 e DSY-30 exigem texto e `lang` intactos, e "Not Found" é um `<path>` do SVG padrão do Rails, não texto: traduzi-lo exige desenhar outra geometria. A página também não tem link de volta (sem elemento focável). Pede decisão do usuário numa demanda própria.
- **"Cancelar" da importação da coleção em vermelho.** É decisão de design mantida. O seletor destrutivo pinta de `--danger` todo `button_to` com `method: :delete`, e cancelar descarta o rascunho (`design.md:151`, `design.md:329`). Não muda.
- **`passwords/new` e `passwords/edit`** seguem só com placeholder, o mesmo padrão do M1. Não foram capturados nem apontados como achado, então ficam fora deste lote.
- **Formulários da TWDA em 1440** quebram em coluna estreita, porque `p { max-width: 72ch }` da base vale também para os `p` de formulário. É o comportamento anterior, agora sem rótulo separado do campo.

### Banco descartável e servidor (DSY-61)

```text
$ date -Is
2026-12-13T22:37:40-03:00
$ psql -d postgres -Atc "select … from pg_stat_activity where datname like 'vtes%'"
(0 linhas)
$ createdb -T vtes_development vtes_design_review
EXIT=0
$ psql -d vtes_design_review -Atc 'select current_database()'
vtes_design_review
$ env DATABASE_URL=postgres:///vtes_design_review … bin/rails runner <scratchpad>/seed.rb   # começa com abort unless current_database == "vtes_design_review"
vtes_design_review
user=1 deck=1 deck_cards=79 collection_items=16 twda=2k6munduko
$ env DATABASE_URL=postgres:///vtes_design_review … bin/rails server -p 3457 -b 127.0.0.1 -P <scratchpad>/server-t13.pid
# guarda antes das recapturas
vtes_design_review
```

```text
# ao fim (23:01:26): servidor 143481 (puma tcp://127.0.0.1:3457) parado com SIGTERM
$ psql -d postgres -Atc "select … from pg_stat_activity where datname like 'vtes%'"
(0 linhas)
# remoção (23:01:29): 0 conexões em vtes_design_review; nome conferido
$ dropdb vtes_design_review
EXIT=0
$ psql … "select datname from pg_database where datname like 'vtes%' and datname not like 'vtes_test%'"
vtes_development
```

Nenhum comando Rails rodou contra o clone sem `DATABASE_URL=postgres:///vtes_design_review` inline. Nenhuma conexão foi aberta em `vtes_development`, fora o `createdb -T` que o usa como modelo. O servidor do outro terminal (`term_63547270`, pid 120848, porta 3000) não foi tocado.

### Gates

- `Gate: T13 | base 8c009b6 | required N2 | executed N2` (Full), na árvore final do lote: 956 runs, 6387 assertions, 0 failures, 0 errors, 0 skips, EXIT=0. A 1ª versão do lote também deu 956/0/0/0, EXIT=0.
- `Gate: T13 | base 8c009b6 | required N3 | executed N3` (`bin/ci` com `RAILS_ENV=test`), na árvore final: todas as 8 etapas verdes, incluindo `bin/bundler-audit` e `importmap audit`. 956 runs, 0 failures, EXIT=0. A árvore (`git status --short`) ficou igual antes e depois. A 1ª versão do lote também deu EXIT=0.
- Scripts: `style[=:]` 0, `outline` 0, `font-size` px 0. Dependências contra `44fabd3`: 0.
- Seleção manual (sem `bin/testes-afetados`): views e `public/` levam à suíte inteira.
- Nenhum teste foi alterado.

**Não coberto:** Firefox e Safari, tema real de alto contraste do Windows, zoom de 400%, alvo 24×24 (risco aceito na matriz) e a captura do frame de sugestões a 320.

## Adendo T13b: correções extras autorizadas pelo usuário

Ficam fora do plano original e não criam requisito novo. O veredito da T13, incluindo a linha N1, fica como registrado acima.

| Item | Correção e evidência |
| --- | --- |
| N1 | `main_nav_link` (`app/helpers/application_helper.rb:4-9`) dá `aria-current="page"` na página exata e `aria-current="true"` à seção quando `request.path` começa com `<link>/`. A raiz fica excluída. O destaque de 2px e o `forced-colors` cobrem os dois valores (`app/assets/stylesheets/components.css:39,47`). Teste: `/cards/:id` marca Catálogo, `/decks/:id` e `/decks/:id/suggestions` marcam Decks, cada uma com exatamente 1 item marcado. `/account` não marca nada (`test/integration/design_system_markup_test.rb:60-84`). O teste anterior "subpágina não marca nada" foi substituído porque afirmava o oposto da correção autorizada. Commit `7e6953d` |
| Senhas | `passwords/new` e `passwords/edit` ganham `form.label` com as strings pt-BR existentes, no padrão do login (M1). for/id e placeholders foram mantidos (`app/views/passwords/new.html.erb:4`, `app/views/passwords/edit.html.erb:4,6`). Teste: `test/integration/design_system_markup_test.rb:366-379`. Commit `17f9c41` |

### Gates (T13b)

- Recortes por commit, com seleção manual. São subconjuntos, não um N2 Full por commit. Em `7e6953d` rodaram `test/controllers` + `test/integration`: 349 runs, 3385 assertions, 0 failures, 0 errors, 0 skips, EXIT=0. Em `17f9c41` rodaram `passwords_controller_test`, `passwords_mailer_test` e `design_system_markup_test`: 34 runs, 0 failures, EXIT=0. `7e6953d` nunca rodou a suíte inteira isolado.
- `Gate: T13b | base 68ad373 | required N2 (Full) | executed N2 (Full)` na árvore final `17f9c41`, pela etapa `Tests: Rails` do `bin/ci` abaixo.
- `Gate: T13b | base 68ad373 | required N3 | executed N3`. `bin/ci` rodou em `17f9c41` com `RAILS_ENV=test PARALLEL_WORKERS=2` sob `flock /tmp/vtes-test-db.lock`: as 7 etapas ficaram verdes, com 958 runs, 6411 assertions, 0 failures, 0 errors, 0 skips, EXIT=0. A árvore ficou igual antes e depois.

**Não coberto:** não houve conferência no navegador do destaque `aria-current="true"` nem dos novos rótulos. A cobertura é só de markup e CSS por inspeção.

---

## Validation: design-system — PASS (Veredito final, Verifier independente)

**Result**: PASS. O gate N3 rodou no nível exigido. Todo DSY tem evidência `file:line`. O sensor matou 3/3 mutantes. Ficam gaps baixos de registro (G1–G2) e riscos aceitos (abaixo).

- **Data:** 2026-12-14
- **Verifier:** claude-opus-5-5, subagente novo. Não implementou nada do design system (author ≠ verifier). O uso deste modelo foi um desvio autorizado só nesta demanda.
- **Diff range:** `main...HEAD` = `4e6b00f...af29d3b` (24 commits, 50 arquivos, +4626/−364). A merge-base é igual a `main`: o ff-only é possível.
- **Árvore:** `af29d3b960bf70b86d246f9f03efd503e2aa62d5`, `git status --short` vazio antes e depois do gate e do sensor.

### Gate N3 (dimensionar-gate-de-testes)

```text
Gate: merge design-system | base main 4e6b00f | nível exigido N3 | executado N3 (sem modo dual)
cmd: flock /tmp/vtes-test-db.lock env PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PARALLEL_WORKERS=2 bin/ci
02:42:28 → 02:43:01 (-03:00). Ruby 4.0.10 (.ruby-version), Node v24.22.3
Setup ✅ | Style: Ruby ✅ | Gem audit ✅ | Importmap audit ✅ | Brakeman ✅ | Tests: Rails ✅ | Tests: Seeds ✅
958 runs, 6411 assertions, 0 failures, 0 errors, 0 skips
Continuous Integration passed in 28.52s — EXIT=0
```

- **Seleção:** manual (o projeto não tem `bin/testes-afetados`). Views, layout, helper, CSS e `public/` levam à suíte inteira, e o merge exige N3.
- **Contagem de testes:** 926 em `main`. A conta parte de `tasks.md:305`: base de 933 runs em `44fabd3`, das quais 7 eram de `design_tokens_contrast_test.rb` (`git show 44fabd3:` → 7 `test`), e 933 − 7 = 926. Ela bate com 958 − 32 (os 32 são as runs dos dois arquivos novos, a baseline do sensor). O delta é de +32 runs, e nenhum teste foi removido.
- **Não coberto pelo gate:** nada em navegador (AD-014). A aparência depende da verificação manual (DSY-60).

### Integridade (Test Contract, dependências, bancos, git)

| Checagem | Evidência | Resultado |
| --- | --- | --- |
| `git diff main -- test/controllers test/helpers` | saída vazia; `git diff --numstat main...HEAD -- test/` = `380 0 design_system_markup_test.rb`, `176 0 design_tokens_contrast_test.rb` (0 deleções) | ✅ Test Contract intacto (`spec.md:227-242`) |
| Teste substituído dentro do branch | só `7e6953d` tem deleções em `test/` (2 linhas). O teste "a subpage of a nav link marks no main nav link as current" virou `test/integration/design_system_markup_test.rb:60` (seção com `aria-current=true`) e `:78` (`/account` sem marca, com a mesma asserção `count 0`). Bate com o adendo T13b (`tasks.md:592`) | ✅ sem enfraquecimento |
| Dependências | `git log main..HEAD -- Gemfile Gemfile.lock` → só `44fabd3`. Nenhum `package*`, `importmap`, `vendor` ou `db/` no diff | ✅ (DSY-03: nenhuma gem nova; `image_processing` 1.2→2.0, sem uso de variants em `app/` ou `config/`) |
| PNG fora do git | o diff não tem nenhum `*.png`. `.gitignore` ignora `/.impeccable/**/*.png`. O único PNG versionado é `public/icon.png`, que já existia em `main` | ✅ |
| `vtes_development` intocado | `schema_migrations` `max=20261130121000, count=18` igual antes (02:42:28) e depois. A única conexão vista foi o pid 211956, com `SELECT printing_segments`, ainda ativa depois do fim do CI. O `ss -xp` liga o socket peer 1994771 ao `ruby` pid 120848, o puma `tcp://localhost:3000` do terminal `term_63547270`, que não foi tocado. Nenhum comando deste Verifier usou `vtes_development` | ✅ |
| ADs 017–021 | `.specs/STATE.md:73,77,81,85,89`, em sequência. O `git diff --numstat main...HEAD -- .specs/STATE.md` dá `21 0`: nenhuma AD anterior mudou (AD-014 segue em `STATE.md:61`). Handoff em `STATE.md:95`, sem push, MR ou merge registrado | ✅ |
| Validadores | `validate_spec.py --strict`: 0 erros, 0 avisos. `validate_tasks.py --strict`: 0 erros, 0 avisos | ✅ |

### Discrimination sensor

Rodou num scratch `git worktree add --detach <scratchpad>/sensor HEAD`. Cada mutante usou os dois arquivos de teste da feature sob o mesmo `flock`, `RAILS_ENV=test` e `PARALLEL_WORKERS=2`, e foi revertido com `git checkout -- .` (porcelain 0) antes do próximo. Depois veio o `git worktree remove --force`. O `git worktree list` voltou a mostrar só `main` e este branch, e o porcelain da árvore real ficou igual à baseline (0).

| # | Mutação | Arquivo:linha | Testes que falharam | Morto? |
| --- | --- | --- | --- | --- |
| 0 | baseline | — | 32 runs, 0 failures, EXIT=0 | — |
| 1 | `--text-muted: #8a8a93` → `#71717a` (o Independent Test do spec) | `app/assets/stylesheets/tokens.css:27` | 3 failures: `design_tokens_contrast_test.rb:76` (DSY-01), `:106` (DSY-05), `:163` (paridade DSY-30) | ✅ |
| 2 | `main_nav_link` sem o ramo `"true"` da seção | `app/helpers/application_helper.rb:6` | 1 failure: `design_system_markup_test.rb:60` (T13b/N1) | ✅ |
| 3 | `<html lang="pt-BR">` → `lang="en"` | `app/views/layouts/application.html.erb:2` | 1 failure: `design_system_markup_test.rb:27` (DSY-10) | ✅ |

**Sensor depth**: lightweight (não é caminho P0). **Resultado do sensor:** 3/3 mortos.

### Cobertura por requisito (evidence-or-zero)

"Teste" é asserção Minitest. "Regra" é presença no CSS. A cascata renderizada só aparece na verificação manual (T12/T13), porque os testes de integração não aplicam CSS (AD-014).

| DSY | Saída definida pelo spec | Evidência `file:line` | Resultado |
| --- | --- | --- | --- |
| DSY-01 | tokens com os valores da Contrast Matrix | teste `test/integration/design_tokens_contrast_test.rb:76`; `app/assets/stylesheets/tokens.css:17,27-33` | ✅ (mutante 1 morto) |
| DSY-02 | escalas de espaço, raio, duração e fontes | teste `design_tokens_contrast_test.rb:82` | ✅ |
| DSY-03 | `stylesheet_link_tag :app`, sem gem nova | teste `design_system_markup_test.rb:115`; `app/assets/stylesheets/application.css:14`; dependências só em `44fabd3` | ✅ |
| DSY-04 | fontes em rem, corpo 0,875rem e piso 0,6875rem | teste `design_tokens_contrast_test.rb:95` | ✅ |
| DSY-05 | pares obrigatórios ≥ mínimo, em `tokens.css` e em cada `public/*.html` | teste `design_tokens_contrast_test.rb:106,149` (e `:122` rejeita os valores do documento) | ✅ (mutante 1 morto) |
| DSY-10 | `html lang="pt-BR"` | teste `design_system_markup_test.rb:27`; `app/views/layouts/application.html.erb:2` | ✅ (mutante 3 morto) |
| DSY-11 | `color-scheme: dark`, fundo, texto e pilha sans | regra `app/assets/stylesheets/base.css:4,9-14`; capturas T12 | ✅ regra + manual (sem teste: AD-014) |
| DSY-12 | hierarquia de h1–h3, p, a, code (mono), dl, ul, fieldset e details | regra `base.css:22-32,71,81,108,112` | ✅ regra + manual (AD-014) |
| DSY-13 | th micro-label `--text-muted`, divisores e tabular-nums, sem wrapper | regra `base.css:123-147`. Sem wrapper: testes de controller intactos e verdes (`spec.md:235`) | ✅ |
| DSY-14 | campos com `--bg-surface-elevated`, ≥40px e borda `--border-control` | regra `app/assets/stylesheets/controls.css:3-15` | ✅ regra + manual (AD-014) |
| DSY-15 | checkbox nativo com `accent-color` | regra `controls.css:88`. Checkbox nativo: `test/controllers/deck_suggestions_controller_test.rb:106` e `test/controllers/cards_controller_test.rb:189` (`input[type=checkbox][…][checked]`), sem diff e verdes | ✅ |
| DSY-16 | no máximo um `.button--primary` por página; nenhum sem formulário principal | teste `design_system_markup_test.rb:313,326,336`; regra `controls.css:125` | ✅ |
| DSY-17 | `:focus-visible` 2px `--accent-primary`, offset 2px, e `forced-colors` | regra `base.css:235-243`; foco por Tab real nas capturas T12 (`validation.md:152`) | ✅ regra + manual |
| DSY-18 | sem `outline: none` | `grep -rnE 'outline:\s*(none\|0)' app/ public/` → 0 ocorrências | ✅ |
| DSY-19 | `nav` filho de `body`, 56px, VTES primeiro | teste `design_system_markup_test.rb:36`; regra `base.css:166-175` | ✅ |
| DSY-20 | `aria-current` na página atual e na aba (mais a seção do T13b); destaque que não depende só de cor | teste `design_system_markup_test.rb:49,60,78,216`; `app/helpers/application_helper.rb:4-9`; regra `components.css:39-48` | ✅ (mutante 2 morto) |
| DSY-21 | `main#conteudo` e atalho como primeiro focável | teste `design_system_markup_test.rb:86`; `application.html.erb:27,35`; regra `base.css:150-161` | ✅ |
| DSY-22 | flash `div.flash--alert`/`--notice` com o texto exato e sem `style` | teste `design_system_markup_test.rb:97,106`; `application.html.erb:36-37` | ✅ |
| DSY-23 | nenhum `color:red` inline; classe `.error` | teste `design_system_markup_test.rb:289,299`; regra `components.css:24`; `grep style= app/views` → 0 | ✅ |
| DSY-24 | selo "⚠" inalterado, `--warning`, foco DSY-17 | regra `components.css:28-33`. Glifo e atributos: `test/helpers/decks_helper_test.rb:19-20,40` (`assert_equal [ "⚠", text, text, "0" ]`), sem diff e verde | ✅ |
| DSY-25 | alvos ≥ 24×24 | regra `components.css:32-33`, `base.css:114` | ⚠️ só regra. Sem captura: risco aceito (`coverage-matrix.md:84`) |
| DSY-26 | `prefers-reduced-motion` zera as transições | regra `base.css:246-253`; medida emulada 68→0 (`validation.md:130`) | ⚠️ regra + medida. Sem teste: risco aceito (`coverage-matrix.md:84`) |
| DSY-27 | em 320px só a tabela rola, dentro de `main` | regra `base.css:146,196-200`; medida T13 (`validation.md:225`) | ✅ manual. Zoom de 400% só por equivalência |
| DSY-28 | textos, rotas e ordem preservados; texto novo só de `pt-BR.yml` | testes de controller e helper sem diff contra `main`, todos verdes (958/0); chaves novas em `config/locales/pt-BR.yml:13-14` e nos `*_label` | ✅ (ver G2: a rastreabilidade diz Pending) |
| DSY-29 | 7 `nav` com `aria-label` distinto vindo do locale | teste `design_system_markup_test.rb:36,157,164,172,182,192,205` | ✅ |
| DSY-30 | 5 `public/*.html` com tokens e base, texto intacto | teste `design_system_markup_test.rb:354`, `design_tokens_contrast_test.rb:149,163` | ✅ |
| DSY-60 | capturas por tela × largura × estado | `validation.md:69-130` (T12) e `:229-235` (T13) | ✅ (só Chrome headless) |
| DSY-61 | só sobre `vtes_design_review` | `validation.md:22-67,244-274` | ✅ |
| DSY-62 | caminhos de dados ou pendência | `validation.md:18` (P1: clone, caminhos dispensados) | ✅ |

**Status**: 29/29 com evidência. 27 ficam ✅. DSY-25 e DSY-26 ficam ⚠️ por risco aceito pelo usuário, sem gap de precisão do spec. Os edge cases do spec têm evidência: nome longo (DSY-28, `base.css:146`, T12 `validation.md:161`), tabela larga (DSY-27), `forced-colors` (`base.css:240-243`, `components.css:46-48`, captura T12) e página sem formulário principal (`design_system_markup_test.rb:313`).

### Tarefas

"Herdada" quer dizer que vale a linha de Evidence do implementador. "Rechecada" quer dizer que este Verifier conferiu de novo.

| Tarefa | Commit(s) | Evidência dos "Done when" | Status |
| --- | --- | --- | --- |
| T1 | `56359d0` | `tasks.md:112-123` (herdada) | ✅ |
| T2 | `47d89a8` | `tasks.md:142-154` (herdada); rechecada pelo sensor (mutante 1) | ✅ |
| T3 | `f714d1a` | `tasks.md:178-196` (herdada) | ✅ |
| T4 | `8277462` | `tasks.md:219-227` (herdada) | ✅ |
| T5 | `34df4d7` (+ deps `44fabd3`) | `tasks.md:250-259` (herdada) | ✅ |
| T6 | `f5513ad` | `tasks.md:291-305` (herdada); rechecada pelo sensor (mutante 3) | ✅ |
| T7 | `b6664e1` | `tasks.md:329-337` (herdada) | ✅ |
| T8 | `2177e5c` | `tasks.md:361-367` (herdada); `grep style= app/views` = 0 rechecado | ✅ |
| T9 | `f15f9ae` | `tasks.md:391-397` (herdada) | ✅ |
| T10 | `a96634d` | `tasks.md:429-437` (herdada) | ✅ |
| T11 | `76d9f8f` | `tasks.md:468-475` (herdada) | ✅ |
| T12 | `6be086c` (+ status `8c009b6`) | `tasks.md:538-546`, `validation.md:156-170` (herdada) | ✅ |
| T13 | `0f02290`, `ca202c3` | `tasks.md:578-584` (herdada) | ✅ |
| T13b | `7e6953d`, `17f9c41`, `f7564d8` | `tasks.md:591-594`, `validation.md:286-301`; rechecada (diff de testes, mutante 2, N3) | ✅ |
| T14 | `68ad373` | `tasks.md:613-621` (rechecada: `DESIGN.md:109` com a P3 aberta, de propósito, em `tasks.md:618-619`) | ✅ |
| T15 | `af29d3b` | sem linhas de Evidence; rechecada: `.specs/STATE.md:73-91` (AD-017..021), `STATE.md:95` (Handoff), `validate_state.py` EXIT=0. As caixas `tasks.md:651-653` seguem desmarcadas (G1) | ✅ no conteúdo |

### Qualidade do código

| Princípio | Status |
| --- | --- |
| Mínimo e cirúrgico: só CSS, views, um helper, locale, `public/` e docs; sem migration nem rota | ✅ |
| Sem scope creep: T13b autorizado e registrado (`tasks.md:591-594`) | ✅ |
| Segue os padrões: `@layer`, tokens únicos, textos do locale (AD-007) | ✅ |
| Spec-anchored: as asserções verificam a saída do spec (valor de token, contagem de `aria-current`, `lang`) | ✅ |
| Todo teste novo tem um DSY ou o T13b no nome | ✅ |
| Diretrizes: `CLAUDE.md` global, `dimensionar-gate-de-testes` e AD-007/AD-014 | ✅ |

### Gaps (ranqueados; nenhum bloqueia)

1. **G1 (baixo, registro):** as três caixas de "Done when" da T15 (`tasks.md:651-653`) seguem `[ ]`, mas o conteúdo está entregue (`STATE.md:73-91,95`) e os validadores passam. Ação para o Orquestrador: marcar e citar a evidência. O Verifier não edita artefatos do implementador.
2. **G2 (baixo, registro):** `spec.md:273` ainda dá DSY-28 como Pending, e `spec.md:282` ainda diz "0 mapeados". A evidência acima sustenta DSY-28. Ação: atualizar a rastreabilidade na integração.

### Lacunas residuais e riscos aceitos

- **AD-014:** não há prova renderizada automatizada. Cor, tamanho, layout, foco e cascata só foram conferidos em capturas manuais (T12/T13). Os destaques `aria-current="true"` e os rótulos de senha do T13b não foram conferidos no navegador (`validation.md:301`).
- **Só Chrome headless:** Firefox, Safari e o alto contraste real do Windows não foram verificados. O `forced-colors` foi emulado.
- **404 em inglês:** `public/*.html` seguem com `lang="en"` e "Not Found" no SVG do Rails (`validation.md:239`). Isso pede uma demanda própria.
- **B3–B5 aceitos:** B3 não é defeito, B4 fica menor por `design.md:119` e B5 parcial (nav com 3 linhas em 320px) (`validation.md:204-206`).
- **P3 pendente do usuário:** a linguagem qualitativa do `DESIGN.md` (`DESIGN.md:109`) espera revisão no UAT.
- **DSY-25 e DSY-26:** sem captura, por risco aceito. Zoom de 400% fica coberto só por equivalência com 320px. O frame de sugestões não foi capturado em 320.
- **`image_processing` 2.x (`44fabd3`):** mudança de versão maior feita para o `bundler-audit`. O app não usa variants hoje, então o risco é baixo, mas a mudança fica fora do escopo visual.
- **Lessons:** nenhuma foi registrada. Os únicos sinais são de registro (G1–G2): não houve mutante sobrevivente, AC sem evidência nem gap de precisão do spec.

### Rastreabilidade

DSY-01..DSY-30 e DSY-60..62 passam de Implemented a **Verified**. DSY-28 sai de Pending, que estava desatualizado (G2). DSY-25 e DSY-26 ficam Verified com o risco aceito. O `spec.md` não foi editado nesta validação.

**Próximo passo:** fechar G1 e G2 (só docs), fazer o UAT do usuário (P3) e pedir a aprovação nomeada para o merge local `--ff-only` em `main`. Nada de push.
