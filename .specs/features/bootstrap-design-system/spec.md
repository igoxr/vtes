# Bootstrap Design System Specification

**Approved**: 2026-12-15 - user: "SPEC APROVADA (BSD-01..30). Q3 = A: e-mail HTML em superficie CLARA (fundo branco, acentos vinho/carmesim) como excecao a premissa dark-only; reescreva a linha Approved da spec com esta resposta. Q1 = B: MIGRAR TAMBEM as paginas estaticas public/*.html (404, 422, 500) para Bootstrap, contra a sua recomendacao A; isto SUPERA a AD-021: ajuste spec, design e tasks (requisitos, fatias, testes) e registre nova AD que substitui a AD-021; atente que essas paginas precisam funcionar quando a app/assets falha (CSS compilado estatico acessivel; avalie e documente o risco no design, sem inline)."

**Status:** Implemented (S1-S13 commitadas localmente em 2026-12-15; `bin/ci` verde na S12); verificação independente pendente. Spec aprovada; mailers HTML e páginas estáticas públicas incluídos; Q3 define mailers claros e Q1=B supera AD-021.
**Fonte:** pedido original e decisões de Bootstrap registradas nesta feature; estado atual da `main` em `c1166e2`.
**Produto:** `PRODUCT.md` na raiz.

## Problem Statement

A versão atual do design system trouxe um kit de componentes ERB inspirado na anatomia do shadcn, com helpers `UiHelper`, classes `ui-*` e uma sidebar recolhível. A aplicação precisa substituir esse kit por componentes Bootstrap 5.3 e ViewComponents/partials compartilhados, removendo as implementações e referências antigas somente depois que equivalentes funcionais estiverem integrados. A migração deve preservar a landing, navegação, comportamento da sidebar, identidade verde/marrom em tema escuro e acessibilidade.

## Goals

- [ ] Integrar Bootstrap 5.3 via `bootstrap` `~> 5.3`, `dartsass-rails`, Propshaft e `bootstrap.bundle` pelo importmap.
- [ ] Substituir todos os componentes/helpers/classes do kit ERB inspirado em shadcn por Bootstrap 5.3 e/ou ViewComponents em `app/shared`.
- [ ] Migrar todas as telas existentes do escopo, preservando a entrega visual e os comportamentos da v2.
- [ ] Atualizar referências antigas para Bootstrap e remover o kit anterior apenas após equivalentes e testes de substituição estarem prontos.
- [ ] Passar `bin/ci` como gate final.

## Out of Scope

| Feature | Reason |
| ------- | ------ |
| Categorias de estratégia | Explicitamente fora do escopo. |
| Administração da TWDA | Explicitamente fora do escopo. |
| Gems além de `bootstrap`, `dartsass-rails` e `view_component` (com dependências transitivas) | Limite explícito do usuário. |
| Instalação global de gems | A instalação autorizada é somente na worktree, após aprovação de spec e design. |
| Alterar regras de negócio, rotas, conteúdo funcional, formatos de formulário ou ordem de dados | A feature migra apresentação e composição de UI; deve preservar contratos atuais. |
| Push, MR, merge ou deploy | Exigem autorização separada. |

## Must never

**Lista proposta pelo Engenheiro-de-produto; confirmação dos itens será feita no UAT.**

| # | Must never | Criterion |
| --- | --- | --- |
| N1 | Nunca perder o estado atual de navegação, os rótulos de senha, o skip link ou foco visível por teclado. | BSD-19, BSD-20, BSD-23 |
| N2 | Nunca enviar mailer com link quebrado nem omitir a parte em texto. | BSD-30, BSD-34, BSD-36 |
| N3 | Nunca remover o kit antigo antes de instalar e cobrir seus substitutos. | BSD-14, BSD-15 |
| N4 | Nunca fazer os mailers dependerem de variáveis CSS, `data-bs-theme`, JavaScript ou stylesheet externo. | BSD-31, BSD-32 |
| N5 | Nunca adicionar/instalar gem além de `bootstrap`, `dartsass-rails` e `view_component` com suas dependências, nem instalá-las globalmente. | BSD-16 |
| N6 | Nunca regredir contraste AA no tema escuro do app, nos mailers claros ou nas páginas estáticas escuras. | BSD-23, BSD-35, BSD-42 |
| N7 | Nunca alterar rotas, conteúdo funcional, parâmetros ou dados durante a migração visual. | BSD-24 |
| N8 | Nunca quebrar recolhimento, abertura estreita, foco e fechamento da sidebar. | BSD-21, BSD-22 |
| N9 | Nunca servir uma página de erro sem seu CSS quando o pipeline de assets da aplicação falha. | BSD-37, BSD-46 |
| N10 | Nunca voltar a embutir estilos ou JavaScript nas páginas estáticas de erro. | BSD-39, BSD-40 |

