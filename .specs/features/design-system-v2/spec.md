# Design System v2 Specification

> **Nota de vigência (2026-12-15):** documento histórico. O design system vigente é Bootstrap 5.3 (gem `bootstrap`, Sass compilado pelo `dartsass-rails`, tema escuro por `data-bs-theme="dark"`, componentes ViewComponent em `app/shared`), definido em `.specs/features/bootstrap-design-system/` e na AD-028 de `.specs/STATE.md`. As afirmações normativas abaixo sobre CSS puro sem framework, sem Sass ou gem nova, cascata por `@layer` e o kit de componentes ERB anterior (AD-017, AD-024) foram superadas pela AD-028; os requisitos ficam como registro histórico e para a rastreabilidade das demandas.

**Status:** Aprovada pelo usuário em 2026-12-14 e implementada (T1 a T14, ver `tasks.md`); verificação independente final e UAT pendentes.
**Fonte do pedido:** "melhoria do design system do site" com base em `/home/igo.rodrigues/Downloads/vtes-assistent` (`card-crypt.png`, `card-library.jpg`, `card-background.jpg`, `landpage.png`, `menu.png` e duas páginas salvas do Veo3), usando a biblioteca de componentes shadcn. As referências são inspiração: nenhuma marca, arte ou imagem de terceiros é copiada sem confirmação (DSV-09).
**Base:** `.specs/features/design-system/` (v1, aprovada e implementada), AD-017 a AD-023 em `.specs/STATE.md`, `DESIGN.md`.

## Problem Statement

O design system v1 entrega tokens, acessibilidade e uma identidade escura vinho/carmesim, mas as telas são formulários e tabelas sem hierarquia de componentes: o menu é uma barra superior simples, a home é uma página sem ação, não há cards, e a identidade das duas metades do jogo (cripta e biblioteca) só aparece como texto. As referências mostram um menu lateral com seções (Veo3), uma landing com busca central e atalhos em duas colunas (ReelMuse) e as costas das cartas de cripta (âmbar) e de biblioteca (verde-azulado).

## Decisões do usuário (2026-12-14)

