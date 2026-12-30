# Rodapé: tag em badge e créditos sob o aviso

**Approved**: 2026-12-30 - user: "aprovo a spec do rodapé, siga com o push e o PR" (transmitida pelo coordenador)

## Problem Statement

No rodapé, a tag de versão é um link de texto solto e a apresentação de "Créditos e direitos" não ocupa o espaço sob o aviso e a tag. O dono pediu um badge e o conteúdo dos créditos abaixo dos dois.

## Goals

- [ ] A versão é um badge preenchido, sem quebra de linha, centralizado na vertical.
- [ ] Os créditos abertos ocupam a largura do aviso mais a da tag.

## Out of Scope

| Feature | Reason |
| --- | --- |
| Textos do rodapé (inclusive o negrito do esboço) | "O restante está excelente" |
| `id="legalWrapper"`, `role="contentinfo"` e a div intermediária do esboço | o `<footer>` já é o landmark; aninhar o `<details>` numa coluna é o que o impede de atravessar até a tag |
| Verificação visual em navegador | AD-014 e pedido do coordenador |

---

## Must never

| # | Must never | Criterion |
| --- | --- | --- |
| N1 | a tag deixar de ser o link para o histórico, com o nome acessível | FTR-01 |
| N2 | o rodapé fechado ficar mais alto que o selo, o que desalinha a sidebar | FTR-04 |

## External behavior

None - nenhuma chamada a terceiro.

## Assumptions & Open Questions

| Assumption / decision | Chosen default | Rationale | Confirmed? |
| --- | --- | --- | --- |
| Q1: estrutura (o app tinha uma linha só e painel para cima; o esboço põe os créditos sob o aviso) | A: como o esboço, com o painel abaixo, dentro do rodapé | segue o esboço e a frase "ocupasse o espaço abaixo" | y - Q1 |
| Q2: tema do badge ("parecido com o botão direitos") | A: preenchido primário, como os botões | regra do dono: botões filled | y - Q2 |

**Open questions:** none - all resolved or logged above.

## Answers

- Q1 estrutura (A: como o esboço, painel abaixo dentro do rodapé): "aprovo a spec do rodapé, siga com o push e o PR" - criteria FTR-02, FTR-03, FTR-04
- Q2 tema do badge (A: preenchido primário): "aprovo a spec do rodapé, siga com o push e o PR" - criteria FTR-01

Relato do coordenador junto da aprovação: "Q1=A e Q2=A ficam como estão, sem troca. Ele viu o layout na 3100."

## User Stories

### P1: Rodapé reorganizado ⭐ MVP

**User Story**: As a pessoa usuária, I want a versão em badge e os créditos sob o aviso so that o rodapé fique organizado.

**Acceptance Criteria**:

1. **FTR-01** The system SHALL mostrar a versão como `.badge` preenchido em `--action-primary` com texto `--text-on-action` (`--action-primary-hover` em hover e foco), sem quebra de linha e centralizado na vertical, mantendo o link para `/changelog` e o nome acessível.
2. **FTR-02** WHILE os créditos estão fechados, the system SHALL mostrar o selo, o aviso em uma linha com reticências com "Créditos e direitos" abaixo dele, e a versão à direita, centralizada nas duas linhas.
3. **FTR-03** WHEN a pessoa abre "Créditos e direitos" THEN the system SHALL mostrar o painel abaixo, no fluxo do rodapé, ocupando as colunas do aviso e da versão, sem limite de 72ch, com altura máxima de 50vh e rolagem.
4. **FTR-04** WHILE os créditos estão fechados, the system SHALL manter a altura das duas linhas dentro dos 44px do selo (`--footer-height` inalterado).

**Independent Test**: abrir qualquer tela, ver o badge e abrir "Créditos e direitos".

---

## Sources

- Item 85, pedido do dono: "Quero que melhore o layout do rodapé. Abaixo segue um esboço de como eu gostaria que ficasse o rodapé. O elemento da tag deve ser um badge. Contexto sem quebra de linha, alinhado ao centro verticalmente, com temas parecidos com o botão direitos. Gostaria que a apresentação do Details ocupasse o espaço abaixo, tanto do texto do fanmade, quanto do botão. No presente momento ele está ficando alinhado ao texto somente do parágrafo. Eu gostaria que ele ocupasse o espaço também abaixo do botão. O restante está excelente."

---

**Run footer**: `flock /tmp/vtes-test-db.lock env PGHOST=127.0.0.1 PGPORT=5433 PGUSER=postgres PGPASSWORD="$(docker inspect vtes-db --format '{{range .Config.Env}}{{println .}}{{end}}' | sed -n 's/^POSTGRES_PASSWORD=//p')" RAILS_ENV=test PARALLEL_WORKERS=2 bin/rails test test/integration/footer_layout_test.rb test/integration/version_indicator_test.rb -v | sed "s/#test_/# /; s/_/ /g"`
**Build**: `flock /tmp/vtes-test-db.lock env PGHOST=127.0.0.1 PGPORT=5433 PGUSER=postgres PGPASSWORD="$(docker inspect vtes-db --format '{{range .Config.Env}}{{println .}}{{end}}' | sed -n 's/^POSTGRES_PASSWORD=//p')" RAILS_ENV=test PARALLEL_WORKERS=2 bin/ci`
