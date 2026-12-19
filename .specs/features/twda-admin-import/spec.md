# TWDA Admin Import Specification

**Approved**: 2026-12-19 - user: "Q23=A: biblioteca local de SVGs (Recomendada); Q24=B: criar SVG específico. Emenda 4: breadcrumb '/ Início' só em /; links Minha coleção/Meus decks na barra só logado; ícones em todos os botões de ação; Sair só ícone no card; breadcrumb de /collection 'Minha coleção'; padding da sidebar 4/8/8."

## Problem Statement

A TWDA só pode ser importada pela tarefa `twda:import` com um arquivo local, e o app ainda não tem papel administrativo. A demanda B deve permitir que administradores enviem uma fonte TWDA com segurança, acompanhem a importação fora da requisição web e consultem quem executou cada carga e seu resultado. Esse registro também é pré-requisito da I1.

## Goals

- [ ] Permitir que apenas administradores iniciem e consultem importações TWDA pela interface autenticada.
- [ ] Receber a fonte por upload validado, processá-la em segundo plano e remover o arquivo temporário ao final.
- [ ] Registrar e exibir o resultado de cada execução conforme a retenção escolhida pelo usuário.
- [ ] Exibir navegação da conta em sidebar e topo, com foto ou iniciais e sem informação de conta para visitantes na sidebar.
- [ ] Instalar Active Storage e associar avatar ao usuário, sem adicionar fluxo de upload nesta demanda.

## Out of Scope

| Feature | Reason |
| ------- | ------ |
| Sincronização automática ou download da KRCG | A sincronização agendada pertence à I1; o upload manual permanece disponível. |
| Corrigir ou editar registros TWDA pela interface | A fonte KRCG continua autoritativa; esta tela apenas inicia e acompanha importações. |
| Categoria estratégica de arquétipo | Pertence à demanda C. |
| Interface para criar, editar ou administrar papéis | Papéis são concedidos e revogados por rake; esta demanda autoriza os papéis `admin` e `moderator` nas operações definidas, sem UI de gestão. |
| Importação síncrona em uma requisição web | Q8 = A; o fluxo usa Solid Queue em segundo plano. |
| Progresso percentual dentro do parser | O importador atual não publica etapas; qualquer mudança de contrato além do necessário depende de decisão e design. |
| Interface ou tarefa de upload de avatar pelo usuário | Esta emenda inclui Active Storage e exibição de avatar, mas o próprio envio da foto será uma demanda futura ("Só a estrutura"). |
| Validar formato e tamanho no fluxo de upload de avatar | Não há upload nesta demanda; os limites e validações serão definidos junto ao recurso futuro de envio. |
| Links Followers/Sales/Friends do snippet AdminLTE | A resposta desta emenda pede links do próprio app; estes destinos sociais não fazem parte da navegação atual. |
| Estrela, recado e horário relativo no card | Omitidos conforme Q22; o exemplo AdminLTE servia apenas como referência. |
| Restyle visual dos grupos da sidebar (tipografia, cores, espaçamento geral e separadores) | Fica para demanda própria futura; esta emenda altera apenas o card de conta e o padding solicitado para o `nav`. |

---

## Superseded decisions and test impact

**Revogação explícita:** a emenda de 2026-12-19 revoga parcialmente a AD-026, registrada em 2026-12-14, no ponto em que define o grupo **Decks** como “Vencedores, Meus decks”. `Meus decks` sai de Decks e passa para o novo grupo **Inventário** junto com `Minha coleção`; Decks fica com `Precons` e `Vencedores`, preservando a ordem confirmada por LRF-20. Os demais itens da AD-026 não são alterados.

**Revogação explícita nesta emenda:** a resposta “Foto agora” e a decisão Active Storage substituem Q16, que havia sido confirmada como iniciais sem foto. O novo conteúdo e a orientação de seguir o design do projeto substituem Q17, que havia excluído estrela, recado e horário relativo; Q22 confirma a omissão desses adornos.

