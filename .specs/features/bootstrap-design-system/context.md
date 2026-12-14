# Bootstrap Design System Context

**Gathered:** 2026-12-14
**Spec:** `.specs/features/bootstrap-design-system/spec.md`
**Status:** Ready for Design — spec aprovada; Q1 confirmou inclusão dos mailers HTML.

---

## Feature Boundary

Substituir o kit de componentes ERB inspirado em shadcn presente na `main` por Bootstrap 5.3 e componentes ViewComponent/partials compartilhados em `app/shared`; atualizar as telas, incluindo os mailers HTML, e referências de design afetadas. Remover cada implementação antiga somente depois de existir substituto funcional e cobertura correspondente. Preservar os comportamentos e a identidade visual da v2. Categorias de estratégia e administração TWDA ficam fora.

## Current Repository Evidence

- A worktree está na branch `main`, commit `c1166e2`; o diff desde `c523be8` contém a entrega da demanda design-system v2.
- O kit está em `app/views/components/_{badge,button,card,input,separator,sidebar,tabs,toggle_group}.html.erb`.
- `app/helpers/ui_helper.rb` oferece `ui_button`, `ui_button_attributes`, `ui_card` e slots de card, `ui_badge`, `ui_input`, `ui_toggle_group`, `ui_tabs`, `ui_separator` e `icon_list`.
- `CardsHelper#filter_group` e `#filter_chip` em `app/helpers/cards_helper.rb` geram grupos e itens com classes `ui-*` e `data-slot`.
- `app/assets/stylesheets/components.css` contém o kit `.ui-*`, estilos de sidebar, paginação, filtros e landing; `controls.css` contém regras que selecionam `.ui-button`; `base.css` compõe o layout da página/sidebar; `tokens.css` define vinho/carmesim, verde da biblioteca e marrom da cripta.
- `app/views/layouts/application.html.erb` inclui topbar, gatilho de menu, sidebar, conteúdo, flash e footer. `app/javascript/controllers/sidebar_controller.js` implementa persistência, modo estreito tipo sheet, foco, inert, Esc e clique externo.
- Testes específicos estão em `test/helpers/ui_helper_test.rb` e `test/integration/design_system_markup_test.rb`; testes de contraste em `test/integration/design_tokens_contrast_test.rb` também cobrem a paleta atual.
- `DESIGN.md`, `.impeccable/design.json`, `.impeccable/surfaces/app-views-layouts-application-html-erb.md`, `.specs/STATE.md` e specs da fundação/v2 ainda descrevem CSS customizado, shadcn ou proibição de Sass/gems.

## Implementation Decisions

### Integração

- Gem `bootstrap` `~> 5.3`, `dartsass-rails`, Propshaft e `bootstrap.bundle` por importmap.
- Sass compilado em `app/assets/builds`.
- As únicas gems novas permitidas são `bootstrap`, `dartsass-rails`, `view_component` e as respectivas dependências transitivas; instalar na worktree após aprovação de spec e design. Sem instalação global.
- ViewComponent fica sob `app/shared`, com autoload/eager-load e preview path mínimos; suportar ERB sidecar e namespace Zeitwerk sem colisões.

### Paleta e superfície preservadas

- A aplicação permanece dark-only via `data-bs-theme="dark"`.
- Preservar identidade vinho/carmesim e as cores verde de biblioteca/marrom de cripta, mapeadas para Sass e variáveis Bootstrap `--bs-*`.
- Preservar landing, busca e seleção de cripta/biblioteca, atalhos de catálogo e grupos/filtros.
- Não reinterpretar essa paleta como modo claro ou como uma nova função de alternância de tema.

### Mailers HTML incluídos com restrições de CSS de e-mail

- Q1 confirmada pelo usuário: incluir `app/views/layouts/mailer.html.erb` e `app/views/*_mailer/*.html.erb` na migração Bootstrap.
- Os mailers usam CSS inline ou CSS Sass compilado e inlinado no build/render; Design escolhe a abordagem.
- O HTML de e-mail não pode depender de `data-bs-theme`, variáveis CSS `--bs-*`, JavaScript ou stylesheet externo.
- Usar tabelas e largura fixa/limitada onde necessário para compatibilidade; manter links acessíveis e contraste AA.
- Preservar as partes `*.text.erb` e testar assunto, conteúdo, links e partes HTML/texto em `test/mailers`.

### Mapeamento do kit para Bootstrap e app/shared

