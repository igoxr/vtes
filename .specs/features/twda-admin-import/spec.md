# TWDA Admin Import Specification

**Approved**: 2026-12-19 - user: "Aprovar" (emenda TAI-17..19)

## Problem Statement

A TWDA só pode ser importada pela tarefa `twda:import` com um arquivo local, e o app ainda não tem papel administrativo. A demanda B deve permitir que administradores enviem uma fonte TWDA com segurança, acompanhem a importação fora da requisição web e consultem quem executou cada carga e seu resultado. Esse registro também é pré-requisito da I1.

## Goals

- [ ] Permitir que apenas administradores iniciem e consultem importações TWDA pela interface autenticada.
- [ ] Receber a fonte por upload validado, processá-la em segundo plano e remover o arquivo temporário ao final.
- [ ] Registrar e exibir o resultado de cada execução conforme a retenção escolhida pelo usuário.

## Out of Scope

| Feature | Reason |
| ------- | ------ |
| Sincronização automática ou download da KRCG | A sincronização agendada pertence à I1; o upload manual permanece disponível. |
| Corrigir ou editar registros TWDA pela interface | A fonte KRCG continua autoritativa; esta tela apenas inicia e acompanha importações. |
| Categoria estratégica de arquétipo | Pertence à demanda C. |
| Interface para criar, editar ou administrar papéis | Papéis são concedidos e revogados por rake; esta demanda autoriza os papéis `admin` e `moderator` nas operações definidas, sem UI de gestão. |
| Importação síncrona em uma requisição web | Q8 = A; o fluxo usa Solid Queue em segundo plano. |
| Progresso percentual dentro do parser | O importador atual não publica etapas; qualquer mudança de contrato além do necessário depende de decisão e design. |

---

## Must never

| # | Must never | Criterion |
| --- | --- | --- |
| N1 | Uma pessoa sem papel autorizado iniciar importação; `moderator` pode somente consultar histórico. | TAI-13, TAI-14 |
| N2 | Conteúdo de upload ser usado como caminho de arquivo ou escapar do armazenamento temporário atribuído à execução. | TAI-04 |
| N3 | Uma falha ou carga concorrente deixar dados TWDA parcialmente atualizados. | TAI-07 |

## External behavior

| Behavior relied on | Verified by | Evidence |
| --- | --- | --- |
| Solid Queue executa jobs persistentes e pode retomar processamento após reinício do worker conforme sua configuração operacional | doc | Fonte do gem Solid Queue 1.7.0 instalado (`Gemfile.lock:357`): parada graciosa devolve o job à fila e ele roda de novo (`lib/solid_queue/worker.rb:51-55`, `app/models/solid_queue/process/executor.rb:11,20-23`, `app/models/solid_queue/claimed_execution.rb:76-82`); queda dura marca falha sem rodar o job (`lib/solid_queue/fork_supervisor.rb:84-90`, `lib/solid_queue/supervisor/maintenance.rb:26-44`, `app/models/solid_queue/process/prunable.rb:24-28`). Detalhe em design.md "Verificação do Solid Queue 1.7.0". |
| Active Storage Disk armazena uploads no serviço configurado | doc | `config/storage.yml` define `test` e `local` como Disk; `config/environments/production.rb` seleciona `local`. |

## Assumptions & Open Questions

