# Deck Simulator Design (I3)

**Reviewed**: review.md

Segue `vtes-intelligence/design.md` (Deck::Simulator): sem tabela, sem gem, sem JavaScript novo.

## Fluxo

```mermaid
flowchart TD
  G[GET /decks/:deck_id/simulation] --> A{logado?}
  A -- não --> S[login]
  A -- sim --> D{Deck.visible_to}
  D -- não --> N[404]
  D -- sim --> F[Deck::SimulationForm lê params]
  F -- sem mode --> P[formulário]
  F -- erro --> E[formulário com mensagens, 422, sem resultado]
  F -- seed vazia ou qty igual ao salvo --> R[redirect ao endereço canônico]
  F -- ok --> C[Deck::Simulator: salvo e variante] --> V[formulário com resultado]
```

## Componentes

| Peça | Local | Interface |
| --- | --- | --- |
| Configuração | `app/models/deck/simulation_settings.rb` | `Deck::SimulationSettings.current` → `from_env(ENV)`; `from_env(env, logger: Rails.logger)` → `Data(default_samples, min_samples, max_samples, tolerance_points, max_section_cards, max_distinct_cards, crypt_min_cards)`; mínimo da cripta abaixo de 4 é inválido; `config/deploy.yml` repassa as sete variáveis. Lida a cada pedido; vazio = default sem aviso |
| Exato | `app/models/deck/hypergeometric.rb` | `Deck::Hypergeometric.at_least(population:, successes:, draws:, at_least:)` → Float 0..1, por `Rational` sobre combinações inteiras |
| Amostragem | `app/models/deck/simulator.rb` | `new(lines, seed:, samples:)`; `lines` respondem a `card` e `quantity`; `draw_probability(section:, card_ids:, at_least:, draws:)` → `Estimate(monte_carlo, exact)`; `crypt_capacity_distribution` (4 compras) → `{ capacity => (average, average_exact, chance, chance_exact) }`, chave nil = sem capacidade. Cada chamada cria seu `Random.new(seed)` |
| Entrada | `app/models/deck/simulation_form.rb` | `new(deck, params, settings:)`; expõe `saved_lines`, `rows`, `variant_lines`, `errors`, `seed`, `samples`, `draws`, `at_least`, `card_ids`, `mode` (`probability`/`crypt`/nil), `canonical_params`, `canonical?` |
| Controller | `app/controllers/deck_simulations_controller.rb` | `show`; `resource :simulation, only: :show` em `decks` |
| Tela | `app/views/deck_simulations/show.html.erb` | formulário GET e resultado; `Components::ButtonComponent`; textos em `pt-BR.yml` sob `deck_simulations` |
| Entrada na UI | `app/views/decks/_header.html.erb` | botão "Simular" quando `authenticated?` |

## Parâmetros

`mode`, `seed`, `samples`, `n`, `k`, `cards[]` (ids), `qty[<card_id>]`, `add` (linhas `2x Nome`). `seed` vazia: gera `SecureRandom.random_number(10**9)` e redireciona. `qty` igual à quantidade salva sai do endereço. `samples` vazio = padrão; `n` vazio = 7 (biblioteca) ou 4 (cripta), limitado ao tamanho da seção; `k` vazio = 1. Parâmetro de tipo inesperado (array ou hash onde se espera texto, e o inverso) conta como inválido, nunca 500.

`add`: cada linha é resolvida como cripta e como biblioteca por `Catalog::CardReference`; vale se houver exatamente uma carta ativa. Carta já no deck soma à linha.

## Regras

- Limites de `n` e `k` valem contra a menor das seções comparadas (salvo e variante): n maior que a seção de qualquer das duas é erro.
- Os tetos (configuráveis; padrão 200 cartas por seção e 200 cartas distintas somando as duas seções) são conferidos antes de expandir qualquer linha e já no primeiro GET; se o deck salvo passa deles, a tela mostra só a mensagem, sem formulário (o formulário estouraria os 10 KB de query do Puma).
- Modo cripta: compara salvo e variante; qualquer das duas com menos cartas que o mínimo configurado (padrão 4) dá a mensagem do SIM-19 e nenhuma distribuição; capacidade ausente de um lado mostra 0 nele. Sem variante, mostra uma coluna.
- Cartas selecionáveis: as do salvo e as da variante. O formulário re-renderizado, também o de erro, lista as acrescentadas. Id fora dessas é campo `cards` inválido.
- Ao re-renderizar, `qty[id]` é preenchido com o valor antes dos acréscimos (parâmetro ou salvo), `add` mantém o texto, e carta que só existe por `add` não tem campo `qty`; reenviar dá a mesma variante.
- Amostragem: a seção vira um array ordenado por `card_id` (AD-068), uma posição por cópia; cada amostra é `population.sample(n, random:)`.
- Legalidade (SIM-13): `Deck::Legality.new(saved_lines, ruleset: deck.ruleset)`.

## Must never

| # | Mecanismo |
| --- | --- |
| N1 | Ação só GET; o form não chama `save`/`update`; a variante são objetos em memória (`Struct` com `card` e `quantity`), nunca `DeckCard` associado ao deck |
| N2 | `Deck.visible_to(Current.user).find` antes de ler qualquer parâmetro |
| N3 | Aviso fixo junto de todo resultado; nenhum texto de vitória |
| N4 | Máximo de amostras, tetos de 200 cartas por seção e 200 distintas, 50 linhas em `add`, seed de até 18 dígitos; pior caso com o máximo padrão (duas versões): 1,07 s em Ruby direto e 4,4 s no pedido completo no ambiente de teste. Aumentar `DECK_SIM_SAMPLES_MAX` aumenta isso em proporção |

## Testes

`test/models/deck/{simulation_settings,hypergeometric,simulator}_test.rb` e `test/controllers/deck_simulations_controller_test.rb` (o formulário é provado pelo controller), sem rede (EVAL-04 os roda no `bin/ci`).

## Risks & Concerns

| Risco | Mitigação |
| --- | --- |
| `Random`/`Array#sample` podem mudar entre versões do Ruby | AD-068 restringe a reprodutibilidade à mesma versão; nenhum teste fixa o número sorteado |
| Pedido custoso repetido por usuário logado | Só logado; custo limitado por N4; sem limite de taxa (fora da spec) |
