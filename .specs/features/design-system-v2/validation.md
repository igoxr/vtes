# Design System v2 Validation

## T9: verificação visual (DSV-11, DSV-12) e auditoria de fechamento parcial

**Result**: PARTIAL (T9; não é o veredito final da feature)

**Veredito da T9: PARTIAL.** O N3 passou (`bin/ci` EXIT=0, 989 runs). DSV-11 e DSV-12 têm evidência medida em navegador. O Test Contract e o backup da v1 estão íntegros e nenhuma dependência nova entrou. Dois critérios marcados como Implemented em `spec.md:132-133` não estão cumpridos por inteiro: DSV-07 (achado M1) e DSV-08 (achado M2). Eles não bloqueiam a T9, mas bloqueiam o fechamento da feature (T10 e Verificador final) enquanto o código não for corrigido ou o usuário não reescrever o critério. O sensor de discriminação não rodou aqui: ele cabe ao Verificador final, depois da T10. Esta seção não substitui aquela verificação.

**Data:** 2026-12-14
**Validador:** independente, `claude-opus-5-5`; não implementou nenhuma tarefa.
**Branch / HEAD sob teste:** `feature/design-system` @ `9c3b9c541d24ac6f9a509027f76c284b9d76cc41`, árvore limpa. A árvore e o SHA estavam iguais antes e depois do N3.
**Diff range:** `3733e29..9c3b9c5` (v2). Test Contract também em `main...HEAD`.
**Banco:** `vtes_t9_validacao_clone`, criado com `createdb -T vtes_development`. O template tinha 0 conexões ativas (`pg_stat_activity`). O `runner` gravou só no clone: usuário confirmado `validador`, deck `Deck de validação T9` com 48 cartas copiadas do primeiro deck TWDA e 25 itens de coleção. O script tem a guarda `abort unless current_database == "vtes_t9_validacao_clone"`. `vtes_development` terminou com 0 usuários, como antes. O clone foi removido com `dropdb` pelo nome exato, depois de conferir 0 conexões.
**Servidor:** Puma próprio em `127.0.0.1:3465` (`RAILS_ENV=development`, `DATABASE_URL=postgresql:///vtes_t9_validacao_clone`). Foi encerrado pelo PID do pidfile, depois de confirmar que esse PID era o dono da porta. O servidor da porta 3000 (outro terminal) não foi tocado.
**Navegador:** Google Chrome local 156 (`/usr/bin/google-chrome`, headless), conduzido pelo Playwright 1.63 que já estava no cache npx, com `PLAYWRIGHT_SKIP_BROWSER_DOWNLOAD=1`. Nada foi baixado. Os scripts ficaram no scratchpad, fora do git.
**Capturas:** 148 PNG em `.impeccable/review/t9/`, ignorados pelo git (`.gitignore:34`).

### Telas e larguras capturadas

| Tela | Rota | 1440 | 390 | 320 |
| ---- | ---- | ---- | --- | --- |
| Home anônima | `/` | normal, rolado, foco | idem | idem |
| Home autenticada | `/` (login real pelo formulário) | idem | idem | idem |
| Cripta | `/cards?kind=crypt` | idem | idem | idem |
| Biblioteca | `/cards?kind=library` | idem | idem | idem |
| TWDA (lista e deck) | `/twda`, `/twda/<external_id>` | idem | idem | idem |
| Deck | `/decks/1` | idem | idem | idem |
| Deck com sugestões | `/decks/1/suggestions` | idem | idem | idem |
| Coleção | `/collection` | idem | idem | idem |
| Login | `/session/new` | idem | idem | idem |
| Erro estático | `/404.html` | idem | idem | idem |

Arquivos: `<tela>-<largura>-{normal,rolado,foco}.png`. Também foram capturados: `hover-*-1440.png`, `{home,cripta,deck}-{1440,390}-{forced-colors,reduced-motion,contrast-more}[-foco].png`, `sidebar-1440-{aberta,recolhida}.png`, `sheet-{390,320}-{aberto,fechado}.png` e `skip-link-*-foco.png`.

### Medições (DSV-11, DSV-12)