| # | Decisão |
| - | ------- |
| 1 | shadcn como **linguagem de componentes em ERB**: anatomia, variantes e acessibilidade do shadcn, reimplementadas em partials ERB e CSS dos nossos tokens. Sem React, Tailwind, Node nem `components.json` (AD-017 e Propshaft preservados). |
| 2 | Escopo: cards de cripta/biblioteca, menu lateral (Veo3), landing page (ReelMuse) e aplicação nas telas atuais. |
| 3 | Um **gradiente único da marca**, diagonal: a biblioteca no canto superior esquerdo, em tons claros; a cripta na diagonal inferior direita, em tons escuros. |
| 4 | Revisar o tema de cores do logo e do favicon: âmbar + verde acompanhando o logo, com criatividade, **mantendo backup** do logo e do favicon atuais para reverter. |
| 5 | Sidebar continua `body > nav` (P1 = sim). |
| 6 | Só as **cores** das costas de carta; nenhuma imagem delas. O **logo** entra como background (marca-d'água). O rodapé mantém as referências da fonte e o aviso de trabalho de fã, no formato do trecho `rd-legal` fornecido pelo usuário. |
| 7 | O gradiente cobre o **fundo da página inteira**, com transparência medida para não agredir a legibilidade, guiado pela skill impeccable. |
| 8 | Acento de ação permanece `#ff5e6f` (P5 = manter). |
| 9 | Pedido posterior: **menu duplo** (barra superior fixa `body > nav` + sidebar recolhível em `<aside>`), rodapé fixo e compacto. |
| 10 | Pedido posterior: o gradiente do usuário no `body` (valores literais), visível inteiro; o box com vidro (`studio-box`) só como opção para os grupos de filtro; texto sobre o gradiente usa tintas próprias medidas (`--text-on-wash*`). |
| 11 | Pedido posterior: tema por tipo: Biblioteca em verde e Cripta em marrom (`data-kind`); Biblioteca antes de Cripta no menu; grupo **Decks** (Vencedores, Meus decks). |

## Goals

- [ ] Um kit de componentes ERB (button, card, badge, input, toggle group, tabs, separator, sidebar, sheet) com as variantes do shadcn, documentado e usado nas telas.
- [ ] Menu lateral recolhível, landing com busca e atalhos, e cards de cripta/biblioteca com o gradiente da marca.
- [ ] Catálogo, TWDA, decks e coleção migrados para os componentes sem mudar rota, texto ou comportamento.
- [ ] Logo, favicon e `theme-color` coerentes com a paleta nova.
- [ ] WCAG 2.2 AA mantido (contraste sobre o gradiente incluído) e `bin/ci` verde sem asserção removida ou afrouxada.

## Out of Scope

| Feature | Reason |
| ------- | ------ |
| React, Tailwind, Node, `npx shadcn init`, `components.json` | Decisão 1. O shadcn não se aplica direto a Rails/ERB. |
| Front separado, API/JSON para UI | Fora desta feature. |
| Tema claro e alternância de tema | Mantém a decisão da v1 (só escuro). |
| Fontes web por CDN ou self-hosted além das de ícones já aprovadas (AD-022) | Mantém AD-019. |
| Geração de imagem ou vídeo (a landing de referência é de um produto de IA) | Só a estrutura de layout é referência. |
| Categorias de estratégia (demanda C) e admin da TWDA (demanda B) | Pausadas pelo usuário. |
| Teste de sistema em navegador | AD-014 mantida; verificação visual manual por captura. |

## Paleta e gradiente (proposta, medida das referências)

| Papel | Cripta (âmbar) | Biblioteca (verde-azulado) |
| ----- | -------------- | -------------------------- |
| Tom escuro | `#1c181d` a `#3d2d22` | `#060c0d` a `#0e2925` |
| Tom médio | `#89612e` | `#235d56` |
| Tom claro | `#c4a984` | `#96aba2` |

Gradiente: `linear-gradient(135deg, <biblioteca clara> 0%, <biblioteca média> 35%, <transição> 55%, <cripta média> 75%, <cripta escura> 100%)`. Os valores finais e a transição ficam para o Design; cada parada de cor precisa de contraste mínimo medido contra o texto que cai sobre ela.

## User Stories

### P1: Fundação de tokens e componentes ⭐ MVP

**Acceptance Criteria**

1. The system SHALL declarar em `tokens.css` os tokens de cripta e biblioteca (escuro, médio, claro) e `--gradient-brand` (DSV-01).
2. The system SHALL oferecer partials ERB em `app/views/components/` (e helpers) para button (variantes default, secondary, outline, ghost, destructive; tamanhos sm, default, lg), card (header, title, description, content, footer), badge, input, toggle group, tabs, separator, sidebar e sheet, com a anatomia e os `data-slot` do shadcn (DSV-02).
3. The system SHALL implementar os componentes só com ERB, CSS em `@layer` e, para interação (recolher sidebar, abrir sheet), Stimulus por importmap, sem build step (DSV-03).
4. The test suite SHALL medir o contraste do texto sobre cada parada do gradiente e falhar abaixo de 4,5:1, e SHALL manter a paridade de tokens com `public/*.html` (DSV-04).

**Independent Test**: teste Minitest de contraste do gradiente; trocar uma parada por um tom claro demais deve falhá-lo.

### P1: Menu lateral e landing ⭐ MVP

**Acceptance Criteria**

1. The system SHALL apresentar a navegação em uma sidebar com seções (Início, Cartas: Cripta e Biblioteca, Decks vencedores e, autenticado, Minha coleção e Meus decks), recolhível, com `aria-current`, rótulo de navegação e operação por teclado; em telas estreitas vira sheet (DSV-05).
2. The system SHALL apresentar em `/` um hero com o logo, uma caixa de busca que envia ao catálogo e dois cards de atalho lado a lado (Cripta e Biblioteca) com o gradiente da marca e seta (DSV-06).
3. The system SHALL desenhar os cards de cripta e biblioteca com a identidade de cor de cada lado e o gradiente diagonal entre eles, sem copiar a arte das cartas (DSV-07).

### P1: Aplicação nas telas atuais ⭐ MVP

**Acceptance Criteria**

1. The system SHALL migrar formulários, botões, chips, tabelas e abas do catálogo, TWDA, decks e coleção para os componentes, sem alterar rotas, textos, nomes de parâmetro ou comportamento (DSV-08).
2. The system SHALL manter verdes todos os testes existentes, alterando um teste só quando o markup que ele congela mudar por decisão registrada, com o motivo no commit (DSV-09).

### P2: Logo, favicon e acabamento

**Acceptance Criteria**

1. The system SHALL revisar a cor da moeda, do emblema, do `icon.svg`, dos PNG, do `theme-color` e do manifest para a paleta nova (DSV-10).
2. The system SHALL respeitar `prefers-reduced-motion` e `forced-colors` nos novos componentes e nos gradientes (DSV-11).
3. The system SHALL registrar a verificação visual (1440, 390 e 320px, foco e hover) em `validation.md`, por captura manual (AD-014) (DSV-12).

### P2: Ativos de terceiros

**Acceptance Criteria**

1. The system SHALL usar das referências só medidas de cor e estrutura de layout; imagens, marcas e textos das referências só entram depois de confirmação do usuário (DSV-13).

### P2: Rodapé e fundo

**Acceptance Criteria**

1. The system SHALL manter no rodapé o selo Dark Pack com link, o aviso de trabalho de fã (gratuito, sem fins comerciais, sem vínculo com a Paradox Interactive nem com a Black Chantry Productions), o crédito das imagens e ícones à KRCG e o aviso de direitos em inglês com `translate="no"`, no formato do trecho `rd-legal` fornecido (DSV-14).
2. The system SHALL manter backup do logo e do favicon atuais em `public/branding/v1/` e documentar como reverter (DSV-15).
3. The system SHALL aplicar o gradiente diagonal (biblioteca clara no canto superior esquerdo, cripta escura no inferior direito) ao fundo da página inteira por uma camada fixa translúcida com alfa máximo 0,18, com o logo em marca-d'água, e um teste SHALL falhar se o texto primário, secundário ou mudo ficar abaixo de 4,5:1 sobre qualquer parada composta (DSV-16).

---

## Test Contract (restrições de markup)

Herda a tabela da v1. Pontos novos: `body > nav` é filho direto de `body` em `cards_controller_test.rb` e `design_system_markup_test.rb`; a barra superior mantém isso e a sidebar fica em `<aside>`; tabelas continuam irmãs, sem wrapper, e a ordem das colunas não muda.

## Assumptions & Open Questions

Open questions: none.

### Assumptions

- A: a barra superior continua o único `body > nav` (fixa); a sidebar fica em `<aside>` com `<nav aria-label="Seções">` (decisão 9). Ordem: Biblioteca antes de Cripta; grupo Decks com Vencedores e Meus decks.
- B: o fundo da página é o gradiente do usuário no `body` (decisão 10), com o logo em marca-d'água; barra, sidebar e rodapé são opacos, e o texto de página usa `--text-on-wash` (5,10:1) e `--text-on-wash-secondary` (4,66:1) no pior ponto `#1d7b70`; só as caixas de filtro usam vidro, sobre piso preto que garante o texto mudo (4,57:1).
- C: o app não ganha dependência npm nem gem.
- D: o texto do rodapé usa o nome do app (VTES) no lugar de "A Meia Lua", que é de outro site; o selo Dark Pack é a imagem `dark-pack.png` da referência, copiada para `public/` por decisão do usuário (6).
- E: o carmesim `#ff5e6f` e o botão `#d60f35` não mudam; âmbar e verde entram no logo, nos cards de atalho, no gradiente e em realces por tipo de carta.

- Revisão do usuário no UAT: a paleta final do logo e o foco carmesim sobre o gradiente (ver AD-027).

## Requirement Traceability

| Requirement ID | Story | Phase | Status |
| -------------- | ----- | ----- | ------ |
| DSV-01 | P1: Fundação de tokens e componentes | 1 | Implemented |
| DSV-02 | P1: Fundação de tokens e componentes | 2 | Implemented |
| DSV-03 | P1: Fundação de tokens e componentes | 2 | Implemented |
| DSV-04 | P1: Fundação de tokens e componentes | 1 | Implemented |
| DSV-05 | P1: Menu lateral e landing | 2 | Implemented |
| DSV-06 | P1: Menu lateral e landing | 3 | Implemented |
| DSV-07 | P1: Menu lateral e landing | 3 | Implemented |
| DSV-08 | P1: Aplicação nas telas atuais | 3 | Implemented |
| DSV-09 | P1: Aplicação nas telas atuais | 3 | Implemented |
| DSV-10 | P2: Logo, favicon e acabamento | 1 | Implemented |
| DSV-11 | P2: Logo, favicon e acabamento | 4 | Implemented |
| DSV-12 | P2: Logo, favicon e acabamento | 4 | Implemented |
| DSV-13 | P2: Ativos de terceiros | 1 | Implemented |
| DSV-14 | P2: Rodapé e fundo | 1 | Implemented |
| DSV-15 | P2: Rodapé e fundo | 1 | Implemented |
| DSV-16 | P2: Rodapé e fundo | 1 | Implemented |

**ID format:** `DSV-NN`. **Coverage:** 16 total, 16 mapeados a tarefas (ver `design.md`), 0 sem mapeamento (a fase Tasks ainda não começou).
