# release-0-1-1 verification

verified_sha: f30fcddd1dc703eed157fcad878c89f5a5dd03b7
**Verdict**: PASS
**Proofs**: `proofs.md` at f30fcdd
**Verifier**: independent sub-agent (author != verifier)

## Findings

| Finding | Probe | Fix | Closed |
| --- | --- | --- | --- |

## Notes

- DEP-01 e N1, sondados: comparados os `Gemfile.lock` de 289b978 e HEAD, só mudam nokogiri 1.19.7 -> 1.19.8 (as 6 plataformas) e puma 8.1.2 -> 8.1.3; `Gemfile` intacto; `bin/bundler-audit` sem vulnerabilidades.
- UI-01 e N2, sondados no Chrome com o CSS compilado, numa página estática com a mesma marcação do item (não a `/changelog` servida): a 1600 e 1280 px o item ocupa toda a lista (1566 e 1246 px), enquanto o item sem `mw-100`, o parágrafo e outro `li` seguem em 577 px (72ch); a 500 px, sem rolagem horizontal. Nenhuma folha de estilo mudou.
- Rotina de versões: branch contém a `main` local; `bin/check-version --base main` aceita 0.1.1; a data de 0.1.0 (2026-12-28 10:12) é a da tag v0.1.0; 0.1.1 está sem data. Itens do histórico neutros, sem vulnerabilidade, issue, link nem componente.
- O teste da DEP-01 exige versão mínima (`>=`), não a exata, e não cobre N1; a exatidão foi conferida pela comparação dos lockfiles.
- O teste da UI-01 confere a classe `mw-100`, não a largura renderizada.
- `bin/ci` não foi reexecutado aqui: o verde vem da linha Build de `proofs.md`.