| Atual | Destino |
| ----- | ------- |
| `ui_button`, `_button`, `.ui-button` | ViewComponent Button; `.btn` e variantes `btn-primary`, `btn-secondary`, `btn-outline-*`, `btn-link`/ghost e destructive. |
| `ui_card`, slots de card, `_card`, `.ui-card*` | ViewComponent Card com slots; `.card`, `.card-header`, `.card-title`, `.card-body`, `.card-footer`; tons verde/marrom pelos tokens. |
| `ui_badge`, `_badge`, `.ui-badge` | ViewComponent/partial Badge; `.badge` e variantes Bootstrap. |
| `ui_input`, `_input`, `.ui-field*` | ViewComponent FormField/partial; `.form-label`, `.form-control`, `.form-text`, `.invalid-feedback`, preservando associações ARIA. |
| `ui_tabs`, `_tabs`, `.ui-tabs*` | `.nav` + `.nav-tabs` ou `.nav-pills`; links de página com `aria-current`. |
| `ui_toggle_group`, `_toggle_group`, `filter_group`, `filter_chip` | `.btn-group`/`.btn-check` ou `.form-check` para checkbox/radio, mantendo nome, valor e estado submetido. |
| `ui_separator`, `_separator`, `.ui-separator` | `<hr>` ou `.border-*`, mantendo orientação e semântica. |
| `_sidebar`, `.sidebar*`, `sidebar_controller.js` | `.offcanvas` em tela estreita e `.collapse`/layout recolhível amplo; preservar toda interação e preferência. |
| `.ui-pagination` | `.pagination`, `.page-item`, `.page-link`. |
| `.page-actions` e forms com helper Bootstrap | Utilitários `.d-flex`, `.gap-*` e `.btn`, preservando formulários Rails. |
| `icon_list` | Manter SVG inline decorativo ou equivalente; não adicionar dependência de ícones. |

### Remoção ordenada

- Substituir em telas e testes antes de apagar partials, métodos de helper ou CSS `ui-*`.
- Migrar asserts de `test/helpers/ui_helper_test.rb` para testes do ViewComponent e manter asserts equivalentes de markup/integração, além de `bin/ci`.
- Atualizar DESIGN.md, JSON de design, brief de superfície, specs de design-system e design-system-v2 e estado arquitetural em STATE.md.
- As decisões AD-017 e AD-024 descrevem arquitetura incompatível; substituí-las por nova decisão sobre Bootstrap/ViewComponent. Preservar AD-025..AD-027 e demais decisões visuais ainda válidas.
- Referências históricas ficam apenas quando necessárias à trilha de decisão; documentos ativos não devem orientar novas mudanças para shadcn/Tailwind.

### Agent's Discretion

- Escolher ViewComponent ou partial para cada composição reutilizável, com a opção mais simples que preserve slots e semântica.
- Definir organização dos pontos de entrada Sass, nomes dos tokens Bootstrap e estrutura mínima de previews.
- Manter ou adaptar o controller Stimulus da sidebar se o comportamento Bootstrap equivalente não cobrir o contrato v2.

### Declined / Undiscussed Gray Areas → Assumptions

- As páginas de erro estáticas `public/*.html` não usam layout Rails; migrá-las apenas se a adoção Bootstrap puder ser servida pelo pipeline previsto sem duplicação inadequada. A confirmar no Design como parte da cobertura “todas as telas”.
- Referências de specs já encerradas podem ter valor histórico. Atualizar afirmações normativas ativas para Bootstrap, preservando as citações estritamente necessárias para explicar a decisão anterior.

## Specific References

- Pedido original: “Desinstale o shadcn/ui e instale o Bootstrap components ( https://github.com/twbs/bootstrap-rubygem ) atualize o design system atualizando as referências para o Bootstrap. crie um diretório app/shared para manter os components/partials a serem reutilizados na aplicação (use a skill impeccable no processo de atualização do design e da aplicação)”
- Fato novo: implementação ERB inspirada em shadcn foi entregue na demanda design-system v2 e está na `main` desde `c1166e2`; a leitura anterior da base `c523be8` está superada.
- Identidade vigente: `DESIGN.md`, `.impeccable/design.json`, `.specs/features/design-system-v2/design.md` e `AD-024..AD-027` em `.specs/STATE.md`.

## Deferred Ideas

Nenhuma função de produto nova. A troca de framework mantém os fluxos da v2 existentes.

## Pending decisions

Nenhuma. Q1 sobre mailers HTML foi confirmada como incluída.
