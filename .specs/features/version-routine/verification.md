# Version Routine verification

verified_sha: 48a244f2c5dcd8bb72fedab720a5e10f3f675cb7
fix_pass_sha: c9e2eb62bb2936bb211c2455009f80237a28bb3f
**Verdict**: FAIL
**Proofs**: `proofs.md` at 2415dbd
**Verifier**: independent sub-agent (author != verifier)

## Findings

| Finding | Probe | Fix | Closed |
| --- | --- | --- | --- |
| A recusa da CHG-10 deixa passar número de issue ou PR e endereço em formas comuns; a página publicaria o texto (N3) | `ChangelogRules.problems` com versão 1.0.0 e um item por vez: `Issue: 12`, `PR: 7`, `issue número 3`, `Veja bit.ly/abc`, `Veja vtes.gg/x` e `Veja exemplo.ai` voltam sem nenhum problema (esperado: recusados, CHG-10). `PR nº 7`, `PR#7` e `exemplo.com.br` são recusados | em `FORBIDDEN` (`test/test_helpers/changelog_rules.rb`), aceitar `:` e `número` entre a palavra issue/PR e os dígitos, e reconhecer domínio seguido de caminho e mais terminações além da lista atual, mantendo aceito "Decks com 12 cartas, em X.Y.Z." | c9e2eb6 |

## Notes

- O `CHANGELOG.md` atual não tem nenhuma dessas formas: nada está exposto hoje.
- CHG-08: tudo antes do primeiro `## ` válido é tratado como apresentação. Com o primeiro título digitado `##0.10.0`, a página responde 200 sem essa versão, sem aviso e sem log. Não é achado porque a spec não define a apresentação (o arquivo do repositório tem uma e o handoff do FinCore a isenta) e a regra da CHG-09 recusa o arquivo ("a primeira versão deveria ser 0.2.0").
- CHG-08: `## 01.2.3` é aceito como título; a spec só proíbe zeros à esquerda em `VERSION`.
- CHG-08: o motivo "nenhuma versão no arquivo" não traz número de linha; não há linha a apontar.
- CHG-10: itens de versão "Sem publicação" não são conferidos; a página omite essas versões, então N3 se mantém.
- `bin/bump` sem o arquivo `VERSION` sai com código 1, mas com o erro cru do Ruby em vez de uma mensagem.
- Sondas que se comportaram: partida com `VERSION` ausente, vazio, `1.2`, `01.2.3`, `v1.2.3` e `1.2.3-rc1` (falha); `bin/bump` e `bin/check-version` num repositório temporário (0.10.0 acima de 0.1.0, igual, menor, ref inexistente, base sem `VERSION`, tags, sem commit nem tag criados); HTML num item exibido como texto; caminho ilegível do histórico com 200 e aviso.
- Lidos, não sondados: posição e sobreposição do indicador a 320, 768 e 1280 px (VER-04), sem navegador nesta verificação.
