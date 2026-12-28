# Rotina de versões

Toda entrega mesclada na `main` sobe a versão, inclusive a só de documentação. SemVer: **major** para
mudança incompatível, **minor** para funcionalidade nova, **patch** para correção.

## No fechamento da entrega, antes do merge

1. Atualize a branch com a `main` (rebase). Worktrees paralelos podem escolher o mesmo número, então o
   bump vem sempre depois do rebase.
2. Suba a versão: `bin/bump patch`, `minor` ou `major`.
3. No topo do `CHANGELOG.md`, crie a seção `## X.Y.Z`, **sem data**, com os itens em `### Adicionado`,
   `### Modificado`, `### Corrigido` ou `### Segurança`.
4. Date a versão anterior: `## X.Y.Z - AAAA-MM-DD HH:MM`, horário de Brasília, pela tag dela:

   ```sh
   TZ=America/Sao_Paulo git for-each-ref --format='%(taggerdate:format-local:%Y-%m-%d %H:%M)' refs/tags/vX.Y.Z
   ```

   Nunca estime. Se a versão anterior não ganhou tag, marque `## X.Y.Z - Sem publicação`, leve para a
   versão nova os itens que interessam a quem usa e não crie mais a tag dela.
5. Confira o número: `bin/check-version --base main`. Fica fora do `bin/ci`, porque na própria `main`
   a versão é igual à da base.
6. Rode `bin/ci`, faça o commit de `VERSION` e `CHANGELOG.md` juntos e faça o merge local na `main`.

## Publicar

Publicar é criar a tag anotada. A tag e o push **exigem autorização nomeada do dono, a cada vez**;
aprovar spec, tarefa ou merge não autoriza.

```sh
git switch main
bin/check-version --tag "v$(cat VERSION)"
git tag -a "v$(cat VERSION)" -m "v$(cat VERSION)"
git push origin main
git push origin "v$(cat VERSION)"
```

Uma tag por vez, nunca `git push --tags`.

## Como escrever os itens

Escreva para quem usa o sistema: o que passa a poder fazer ou o que deixou de falhar. Sem nome de
componente ou arquivo, número de issue ou PR, link, negrito, crase ou código de vulnerabilidade. A
página `/changelog` é pública: em "Segurança", diga que houve reforço, sem descrever o problema.

## Histórico anterior à 0.1.0

As seções `0.0.1` a `0.0.17` do `CHANGELOG.md` são uma exceção à regra das datas (AD-066): cada uma é
uma entrega anterior à rotina de versões e leva a data do commit do último trabalho visível dela,
no horário de Brasília. Elas não têm tag, e nenhuma deve ser criada.