A justificativa é reunir os destinos pessoais do usuário em Inventário, manter Decks para navegação de conteúdo de decks e oferecer identificação/saída diretamente nas duas áreas de navegação, conforme a emenda solicitada.

| Teste/critério afetado | Impacto a refletir nos testes da implementação |
| ---------------------- | --------------------------------------------- |
| BSD-13 | Substituir a expectativa de `Meus decks` em Decks por Inventário, com `Minha coleção` antes de `Meus decks`; manter o grupo só para usuário autenticado. |
| LRF-20 | Preservar `Precons` antes de `Vencedores` em Decks; verificar que `Meus decks` passou para Inventário e que Inventário fica abaixo de Decks e acima de Administração. |
| DSV-05 | Atualizar a hierarquia da sidebar para o card de conta acima de Início, com Sair somente por ícone, e Inventário abaixo de Decks; conferir padding superior de 4 px e laterais de 8 px no `nav`; manter os demais destinos e estados de autenticação. |
| DSY-19 | Atualizar as expectativas da barra superior: VTES segue como primeiro link; para pessoa autenticada, Minha coleção e Meus decks aparecem em sequência na barra e continuam no dropdown; saída no dropdown mantém texto e recebe ícone; visitante permanece sem esses links. |
| BSD-10 | Preservar as garantias do offcanvas da sidebar, foco, Esc e responsividade com card acima de Início e o novo grupo; verificar ação Sair icon-only com nome acessível e padding definido; o dropdown do topo usa controller Stimulus próprio, sem Bootstrap JS. O card de conta não aparece na sidebar deslogada. |
| C1 (aprovação do usuário em 2026-12-19) | Aplicar ressalva aprovada para o `<nav class="bg-body-secondary">` da sidebar: padding superior 4 px, esquerdo 8 px e direito 8 px. |
| Breadcrumb da página inicial | Na `/`, conferir ícone da casa seguido de “/ Início”; demais breadcrumbs permanecem inalterados. |
| Breadcrumbs da coleção | Em `/collection`, conferir “Minha coleção”; na edição de item, conferir o mesmo rótulo no nível ancestral da coleção. |
| ButtonComponent e botões equivalentes nas views | Conferir ícone de ação, nome acessível preservado, SVG decorativo ignorado por tecnologia assistiva e `title` + `aria-label` em controles somente com ícone; atualizar testes de marcação das views afetadas. |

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
| Estrutura e conteúdo dos menus autenticados | Sidebar logada: card acima de Início; Decks contém Precons e Vencedores; Inventário, visível só para logados, contém Minha coleção e Meus decks nesta ordem, abaixo de Decks e acima de Administração. Barra superior logada: dropdown de conta com Minha coleção e Meus decks nesta ordem e Sair. Sidebar deslogada não mostra card nem ações de sessão; a barra superior deslogada mostra Entrar e Cadastrar. | Respostas desta emenda; sem informações de conta para visitantes na sidebar. | y - 2026-12-19 |
| Links pessoais na barra superior | Para pessoa autenticada, exibir “Minha coleção” e “Meus decks” como links da barra superior nesta ordem e mantê-los no dropdown e no grupo Inventário da sidebar; visitantes não os veem. | Resposta desta emenda; altera TAI-21 quanto à localização, sem remover links do dropdown. | y - 2026-12-19 |
| Breadcrumb da página inicial | Na rota `/`, sufixar o ícone da casa com “ / Início”; manter breadcrumbs das demais páginas como estão. | Resposta desta emenda. | y - 2026-12-19 |
| Rótulo do breadcrumb da coleção | Usar “Minha coleção” em `/collection` e como ancestral de coleção no breadcrumb de edição de item. | Resposta do usuário de 2026-12-19; substitui o rótulo atual “Coleção” nesses contextos. | y - 2026-12-19 |
| Ícones em ações | Usar biblioteca local de SVGs para ícones de ação; toda ação sem ícone semanticamente equivalente recebe SVG próprio, sem usar símbolo enganoso. SVGs decorativos têm `aria-hidden="true"`, rótulos textuais preservam o nome acessível e controles somente com ícone têm `title` e `aria-label`. | Respostas Q23=A e Q24=B. | y - Q23, Q24 |
| Card de conta e controle Sair | Melhorar hierarquia visual segundo referência: avatar, nome em destaque, papel, “Desde <mês/ano>” e Sair alinhado à direita; botão Sair da sidebar tem 2rem × 2rem e somente ícone, title e aria-label “Sair”, com hover/focus-visible usando tokens do tema. No dropdown, Sair mantém texto e recebe ícone. | Respostas desta emenda; cores fixas do exemplo não se aplicam. | y - 2026-12-19 |
| Padding do nav da sidebar | `<nav class="bg-body-secondary">` com padding superior 4 px, esquerdo 8 px e direito 8 px. | Ressalva aprovada pelo usuário após percorrer C1. | y - 2026-12-19 |
| Grafia do novo grupo | “Inventário”. | Confirmada pelo usuário em Q14. | y - Q14 |
| Capitalização do link da coleção | “Minha coleção”. | Confirmada pelo usuário em Q15. | y - Q15 |
| Avatar no card e dropdown | Mostrar a foto anexada quando houver; caso contrário, iniciais em círculo. | “Foto agora” revoga Q16; Active Storage mantém a associação do avatar. | y - emenda 2026-12-19 |
| Estrutura de avatar | `has_one_attached :avatar` e tabelas do Active Storage instaladas; sem upload nesta demanda. | Respostas “Active Storage (Recomendada)” e “Só a estrutura”. | y - emenda 2026-12-19 |
| Dimensões da variante do avatar | Sidebar 40×40 px e dropdown 64×64 px, quadradas e com `object-fit: cover`. | Confirmado pelo usuário em Q19. | y - Q19 |
| Serviço Active Storage em produção | Usar `:local` com o volume persistente atual do deploy. | Confirmado pelo usuário em Q20. | y - Q20 |
| Privacidade e retenção do avatar | Privado, acessível somente ao próprio usuário autenticado; sem URL pública permanente e apagar o anexo junto à conta. | Confirmado pelo usuário em Q21. | y - Q21 |
| Exibição segura do avatar | Renderizar somente imagem anexada que seja imagem e possa ser processada; usar variantes de 40×40 px na sidebar e 64×64 px no dropdown; em ausência ou falha, exibir iniciais; não renderizar arquivo arbitrário nem criar URL pública permanente. | Evita descarregar originais grandes ou exibir conteúdo não-imagem; dimensões, serviço e política privada foram confirmados em Q19–Q21. | y - Q19–Q21 |
| Detalhes decorativos da referência | Omitir estrela, recado e horário relativo. | Confirmado pelo usuário em Q22; o exemplo é apenas referência. | y - Q22 |
| Composição do grupo Decks após a emenda | Manter `Precons` e `Vencedores`; mover `Meus decks` para Inventário. | Confirmado pelo usuário em Q18; preserva a ordem de LRF-20. | y - Q18 |

