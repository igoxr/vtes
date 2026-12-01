# Design System Context

**Gathered:** 2026-11-30. O usuário respondeu "tudo A" ao questionário Q0–Q9, repassado pelo Orquestrador.
**Spec:** `.specs/features/design-system/spec.md`
**Produto:** `PRODUCT.md` na raiz.
**Status:** Decisões confirmadas. Aguarda aprovação da spec para seguir a Design.

---

## Feature Boundary

Um design system em CSS puro: tokens em custom properties e estilos base por seletor de elemento, derivados do documento do usuário e ajustados para WCAG 2.2 AA. Ele é aplicado pelo layout às 38 views e às 5 páginas `public/*.html`, sem mudar texto existente, rota nem comportamento. Componentes com classe nas views ficam fora, com exceção de `.button--primary`, `.flash` e da classe de erro. Também ficam fora as demandas B (admin TWDA) e C (categorias de estratégia).

## Enquadramento impeccable

- **Modo da superfície:** Operate.
- **Autoridade visual atual:** nenhuma; o CSS está vazio.
- **Direção:** fixada pelo documento, com paleta, tipografia, raios e componentes dados. Sem `concept-seed`. Build code-led.
- **`PRODUCT.md`:** criado após a rodada de entrevista.
- **`DESIGN.md`:** escrito só ao final, a partir do que foi construído.

---

## Implementation Decisions

### Produto (Q0 = A)

- Público: uso pessoal ou grupo fechado. A densidade de informação pode ser alta, sem onboarding.
- Contexto: desktop como uso principal, celular aceitável. A largura de 1440px é a prioridade, e 390px precisa funcionar.
- Acessibilidade: WCAG 2.2 AA.

### Marca e escopo (Q1 = A, Q2 = A)

- Cabeçalho só com o texto "VTES". Sem logotipo, monograma ou troca de `public/icon.svg`.
- Escopo de fundação global: tokens, estilos por elemento, remoção dos 15 estilos inline e `.button--primary` no envio principal de cada página (no máximo um por página), nas 38 views e nas 5 páginas estáticas.
- Switch, badge `--accent-subtle`, painéis, segmented control, paginação estilizada e placeholder de turbo-frame (a opção B) ficam fora.

### Tema e fontes (Q3 = A, Q4 = A)

- Só tema escuro, com `color-scheme: dark`.
- Pilha de fontes do sistema (sans e mono). Diverge do §3 do documento por decisão do usuário. Sem download e sem CDN.

### Contraste (Q5–Q7 e foco = A)

- `--text-on-accent: #0d0d0e` (6,23 / 6,97).
- `--text-muted: #8a8a93` (4,52–5,68).
- `--border-control: #6d6d71` (3,00–3,77) em `input`, `select`, `textarea` e checkbox. `--border-subtle` só nos divisores de layout.
- Foco: contorno `:focus-visible` de 2px laranja com afastamento de 2px. O anel de 14% é só reforço decorativo.

### Cores de estado (Q8 = A)

- `--danger: #f87171`, `--success: #4ade80` e `--warning: #fbbf24`, separados do acento.

### Verificação visual (Q9 = A)

- Screenshots manuais num banco descartável (`vtes_design_review`) populado com o ZIP da VEKN e o `twda.json`. Nunca em `vtes_development`.
- **Dependência aberta:** o usuário ainda não informou os caminhos dos dois arquivos. Isso só afeta DSY-60–62. Os caminhos são pedidos antes da verificação e não bloqueiam Design nem Execute.

### Agent's Discretion

Defaults do agente que o usuário não decidiu explicitamente, registrados com `Confirmed? = n` na spec para aprovação junto com ela:

- Regra de "envio principal".
- Botão de excluir em `--danger`.
- Links neutros sublinhados.
- Barra de navegação de 56px que rola com a página, com "VTES" como primeiro link.
- `main` e o atalho "Pular para o conteúdo".
- Rolagem horizontal de `main` para tabelas largas.
- Classes do flash.
- Selo ⚠ em `--warning`.
- Tamanhos em `rem`.
- `prefers-reduced-motion`.
- Tokens copiados nas páginas estáticas.
- Nome do banco descartável.

### Declined / Undiscussed Gray Areas → Assumptions

Nenhuma área foi recusada. Os pontos não perguntados estão em Agent's Discretion e na tabela Assumptions da spec.

---

## Inventário de telas

| Área | Views |
| ---- | ----- |
| Layout | `layouts/application.html.erb` (`nav`, flash) |
| Início | `home/show` |
| Conta | `sessions/new`, `registrations/new`, `passwords/new` e `edit`, `confirmations/new`, `accounts/show` |
| Catálogo | `cards/index`, `_search_form`, `_results`, `show`, `_printings`, `_deck_form`, `not_found` |
| Coleção | `collections/show`, `collection_items/edit`, `collection_imports/new` e `show`, `_rows` |
| Decks | `decks/index`, `new`, `edit`, `show`, `_form`, `_section`, `_legality`, `_statistics`; `deck_imports/new` e `preview`; `deck_comparisons/show` |
| Sugestões e estilo | `deck_suggestions/show`, `style_profiles/show`, `_buckets` |
| TWDA | `twda_decks/index`, `show`, `not_found`; `twda_deck_copies/new` |
| Estáticas | `public/400`, `404`, `406-unsupported-browser`, `422`, `500.html` |
| Fora | E-mails (`layouts/mailer`, `passwords_mailer`, `user_mailer`) |

---

## Specific References

- Documento do usuário, §1–§6: paleta, tipografia, espaçamento de 4px, raios, header de 56–64px, inputs de 40–44px, botões primário, secundário e ghost, transição de 150ms.
- Referência: atmosfera escura modular e laranja só na ação principal e no estado ativo. Nada de conteúdo, marca ou ícone dela vai para o produto.

---

## Deferred Ideas

- Componentes com classe da opção B: switch para "Priorizar meu estilo", badge, painéis, segmented control nas abas Cripta/Biblioteca, paginação.
- Fontes do documento (Inter ou Geist self-hosted).
- Tema claro.
- Stepper, quando surgir um fluxo em etapas.
- Biblioteca de ícones.
