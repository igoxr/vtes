# Design System Validation

Este arquivo ainda não traz o veredito final da feature. A seção abaixo registra a T12 (Phase 5, verificação visual). Quem a escreveu é o Validador independente, que não implementou nada do design system. O Verifier final acrescenta o veredito, o gate N3 e a cobertura depois da T13/T14.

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
