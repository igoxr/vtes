---
version: 1
slug: "app-views-layouts-application-html-erb"
primary_target: "app/views/layouts/application.html.erb"
related_targets: []
---

## Escopo

- Superfície: layout da aplicação (`app/views/layouts/application.html.erb`), que alcança as 38 views HTML; as 5 páginas `public/*.html` recebem uma cópia dos tokens e da base.
- Modo: **Operate**. Build code-led, sem comp.
- Visitante: jogador de VTES no desktop, em sessões longas de montagem e estudo de decks, muitas vezes à noite. Tarefa: achar a carta, comparar com a coleção e decidir o que entra no deck.
- Restrições: WCAG 2.2 AA; só tema escuro; pilha de fontes do sistema; CSS puro (Propshaft), sem npm, Sass, Tailwind, gem, fonte web ou ícone.

## Direction contract

- **THESIS:** uma bancada de montagem de decks. Tabelas densas e legíveis em grafite, e laranja só onde há decisão: a ação principal, o foco e o lugar atual. Recusa o dashboard de cards genérico e o "neon sobre preto" com bordas brilhantes.
- **OWN-WORLD:** camadas de grafite `#0d0d0e` → `#141416` → `#1c1c1f` → `#242428`, separadas por bordas de 1px e sem sombras. Texto em `#f4f4f6`, `#a1a1aa` e `#8a8a93`. Acento mandarina `#ff5a1f` com texto escuro `#0d0d0e`. Cabeçalhos de tabela e labels em micro-label caixa alta com +0,06em. Algarismos tabulares. Raio de 8px nos controles. Pilha sans do sistema.
- **STORY:** o jogador acha a carta, compara com a coleção e decide o que entra no deck. Sabe sempre em que página está e qual é a única ação principal da página.
- **FIRST VIEWPORT (catálogo, 1440px):**
  - Barra de 56px em `--bg-surface` com borda inferior de 1px: "VTES" à esquerda, seguido dos links Catálogo, Decks vencedores, Minha coleção e Meus decks. O item atual tem a barra mandarina.
  - Abaixo vêm o h1 de 22px, as abas Cripta/Biblioteca (a atual com a mesma barra) e o formulário de busca, com o único botão laranja.
  - Por fim, a tabela de resultados em largura total, com cabeçalho em micro-label.
- **FORM:** `seed: none (pinned)`. Palavras do brief que fixam a direção: "*Dark Mode* monocromático em tons de carvão e grafite profundo"; "Laranja vibrante/mandarina aplicado com parcimônia exclusivamente para estados ativos, foco, ações primárias e indicadores de progresso"; "Técnica, modular, limpa e orientada à produtividade".
- **FINISH:** unreviewed and undocumented is unfinished; this build ends with the finish review, the verdict, DESIGN.md, and every shipping raster carrying its provenance

## Momento memorável

Signature move: o traço mandarina de 2px marca onde você está e onde você age. A mesma espessura e cor aparecem como barra inferior no item atual da navegação e na aba Cripta/Biblioteca selecionada (`aria-current`) e como contorno de foco. Não depende só de cor (forma mais peso 600) e sobrevive a `forced-colors`.

## Decisões em aberto

- Caminhos do ZIP da VEKN e do `twda.json` para as capturas de DSY-60 (banco `vtes_design_review`).
- Linguagem qualitativa do `DESIGN.md`, escrito só ao final.