**Open questions:** none - Q7–Q24, P1 e P2 foram respondidas. As respostas anteriores permanecem vigentes salvo revogações explícitas desta emenda; a verificação do Solid Queue foi feita no design (External behavior = doc, fonte do gem).

## Answers

**Recorded:** 2026-12-16; emendas de navegação e avatar: 2026-12-18 e 2026-12-19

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
- Aprovação da emenda TAI-17..19: "Aprovar" - aprovação da versão anterior; criteria TAI-17, TAI-18, TAI-19
- Emenda de escopo da demanda B: "Incluir na B" - TAI-17..23; supersedes parcialmente AD-026; Answers
- Pedido 1 (verbatim): "No menu crie um grupo "Inventório" e coloque internamente Minha Coleção e Meus decks (nesta ordem), o grupo deve ficar abaixo de decks e acima de administração. Aproveite e estilize um card para ficar acima de Início, para quando o usuário estiver logado aparecer sua identificação e o logout. A exemplo de [imagem: card escuro numa linha; à esquerda avatar redondo com foto; à direita nome em destaque ("John Pierce"), recado ("I got your message bro"), em cinza relógio + "4 Hours Ago"; estrela cinza no canto superior direito]" - TAI-17, TAI-20, TAI-21, TAI-22, TAI-23; Out of Scope; supersedes parcialmente AD-026
- Pedido 2 (verbatim): "No menu em barra do topo criar a apresentação dos dados do usuário semelhante há" + snippet AdminLTE: li.nav-item.dropdown.user-menu com toggle (img circular + span nome d-none d-xl-inline), dropdown-menu-lg dropdown-menu-end com user-header (imagem redonda, "Nome - Cargo", small "Member since Nov. 2023"), user-body com 3 links (Followers/Sales/Friends), user-footer com botão "Profile" (btn-outline-secondary) e "Sign out" (btn-outline-danger float-end; comentário: sair via POST com CSRF, nunca link GET). - TAI-18, TAI-19, TAI-21, TAI-22, TAI-23; Out of Scope
- Escopo: "Incluir na B" - TAI-17..23; Answers
- Card do usuário: "Iniciais + nome + papel + Sair (Recomendada)" - TAI-17, TAI-18, TAI-22
- Visibilidade do grupo Inventário: "Só logado (Recomendada)" - TAI-20
- Barra superior: "Sim, nos dois (Recomendada)" - TAI-18, TAI-21, TAI-22
- Visitante: "Entrar e Cadastrar (Recomendada)" - TAI-17
- Sem papel: "\"Usuário\"" - TAI-17, TAI-22
- Dropdown: "Stimulus próprio (Recomendada)" - TAI-19, TAI-23; BSD-10
- Conteúdo: "Iniciais+nome+papel, Membro desde, links do app (Recomendada)" - TAI-17, TAI-21, TAI-22
- Cor do Sair: "Cinza outline (Recomendada)" - TAI-18
- Responsivo: "Seguir exemplo + manter os dois (Recomendada)" - TAI-22
- Respostas do usuário ao Designer (via agente): “1. Utilizar design do projeto. o exemplo é apenas uma referência de layout e comportamento; 2. adicione a foto ao usuário e futuramente adicionar uma opção pra que ele possa addicionar sua foto; 3. mostre a foto ou iniciais, nome, pefil e membro desde de; 4. coloque links para 'Minha coleção' e 'Meus Decks'; 5. sim, leva; 6. decida a cor dentro do tema da aplicação. os botões vermelhos não estão ficando agradavéis; 7. manter os 2; 8. não mostrar informações para visitantes. 9. Fica acima de Início (aparecendo quando o usuário está logado). No topo também deve ter com seu layout específico e com dropdow; 10. atualize os testes.” - TAI-17..26; revoga Q16 e Q17
- Visitante: "Entrar / Cadastrar apenas no topo para visistante. Não exibir estas opções no sidebar para o visitante." - TAI-17, TAI-21
- Foto: "Foto agora" - TAI-17, TAI-21, TAI-24, TAI-25; revoga Q16
- Armazenamento: "Active Storage (Recomendada)" - TAI-24; Assumptions
- Definir foto: "Só a estrutura" - TAI-24; Out of Scope
- Perfil: "Perfil = Perfil/papel e link para a conta." - TAI-17, TAI-21
- Cor do Sair: "Cinza outline (sem vermelho)" - TAI-18
- Validação do upload futuro: "deixe a validação de tipo/tamanho do upload para quem criar o upload" - Out of Scope
- Revogação de Q16: "Foto agora" - substitui Q16 “iniciais, sem foto”; TAI-17, TAI-21, TAI-24, TAI-25
- Revogação de Q17: "Utilizar design do projeto. o exemplo é apenas uma referência de layout e comportamento" - TAI-23, TAI-25; substitui o visual fechado em Q17; adornos agora dependem de Q22
- Avatar/display: “foto quando anexada; caso contrário, iniciais” - TAI-17, TAI-21, TAI-25
- Acesso e posição: "manter os 2" - TAI-17, TAI-21, TAI-22
- Recomendação de referência visual: "decida a cor dentro do tema da aplicação. os botões vermelhos não estão ficando agradavéis" - TAI-18, TAI-23
- Q19 Variante de avatar: "A: 40×40 sidebar, 64×64 dropdown (Recomendada)" - TAI-25 / Assumptions
- Q20 Serviço Active Storage em produção: "A: :local no volume Kamal (Recomendada)" - TAI-24, TAI-26 / Assumptions
- Q21 Privacidade e retenção: "A: privado, só o próprio usuário autenticado (Recomendada)" - TAI-26 / Assumptions
- Q22 Detalhes da imagem de referência: "A: Omitir (Recomendada)" - TAI-23, TAI-25 / Assumptions
- Pedido do usuário (verbatim): "- No breadcrumb da página http://localhost:3000/, coloque após o icone 'icon-house' o sufixo \" / Início\"; - No menubar superior retorne os links 'Minha coleção' e 'Meus decks' - mantendo os que foram colocados dropdown de identificação do usuário; - Adicione icones nos botões; - Melhore o card de identificação do usuário no sidebar. Por exemplo," + exemplo: botão de logout só com ícone SVG de saída 16×16 (path M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4, polyline 16 17 21 12 16 7, line 21 12 9 12), title="Sair da conta", aria-label="Sair", form_class account-card__logout-form, class account-card__logout-btn 2rem×2rem com raio 0.5rem, sem borda, hover/focus-visible colorido (CSS de exemplo com cores fixas) + imagem de referência do card (avatar redondo vinho com iniciais "MO", nome em destaque "moderator", papel "Moderador", "Desde dez/2026" em cinza, ícone de sair à direita, card escuro com borda sutil). - TAI-27..31; Questions Q23–Q24
- Ressalva de C1: "No C1, aprovado! única ressalva ... Padding da sidebar: topo 4 px, esquerda 8 px, direita 8 px" - TAI-31; Assumptions
- Acréscimo à emenda 4 (verbatim): "O breadcumb da página /collection é Minha coleção" - TAI-32; Assumptions
- Resposta: "Só na página inicial / (Recomendada)" - TAI-27 / Assumptions
- Resposta: "Só logado (Recomendada)" - TAI-28 / Assumptions; revoga TAI-21/design quanto a links pessoais somente no dropdown
- Resposta: "Todos os botões de ação do app" - TAI-29 / Assumptions; pendente definição do catálogo e exceções em Q23–Q24
- Resposta: "Só ícone + tokens do projeto (Recomendada)" - TAI-18, TAI-30 / Assumptions; revoga TAI-18/TAI-22 quanto a texto no Sair do card; o Sair do dropdown mantém texto e recebe ícone
- Revogações desta emenda: "Minha coleção e Meus decks voltam à barra superior para usuários logados, além do dropdown e Inventário; Sair do card passa a ser só ícone, e no dropdown permanece texto mais ícone." - TAI-18, TAI-21, TAI-22, TAI-28, TAI-30 / Assumptions
- Q23 Catálogo de ícones: "A: biblioteca local de SVGs (Recomendada)" - TAI-29 / Assumptions
- Q24 Ícone sem equivalente: "B: criar SVG específico" - TAI-29 / Assumptions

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
17. **TAI-17** WHEN uma pessoa autenticada abre a aplicação THEN the system SHALL mostrar acima de Início um card horizontal com foto anexada ou iniciais, nome, perfil/papel ("Administrador" ou "Moderador"; "Usuário" sem papel), "Membro desde <mês/ano>" e "Sair"; para visitante the system SHALL omitir totalmente o card e SHALL omitir Entrar/Cadastrar da sidebar.
18. **TAI-18** WHEN o usuário autenticado aciona "Sair" no card da sidebar ou no dropdown superior THEN the system SHALL enviar uma requisição DELETE para `session_path` usando formulário `button_to` protegido por CSRF, encerrar a sessão e usar tokens de cor do tema do projeto sem botão vermelho; no card da sidebar o controle SHALL ser somente ícone e no dropdown SHALL manter texto visível acompanhado por ícone.
19. **TAI-19** WHEN a pessoa opera o dropdown de conta por teclado THEN the system SHALL anunciar `aria-expanded`, abrir/fechar com controller Stimulus próprio, fechar com Esc e gerenciar/restaurar o foco, com controles nativos, nome acessível e foco visível; o controller SHALL operar sem Bootstrap JS, preservando BSD-10 e usando o design system do projeto.

