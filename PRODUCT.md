# Product

<!-- impeccable:product-schema 1 -->

Fonte: rodada de entrevista de 2026-11-30 (respostas "tudo A" do usuário) e leitura do repositório. Os itens marcados **[confirmado]** foram respondidos ou ratificados pelo usuário. Os marcados **[inferido]** vêm do repositório (`README.md`, `.specs/ROADMAP.md`, `.specs/STATE.md`, `config/locales/pt-BR.yml`) e foram confirmados em bloco junto com a rodada.

## Platform

web

## Users

- **[confirmado]** Jogadores de Vampire: The Eternal Struggle (VTES) que montam decks e acompanham a própria coleção. Uso pessoal ou de um grupo fechado, não uma comunidade pública.
- **[confirmado]** Uso principal no desktop, durante a montagem e o estudo de decks. O uso no celular precisa funcionar, mas não é o cenário principal.

## Product Purpose

- **[inferido]** Plataforma para jogadores de VTES, na linha do VDB e do vtesdecks: catálogo de cartas, coleção pessoal e deckbuilder.
- **[inferido]** O sucesso é montar um deck legal e competitivo mais rápido, com sugestões apoiadas em decks vencedores de torneio e no estilo do próprio jogador.

## Positioning

- **[inferido]** Um deckbuilder inteligente que sugere cartas por coocorrência e sinergia na TWDA, condicionadas ao deck em edição e ponderadas pelo perfil de estilo derivado dos decks do próprio jogador.

## Operating Context

- **[inferido]** O catálogo vem do ZIP oficial da VEKN (`vtescsv_utf8.zip`) e os decks vencedores da TWDA via KRCG (`twda.json`), ambos importados por tarefas `bin/rails`.
- **[inferido]** Formato de deck em texto compatível com o ecossistema (`Crypt (N cards)` / `Library (N cards)`, AD-011), para importar e exportar.
- **[inferido]** Validação de legalidade pelo Rulebook V5 (cripta ≥ 12, biblioteca 60–90, grupos consecutivos).

## Capabilities and Constraints

- **[inferido]** Funções existentes:
  - Contas (cadastro, confirmação por e-mail, login, troca de senha).
  - Busca de cartas com filtros de cripta e biblioteca, e página da carta com impressões.
  - Coleção por impressão, com importação e exportação CSV.
  - Decks com CRUD, legalidade, estatísticas, importação/exportação em texto, decks públicos e comparação "tenho × falta".
  - Navegação e busca na TWDA, com cópia para os próprios decks.
  - Painel de sugestões e perfil de estilo.
- **[inferido]** Código, rotas e chaves de I18n em inglês; todo texto exibido em pt-BR (AD-007).
- **[inferido]** Stack: Rails 8.1, Propshaft, importmap, Turbo e Stimulus, PostgreSQL. Sem build de JavaScript ou CSS.
- **[inferido]** Sem testes de sistema em navegador (AD-014).
- **[inferido]** Futuro, fora do escopo atual: estatísticas de partidas, jogo online e motor de regras.

## Brand Commitments

- **[confirmado]** O nome exibido é só o texto "VTES". Não há logotipo próprio. VTES é marca do jogo, então nenhuma arte, logotipo ou ícone oficial ou de terceiros é usado como marca do produto.

## Evidence on Hand

- **[inferido]** Dados reais vêm dos arquivos de importação, ainda não versionados no repositório: o catálogo VEKN e a TWDA. Os caminhos para a verificação visual ainda não foram informados.
- **[inferido]** Não há depoimentos, usuários externos, métricas de uso nem material de divulgação. Nada disso pode ser inventado.

## Product Principles

1. **[inferido]** O deck do jogador é o centro: catálogo, coleção, TWDA e sugestões servem à montagem.
2. **[inferido]** Sugestões vêm de dados verificáveis (TWDA, coleção, estilo) e mostram de onde vêm.
3. **[inferido]** Densidade de informação acima de ornamento, porque o público é pequeno e experiente.
4. **[inferido]** Interoperar com o ecossistema VTES existente (formatos de texto, VEKN, KRCG).

## Accessibility & Inclusion

- **[confirmado]** WCAG 2.2 nível AA: contraste de 4,5:1 para texto e 3:1 para controles e foco, navegação completa por teclado, foco visível e `prefers-reduced-motion` respeitado.
- **[inferido]** Idioma da interface: pt-BR, declarado no documento (`lang="pt-BR"`).
