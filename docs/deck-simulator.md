# Simulador de compras

Em `/decks/:id/simulation`, para usuários logados, em deck próprio ou público. Nada é gravado: a variante e a seed vivem no endereço.

## O que calcula

- Chance de comprar pelo menos k cartas de um conjunto marcado (todas da cripta ou todas da biblioteca) em n compras, por Monte Carlo e pelo valor hipergeométrico exato.
- Para a cripta, por capacidade: média de vampiros e chance de pelo menos um entre os 4 da compra inicial.

Não considera turnos, combate, decisões dos jogadores nem chance de vitória.

## Reprodutibilidade

O mesmo conteúdo de deck, seed e número de amostras dá o mesmo resultado, na mesma versão do Ruby.

## Limites

Por padrão, até 200 cartas na cripta ou na biblioteca (`DECK_SIM_MAX_SECTION_CARDS`) e 200 cartas diferentes (`DECK_SIM_MAX_DISTINCT_CARDS`); o modo cripta pede pelo menos 4 cartas na cripta (`DECK_SIM_CRYPT_MIN_CARDS`, nunca menos que 4). Até 50 linhas acrescentadas à variante e seed de até 18 dígitos, fixos.

Esses limites, o número de amostras e a tolerância vêm das variáveis de ambiente descritas no [README](../README.md#simulador-de-compras). Em produção, `config/deploy.yml` as repassa.