| Assumption / decision | Chosen default | Rationale | Confirmed? |
| --------------------- | -------------- | --------- | ---------- |
| Modelo e concessão de papéis | Tabelas `roles` e `user_roles`; após existir um usuário cadastrado, `users:grant_role EMAIL=... ROLE=admin|moderator` cria/atribui um dos papéis permitidos e `users:revoke_role EMAIL=... ROLE=admin|moderator` o remove; sem autopromoção ou UI de gestão | Q7 = C; Q12 = B. O rake permite bootstrap operacional após o primeiro cadastro e mantém concessão fora da interface. | y - Q7, Q12 |
| Autorização por papel | `admin` pode enviar, iniciar importação e consultar histórico; `moderator` pode consultar somente o histórico; usuários autenticados sem esses papéis recebem HTTP 404 nas rotas administrativas | Q11 = B define 404; Q12 = B inclui `moderator` somente para leitura do histórico. | y - Q11, Q12 |
| Execução em segundo plano | Solid Queue; guardar o arquivo até conclusão e removê-lo depois; manter todas as execuções e listar as 20 mais recentes | Q8 = A e Q9 = A. | y - Q8, Q9 |
| Apresentação do andamento | Estados enfileirada, em execução, concluída ou falhou, com timestamps e atualização da tela, sem percentual | Q10 = A; o importador atual não expõe etapas internas. | y - Q10 |
| Recuperação após reinício do worker | Reentrega do job após parada graciosa reexecuta a importação; execução presa por queda dura vira `failed` (interrompida) por reconciliação periódica e o arquivo é apagado | P1 = A; verificação do Solid Queue 1.7.0 no design. | y - P1 |
| Navegação até a tela | Grupo "Administração" na sidebar com o link "Importar TWDA", visível só para `admin` e `moderator` | P2 = A. | y - P2 |
| Itens de autenticação na navegação | Em usuário autenticado, mostrar nome + "Sair"; em usuário deslogado, mostrar "Entrar" + "Cadastrar". Repetir os controles na sidebar e na barra superior. | Q13 = A; a rota de registro existe atualmente. | y - Q13 |

**Open questions:** none - Q7–Q13, P1 e P2 foram respondidas. A verificação do Solid Queue foi feita no design (External behavior = doc, fonte do gem).

## Answers

**Recorded:** 2026-12-16; escopo de navegação: 2026-12-18; Q13 e aprovação da emenda: 2026-12-19

- Q7 Quem é admin e como alguém vira admin: "C: tabela de papéis" - criteria TAI-01, TAI-02 / Assumptions
- Q8 Como a importação roda depois do upload: "A: Solid Queue (Recomendada)" - criteria TAI-02, TAI-04, TAI-06, TAI-12 / Assumptions
- Q9 Quanto histórico manter: "A: Todas, lista as 20 mais recentes (Recomendada)" - criteria TAI-08 / Assumptions
- Q10 O que significa mostrar o andamento: "A: Estados + timestamps (Recomendada)" - criteria TAI-05, TAI-06 / Assumptions
- Q11 Qual resposta para pessoa autenticada sem admin: "B: HTTP 404" - criteria TAI-14 / Assumptions
- Q12 Papéis adicionais nesta demanda: "B: Outros papéis já" - criteria TAI-01, TAI-13, TAI-14, TAI-15 / Assumptions
- Detalhe do Q12=B: "Adicionar `moderator` (somente leitura do histórico)" - criteria TAI-01, TAI-13, TAI-15 / Assumptions
- Aprovação da spec após Q12: "Aprovar após Q12" - Approved; criteria TAI-01, TAI-13, TAI-14, TAI-15
- P1 Política de recuperação após reinício do worker: "A: Reexecutar automaticamente (Recomendada)" - criteria TAI-12 / Assumptions
- P2 Link na sidebar: "A: Grupo Administração > Importar TWDA (Recomendada)" (visível só para admin e moderator) - criteria TAI-16 / Assumptions
- Aprovação de design e tasks após P1–P3: "Aprovar e implementar" - aprovação da versão anterior; criteria TAI-12, TAI-16
- Emenda de escopo da demanda B: "Incluir na B" - Out of Scope, TAI-17, TAI-18, TAI-19
- Posição dos controles de autenticação: "Sidebar e topo" - TAI-17, TAI-18, TAI-19
- Pedido original ao Validador: "login/logout no menu" - TAI-17, TAI-18, TAI-19
- Q13 Itens e rótulos dos controles de autenticação: "A: Nome + Sair / Entrar + Cadastrar (Recomendada)" - criteria TAI-17, TAI-18, TAI-19 / Assumptions
- Aprovação da emenda TAI-17..19: "Aprovar" - Approved; criteria TAI-17, TAI-18, TAI-19