20. **TAI-20** WHERE a pessoa está autenticada THEN the system SHALL exibir na sidebar, abaixo do grupo Decks e acima de Administração, o grupo "Inventário" com "Minha coleção" e "Meus decks" nesta ordem; para visitante SHALL omitir o grupo.
21. **TAI-21** WHEN pessoa autenticada abre o menu da barra superior THEN the system SHALL mostrar dropdown no design do projeto com foto anexada ou iniciais, nome, perfil/papel ou "Usuário", "Membro desde <mês/ano>", links "Minha coleção" e "Meus Decks" nesta ordem, e rodapé com "Perfil" para `account_path` e controle "Sair" com texto visível; os links pessoais também aparecem no primeiro nível da barra conforme TAI-28. Visitante SHALL ver apenas "Entrar" e "Cadastrar" no topo, sem informações de conta.
22. **TAI-22** WHEN a barra superior é exibida em viewport estreito THEN the system SHALL ocultar o nome visível do toggle mantendo iniciais circulares e nome acessível; em viewport largo SHALL mostrar o nome; o card da sidebar e o dropdown superior SHALL coexistir.
23. **TAI-23** The system SHALL seguir o design system do projeto para o card e o dropdown; o exemplo AdminLTE SHALL servir somente como referência de layout e comportamento, sem impor suas cores, classes ou aparência.

