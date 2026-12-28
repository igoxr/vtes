# Version Routine Specification

## Problem Statement

O vtes não tem número de versão, histórico de mudanças nem como saber, pela tela, o que está rodando. O dono quer a rotina de versões do FinCore, adaptada ao vtes, porque após cada entrega há push da `main` e uma tag de versão.

## Goals

- [ ] Toda tela do layout da aplicação mostra a versão em execução, no rodapé, à direita, com link para o histórico.
- [ ] O histórico de versões é uma página alimentada só pelo `CHANGELOG.md`.
- [ ] Subir a versão e conferir o número se faz com dois scripts, sem gem nova.

## Out of Scope

| Feature | Reason |
| --- | --- |
| `GET /revision`, tabela `releases`, data gravada pela aplicação | Sem hospedagem real (`config/deploy.yml` tem os valores de exemplo do Kamal); pendente de Q2/Q3 |
| Workflows do GitHub (`version.yml`, `ci.yml`, publicação), deploy hook, `bin/deploy-staging` | Não existe `.github`, o merge é local; escrever no GitHub é proibido sem aprovação nomeada; pendente de Q3/Q4 |
| Gem `bump` ou qualquer gem nova | Pedido do dono: sem gem nova |
| Shell do FinCore (sidebar, topbar, `_footer`, `_page_header`, `uncoverFocus`, tokens `--fc-*`, tema claro) | O vtes já tem layout próprio, rodapé sticky e `scroll-padding-block`, e só tema escuro |
| Geração automática do texto pelos commits, Markdown por biblioteca, aviso de versão nova, edição pela aplicação, paginação, busca, item de menu | Fora de escopo também no FinCore |
| Teste de navegador | Pedido do dono |

---

## Must never

| # | Must never | Criterion |
| --- | --- | --- |
| N1 | `CHANGELOG.md` ausente ou inválido derrubar a aplicação | CHG-07 |
| N2 | HTML escrito num item ser interpretado pela página | CHG-06 |
| N3 | A página publicar referência a vulnerabilidade, issue, PR ou link | CHG-10 |
| N4 | Um script de versão fazer commit, tag ou push | VER-06 |

## External behavior

None - nenhum terceiro é chamado; `bin/check-version` só lê o repositório git local.

## Assumptions & Open Questions

Os critérios abaixo seguem a recomendação de cada pergunta ainda aberta (`n`). Uma resposta diferente os altera antes da aprovação.

| Assumption / decision | Chosen default | Rationale | Confirmed? |
| --- | --- | --- | --- |
| Q1 Versão inicial e histórico | `0.1.0`, com uma única seção que resume o que já existe | Não há tags; reconstruir versões passadas seria inventar | n |
| Q2 O que é "publicada" e a origem da data | Publicar é criar a tag anotada `vX.Y.Z`; a versão atual fica sem data e a anterior recebe, no bump seguinte, a data e hora da tag dela (horário de Brasília) | Não há deploy real | n |
| Q3 `/revision`, `releases` e publicação automática | Fora de escopo até haver hospedagem | Dependem do SHA e do disparo do provedor | n |
| Q4 Onde cobrar o aumento de versão | `bin/check-version --base main` como passo do fechamento; fora do `bin/ci` | No CI, a própria `main` e toda branch sem bump falhariam | n |
| Q5 O que exige bump e quando | Toda entrega mesclada na `main`, inclusive só de documentação; bump no fechamento, depois do rebase | Worktrees paralelos podem escolher o mesmo número | n |
| Q6 Push da `main` e tag após cada entrega | Autorização nomeada a cada vez; o guia só lista os comandos | A proibição vigente vale até o dono decidir | n |
| Q7 Quem lê `/changelog` | Todos, inclusive sem login | Decisão do FinCore; o texto não tem dado pessoal | n |
| Q8 Apresentação dos grupos | Badge com a palavra (Novidade, Melhoria, Correção, Segurança); um `h1` na página e um `h2` por versão; sem botão "Entrar" (o topo já o oferece) | Acrônimos FEA/ENC/FIX/SEC do FinCore não têm legenda | n |
| Q9 O que nunca pode acontecer | N1 a N4 | Lista proposta | n |

**Open questions:** Q1 a Q9 (linhas `n`).

## Answers

Q1 a Q9 enviadas ao coordenador para o dono; sem resposta ainda. Do pedido da tarefa:

- Q0 Gems: "Sem gem nova." - criteria VER-05, VER-07 (`bin/bump` em Ruby puro) / Out of Scope

## Decisões decorrentes do código

- `config.time_zone` não muda; as datas do `CHANGELOG.md` são lidas e exibidas em Brasília só nesta rotina (mudar o fuso global afeta telas e testes).
- `VERSION` e `CHANGELOG.md` entram na imagem pelo `COPY . .`; o `.dockerignore` não os exclui.

---

## User Stories

### P1: Versão na tela ⭐ MVP

**User Story**: Como pessoa usuária, quero ver a versão no rodapé para saber o que está em uso.

**Acceptance Criteria**:

1. **VER-01** The system SHALL ler o número de `VERSION` uma única vez, na partida.
2. **VER-02** IF `VERSION` não existe ou não é `X.Y.Z` sem zeros à esquerda THEN the system SHALL falhar na partida.
3. **VER-03** The system SHALL mostrar `vX.Y.Z` uma única vez, à direita no rodapé do layout da aplicação, com e sem sessão, como link para `/changelog` de nome acessível `vX.Y.Z, histórico de versões` e ícone decorativo.
4. **VER-04** The system SHALL manter no rodapé o selo Dark Pack, o aviso de fã e "Créditos e direitos", sem sobreposição do indicador em 320, 768 e 1280 px de largura.

**Independent Test**: abrir a página inicial com e sem sessão e conferir o rodapé.

### P1: Subir e conferir a versão ⭐ MVP

**User Story**: Como mantenedor, quero subir e conferir o número por script para não repetir nem retroceder versão.

**Acceptance Criteria**:

1. **VER-05** WHEN `bin/bump patch`, `minor` ou `major` roda THEN the system SHALL gravar em `VERSION` o próximo número SemVer, zerando as partes à direita.
2. **VER-06** The system SHALL limitar `bin/bump` e `bin/check-version` a não criar commit, tag nem push.
3. **VER-07** IF `bin/bump` recebe argumento ausente ou diferente de `patch`, `minor` e `major` THEN the system SHALL sair com código diferente de zero sem alterar `VERSION`.
4. **VER-08** WHEN `bin/check-version --base <ref>` roda e `VERSION` é maior, na comparação numérica, que o do ref, ou o ref não tem `VERSION`, THEN the system SHALL sair com código 0.
5. **VER-09** IF `VERSION` é igual ou menor que o do ref, ou o ref não existe, THEN the system SHALL sair com código diferente de zero e dizer o motivo.
6. **VER-10** WHEN `bin/check-version --tag <tag>` roda THEN the system SHALL sair com código 0 somente se a tag for `v` seguido do conteúdo de `VERSION`.

**Independent Test**: rodar os scripts num repositório git temporário.

### P1: Histórico de versões ⭐ MVP

**User Story**: Como pessoa usuária, quero ler o que mudou em cada versão, em linguagem de uso.

**Acceptance Criteria**:

1. **CHG-01** WHEN qualquer visitante abre `/changelog` THEN the system SHALL responder 200 com o título "Histórico de versões", no layout com ou sem sessão conforme a sessão dele.
2. **CHG-02** The system SHALL listar as versões da maior para a menor em ordem numérica (0.10.0 acima de 0.9.0), lendo `CHANGELOG.md` a cada visita.
3. **CHG-03** WHEN uma versão está marcada "Sem publicação" THEN the system SHALL omiti-la da página.
4. **CHG-04** WHEN uma versão tem data no arquivo THEN the system SHALL mostrar "Publicada em DD/MM/AAAA às HH:MM" em um elemento `time`; a versão atual sem data mostra "Data de publicação ainda não registrada".
5. **CHG-05** The system SHALL mostrar os itens de cada versão na ordem Adicionado, Modificado, Corrigido, Segurança, cada um com o badge do grupo por extenso.
6. **CHG-06** The system SHALL exibir o texto dos itens escapado.
7. **CHG-07** IF `CHANGELOG.md` está ausente ou fora do formato THEN the system SHALL responder 200 com o aviso "O histórico de versões não está disponível agora." e registrar o motivo no log.
8. **CHG-08** IF o arquivo tem título de versão inválido, data impossível, grupo desconhecido, item fora de grupo (exceto em versão "Sem publicação"), texto fora de item ou nenhuma versão THEN the system SHALL tratá-lo como fora do formato, com o número da linha no motivo.
9. **CHG-09** The system SHALL ter no `CHANGELOG.md` do repositório a versão de `VERSION` como primeira seção, sem data nem marcador, e as demais em ordem decrescente, cada uma com data não futura ou "Sem publicação".
10. **CHG-10** The system SHALL recusar, no teste do `CHANGELOG.md` do repositório, item com crase, negrito, link, endereço, número de issue ou PR, `CVE-` ou `GHSA-`, e versão publicada sem item.

**Independent Test**: abrir `/changelog` sem sessão; trocar o arquivo lido por um inválido e reabrir.

### P2: Guia do processo

**User Story**: Como mantenedor, quero os passos escritos para repetir a rotina a cada entrega.

**Acceptance Criteria**:

1. **VER-11** The system SHALL ter em `docs/versioning.md` os passos: rebase, `bin/bump`, seção nova no `CHANGELOG.md`, data da versão anterior, `bin/check-version --base main`, merge, e a tag anotada e o push como operações que exigem a autorização do dono.

---

## Sources

- `/home/igo.rodrigues/Downloads/fincore-versionamento-handoff.md` - rotina do FinCore 0.7.0, lida e não executada no vtes; é referência a adaptar, sem telas vinculantes (os desenhos em texto são do layout do FinCore).