## User Stories

### P1: Administrar importações da TWDA ⭐ MVP

**User Story**: Como administrador, quero enviar uma fonte TWDA, acompanhar seu processamento e consultar seus resultados para manter os decks vencedores atualizados com uma trilha de auditoria.

**Why P1**: O papel admin e o registro de execuções são dependências declaradas para a I1, e a carga atual leva dezenas de segundos e centenas de MiB.

**Acceptance Criteria**:

1. **TAI-01** WHERE a pessoa autenticada tem papel `admin` THEN the system SHALL permitir envio de upload, início de importação e consulta ao histórico.
2. **TAI-02** WHEN o usuário com papel `admin` envia um arquivo de importação THEN the system SHALL criar um registro com o usuário solicitante, instante de submissão e estado inicial, e enfileirar a importação no Solid Queue.
3. **TAI-03** IF o upload exceder 64 MiB, tiver encoding inválido, não for JSON válido ou não representar uma fonte aceita por `Twda::Source` THEN the system SHALL rejeitá-lo sem enfileirar job e exibir erro em pt-BR.
4. **TAI-04** WHEN o arquivo é recebido THEN the system SHALL atribuir um nome interno não controlado pelo usuário, armazená-lo temporariamente sem usar o nome/path recebido para acesso ao filesystem, e apagar o blob/arquivo temporário após o processamento ou falha definitiva.
5. **TAI-05** WHEN um usuário admin abre a tela de importação THEN the system SHALL exibir o estado atual da execução, com estado enfileirada, em execução, concluída ou falhou, timestamps e atualização da tela, sem percentual, em UI pt-BR acessível e composta no padrão Bootstrap 5.3/ViewComponent existente.
6. **TAI-06** WHEN a importação termina com sucesso ou falha THEN the system SHALL persistir estado terminal, contagens quando disponíveis, mensagens pt-BR de `Twda::ImportResult`, usuário solicitante e timestamps de submissão e conclusão.
7. **TAI-07** IF outra importação TWDA estiver em curso quando o importador tentar obter o lock compartilhado THEN the system SHALL registrar o resultado de conflito como falha da execução, preservar os dados atuais e exibir a mensagem operacional correspondente.
8. **TAI-08** WHEN um usuário com papel `admin` ou `moderator` consulta o histórico THEN the system SHALL listar as 20 execuções mais recentes, mantendo todas as execuções no histórico, com usuário, instante, estado, contagens e mensagens disponíveis, usando ordenação mais recente primeiro.
9. **TAI-09** WHEN uma pessoa autenticada envia o formulário THEN the system SHALL exigir token CSRF válido para criar a execução.
10. **TAI-10** The system SHALL reutilizar `Twda::Importer` e `Twda::ImportResult` sem mudar o contrato do importador além do estritamente necessário para enfileirar e persistir o resultado; erros e avisos de importação não serão descartados do registro.
11. **TAI-11** The system SHALL fornecer controles operáveis por teclado, rótulos programáticos para upload e estado, foco visível e mensagens de erro associadas ao campo, respeitando a acessibilidade existente.
12. **TAI-12** IF um worker reiniciar durante uma importação THEN the system SHALL deixar a execução sem sucesso falso e aplicar a política de recuperação definida após a verificação do Solid Queue; a interface SHALL expor o estado recuperável/falha conforme a política aprovada.
13. **TAI-13** WHERE a pessoa autenticada tem papel `moderator` THEN the system SHALL permitir consulta ao histórico e responder HTTP 404 às rotas e ações de upload ou início de importação, sem criar execução.
14. **TAI-14** WHERE a pessoa autenticada não tem papel `admin` nem `moderator` THEN the system SHALL responder HTTP 404 às rotas administrativas de upload, importação e histórico, sem revelar dados nem alterar estado.
15. **TAI-15** WHEN uma tarefa rake concede ou revoga um papel THEN the system SHALL aceitar somente `ROLE=admin` ou `ROLE=moderator` para um usuário existente, criar/atribuir ou remover a associação correspondente de modo idempotente, e recusar qualquer outro papel; o papel `admin` inicial é concedido operacionalmente após o cadastro do primeiro usuário.
16. **TAI-16** WHERE a pessoa autenticada tem papel `admin` ou `moderator` THEN the system SHALL exibir na sidebar o grupo "Administração" com o link "Importar TWDA" para a tela de importação, e WHERE não tem nenhum desses papéis the system SHALL omitir o grupo e o link.
17. **TAI-17** WHEN a pessoa abre a aplicação THEN the system SHALL exibir os controles de autenticação na sidebar e na barra superior; usuário autenticado SHALL ver seu nome e "Sair", e usuário deslogado SHALL ver "Entrar" e "Cadastrar" porque a rota de registro existe.
18. **TAI-18** WHEN o usuário autenticado aciona "Sair" em qualquer dos dois locais THEN the system SHALL enviar uma requisição DELETE para `session_path` usando formulário `button_to` protegido por CSRF e encerrar a sessão.
19. **TAI-19** The system SHALL tornar os controles de autenticação da sidebar e da barra superior acessíveis por teclado, com nome acessível, foco visível e estrutura de navegação identificável por tecnologia assistiva.

