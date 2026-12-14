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
