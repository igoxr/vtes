# Simulador de compras

Em `/decks/:id/simulation`, para usuários logados, em deck próprio ou público. Nada é gravado: a variante e a seed vivem no endereço.

## O que calcula

- Chance de comprar pelo menos k cartas de um conjunto marcado (todas da cripta ou todas da biblioteca) em n compras, por Monte Carlo e pelo valor hipergeométrico exato.
- Para a cripta, por capacidade: média de vampiros e chance de pelo menos um entre os 4 da compra inicial.

Não considera turnos, combate, decisões dos jogadores nem chance de vitória.

## Reprodutibilidade

O mesmo conteúdo de deck, seed e número de amostras dá o mesmo resultado, na mesma versão do Ruby.

## Limites

Até 200 cartas na cripta, 200 na biblioteca e 200 cartas diferentes; até 50 linhas acrescentadas à variante; seed de até 18 dígitos. O número de amostras e a tolerância vêm das variáveis de ambiente descritas no [README](../README.md#simulador-de-compras).