| Verificação | Resultado | Evidência |
| ----------- | --------- | --------- |
| Rolagem horizontal da página | 0px nas 33 combinações tela × largura | `scrollWidth - clientWidth = 0` |
| Barra superior presa ao rolar | `position: sticky`; no meio da página, `top = 0` em todas as telas com layout | `app/assets/stylesheets/base.css:232-235`; `*-rolado.png` |
| Rodapé preso ao rolar | `position: sticky`; `bottom` igual à altura da viewport (900/844/640) em todas as telas; altura de 61px | `app/assets/stylesheets/base.css:265-268`; `*-rolado.png` |
| Foco não coberto (WCAG 2.4.11) | Tab real, até 150 paradas por tela e largura, com teste de acerto (`elementFromPoint` no centro e nos 4 cantos do foco): 0 focos cobertos pela barra ou pelo rodapé. O único acerto foi no canto arredondado do link de pular, que fica acima da barra (z-index 5 > 3), um falso positivo conferido em `skip-link-*-foco.png`. Shift+Tab a partir do rodapé, 60 paradas em cripta, deck, sugestões, coleção e TWDA × 3 larguras: 0 cobertos | `base.css:186-199` (link de pular), `base.css:233-235`, `:266-268` |
| Indicador de foco visível | Todo elemento focado tem `outline`; o atalho da home recebe o contorno no card | `app/assets/stylesheets/components.css:887-894`; `home-auth-1440-foco.png` |
| Sidebar em 1440 | Aberta com 240px → Menu → 0px, `aria-expanded=false`, `localStorage.sidebar=collapsed`; continua recolhida depois de recarregar; reabre com 240px e `expanded` | `app/javascript/controllers/sidebar_controller.js:30-40`; `sidebar-1440-{aberta,recolhida}.png` |
| Sheet em 390 e 320 | Enter no Menu: `aria-expanded=true`, `main` e rodapé `inert`, foco no link atual. 14 Tabs e 3 Shift+Tabs ficam no sheet. `Esc` fecha, tira o `inert` e devolve o foco ao Menu | `sidebar_controller.js:42-70`; `sheet-{390,320}-{aberto,fechado}.png` |
| `forced-colors: active` (emulado) | `body::before` (lavagem) e `::after` (marca-d'água) com `display: none`; controles com contorno do sistema, foco visível | `base.css:45`, `components.css:46,133,767,923`; `*-forced-colors*.png` |
| `prefers-contrast: more` | Lavagem e marca-d'água somem (`display: none`) | `base.css:45`; `*-contrast-more*.png` |
| `prefers-reduced-motion: reduce` | 0 transições acima de 10ms na amostra (atalhos, botões, sidebar, links); seta do atalho sem `transform` | `base.css:382`, `components.css:913-921` |
| Hover | Link da barra: `#cdbca5` → `#f3e8d4`. Link de carta na tabela: carmesim com sublinhado. Botão do kit: `#d60f35` → `#c40025`. Atalho da home: a seta anda 4px | `base.css:255-257`, `components.css:909-911`; `hover-*-1440.png` |
| Legibilidade na parte mais clara do fundo | Pixel mais claro da lavagem no canto superior esquerdo, fora do texto: `rgb(25,38,31)`. Contraste do primário 12,93, do secundário 8,47 e do mudo 4,70 (≥ 4,5). Confere com `design.md:21` (`#19271f`, mudo 4,65). Menor texto real medido sobre a lavagem: cabeçalhos de coluna mudos, 4,85 (deck e coleção a 1440). Títulos dos atalhos sobre a tinta do card: 7,67 (Cripta) e 7,35 (Biblioteca) | `test/integration/design_tokens_contrast_test.rb:201-218` cobre isso em teste; `login-{390,320}-normal.png`, `home-anon-1440-normal.png` |

Limitações da medição: as varreduras de Tab das telas longas (catálogo, deck, sugestões) pararam no teto de 150 paradas; a varredura reversa a partir do rodapé cobriu o fim dessas páginas. A medição automática de legibilidade por pixel máximo deu falsos positivos onde o card usa `background-image` (não detectado como opaco), por exemplo 3,15 nos atalhos. A amostragem direta dos pixels (`home-anon-1440-normal.png`) mostrou fundo `rgb(37,24,21)` e 7,67:1.

### Achados por severidade

**Alta:** nenhum.

**M1 (Média): DSV-07 cumprido só em parte. Bloqueia o fechamento do DSV-07 como Implemented; não bloqueia a T9.** O critério `spec.md:73` pede os cards "com a identidade de cor de cada lado e o gradiente diagonal entre eles". Cada atalho tem só o próprio degradê de borda, da cor clara para a escura do mesmo lado (`app/assets/stylesheets/components.css:854-862`: `linear-gradient(135deg, var(--crypt-light), var(--crypt-dark))` e o equivalente da biblioteca). Nenhum gradiente liga os dois cards (biblioteca → cripta). O único diagonal entre eles é a lavagem da página inteira (`base.css` `body::before`, DSV-16). O teste `test/controllers/home_controller_test.rb:26-27` só verifica `data-tone` e a seta, não o gradiente. Captura: `home-anon-1440-normal.png`. Saídas: (a) uma tarefa de correção que ligue os dois cards pelo `--gradient-brand`, por exemplo uma faixa ou borda contínua; ou (b) o usuário aceita a lavagem da página como o "gradiente entre eles" e o critério é reescrito. Até lá, o status deve sair de Implemented.

**M2 (Média): DSV-08 cumprido só em parte nas telas do escopo. Bloqueia o fechamento do DSV-08 como Implemented; não bloqueia a T9.** O escopo de `spec.md:79` é catálogo, TWDA, decks e coleção. O padrão que as telas migradas adotaram mantém `select` e `number_field` nativos e passa o envio por `ui_button_attributes` (por exemplo `app/views/collection_items/edit.html.erb:15-23`). Por isso, o que discrimina estar fora do kit é o envio sem `ui_button_attributes`/`data-slot="button"`. O kit não tem textarea (`spec.md:61`; `app/views/components/_input.html.erb:4` só renderiza `<input>`), então o `text_area` nativo segue o mesmo padrão dos `select`. A classe `.button--primary` sozinha não discrimina, porque o kit também a emite (`app/helpers/ui_helper.rb:17-20`). Telas do escopo ainda fora do kit:
- `app/views/deck_imports/new.html.erb:26`: `form.submit ... class: "button--primary"` sem o slot do kit.
- `app/views/deck_imports/preview.html.erb:66`: `form.submit ... class: "button--primary"` sem o slot.
- `app/views/deck_suggestions/show.html.erb:26` e `:37`: `submit_tag` nu.
- `app/views/cards/_deck_form.html.erb:24`: `form.submit t(".add"), class: "button--primary"` sem o slot.
- `app/views/cards/_printings.html.erb:47`: `form.submit t(".add")` nu.

O teste de DSV-08 (`test/integration/design_system_markup_test.rb:461`) cobre TWDA, decks, coleção e importação da coleção, mas não `deck_imports`, `deck_suggestions` nem `cards#show`. Por isso a lacuna passou pelo gate. Sem estes itens, o status do DSV-08 deve ser Partial, ou uma tarefa de correção (com teste) deve migrar os cinco pontos acima.

**B1 (Baixa): fora da letra do DSV-08, sem bloqueio.**
- `app/views/deck_comparisons/show.html.erb:3,12`: só um link e uma tabela, que não são componentes do kit. Não há controle fora do kit.
- `app/views/accounts/show.html.erb:1-7` e `app/views/style_profiles/show.html.erb:3-24`: só conteúdo (`dl`, `ul`, títulos), sem controles e sem `ui_card`.
- `app/views/sessions/new.html.erb:5-8` (login): campos e envio nativos com `.button--primary`; auth não está no escopo do DSV-08. Captura `login-320-foco.png`: legível, foco visível.

**B2 (Baixa): hover fraco no atalho da home.** No hover, o card só desloca a seta 4px (`components.css:909-911`); borda e fundo não mudam (medido: estilo computado do card igual antes e depois). Funciona, mas a resposta visual é pequena para o alvo inteiro do card. Captura `hover-home-card-1440.png`.

**B3 (Baixa, herdado da v1): coluna de ações presa a 320px.** Em deck e coleção, a coluna fixa de ações (`base.css:356-361`, commit v1 `0f02290`) deixa visíveis só 4 a 5 letras do nome da carta; o nome exige rolagem horizontal da tabela. Captura `deck-320-normal.png`.

**B5 (Baixa, documentação): o Gate Docs não fica verde.** `validate_spec.py --strict` sai com 1 porque não reconhece `.specs/features/design-system-v2/spec.md:120` ("- Open questions: nenhuma pendente.") como a linha de perguntas resolvidas; o validador espera `Open questions: none` dentro da seção de premissas. O aviso é anterior à T9 e o `spec.md` é da T10, então a T9 não o alterou. Por isso o item "Gate Docs verde" da T9 ficou aberto em `tasks.md`.

**B6 (Baixa, cobertura): o sheet aberto sob `forced-colors` não foi emulado.** As emulações rodaram em 1440 e 390 (home, cripta, deck), sempre com o sheet fechado, e nenhuma rodou em 320. Pelo código, o painel mantém a borda `border-inline-end: 1px solid` (`app/assets/stylesheets/components.css:63`), que o modo de cores forçadas pinta na cor do sistema. Já a scrim é um `box-shadow` (`components.css:167`), que o modo forçado remove, então a página atrás não escurece; ela continua `inert`, como foi medido sem emulação. Isso precisa de confirmação visual.

**B4 (Baixa, observação): moldura fixa a 320px.** A barra (56px) e o rodapé (61px) ocupam 117 dos 640px de altura (18%). O foco nunca fica coberto, mas a área útil diminui. Capturas `*-320-rolado.png`.

**Informativo:** as páginas estáticas de erro (`public/404.html`) seguem o layout padrão do Rails, em inglês (`lang="en"`), sem barra, rodapé ou lavagem. A v2 só acrescentou a paridade de tokens (16 linhas por página em `3733e29..HEAD`). O título "Not Found" sobre o "404" fica legível pelo contorno. Captura `erro-404-*-normal.png`.

### Test Contract

- **Faixa v2 (`3733e29..HEAD`):** 0 linhas removidas em `test/controllers` e `test/helpers` (`git diff -U0 3733e29..HEAD -- test/controllers test/helpers | grep '^-[^-]'` vazio). Só houve acréscimos: `test/controllers/home_controller_test.rb:11-46` e `test/helpers/ui_helper_test.rb` (novo).
- **`home#show` saiu de `WITHOUT_PRIMARY`** (`test/integration/design_system_markup_test.rb:356-358`). Com isso, a home passa a exigir exatamente 1 botão primário (`:364-367`), o que é mais estrito. As outras remoções em `test/integration` na faixa v2 só acrescentam o rótulo "Seções" às listas de `assert_nav_labels`, também mais estritas.
- **`main...HEAD`:** 15 linhas removidas em `test/controllers/cards_controller_test.rb`, todas dos commits da v1 (`13501f4`, `c3ab83c`, `daa141c`), cada um com o motivo da mudança de markup no corpo. Classificação:
  - Redirecionamento: `ul li` → `tbody tr` e `select option` → inputs de rádio.
  - Mais estrito: `nav strong` → `body > nav a[aria-current=page]`, e o texto do `li` virou `assert_equal` coluna a coluna.
  - Renomeação de texto: `Traits` → `Características`, e "Catálogo de cartas" → link "Cripta".

  Nenhuma asserção foi afrouxada.

### Backup, dependências e ativos

- **Backup `public/branding/v1/`:** igual byte a byte ao pai de `ca73aa3` (`97b6c3a`) e a `3733e29`, nos 4 arquivos (sha256 por `git show <sha>:public/<arquivo>`): `icon.svg` `d46761d3…`, `icon.png` `a618b701…`, `icon-maskable.png` `2926a285…`, `apple-touch-icon.png` `a405dd4b…`. `REVERTER.md` está presente.
- **Dependências:** `git diff --stat main...HEAD` e `44fabd3 HEAD` em `Gemfile`, `Gemfile.lock`, `package.json` e `config/importmap.rb` vêm vazios.
- **Imagens:** a única imagem de terceiros é `public/img/dark-pack.png` (decisão 6). As demais imagens novas são da própria marca: `public/branding/*.svg`, `app/assets/images/watermark.svg`, `public/icon*.png/svg`, `public/apple-touch-icon.png` e os backups.

### Gates

```text
Gate: T9 (N3 de fase) | HEAD 9c3b9c5 | exigido N3 | executado N3
flock /tmp/vtes-test-db.lock env PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PARALLEL_WORKERS=2 bin/ci
Setup ok | rubocop 221 arquivos, 0 ofensas | bundler-audit ok | importmap audit ok | Brakeman sem avisos
989 runs, 6765 assertions, 0 failures, 0 errors, 0 skips | seeds ok | EXIT=0
Árvore: SHA e git status iguais antes e depois.
Gate Docs: validate_tasks.py --strict EXIT=0 | validate_spec.py --strict EXIT=1 (0 erros, 1 aviso preexistente: "no 'Open questions:' line")
Não coberto: sensor de discriminação (Verificador final), leitor de tela real, Windows High Contrast real (só emulado), sheet aberto sob forced-colors (só código, B6), emulações em 320, destilação de lições (lessons.py; sinal M1/M2 pendente para o Verificador final)
```

### Recomendações para a T10

1. Não marcar DSV-07 nem DSV-08 como Implemented sem corrigir M1 e M2 ou sem uma decisão do usuário que reescreva os critérios.
2. DSV-12 pode passar a Implemented com esta evidência. DSV-11 também, desde que se aceite a ressalva B6 (sheet aberto sob `forced-colors` conferido só pelo código) ou que o Verificador final o emule.
3. Corrigir a linha de perguntas abertas do `spec.md` (B5) para o Gate Docs ficar verde.
4. `validate_state.py design-system-v2` sai com 1 ("no PASS/FAIL verdict"), como esperado, porque o veredito da T9 é PARTIAL e não conta como PASS da feature. O fechamento exige o relatório do Verificador final.

---

## Verificação final da feature (Verifier independente)

**Result**: PASS

Verdict: PASS

**Veredito final: PASS.** Os 16 requisitos DSV têm evidência em código, teste ou captura. M1 (DSV-07) e M2 (DSV-08), que levaram a T9 a PARTIAL, estão corrigidos. O N3 passou (`bin/ci` EXIT=0, 998 runs). O sensor de discriminação matou 11 de 11 mutantes. Os contrastes de pior caso, recalculados à parte, batem com os testes. O Test Contract, o backup da v1 e as dependências estão íntegros. Restam só achados baixos e lacunas de precisão da spec: três critérios (DSV-02, DSV-05, DSV-16) ainda têm o texto anterior às decisões 9 a 11 do usuário, que estão registradas na própria spec. Nenhum deles bloqueia o fechamento.

**Data:** 2026-12-14
**Verifier:** independente, `claude-opus-5-5`; não implementou nenhuma tarefa da v2.
**Branch / HEAD sob teste:** `feature/design-system` @ `1d10143350a32976f0be35cbdb75090ddd0cf213`, árvore limpa. SHA e `git status --porcelain` iguais antes e depois do N3, do sensor e das capturas.
**Diff range:** `3733e29..1d10143` (25 commits da v2, de `97b6c3a` a `1d10143`).
**Banco das capturas:** `vtes_dsv2_final_clone`, criado vazio com `createdb` e preenchido por `pg_dump --no-owner vtes_development | psql`. O dump só lê a origem. Gravações só no clone: um usuário `verificador`, um deck com 48 cartas copiadas do primeiro deck TWDA e 25 itens de coleção, por SQL com `SELECT current_database()` conferido. `vtes_development` terminou com 0 usuários, como antes. O clone foi apagado com `dropdb` pelo nome exato, depois de conferir 0 conexões em `pg_stat_activity`.
**Servidor:** Puma próprio em `127.0.0.1:3467` (`RAILS_ENV=development`, `DATABASE_URL=postgresql:///vtes_dsv2_final_clone`). Foi encerrado pelo PID do pidfile, depois de confirmar que esse PID era o dono da porta. O servidor da porta 3000 (PID 247776, outro terminal) não foi tocado.
**Navegador:** Google Chrome local (`/usr/bin/google-chrome`, headless), conduzido pelo Playwright 1.63 que já estava no cache npx. Nada foi baixado. Os scripts ficaram no scratchpad, fora do git.
**Capturas:** 133 PNG e `report.json` em `.impeccable/review/final/`, ignorados pelo git.

### Gates

```text
Gate: Verifier final (antes do merge) | base 3733e29 | HEAD 1d10143 | exigido N3 | executado N3
flock /tmp/vtes-test-db.lock env PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PARALLEL_WORKERS=2 bin/ci
Setup ok | rubocop 221 arquivos, 0 ofensas | bundler-audit: No vulnerabilities found | importmap audit ok | Brakeman: 0 warnings
998 runs, 6853 assertions, 0 failures, 0 errors, 0 skips | Tests: Seeds ok | EXIT=0
Árvore: SHA e git status iguais antes e depois.
Docs: validate_spec.py --strict EXIT=0 (0 erros, 0 avisos) | validate_tasks.py --strict EXIT=0 (0/0)
validate_state.py design-system-v2: EXIT=1 antes deste relatório (sem veredito); deve sair 0 com esta seção
Não coberto: leitor de tela real, Windows High Contrast real (só emulado), Firefox e Safari, GPU real (blur)
```

### Sensor de discriminação

Cópia isolada por `git archive HEAD` no scratchpad, sem worktree registrada e sem `git stash`. Os testes rodaram sob o lock, com `RAILS_ENV=test PARALLEL_WORKERS=1`. Na base, a cópia deu 58 runs e 0 falhas. Cada mutante foi revertido do backup, e a cópia foi apagada no fim. A árvore real ficou igual à linha de base (`git status --porcelain`).

| # | Mutação | Testes | Resultado |
| - | ------- | ------ | --------- |
| S1 | `--text-on-wash-secondary` `#fbf4e8` → `#e0d6c4` (`tokens.css:70`) | `design_tokens_contrast_test.rb` | morto |
| S2 | `--panel-floor` 0,78 → 0,70 (`tokens.css:74`) | idem | morto |
| S3 | halo do foco `box-shadow: 0 0 0 6px var(--bg-canvas)` → `none` (`components.css:1019`) | idem | morto (1 falha) |
| S4 | sem `data-kind` no `body` (`app/views/layouts/application.html.erb:33`) | `design_system_markup_test.rb` | morto |
| S5 | Cripta antes de Biblioteca na barra (`application.html.erb:41-42`) | idem | morto |
| S6 | sem `translate="no"` no aviso de direitos (`app/views/shared/_legal.html.erb:9`) | idem | morto (2 falhas) |
| S7 | envio da importação sem `ui_button_attributes` (`app/views/deck_imports/new.html.erb:26`) | idem | morto |
| S8 | moldura dos atalhos sem `var(--gradient-brand) border-box` (`components.css:907`) | `home_controller_test.rb` | morto |
| S9 | `--kind-light` da cripta → `--crypt-mid` (`tokens.css:123`) | `design_tokens_contrast_test.rb` | morto |
| S10 | parada clara demais: `--page-glow` com alfa 0,45 → 0,75 (`tokens.css:59`; teste independente do DSV-04) | idem | morto (7 falhas) |
| S11 | parada clara demais: `--page-teal` `#1b6e64` → `#2a9a8c` (`tokens.css:60`) | idem | morto (7 falhas) |

S10 e S11 morrem primeiro pelos valores fixados (`assert_equal "#1d7b70"`, os deltas de razão e o literal do token). As asserções `>= 4.5` vêm depois no mesmo teste e não chegam a rodar. As duas paradas também reprovariam o piso: com o brilho a 0,75, o canto fica perto de `#1e8378`, e o `--text-on-wash-secondary` cai abaixo de 4,5. O teste discrimina, mas pelo valor fixado antes do mínimo.

### Contrastes de pior caso (recalculados à parte)

Usei um script próprio com luminância relativa sRGB (WCAG 2.x) e composição alfa por canal, arredondada a 8 bits. Comparei os valores com o pixel real das capturas.

| Par | Fundo | Razão | Mínimo | Evidência |
| --- | ----- | ----- | ------ | --------- |
| Ponto mais claro do gradiente | `rgba(31,138,126,.45)` sobre `#1b6e64` = `#1d7b70` (pixel real `rgb(29,122,111)` a 1440, 390 e 320) | — | — | `tokens.css:58-64`; `raw-gradient-*.png` |
| `--text-on-wash` `#ffffff` | `#1d7b70` | 5,10 (pixel real 5,17) | 4,5 | `tokens.css:69`; teste `design_tokens_contrast_test.rb:229` |
| `--text-on-wash-secondary` `#fbf4e8` | `#1d7b70` | 4,66 (pixel real 4,72) | 4,5 | `tokens.css:70`; idem |
| Tintas de superfície no gradiente nu (nunca usadas ali) | `#1d7b70` | primário 4,20, mudo 1,53, carmesim 1,72 | — | negativos em `design_tokens_contrast_test.rb:240` |
| Caixa de filtro: primário / secundário / mudo / acento | piso 0,78 + tinta 0,35 sobre o canto = `#0a2a27` (com a marca-d'água hipotética, `#0c2a27`) | 12,57 / 8,24 / 4,57 / 5,15 | 4,5 / 3 | `components.css:240-249`; teste `:252` |
| Tema biblioteca: `--kind-light` / `--kind-dark` | `#162e22` | 6,01 | 4,5 | `tokens.css:116-119`; teste `:300` |
| Tema cripta: `--kind-light` / `--kind-dark` | `#3d2d22` | 5,86 | 4,5 | `tokens.css:121-124` |
| Cabeçalho do tema (texto medido `#fbf4e8`) | `--kind-dark` biblioteca / cripta | 13,26 / 12,03 | 4,5 | `components.css:1045-1049` |
| `--kind-light` na caixa de filtro / na legenda `--bg-surface` | — | 6,33 a 6,80 / 8,05 a 8,65 | 4,5 | `components.css:1026-1032`, `:290-294` |
| Foco carmesim `#ff5e6f` sobre o halo `--bg-canvas` | `#0a0708` | 6,77 (halo × canto mais claro: 3,94) | 3 | `components.css:1017-1020`; computado em todo foco de `main` (0 sem halo) |
| Botão primário, branco sobre `#d60f35` | — | 5,28 | 4,5 | `tokens.css:29,37` |
| Borda do preenchimento do botão primário × gradiente | pixel real em volta do "Buscar" da TWDA | 1,93 (1440) a 2,90 (390); 1,04 no canto teórico | não exigido | `buscar-twda-*.png`; ver B8 |

### Capturas e medições (o que mudou depois da T9)

Páginas: home anônima e autenticada, biblioteca, cripta, carta da cripta (`/cards/200001`), carta da biblioteca (`/cards/100001`), TWDA, deck da TWDA, deck e coleção. Cada uma a 1440, 390 e 320, num total de 33 combinações, com status 200 em todas.

| Verificação | Resultado | Evidência |
| ----------- | --------- | --------- |
| Gradiente do usuário no `body`, sem painel em `main` | `background-image: radial-gradient(…)`, `background-attachment: fixed`, `body::before` com `content: none` nas 33 combinações | `app/assets/stylesheets/base.css:13-21`; `*-1440.png` |
| Tintas `--text-on-wash` em `main` | `color` de `main` = `#ffffff`. Auditoria de DOM: todo texto visível de `main` sem fundo pintado até o `main` está em `#ffffff` ou `#fbf4e8`. Foram 3.814 nós de texto conferidos e 0 violações nas 33 combinações, inclusive a 1440 com o sidebar recolhido | `base.css:245-250` |
| Tema por `data-kind` | `library` na biblioteca e na carta da biblioteca; `crypt` na cripta e na carta da cripta; nenhum valor na home, na TWDA, no deck e na coleção. Cabeçalho `#162e22`/`#5fb889` (biblioteca) e `#3d2d22`/`#c4a984` (cripta); chip marcado no mesmo par | `application.html.erb:33`, `app/views/cards/index.html.erb:2`, `app/views/cards/show.html.erb:2`, `components.css:1026-1067` |
| Menu | Barra (anônimo): VTES, Biblioteca, Cripta, DECKS, Vencedores. Autenticado: VTES, Biblioteca, Cripta, Decks, Vencedores, Meus decks e Minha coleção. Sidebar: Início, Biblioteca, Cripta, Vencedores, Meus decks e Minha coleção | `application.html.erb:41-48`, `app/views/components/_sidebar.html.erb:21-33` |
| Vidro só nas caixas de filtro | `backdrop-filter: blur(24px)` só em `.filter-box` (TWDA) a 1440. `.filter-group` e todas as caixas a 390 e 320: `none`. Nenhum outro elemento da página tem `backdrop-filter` | `components.css:240-256` |
| Rolagem horizontal da página | 0px nas 33 combinações | `scrollWidth - clientWidth` |
| Foco | Até 60 Tabs por página. Todo foco em `main` tem contorno e o halo de 6px; os atalhos da home levam o contorno no card (`solid 2px #ff5e6f` + halo). A barra, o sidebar e o rodapé não cobrem nenhum foco. O único foco tapado é o B3 (deck a 320) | `components.css:959-967`, `:1017-1020`; `foco-atalho-1440.png` |
| Hover | Atalho da biblioteca: borda `#4f9f7c` → `#5fb889`; da cripta: `#89612e` → `#c4a984`. Link em `main`: sublinhado `auto` → 2px, branco. Linha do catálogo: transparente → `#162e22` (biblioteca) e `#3d2d22` (cripta) | `hover-*-1440.png` |
| Sidebar a 1440 | Recolhe por teclado: `aria-expanded=false`, largura 0, `localStorage.sidebar=collapsed` | `app/javascript/controllers/sidebar_controller.js:37`; `sidebar-recolhido-1440.png` |
| Sheet a 390 e 320 (com e sem `forced-colors`) | Enter abre: `aria-expanded=true`, `main` e rodapé `inert`, foco no item atual. 16 Tabs sem sair do sheet. `Esc` fecha, tira o `inert` e devolve o foco ao Menu | `sidebar_controller.js:47,55,66,86`; `sheet-{390,320}-aberto[-forced].png` |
| `forced-colors: active` | `body` sem imagem de fundo, marca-d'água com `display: none`, caixas sem blur e sem sombra, sheet com borda do sistema | `base.css:39-47`, `components.css:272-279` |
| `prefers-contrast: more` | `body` chapado em `#0a0708`, sem marca-d'água, caixas opacas `#150a0d` | `base.css:39-47` |
| `prefers-reduced-motion: reduce` | 0 elementos com transição acima de 10ms (TWDA e biblioteca, 1440 e 320) | `base.css:413-417` |
| `prefers-reduced-transparency: reduce` | Caixas opacas `#150a0d` e sem `backdrop-filter`; o gradiente continua | `components.css:264-270` |
| Rodapé | Selo Dark Pack com `rel=noopener`, aviso de fã e `p[translate=no][lang=en]` em todas as 33 combinações | `app/views/shared/_legal.html.erb:2-11`, `config/locales/pt-BR.yml:30-34` |

### Cobertura por requisito

| ID | Status | Evidência |
| -- | ------ | --------- |
| DSV-01 | PASS | `tokens.css:44-53` (seis tokens e `--gradient-brand`), `:113-124` (`--kind-*`); teste `design_tokens_contrast_test.rb:180` |
| DSV-02 | PASS, com desvio registrado | Helpers `app/helpers/ui_helper.rb:12-62` e partials em `app/views/components/` (button, card, badge, input, toggle group, tabs, separator, sidebar); testes `test/helpers/ui_helper_test.rb:10-148`. Não há partial de sheet: o sheet é o modo estreito do sidebar (SPEC_DEVIATION em `app/views/components/_sidebar.html.erb:1-5`, `design.md:67`). Ver B9 |
| DSV-03 | PASS | `config/importmap.rb:7` (`pin_all_from`, sem mudança); `app/javascript/controllers/sidebar_controller.js` é o único JS novo; Gemfile, Gemfile.lock, package.json e importmap sem diff em `3733e29..HEAD`; teste `design_system_markup_test.rb:133` |
| DSV-04 | PASS | `design_tokens_contrast_test.rb:229,240,252,264,300,318` (pior caso real); paridade `:347`; S10 e S11 mortos |
| DSV-05 | PASS, texto do critério desatualizado | `application.html.erb:41-48`, `_sidebar.html.erb:15-33`; testes `design_system_markup_test.rb:38,51,66,77,97,122`; sheet medido. A ordem e os rótulos seguem a decisão 11 (`spec.md:25`), não a lista de `spec.md:74`. Ver B9 |
| DSV-06 | PASS | `app/views/home/show.html.erb:3-24`; testes `home_controller_test.rb:31,53` |
| DSV-07 | PASS (M1 fechado) | `components.css:896-907` (moldura única com `var(--gradient-brand) border-box`); captura `home-1440.png` (verde à esquerda, marrom à direita); teste `home_controller_test.rb:40`; S8 morto |
| DSV-08 | PASS (M2 fechado) | Nova varredura do escopo (cards, twda_decks, twda_deck_copies, decks, deck_imports, deck_suggestions, deck_comparisons, collections, collection_items, collection_imports e home): 0 `submit`, `submit_tag` ou `<button` fora do kit, e 6 de 6 `button_to` com `ui_button_attributes`; teste `design_system_markup_test.rb:522`; S7 morto |
| DSV-09 | PASS | Ver Test Contract abaixo |
| DSV-10 | PASS | `public/icon.svg`, `public/icon*.png`, `public/apple-touch-icon.png` e `public/branding/logo*.svg` alterados em `ca73aa3`; `app/views/pwa/manifest.json.erb:20-21` (`#360511` → `#150a0d`/`#0a0708`); `application.html.erb:20` (`theme-color` `#150a0d`) |
| DSV-11 | PASS | Emulações de `forced-colors`, `prefers-contrast: more`, `prefers-reduced-motion` e `prefers-reduced-transparency` (tabela acima); `base.css:39-47,413-417`, `components.css:264-279` |
| DSV-12 | PASS | Esta seção (1440, 390 e 320, foco e hover) e a seção T9 acima |
| DSV-13 | PASS | Única imagem de terceiros: `public/img/dark-pack.png` (decisão 6, premissa D em `spec.md:122`); as outras imagens novas são da marca (`app/assets/images/watermark.svg`, `public/branding/*.svg`, ícones e backups) |
| DSV-14 | PASS | `app/views/shared/_legal.html.erb:2-11`; `config/locales/pt-BR.yml:31-34`; testes `design_system_markup_test.rb:139,542`; S6 morto |
| DSV-15 | PASS | `public/branding/v1/` igual byte a byte a `97b6c3a^` (sha256 `d46761d3…`, `a618b701…`, `2926a285…`, `a405dd4b…`); `public/branding/v1/REVERTER.md:1` |
| DSV-16 | PASS, texto do critério desatualizado | `base.css:13-47`, `tokens.css:55-75`; testes `design_tokens_contrast_test.rb:197-275`. O critério de `spec.md:105` ainda pede uma camada translúcida com alfa ≤ 0,18 e o mudo medido por parada. A decisão 10 (`spec.md:24`, AD-025 em `.specs/STATE.md:105`) trocou isso pelo gradiente no `body` com as tintas `--text-on-wash`, sem o mudo fora das caixas. Ver B9 |

Done when dos adendos:
- **T9b.** M2: `deck_imports/new.html.erb:26`, `preview.html.erb:65-66`, `deck_suggestions/show.html.erb:26,37`, `cards/_deck_form.html.erb:24` e `cards/_printings.html.erb:47` passam pelo kit; teste em `:522`. M1: `components.css:896-907`; teste em `home_controller_test.rb:40`. Os dois foram conferidos.
- **T11.** O (A) foi conferido (`base.css:13-21`). O (B) foi substituído pela T12, e o painel não existe mais (`body::before` `none`).
- **T12.** O painel saiu, e as tintas estão em `main` (`base.css:245-250`). O vidro ficou só na TWDA, a partir de 48rem (`components.css:251-256`). O halo está em `:1017-1020`.
- **T13.** `data-kind` está no `body` (`application.html.erb:33`). Os destaques estão em `components.css:1026-1067`, e os pares em `design_tokens_contrast_test.rb:300,318`.
- **T14.** A ordem e o grupo Decks estão em `application.html.erb:41-48` e `_sidebar.html.erb:15-33`, com `aria-current` testado em `design_system_markup_test.rb:66,77,97`.
- **T10.** AD-024 a AD-027 estão em `.specs/STATE.md:101,105,109,113`; as ADs anteriores não mudaram (o diff de `STATE.md` em `3733e29..HEAD` só acrescenta linhas). O Gate Docs deu EXIT=0 nos dois validadores nesta execução.

### Test Contract

- **Faixa v2 (`3733e29..HEAD`).** Toda remoção em `test/` tem uma decisão registrada e o motivo no corpo do commit:
  - `794c055` troca o verde da biblioteca: valores e deltas de contraste novos, mesmos mínimos.
  - `674ab69` e `aa02185` trocam a barra pelo sidebar e depois pelo menu duplo: os testes de ordem e do sidebar passam a olhar o `aside`, e `assert_nav_labels` ganha "Seções".
  - `181fb1b` tira `home#show` de `WITHOUT_PRIMARY`, o que deixa o teste mais estrito.
  - `f326187` remove os três testes da lavagem `--wash-alpha`, que deixou de existir (decisão 10).
  - `7f55d75` remove os testes do painel da T11, que também deixou de existir.
  - `9067eda` troca a ordem do menu e o rótulo "Decks vencedores" → "Vencedores" em `twda_decks_controller_test.rb`. O `h1` "Decks vencedores (TWDA)" segue testado.
- **Pisos.** Nenhum piso caiu. As asserções `:>=, 4.5` em `test/` passaram de 4 (em `3733e29`) para 8 (em `HEAD`), e as `:>=, 3` de 0 para 2. Todo mínimo dos testes removidos reaparece sobre o fundo real: texto ≥ 4,5 em `design_tokens_contrast_test.rb:229,252,300` e acento ≥ 3 em `:252`.
- **`main...HEAD` (v1).** O diff da v1 segue como a T9 classificou, sem asserção afrouxada.

### Reavaliação dos achados da T9

| Achado | Estado | Evidência |
| ------ | ------ | --------- |
| M1 (DSV-07) | Fechado | `components.css:896-907`; `home-1440.png`; `home_controller_test.rb:40`; S8 |
| M2 (DSV-08) | Fechado | Varredura acima; `design_system_markup_test.rb:522`; S7 |
| B1 (telas fora da letra do DSV-08) | Mantido, aceito | `app/views/sessions/new.html.erb:8` segue com `class: "button--primary"`, mas autenticação está fora do escopo |
| B2 (hover fraco no atalho) | Fechado | A borda sobe ao tom claro (`#4f9f7c` → `#5fb889`, `#89612e` → `#c4a984`); `hover-atalho-*-1440.png` |
| B3 (coluna de ações presa a 320, herança da v1) | Aberto, baixo | No deck a 320, o link do nome com foco fica no pior caso 33% visível sob a coluna fixa. Cumpre WCAG 2.4.11 (AA: não fica todo oculto), mas não 2.4.12 (AAA). A 390, fica 100% visível. Captura `deck-foco-coberto-320.png` |
| B4 (moldura fixa a 320) | Mantido, observação | Barra e rodapé ocupam a mesma altura |
| B5 (Gate Docs) | Fechado | `validate_spec.py --strict` EXIT=0 com 0 avisos. O item "Gate Docs verde" da T9 (`tasks.md:302`) continua desmarcado, por registro histórico |
| B6 (sheet sob `forced-colors`) | Fechado | Emulado a 390 e 320: borda do sistema, `inert` e foco preso. Sem a scrim, a página atrás não escurece, mas fica inerte; `sheet-*-aberto-forced.png` |

### Achados novos (todos baixos, nenhum bloqueia)

- **B7: a borda das caixas de filtro com tema fica abaixo de 3:1 contra o gradiente nu.** Na biblioteca, `--kind-light` dá 2,11 sobre `#1d7b70`; na cripta, 2,27; o `--text-secondary` sem tema dá 2,75. É a borda de um contêiner `fieldset`, não de um controle, então o WCAG 1.4.11 não a exige: a legenda e o texto passam. O comentário de `components.css:1022-1025` diz que as cores de tipo "nunca" tocam o gradiente nu, mas a face externa da borda toca.
- **B8: o preenchimento do botão primário quase some sobre o gradiente claro.** `#d60f35` dá 1,04:1 contra o canto teórico e de 1,93 a 2,90 contra o pixel real em volta do "Buscar" da TWDA. O rótulo branco (5,28) identifica o controle, então o 1.4.11 não exige a borda. É risco visual, não falha de AA.
- **B9: lacunas de precisão da spec.** Os critérios de DSV-16 (`spec.md:105`), DSV-05 (`spec.md:74`) e DSV-02 (`spec.md:64`, sheet) não foram reescritos depois das decisões 9 a 11 e do desvio do sheet. O código segue as decisões registradas na própria spec (`spec.md:23-25`, premissas A e B em `spec.md:119-120`, AD-025 e AD-026). A nota de cobertura de `spec.md:148` ainda diz que "a fase Tasks ainda não começou".
- **B10: documentação.** `DESIGN.md:139` e `:156` citam a v2, mas a "T11b" que `DESIGN.md:139` menciona não existe (a mudança é da T12). O `DESIGN.md` também não lista os tokens de cripta, biblioteca e `--kind-*` na paleta nem o kit de componentes.
- **Observação:** a evidência do Gate Docs da T10 (`tasks.md:476`) não cita arquivo e linha. Esta verificação refez os dois validadores, com EXIT=0.

### Lacunas residuais

- Leitor de tela real (NVDA, VoiceOver), Windows High Contrast real, Firefox e Safari não foram testados: só Chrome headless com emulação.
- A rolagem com blur não foi medida nesta verificação. Vale a medição da T12 (CPU ×4).
- A destilação de lições (`lessons.py`) não rodou, porque o escopo deste commit é só `validation.md`; ela fica para o orquestrador. Candidatas:
  - Critério EARS reescrito quando uma decisão posterior do usuário muda o comportamento (B9).
  - SPEC_DEVIATION registrada só em comentário ERB também deve ir para a spec (DSV-02).
  - Teste de contraste que mata por valor fixado antes do piso (S10 e S11).

### Riscos aceitos

- **AD-014:** sem teste de sistema em navegador. A verificação visual é manual, por captura.
- **Só Chrome headless:** nenhum outro motor foi conferido.
- **Firefox sem dica de rolagem por máscara:** o esmaecimento da borda depende de `animation-timeline: scroll()` (`base.css:362-367`). Sem ele (Firefox), a tabela rola sem a dica, e só a coluna de formulário fixada sinaliza a rolagem.
- **Vidro caro sem GPU:** o `backdrop-filter` da TWDA a partir de 48rem custa quadros em máquina sem aceleração. Os fallbacks `@supports not`, `prefers-reduced-transparency` e `forced-colors` deixam a caixa opaca.
- **Foco carmesim sobre o gradiente (AD-027, P5):** o carmesim dá 1,72:1 no ponto mais claro. O halo `--bg-canvas` de 6px leva a 6,77:1 e está presente em todo foco de `main` medido. A revisão da cor fica para o UAT do usuário.