24. **TAI-24** WHEN o sistema persiste o avatar do usuário THEN the system SHALL instalar as tabelas do Active Storage e associar um único anexo `avatar` a `User` por `has_one_attached :avatar`, sem fornecer formulário, endpoint ou tarefa rake para upload nesta demanda.
25. **TAI-25** WHEN um avatar anexado é renderizado THEN the system SHALL aceitar somente conteúdo que Active Storage reconhece e consegue processar como imagem, exibir variantes quadradas de 40×40 px na sidebar e 64×64 px no dropdown com corte `object-fit: cover`, usar alt vazio quando nome e papel já identificam a pessoa, e retornar às iniciais se não houver anexo ou se a imagem não puder ser processada; the system SHALL never renderizar conteúdo arbitrário como imagem.
26. **TAI-26** WHEN o sistema fornece o avatar para renderização THEN the system SHALL entregar o avatar somente ao próprio usuário autenticado, apagar o anexo junto à conta e SHALL never publicar uma URL permanente e pública do blob.
27. **TAI-27** WHEN a rota inicial `/` renderiza seu breadcrumb THEN the system SHALL mostrar o ícone `icon-house` seguido visualmente pelo texto “ / Início”; em qualquer outra rota, the system SHALL preservar o breadcrumb vigente.
28. **TAI-28** WHERE a pessoa está autenticada THEN the system SHALL exibir “Minha coleção” e “Meus decks” como links de primeiro nível na barra superior, nesta ordem, além de mantê-los no dropdown da conta e no grupo Inventário da sidebar; para visitante the system SHALL omitir esses links da barra superior.
29. **TAI-29** WHEN um botão de ação do app é renderizado THEN the system SHALL incluir um ícone SVG de ação da biblioteca local em ButtonComponent e nos botões equivalentes das views, manter o rótulo textual como nome acessível e marcar o SVG decorativo como `aria-hidden="true"`; um botão somente com ícone SHALL fornecer `title` e `aria-label` descritivos. Toda ação sem ícone semanticamente equivalente SHALL receber um SVG específico próprio, sem substituição por símbolo enganoso. A validação SHALL cobrir exemplos de cada família de renderização.
30. **TAI-30** WHEN o card de conta aparece para pessoa autenticada THEN the system SHALL apresentar avatar, nome em destaque, papel, “Desde <mês/ano>” e Sair alinhado à direita; o controle Sair da sidebar SHALL ter área de 2rem × 2rem, somente ícone, `title="Sair da conta"`, `aria-label="Sair"`, sem borda e estados hover/focus-visible com tokens do tema. No dropdown superior, Sair SHALL manter o texto visível acompanhado por ícone. O card SHALL seguir a hierarquia visual da referência sem impor suas cores fixas.
31. **TAI-31** WHEN a sidebar é renderizada THEN o `<nav class="bg-body-secondary">` SHALL ter padding superior de 4 px e padding esquerdo e direito de 8 px, preservando o padding inferior existente.
32. **TAI-32** WHEN o breadcrumb da rota `/collection` ou da edição de um item da coleção é renderizado THEN the system SHALL usar “Minha coleção” como rótulo da página ou do nível ancestral de coleção, respectivamente, em vez de “Coleção”.