## External behavior

| Behavior relied on | Verified by | Evidence |
| --- | --- | --- |
| Bootstrap 5.3 disponibiliza personalização Sass, variáveis CSS de tema e componentes JavaScript no bundle; o gem `bootstrap-rubygem` empacota Bootstrap para Rails. | doc | [bootstrap-rubygem](https://github.com/twbs/bootstrap-rubygem) e [Bootstrap 5.3 Sass](https://getbootstrap.com/docs/5.3/customize/sass/). Conferir os caminhos do artefato instalado na S1. |
| `dartsass-rails` compila Sass para assets servidos pelo pipeline Rails e define o caminho de compilação/inclusão Sass. | doc | [dartsass-rails README](https://github.com/rails/dartsass-rails). Confirmar load path e saída `app/assets/builds` na S1 após instalação. |
| ViewComponent define descoberta de previews, resolução de templates sidecar e configuração de paths. | doc | [ViewComponent previews](https://viewcomponent.org/guide/previews.html), [templates](https://viewcomponent.org/guide/templates.html) e [configuration](https://viewcomponent.org/guide/configuration.html). Confirmar o path `app/shared` e Zeitwerk na S1. |
| Clientes de e-mail variam suporte a CSS; HTML inline e tabelas evitam depender de JavaScript ou variáveis CSS. | doc | [Can I Email](https://www.caniemail.com/) e [Gmail CSS support](https://developers.google.com/gmail/design/css). A compatibilidade específica será conferida no Design/S1. |
| Rails renderiza exceções com páginas em `public/` e serve arquivos estáticos via `public_file_server` quando habilitado; a disponibilidade do CSS público é separada do build de `app/assets`. | doc | [ActionDispatch::PublicExceptions](https://api.rubyonrails.org/classes/ActionDispatch/PublicExceptions.html) e [config.public_file_server.enabled](https://guides.rubyonrails.org/configuring.html#config-public-file-server-enabled). Confirmar middleware/configuração e requisição do CSS na S13. |

---

## Assumptions & Open Questions

| Assumption / decision | Chosen default | Rationale | Confirmed? |
| --------------------- | ------------- | --------- | ---------- |
| Tema dark-only da aplicação | Manter tema escuro nas telas web da aplicação, sem introduzir tema claro ou seletor nesta feature. | Default coerente com o layout e tokens da v2; decisão delegada ao padrão existente. | y - delegated |
| Paleta verde/marrom | Preservar cores de biblioteca/cripta e mapeá-las às variáveis Bootstrap sem trocar a identidade da v2. | Default dos tokens e superfícies atuais; decisão delegada ao sistema visual existente. | y - delegated |
| Estratégia de CSS para e-mail | Design escolhe CSS inline direto ou Sass compilado e inlinado; não depende de runtime do browser. | O pedido delega explicitamente a escolha técnica ao Design, preservando as restrições dos mailers. | y - delegated |
| Testes do kit substituído | Migrar asserções para os substitutos e conservar cobertura dos comportamentos existentes. | Default de manutenção do contrato de testes; não remover cobertura funcional ao trocar componentes. | y - delegated |
| Gate local | Usar `bin/ci` como gate final. | Gate indicado no brief da demanda. | y - delegated |

**Open questions:** none - decisões do usuário foram respondidas ou delegadas; comportamentos documentados da integração e do servidor público serão conferidos nas fatias indicadas.

**Pending decisions:** none.

## Answers

- Pedido original - user, relayed: "Desinstale o shadcn/ui e instale o Bootstrap components ( https://github.com/twbs/bootstrap-rubygem ) atualize o design system atualizando as referências para o Bootstrap. crie um diretório app/shared para manter os components/partials a serem reutilizados na aplicação (use a skill impeccable no processo de atualização do design e da aplicação)" - criteria BSD-01..BSD-30.
- Q1/Q2 integração - user, relayed: "Q1/Q2 integracao = gem bootstrap 5.3 + dartsass-rails (Propshaft, JS via importmap)." - criteria BSD-16.
- Q4/Q5 escopo - user, relayed: "Q4/Q5 escopo = tokens atuais mapeados em --bs-* e TODAS as telas, preservando tema escuro, AA, aria-current e rotulos de senha." - criteria BSD-17..BSD-24, BSD-30..BSD-35.
- Q6 app/shared - user, relayed: "Q6 app/shared = ADICIONAR ViewComponent (gem view_component aprovada pelo usuario; componentes em app/shared, partials onde couber; defina na spec o autoload/preview path minimo)." - criteria BSD-01, BSD-02.
- Q7 instalação - user, relayed: "Q7 rede = autorizado bundle install SOMENTE das gems da demanda: bootstrap, dartsass-rails e view_component (com dependencias), na worktree, quando spec e design estiverem aprovados; nada global." - criteria BSD-16; Out of scope.
- Correção de inventário shadcn - user, relayed: "Shadcn: sem rastros reais (so 'Tailwind' como anti-referencia): ajuste essas citacoes para Bootstrap no design system." (a v2 em `main` trouxe um kit shadcn-ERB real, coberto pela spec) - criteria BSD-15, BSD-25..BSD-28.
- Delegação de padrões - user, relayed: "Demais pontos (versao 5.3, JS via importmap, acessibilidade AA): padrao recomendado por voce, sem objecao." - Assumptions: Tema dark-only, Paleta verde/marrom, Testes do kit substituído.
- Q1 mailers - user, relayed: "Q1 = INCLUIR os mailers HTML (layouts/mailer.html.erb e *_mailer/*.html.erb) na migracao: ajuste a spec (requisitos, escopo, testes de mailer) antes de seguir; atente as limitacoes de CSS em e-mail (inline/compilado, sem JS) e registre como decisao." - criteria BSD-30..BSD-36; Assumptions: Estratégia de CSS para e-mail.
- Escopo pausado - user, relayed: "Fora de escopo: demandas C (categorias de estrategia) e B (admin TWDA), pausadas." - Out of scope.
- Gate - user, relayed: "gate final bin/ci" - criteria BSD-29; Assumptions: Gate local.
- Aprovação - user, relayed: "SPEC APROVADA (BSD-01..30)." - criteria BSD-01..BSD-30; BSD-31..BSD-36 decorrem da resposta Q1 mailers acima.
- Q3 tema dos mailers - user, relayed: "Q3 = A: e-mail HTML em superficie CLARA (fundo branco, acentos vinho/carmesim) como excecao a premissa dark-only; reescreva a linha Approved da spec com esta resposta." - criteria BSD-31, BSD-35, BSD-47.
- Q1 páginas estáticas - user, relayed: "Q1 = B: MIGRAR TAMBEM as paginas estaticas public/*.html (404, 422, 500) para Bootstrap, contra a sua recomendacao A; isto SUPERA a AD-021: ajuste spec, design e tasks (requisitos, fatias, testes) e registre nova AD que substitui a AD-021; atente que essas paginas precisam funcionar quando a app/assets falha (CSS compilado estatico acessivel; avalie e documente o risco no design, sem inline)." - criteria BSD-37..BSD-46; AD-033 em design.md/STATE.md.
- Gems e compilação - user, relayed: "Gems = vendor/bundle dentro da worktree (aprovado: rede, reinstala todas, compila pg); bundle install so das 3 gems da demanda mais dependencias, nada global." - criteria BSD-16, BSD-48; Out of scope.
- Autorização de execução - user, relayed: "O usuario AUTORIZA retomar e executar." - criteria BSD-48; fatias autorizadas após aprovação e conforme as restrições do despacho atual.

## User Stories

### P1: Substituir kit ERB inspirado em shadcn ⭐ MVP

**User Story**: Como jogador de VTES, quero os mesmos controles e composições usando Bootstrap e componentes compartilhados, para continuar usando a aplicação com apresentação consistente após a migração.

**Why P1**: O kit customizado atual está aplicado em telas reais e precisa de substituto antes de ser removido.

**Acceptance Criteria**:

1. BSD-01: The system SHALL oferecer ViewComponents reutilizáveis em `app/shared` e partials ERB compartilhados onde forem apropriados.
2. BSD-02: The system SHALL configurar o menor conjunto necessário de autoload/eager-load, `view_component.preview_paths` e resolução de templates ERB sidecar para `app/shared`, sem colisão de namespace no Zeitwerk.
3. BSD-03: The system SHALL substituir `ui_button` e o partial `_button` por controles e links com semântica Bootstrap `.btn` e variantes equivalentes (`btn-primary`, `btn-secondary`, `btn-outline-*`, `btn-link`/ghost e destructive), preservando href, type, disabled, tamanhos e atributo de ação primária.
4. BSD-04: The system SHALL substituir `ui_card`, slots `ui_card_header/title/description/content/footer` e `_card` por `.card` e estruturas Bootstrap equivalentes, preservando conteúdos, tons de cripta/biblioteca e layout da landing.
5. BSD-05: The system SHALL substituir `ui_badge` e `_badge` por `.badge` com variantes visuais e tons de tipo equivalentes.
6. BSD-06: The system SHALL substituir `ui_input` e `_input` por controles `.form-control` e rótulos/descrições/erros Bootstrap, mantendo IDs, `aria-describedby`, `aria-invalid`, valor, tipo e associação label-control.
7. BSD-07: The system SHALL substituir `ui_tabs` e `_tabs` por navegação `.nav` com `.nav-tabs` ou `.nav-pills`, mantendo links de navegação, rótulo da navegação e `aria-current="page"` no destino atual.
8. BSD-08: The system SHALL substituir `ui_toggle_group`, `_toggle_group`, `filter_group` e `filter_chip` por grupos Bootstrap `.btn-group`/`.btn-check` ou `.form-check` conforme o tipo de seleção, preservando inputs nativos, nomes, valores, estados marcados e submissão dos filtros.
9. BSD-09: The system SHALL substituir `ui_separator` e `_separator` por `.border-*` ou `<hr>` sem perder orientação ou semântica de separador.
10. BSD-10: The system SHALL substituir `_sidebar` e seus estilos de sidebar por navegação Bootstrap com `.offcanvas` em viewport estreito e `.collapse`/layout recolhível em viewport amplo, preservando alvo, estado anunciado, fechar, Esc, contenção/restauração de foco, inert, clique externo, responsividade e preferência persistida.
11. BSD-11: The system SHALL substituir `ui_pagination` e `page-actions` quando usados como apresentação de controles Bootstrap e preservar URLs, rótulos e navegação por teclado.
12. BSD-12: The system SHALL manter `icon_list` como ícone decorativo funcional no controle de menu ou substituí-lo por mecanismo Bootstrap sem adicionar gem de ícones ou dependência externa.
13. BSD-13: The system SHALL manter a organização de menu em grupos, incluindo o grupo “Decks” com TWDA e Meus decks, e os links atuais e condicionais conforme autenticação.
14. BSD-14: The system SHALL atualizar `test/helpers/ui_helper_test.rb`, testes de markup e demais asserções vinculadas ao kit para testar substitutos Bootstrap/ViewComponent, sem remover cobertura de comportamento, segurança, acessibilidade ou contratos de tela.
15. BSD-15: The system SHALL remover os oito partials `app/views/components/_{badge,button,card,input,separator,sidebar,tabs,toggle_group}.html.erb`, os métodos de componente de `UiHelper` e `CardsHelper#filter_group/#filter_chip`, e as regras `.ui-*` de `components.css`/`controls.css` somente depois que os substitutos e testes correspondentes estiverem presentes.

**Independent Test**: Renderizar cada tipo de componente reutilizável e verificar markup/classe Bootstrap, valores de formulário, slots de card, navegação atual, grupos de filtros e estados de sidebar com teste de componente/integração.

### P1: Migrar a identidade visual v2 sem regressão ⭐ MVP

**User Story**: Como usuário, quero manter a identidade e os fluxos da v2 durante a adoção do Bootstrap, para que a mudança de framework não apague o trabalho visual já aprovado.

**Why P1**: O kit está ligado à landing, navegação, filtros e ações de várias telas.

**Acceptance Criteria**:

1. BSD-16: The system SHALL integrar a gem `bootstrap` `~> 5.3`, `dartsass-rails`, Propshaft e `bootstrap.bundle` via importmap, com CSS compilado em `app/assets/builds`.
2. BSD-17: WHILE a aplicação for renderizada, the system SHALL usar `data-bs-theme="dark"` e mapear tokens da paleta vinho/carmesim e dos tons biblioteca verde/cripta marrom às variáveis Sass e `--bs-*` correspondentes.
3. BSD-18: The system SHALL preservar a landing da v2, com busca de cartas, seleção de cripta/biblioteca e atalhos de entrada para ambos os lados do jogo.
4. BSD-19: The system SHALL preservar o estado atual de navegação em links principais, sidebar e abas através de `aria-current` e indicador visual que não dependa apenas de cor.
5. BSD-20: The system SHALL preservar o rótulo associado em cada campo de senha e o link de salto para o conteúdo principal com destino `#conteudo`.
6. BSD-21: WHEN a sidebar for recolhida em viewport amplo THEN the system SHALL manter a preferência e sincronizar estado visual e `aria-expanded`.
7. BSD-22: WHEN a sidebar for aberta como offcanvas em viewport estreito THEN the system SHALL tornar o restante da página inerte, mover o foco para a navegação, conter Tab, fechar em Esc/clique externo/ação de fechar e restaurar foco ao gatilho.
8. BSD-23: The system SHALL manter contraste WCAG 2.2 AA em tema escuro para texto e controles, foco visível, navegação completa por teclado e `prefers-reduced-motion`.
9. BSD-24: The system SHALL migrar todas as telas existentes de layout, home, cards, TWDA decks/copies, decks, coleções, collection imports/items, deck imports, comparações, sugestões, accounts, sessions, passwords, registrations, confirmations e style profiles sem alterar rotas ou conteúdo funcional.

**Independent Test**: Testes de markup e acessibilidade cobrem login/senha, navegação, home, filtros de catálogo, decks, coleção e estados amplo/estreito da sidebar; gate final `bin/ci`.

### P1: Remover rastros antigos e atualizar documentação ⭐ MVP

**User Story**: Como mantenedor, quero que a documentação e os testes descrevam Bootstrap como a solução vigente, para não preservar instruções obsoletas do kit removido.

**Why P1**: O estado atual declara a arquitetura shadcn/ERB e proíbe Sass/gems, em conflito com a decisão de migração.

**Acceptance Criteria**:

1. BSD-25: The system SHALL atualizar `DESIGN.md`, `.impeccable/design.json` e `.impeccable/surfaces/app-views-layouts-application-html-erb.md` para documentar Bootstrap, Sass Rails, o tema e tokens atuais, mantendo a direção visual e os comportamentos aprovados.
2. BSD-26: The system SHALL atualizar specs e tarefas de design system que descrevem shadcn, Tailwind, ausência de Sass/gems ou CSS puro para registrar a implementação Bootstrap vigente sem apagar requisitos históricos necessários à rastreabilidade da demanda.
3. BSD-27: The system SHALL atualizar `.specs/STATE.md` para substituir as decisões de arquitetura incompatíveis AD-017 e AD-024 e as referências correlatas à implementação ERB shadcn/Tailwind por decisão Bootstrap/ViewComponent, sem apagar decisões da identidade visual v2 que continuam válidas.
4. BSD-28: The system SHALL deixar de conter referências normativas a shadcn ou Tailwind nos documentos de design ativos, no código ativo e nos testes após a migração; a referência ao framework no próprio histórico do changelog da feature permanece permitida quando necessária à rastreabilidade.
5. BSD-29: WHEN `bin/ci` for executado THEN the system SHALL concluir com código de saída zero.
6. BSD-30: The system SHALL migrar `app/views/layouts/mailer.html.erb` e `app/views/*_mailer/*.html.erb` para o estilo Bootstrap compatível com e-mail, preservando conteúdo e links.

**Independent Test**: Revisar resultados de busca de `shadcn` e `Tailwind` nos caminhos ativos acordados, conferir decisões do `STATE.md` e executar `bin/ci`.

### P1: Mailers HTML compatíveis com clientes de e-mail ⭐ MVP

**User Story**: Como destinatário de e-mails do VTES, quero mensagens HTML consistentes com o design system Bootstrap e legíveis no meu cliente de e-mail, para acessar com clareza confirmações e redefinições de senha.

**Why P1**: Q1 foi confirmada como incluída; estilos de web dependentes de JavaScript ou variáveis CSS não são confiáveis em clientes de e-mail.

**Acceptance Criteria**:

1. BSD-31: WHEN um mailer HTML for renderizado THEN the system SHALL aplicar estilos derivados dos tokens/componentes Bootstrap com CSS inline, ou CSS Sass compilado e inlinado no build/render, conforme a decisão de Design.
2. BSD-32: The system SHALL renderizar mailers sem depender de `data-bs-theme`, variáveis CSS (`--bs-*`), JavaScript ou folhas de estilo externas para apresentar conteúdo e links.
3. BSD-33: The system SHALL usar estrutura e larguras compatíveis com clientes de e-mail, incluindo layout baseado em tabelas e largura fixa ou limitada onde necessário.
4. BSD-34: The system SHALL preservar os templates `*.text.erb` e o conteúdo semântico correspondente nas partes HTML e texto dos mailers.
5. BSD-35: The system SHALL manter contraste WCAG 2.2 AA no texto e nos links dos mailers HTML, com links acessíveis por teclado e identificáveis sem depender apenas da cor.
6. BSD-36: WHEN os mailers forem testados THEN a suíte SHALL verificar renderização, assunto, URLs/links e presença das partes HTML e texto, sem regressão de conteúdo.

**Independent Test**: Os testes em `test/mailers` renderizam confirmação e redefinição de senha, e afirmam assunto, destinos dos links, texto e parte HTML; inspeção do HTML confirma estilos inline e ausência de dependência runtime de tema/JS.

### P1: Páginas públicas de erro independentes do pipeline ⭐ MVP

**User Story**: Como visitante que recebe um erro HTTP, quero que as páginas de erro mantenham a identidade Bootstrap mesmo quando os assets da aplicação falham, para continuar lendo a mensagem e usando seus links.

**Why P1**: As páginas `public/` são a saída de falha e não podem depender do mesmo pipeline de assets indisponível.

**Acceptance Criteria**:

1. BSD-37: WHEN Rails serve uma página estática de erro THEN the system SHALL referenciar uma folha de estilos estática em `public/`, acessível sem `app/assets` ou Propshaft em runtime.
2. BSD-38: The system SHALL compilar Bootstrap e os estilos das páginas de erro em `public/bootstrap-errors.css`, disponível como arquivo estático fora de `app/assets/builds`.
3. BSD-39: The system SHALL manter as páginas públicas de erro sem blocos ou atributos de estilo inline.
4. BSD-40: The system SHALL manter as páginas públicas de erro sem JavaScript.
5. BSD-41: The system SHALL apresentar as páginas públicas de erro com tema Bootstrap escuro.
6. BSD-42: The system SHALL manter contraste WCAG 2.2 AA em texto, links e controles das páginas públicas de erro.
7. BSD-43: The system SHALL declarar `lang="pt-BR"` em cada página pública de erro migrada.
8. BSD-44: The system SHALL preservar códigos HTTP, links funcionais e saída de erro correspondente em `400.html`, `404.html`, `406-unsupported-browser.html`, `422.html` e `500.html`.
9. BSD-45: WHEN as páginas públicas de erro forem testadas THEN the system SHALL verificar o markup Bootstrap, a referência ao CSS estático e a existência de `public/bootstrap-errors.css`.
10. BSD-46: WHEN uma resposta de exceção Rails for testada sem CSS de `app/assets/builds` THEN the system SHALL devolver o status e o documento de erro esperados e servir `public/bootstrap-errors.css` com sucesso.

**Independent Test**: Requisitar as cinco páginas de erro e o stylesheet estático; conferir tema, idioma, ausência de inline/JS, links, status, contraste e funcionamento da referência ao CSS sem build de assets da aplicação.

### P1: Exceções de superfície por canal e instalação isolada ⭐ MVP

**User Story**: Como destinatário de mailers e mantenedor da aplicação, quero que o e-mail use a superfície clara aprovada e que as dependências fiquem isoladas na worktree, para manter legibilidade e evitar alterações globais.

**Why P1**: Q3 definiu uma exceção visual para e-mail, e o caminho de instalação das gems foi aprovado pelo usuário.

**Acceptance Criteria**:

1. BSD-47: The system SHALL renderizar mailers HTML em superfície clara com fundo branco e acentos vinho/carmesim, como exceção ao tema escuro das telas web.
2. BSD-48: WHEN `bundle install` for executado para esta feature THEN the system SHALL instalar as três gems aprovadas e suas dependências em `vendor/bundle` dentro da worktree e compilar a extensão nativa de `pg`, sem alterar o gem home global.

**Independent Test**: Conferir os tokens CSS do mailer contra a decisão de Q3; inspecionar `.bundle/config`, caminho das gems e resultado da compilação de `pg` depois da instalação autorizada.

---

## Component Replacement Map

| Implementação atual | Localização/uso | Substituto Bootstrap 5.3 / `app/shared` |
| ------------------- | --------------- | --------------------------------------- |
| Badge | `app/views/components/_badge.html.erb`; `UiHelper#ui_badge`; `.ui-badge` | ViewComponent/partial compartilhado com `.badge`, `.bg-*` e tons biblioteca/cripta via tokens `--bs-*`. |
| Button | `_button`; `ui_button`, `ui_button_attributes`; `.ui-button` e variantes/tamanhos | ViewComponent Button; `.btn`, `.btn-primary`, `.btn-secondary`, `.btn-outline-*`, `.btn-link`, `.btn-sm`; preservar botões gerados por Rails helpers. |
| Card e slots | `_card`; `ui_card`, header/title/description/content/footer; `.ui-card*` | ViewComponent Card e slots; `.card`, `.card-header`, `.card-title`, `.card-body`, `.card-footer`; tons por tokens. |
| Input | `_input`; `ui_input`; `.ui-field`, `.ui-label`, `.ui-input`, description/error | ViewComponent FormField ou partial; `.form-label`, `.form-control`, `.form-text`, `.invalid-feedback`, atributos ARIA existentes. |
| Separator | `_separator`; `ui_separator`; `.ui-separator` | `<hr class="border-…">` ou elemento `.border-*`, mantendo horizontal/vertical. |
| Sidebar | `_sidebar`; `.sidebar*`, `.sidebar-menu/group/header`; `sidebar_controller.js`, layout trigger | Partial/VC de navegação usando `.offcanvas` estreito e `.collapse`/layout recolhível amplo; manter controller/comportamento ou substituto Stimulus equivalente. |
| Tabs | `_tabs`; `ui_tabs`; `.ui-tabs*` | Partial/VC com `.nav`, `.nav-tabs` ou `.nav-pills`; links de página e `aria-current`, sem role tab para navegação entre páginas. |
| Toggle group | `_toggle_group`; `ui_toggle_group`; `.ui-toggle-group*` | Partial/VC com `.btn-group` + `.btn-check` ou `.form-check`, preservando checkbox/radio e payload de filtros. |
| Paginação | `ui-pagination` em views; classes `.ui-pagination` | `.pagination`, `.page-item`, `.page-link`, preservando rotas e rótulos. |
| Grupos/chips de filtro | `CardsHelper#filter_group`, `#filter_chip`; `.filter-group.ui-card`, `.chips.ui-toggle-group`, `.ui-toggle-group-item` | Fieldset/legend com `.card` e checkboxes/radios `.btn-check` ou `.form-check`; manter ícones/glyphs decorativos e serialização atual. |
| `icon_list` | `UiHelper#icon_list`; gatilho da sidebar | Manter SVG inline decorativo ou equivalente sem nova dependência; não é componente shadcn. |
| Layout de ações | `.page-actions`, forms inline e variantes Rails | Utilitários Bootstrap `.d-flex`, `.gap-*`, `.btn`; manter composição e semântica de formulário. |

## Edge Cases

- IF uma substituição Bootstrap ainda não estiver implementada THEN o componente shadcn correspondente SHALL permanecer até o componente e seus testes de substituição existirem (BSD-15).
- IF uma navegação visualmente se parecer com tabs mas levar a outra página THEN o substituto SHALL usar links de `.nav-tabs`/`.nav-pills` e `aria-current`, sem semântica interativa de `role=tab` (BSD-07).
- IF filtros têm seleções múltiplas ou uma seleção única THEN o substituto SHALL manter respectivamente checkbox ou radio nativo e os mesmos parâmetros submetidos (BSD-08).
- IF o menu for fechado ou a largura passar entre modos sidebar/offcanvas THEN o estado e o foco SHALL ficar consistentes com o viewport e o gatilho (BSD-21, BSD-22).
- IF uma tela não escolhe o tema explicitamente THEN a raiz SHALL usar `data-bs-theme="dark"` (BSD-17).

## Implicit-Requirement Dimensions

- Estado/transição da sidebar: requisitos BSD-21 e BSD-22 cobrem recolher/expandir, abrir/fechar, foco, inert, persistência e viewport.
- Falha de compilação de Sass/asset ou carregamento JS: coberta pelo gate `bin/ci` (BSD-16, BSD-29).
- Autoload/sidecar/preview: BSD-02 exige descoberta e namespace sem colisão.
- Dados de formulário, retry, concorrência, expiração, auth e rate limits: N/A; não há mudança de domínio, persistência ou contrato de autorização.

## Requirement Traceability

| Requirement ID | Story | Phase | Status |
| -------------- | ----- | ----- | ------ |
| BSD-01 | P1: Substituir kit ERB inspirado em shadcn | Tasks (S2) | Implemented |
| BSD-02 | P1: Substituir kit ERB inspirado em shadcn | Tasks (S2) | Implemented |
| BSD-03 | P1: Substituir kit ERB inspirado em shadcn | Tasks (S2, S6) | Implemented |
| BSD-04 | P1: Substituir kit ERB inspirado em shadcn | Tasks (S3, S6) | Implemented |
| BSD-05 | P1: Substituir kit ERB inspirado em shadcn | Tasks (S2) | Implemented |
| BSD-06 | P1: Substituir kit ERB inspirado em shadcn | Tasks (S3, S6) | Implemented |
| BSD-07 | P1: Substituir kit ERB inspirado em shadcn | Tasks (S3, S8) | Implemented |
| BSD-08 | P1: Substituir kit ERB inspirado em shadcn | Tasks (S4, S6) | Implemented |
| BSD-09 | P1: Substituir kit ERB inspirado em shadcn | Tasks (S5) | Implemented |
| BSD-10 | P1: Substituir kit ERB inspirado em shadcn | Tasks (S5) | Implemented |
| BSD-11 | P1: Substituir kit ERB inspirado em shadcn | Tasks (S3, S7) | Implemented |
| BSD-12 | P1: Substituir kit ERB inspirado em shadcn | Tasks (S5) | Implemented |
| BSD-13 | P1: Substituir kit ERB inspirado em shadcn | Tasks (S5) | Implemented |
| BSD-14 | P1: Substituir kit ERB inspirado em shadcn | Tasks (S10) | Implemented |
| BSD-15 | P1: Substituir kit ERB inspirado em shadcn | Tasks (S10) | Implemented |
| BSD-16 | P1: Migrar a identidade visual v2 sem regressão | Tasks (S1) | Implemented |
| BSD-17 | P1: Migrar a identidade visual v2 sem regressão | Tasks (S1) | Implemented |
| BSD-18 | P1: Migrar a identidade visual v2 sem regressão | Tasks (S6) | Implemented |
| BSD-19 | P1: Migrar a identidade visual v2 sem regressão | Tasks (S5) | Implemented |
| BSD-20 | P1: Migrar a identidade visual v2 sem regressão | Tasks (S5, S8) | Implemented |
| BSD-21 | P1: Migrar a identidade visual v2 sem regressão | Tasks (S5) | Implemented |
| BSD-22 | P1: Migrar a identidade visual v2 sem regressão | Tasks (S5) | Implemented |
| BSD-23 | P1: Migrar a identidade visual v2 sem regressão | Tasks (S1, S8) | Implemented |
| BSD-24 | P1: Migrar a identidade visual v2 sem regressão | Tasks (S6, S7, S8) | Implemented |
| BSD-25 | P1: Remover rastros antigos e atualizar documentação | Tasks (S11) | Implemented |
| BSD-26 | P1: Remover rastros antigos e atualizar documentação | Tasks (S12) | Implemented |
| BSD-27 | P1: Remover rastros antigos e atualizar documentação | Tasks (S12) | Implemented |
| BSD-28 | P1: Remover rastros antigos e atualizar documentação | Tasks (S10, S12) | Implemented |
| BSD-29 | P1: Remover rastros antigos e atualizar documentação | Tasks (S12) | Implemented |
| BSD-30 | P1: Remover rastros antigos e atualizar documentação | Tasks (S9) | Implemented |
| BSD-31 | P1: Mailers HTML compatíveis com clientes de e-mail | Tasks (S9) | Implemented |
| BSD-32 | P1: Mailers HTML compatíveis com clientes de e-mail | Tasks (S9) | Implemented |
| BSD-33 | P1: Mailers HTML compatíveis com clientes de e-mail | Tasks (S9) | Implemented |
| BSD-34 | P1: Mailers HTML compatíveis com clientes de e-mail | Tasks (S9) | Implemented |
| BSD-35 | P1: Mailers HTML compatíveis com clientes de e-mail | Tasks (S9) | Implemented |
| BSD-36 | P1: Mailers HTML compatíveis com clientes de e-mail | Tasks (S9) | Implemented |
| BSD-37 | P1: Páginas públicas de erro independentes do pipeline | Tasks (S13) | Implemented |
| BSD-38 | P1: Páginas públicas de erro independentes do pipeline | Tasks (S13) | Implemented |
| BSD-39 | P1: Páginas públicas de erro independentes do pipeline | Tasks (S13) | Implemented |
| BSD-40 | P1: Páginas públicas de erro independentes do pipeline | Tasks (S13) | Implemented |
| BSD-41 | P1: Páginas públicas de erro independentes do pipeline | Tasks (S13) | Implemented |
| BSD-42 | P1: Páginas públicas de erro independentes do pipeline | Tasks (S13) | Implemented |
| BSD-43 | P1: Páginas públicas de erro independentes do pipeline | Tasks (S13) | Implemented |
| BSD-44 | P1: Páginas públicas de erro independentes do pipeline | Tasks (S13) | Implemented |
| BSD-45 | P1: Páginas públicas de erro independentes do pipeline | Tasks (S13) | Implemented |
| BSD-46 | P1: Páginas públicas de erro independentes do pipeline | Tasks (S13) | Implemented |
| BSD-47 | P1: Exceções de superfície por canal e instalação isolada | Tasks (S9) | Implemented |
| BSD-48 | P1: Exceções de superfície por canal e instalação isolada | Tasks (S1) | Implemented |

**ID format:** `BSD-NN`; cada critério de aceite tem ID único.

**Coverage:** 48 requisitos; 48 mapeados para as fatias S1-S13 de `tasks.md`; 48 Implemented, 0 pendentes. Verificação independente (check_proofs + Verifier) pendente.

## Success Criteria

- [ ] Cada componente/helper/CSS shadcn ativo tem substituto Bootstrap/ViewComponent identificado e aplicado antes da remoção.
- [ ] Sidebar recolhível, menu Decks, landing, tons verde/marrom, tema escuro e estado atual continuam funcionais.
- [ ] Tema, foco e controles atendem AA; labels de senha e skip link permanecem funcionais.
- [ ] Mailers HTML usam CSS inline compatível, preservam partes texto/HTML, assunto e links, e atendem contraste AA.
- [ ] As páginas públicas de erro funcionam com CSS estático servido por `public/` quando o build de assets da aplicação não está disponível.
- [ ] Os mailers são claros; o tema escuro continua nas telas web e os erros públicos usam Bootstrap escuro.
- [ ] Referências normativas ativas descrevem Bootstrap/ViewComponent em vez do kit shadcn/Tailwind.
- [ ] `bin/ci` termina com sucesso.
