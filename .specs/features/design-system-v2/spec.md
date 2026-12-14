# Design System v2 Specification

**Status:** Draft, aguardando aprovação do usuário (Specify). Nada foi implementado.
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
| 4 | Revisar o tema de cores do logo e do favicon. |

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

## Test Contract (restrições de markup)

Herda a tabela da v1. Pontos novos: `body > nav` é filho direto de `body` em `cards_controller_test.rb` e `design_system_markup_test.rb`; a sidebar mantém isso (ver P1 pendente); tabelas continuam irmãs, sem wrapper, e a ordem das colunas não muda.

## Assumptions & Open Questions

### Assumptions

- A: a sidebar substitui a barra superior em todas as telas, com a mesma lista de links e a mesma ordem lógica.
- B: o gradiente vale no fundo do hero e nos cards de atalho, e é uma borda/realce discreto no botão primário; o fundo do corpo continua `--bg-canvas` para não reduzir a legibilidade.
- C: o app não ganha dependência npm nem gem.

### Open Questions (pending decisions, para a aprovação)

| # | Pergunta | Default |
| - | -------- | ------- |
| P1 | A sidebar deve continuar `body > nav` (mantém os testes) ou o teste muda para `body > aside nav`? | Manter `body > nav`. |
| P2 | Usar as imagens das costas de carta como arte dos cards (direitos da Paradox/White Wolf) ou só as cores? | Só as cores. |
| P3 | O gradiente cobre o fundo da página inteira (como você descreveu) ou só hero e cards? | Hero e cards; fundo do corpo sólido. |
| P4 | Qual a cor final da moeda do logo: vinho `#360511` atual ou o âmbar/verde das costas de carta? | Moeda vinho e emblema em carmesim, com o gradiente só no hero. |
| P5 | Manter o carmesim `#ff5e6f` como acento de ação ou trocar para âmbar/teal? | Manter. |

## Requirement Traceability

| Requirement ID | Story | Phase | Status |
| -------------- | ----- | ----- | ------ |
| DSV-01 | P1: Fundação de tokens e componentes | - | Pending |
| DSV-02 | P1: Fundação de tokens e componentes | - | Pending |
| DSV-03 | P1: Fundação de tokens e componentes | - | Pending |
| DSV-04 | P1: Fundação de tokens e componentes | - | Pending |
| DSV-05 | P1: Menu lateral e landing | - | Pending |
| DSV-06 | P1: Menu lateral e landing | - | Pending |
| DSV-07 | P1: Menu lateral e landing | - | Pending |
| DSV-08 | P1: Aplicação nas telas atuais | - | Pending |
| DSV-09 | P1: Aplicação nas telas atuais | - | Pending |
| DSV-10 | P2: Logo, favicon e acabamento | - | Pending |
| DSV-11 | P2: Logo, favicon e acabamento | - | Pending |
| DSV-12 | P2: Logo, favicon e acabamento | - | Pending |
| DSV-13 | P2: Ativos de terceiros | - | Pending |

**ID format:** `DSV-NN`. **Coverage:** 13 total, 0 mapeados a tarefas, 13 sem mapeamento (a fase Tasks ainda não começou).