**Independent Test**: Conceder por rake os papéis `admin` e `moderator` a usuários de teste, verificar que admin envia e consulta histórico, moderator consulta histórico mas recebe 404 ao tentar upload/iniciar importação, e usuário sem ambos recebe 404 em todas as rotas administrativas; validar concessão e revogação por rake, upload válido/inválido, execução e histórico, e os estados autenticado/deslogado dos controles de navegação na sidebar e no topo.

## Risks

- A importação medida consome aproximadamente 589 MiB de RSS e leva 28–38 segundos; worker e processo web podem competir por memória.
- Duas execuções simultâneas disputam o advisory lock compartilhado; o segundo importador retorna `import_in_progress` sem aplicar alterações.
- Falhas de job e reinício de worker podem deixar registro sem resultado terminal se não houver mecanismo explícito de recuperação.
- A remoção do arquivo deve ocorrer em sucesso e falha, inclusive quando o job não conclui normalmente.
- A duração da carga torna percentual de progresso indisponível sem alterações adicionais no importador.

## Sources

- `.specs/features/usability-adjustments/context.md` — palavras originais do pedido B, pesquisa de item 3 e perguntas Q7–Q9.
- `.specs/features/usability-adjustments/spec.md` — divisão da demanda A e exclusão da tela de administração.
- `.specs/features/twda-ingest/spec.md` — contrato do importador e `Twda::ImportResult`.
- `.specs/features/twda-ingest/validation.md` — limites e medição: 28,5–31,5 s na carga/reimportação; 37,6 s e RSS de 589 MiB; parser limita a 64 MiB.
- `.specs/features/vtes-intelligence/spec.md` — B deve entregar papel admin e registro de execuções antes da I1.
- `.specs/features/vtes-intelligence/gap-map.md` — execução não existe como endpoint, `ImportResult` não persistido e ausência de papel admin.
- `.specs/features/vtes-intelligence/roadmap-proposto.md` — ordem B → C → I1 e critério de entrada da I1.
- `.specs/STATE.md` — AD-007, AD-028 e stack/design system vigente.
- `DESIGN.md`, `PRODUCT.md` — produto e padrões visuais do projeto.
- `app/models/user.rb`, `app/models/twda/source.rb`, `app/models/twda/importer.rb`, `app/models/twda/import_result.rb`, `app/models/catalog/import_result.rb`, `lib/tasks/twda.rake`, `config/queue.yml`, `config/storage.yml`, `config/routes.rb` — estado atual do código.