**Independent Test**: Conceder por rake os papéis `admin` e `moderator` a usuários de teste, verificar autorização de importação/histórico, grupos e ordem da sidebar, card para usuário autenticado e ausência de card/links de conta na sidebar visitante, dropdown superior visitante/autenticado, links pessoais de primeiro nível apenas para autenticados, saída via DELETE com CSRF, breadcrumbs da rota `/`, de `/collection` e da edição de item, ícones e nomes acessíveis nos botões de ação, padding solicitado, estados responsivos e operação por teclado; anexar imagem válida, imagem não processável e ausência de avatar e confirmar variantes/fallback e acesso privado conforme Q19–Q21, além de upload TWDA válido/inválido, execução e histórico.

## Risks

- A importação medida consome aproximadamente 589 MiB de RSS e leva 28–38 segundos; worker e processo web podem competir por memória.
- Duas execuções simultâneas disputam o advisory lock compartilhado; o segundo importador retorna `import_in_progress` sem aplicar alterações.
- Falhas de job e reinício de worker podem deixar registro sem resultado terminal se não houver mecanismo explícito de recuperação.
- A remoção do arquivo deve ocorrer em sucesso e falha, inclusive quando o job não conclui normalmente.
- A duração da carga torna percentual de progresso indisponível sem alterações adicionais no importador.
- A adoção de ícones em todos os botões de ação alcança múltiplas views e pode exigir atualização ampla de testes de marcação; escolhas de catálogo e exceções aguardam Q23–Q24.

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
- `app/models/user.rb`, `app/models/twda/source.rb`, `app/models/twda/importer.rb`, `app/models/twda/import_result.rb`, `app/models/catalog/import_result.rb`, `lib/tasks/twda.rake`, `config/queue.yml`, `config/storage.yml`, `config/routes.rb`, `app/views/layouts/application.html.erb`, `app/shared/partials/_sidebar.html.erb`, `app/shared/partials/_account_nav.html.erb` — rotas, barra superior, sidebar e componente de conta atuais.
