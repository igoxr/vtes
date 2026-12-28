# Changelog Backfill verification

verified_sha: 2c6dd3b9cd5b804a3eb41d0a7a9fb85bbf0e8da2
**Verdict**: PASS
**Proofs**: `proofs.md` at fd8873f
**Verifier**: independent sub-agent (author != verifier)

## Findings

None - uma sonda descartável no HEAD: GET `/changelog` sem sessão (200, 18 datas em ordem decrescente) e recálculo, pelo git, da contagem de commits visíveis e da data do último commit das 18 linhas da tabela, comparadas às seções (18 de 18 iguais).

## Notes

- Os 60 itens das seções 0.0.x e os 3 da 0.1.1 foram conferidos contra os commits da entrega: todos pelo assunto, e os menos óbvios também pela mensagem completa ou pelo código. Nenhum descreve falha de segurança nem cita issue ou link. As notas abaixo são de texto: nenhum critério HIST fixa a redação desses itens.
- 0.0.16, Adicionado, "confirmação antes de remover o deck": não é novidade. A 0.0.15 já pedia confirmação (`turbo_confirm` em `app/views/decks/show.html.erb` no `9960d2f`); `bd87231` só a trocou por uma janela da própria página. Sugestão: retirar o trecho ou dizer, em Modificado, "A confirmação para remover o deck passa a abrir numa janela da própria página.".
- 0.0.16, Adicionado, "sugestões dos decks vencedores para adicionar": o painel já estava na página do deck desde a 0.0.6 (`09b7f27`); o novo é a lista compacta com o botão Adicionar (`16de1c6`, `8cdcb15`). Sugestão: "Na página do deck, botão para adicionar direto as cartas sugeridas.".
- 0.0.16 e 0.0.10, Corrigido: as mensagens dos commits indicam defeitos criados, ao menos em parte, pelo redesenho da própria entrega (0.0.16: `c3a725f`, `37fbae0`, `c0c030f`; 0.0.10: `ee936a3`, `d8c1320`, sobre o gradiente e o menu lateral novos). Quem usava a versão anterior não os viu assim. Sugestão: retirar os dois itens ou levá-los para Modificado.
- 0.0.16, "ícones oficiais de disciplina e tipo": os SVGs vêm da KRCG, sob o acordo Dark Pack (`5e6d920`, LAY-42). Sugestão: "novos ícones de disciplina e tipo".
- 0.0.10, Adicionado, "Página inicial com busca e atalhos": a página inicial existia desde a 0.0.1 (`318572c`), só com boas-vindas; o novo são a busca e os atalhos (`181fb1b`). Sugestão: "Busca e atalhos para cripta e biblioteca na página inicial.".
- Imprecisões menores, sem ajuste necessário: 0.0.15 só identifica a estratégia de deck legal e sem carta banida (`2dc3436`); 0.0.12 não tem trilha nas páginas de não encontrado (`f4b368c`); 0.0.1 mantinha em inglês as páginas de erro estáticas, até a 0.0.11 (`54bf311`).
- `bin/check-version --base v0.1.0` passa; `--base main` falha por construção, por decisão do dono (sem bump), e não foi tratado como achado.
- A suíte e o `bin/ci` não foram repetidos nesta verificação: vale o resultado de `proofs.md`.
