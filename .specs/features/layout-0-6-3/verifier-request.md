# Pedido de Verifier independente: layout 0.6.3

- **Árvore:** `.worktrees/feature/layout-refinements-2`, branch `feature/layout-refinements-2`. Diff: `git diff 5b9e679..HEAD` (base `main`).
- **Requisitos:** `spec.md` LY3-01..31, N1..N4; respostas literais em `## Answers`. Provas: `proofs.md` (32 pass em `b653a5b`, 0 fail). Gate N3: 2217 runs, 17870 asserções, 0 falhas, EXIT=0.
- **Regras:** não editar código nem testes; escrever `verification.md` (só comportamento Major confirmado por sonda é achado, o resto é nota) e terminar com `validate_verification.py layout-0-6-3` saindo 0. Testes com `flock /tmp/vtes-test-db.lock`, banco do container na porta 5433 (senha lida do `docker inspect vtes-db`, nunca impressa). Não tocar no `vtes_development` nem no Ollama; a porta 3100 serve esta árvore: não derrubar.

## Onde sondar
- **N2, gravação no deck:** painel editável (LY3-22/23) e carta sugerida (LY3-12/29): nada grava sem ação do usuário; deck de outro usuário não é alcançado; volta só para conversa do próprio usuário.
- **N3/N4:** fontes recolhidas e não oficiais (LY3-14); recusa sem texto do modelo (LY3-15).
- **Estado no endereço (AD-082):** `panel`, `tab`, `highlight` com valores inesperados.
- **Ícones e disciplinas (LY3-30/31):** telas de outras specs (catálogo, TWDA, precons, sugestões, perfil) depois da troca de margem por `.icon-label`.
- **Provas fracas:** muitos requisitos visuais são provados por texto do CSS compilado, não por comportamento.

## Fora do alcance das provas (sem navegador, AD-014)
Rolagem única e campo sempre visível, alturas baixas, abas no celular, vidro e contraste, miniaturas, respiro e alinhamento dos ícones, menu dos três pontos.

## Também no diff, sem código de app
`deck-revisions/spec.md` e `layout-standardization/` (perguntas ao dono, nada implementado). Rodapé: `27b1cca` e `0c42861` são cherry-pick de `footer-layout`, fora da v0.6.2.

## Desvio de processo
Não há `tasks.md` nesta feature: cada melhoria virou uma fatia com commit próprio.
