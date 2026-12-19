# TWDA Admin Import Design

**Spec**: `.specs/features/twda-admin-import/spec.md`
**Status**: Approved
**Reviewed**: review.md

---

## Architecture Overview

Upload síncrono só até a validação (TAI-03) e a gravação do arquivo; a importação roda num job do Solid Queue que reutiliza `Twda::Importer` sem mudar o seu contrato (TAI-10). Um registro `import_runs` guarda estado, timestamps, contagens e mensagens; um job recorrente fecha execuções presas (TAI-12). A tela é server-rendered; enquanto houver execução ativa, um `turbo-frame` se recarrega sozinho (TAI-05).

```mermaid
flowchart TD
    A[POST /admin/twda_imports<br>papel admin, depois CSRF] --> B{ImportRun.submit}
    B -->|tamanho, UTF-8, JSON, Twda::Source.read falham| E[422 + erros pt-BR<br>nenhum registro, nenhum job]
    B -->|válido| C[cópia para storage/import_runs/&lt;uuid&gt;.json<br>INSERT import_runs status=queued]
    C --> D[enqueue Twda::ImportJob<br>depois do commit]
    D -->|falha ao enfileirar| F[run failed enqueue_failed<br>apaga arquivo]
    D --> G[Solid Queue worker]
    G --> H{run.start!}
    H -->|terminal| I[no-op]
    H -->|queued -> running<br>ou running -> running reentrega| J[Twda::Importer.new path .call<br>transação + advisory lock próprios]
    J --> K[run.finish! result<br>succeeded/failed, contagens, mensagens]
    J -->|exceção inesperada| L[run.fail! unexpected_error]
    K --> M[apaga arquivo]
    L --> M
    N[ImportRunReaperJob<br>recurring, produção] -->|queued/running além de STALE_AFTER| O[run.fail! interrupted<br>apaga arquivo]
    P[GET /admin/twda_imports<br>admin ou moderator] --> Q[ImportRun.recent 20<br>turbo-frame com refresh se ativa]
```

### Abordagens consideradas

| Tema | Escolha | Alternativas descartadas |
| --- | --- | --- |
| Armazenamento do arquivo | Diretório próprio `storage/import_runs/` com nome `<uuid>.json` gerado no servidor | Active Storage: `db/schema.rb` não tem as tabelas `active_storage_*`; exigiria migração de instalação, rotas públicas de blob e jobs de análise/purge para um arquivo que vive segundos e só é lido no mesmo host (`config/deploy.yml`: um servidor, Solid Queue dentro do Puma). |
| Atualização da tela | `turbo-frame` + controller Stimulus `refresh` que chama `frame.reload()` a cada 5 s, renderizado só enquanto existe execução `queued`/`running` | `<meta http-equiv="refresh">` recarrega a página inteira e perde o arquivo escolhido no formulário; Turbo Stream por Solid Cable não é verificável em teste de integração (AD-014). |
| Concorrência | Só o advisory lock existente do importador (`twda/importer.rb:28`) | `limits_concurrency` do Solid Queue serializaria as execuções e mudaria o resultado observável da TAI-07 (a segunda deixaria de falhar com conflito). |

---

## Verificação do Solid Queue 1.7.0 (External behavior da spec)

Lido no gem instalado (`~/.asdf/installs/ruby/4.0.10/lib/ruby/gems/4.0.0/gems/solid_queue-1.7.0`, `Gemfile.lock:357`). Em produção o Solid Queue roda dentro do Puma (`config/deploy.yml` `SOLID_QUEUE_IN_PUMA: true`, `config/puma.rb:38`), em modo `fork` (`lib/puma/plugin/solid_queue.rb:5,21,35`): a importação roda num processo filho do supervisor, não num worker do Puma. `shutdown_timeout` = 5 s e `process_alive_threshold` = 5 min (`lib/solid_queue.rb:32,35`); a carga leva 28–38 s (spec, Risks).

| Situação | O que o gem faz | Evidência | Efeito no `import_runs` sem tratamento |
| --- | --- | --- | --- |
| Parada graciosa (deploy, `TERM`) com job em curso | O worker espera o pool por 5 s, faz `deregister` → `destroy!` → `after_destroy :release_all_claimed_executions` → `ClaimedExecution#release` → `job.dispatch_bypassing_concurrency_limits`: o job volta a `ready` e roda **de novo, do início** | `lib/solid_queue/worker.rb:51-55`, `lib/solid_queue/processes/registrable.rb:10,32`, `app/models/solid_queue/process.rb:30-32`, `app/models/solid_queue/process/executor.rb:11,20-23`, `app/models/solid_queue/claimed_execution.rb:76-82` | Reentrega do mesmo job com o run em `running` |
| Supervisor esgota o prazo (`QUIT` → `exit!`) ou o fork morre (OOM, `KILL`) | O supervisor reaproveita o fork e marca a execução como falha com `ProcessExitError`; nenhum código do job roda (nem `ensure`, por `exit!`) | `lib/solid_queue/fork_supervisor.rb:7-25,84-90`, `lib/solid_queue/processes/supervised.rb:42-43`, `lib/solid_queue/supervisor/maintenance.rb:39-44` | Run fica `running` para sempre |
| Máquina ou supervisor inteiro cai | No boot seguinte, `fail_orphaned_executions` marca falha com `ProcessMissingError`; processos sem heartbeat há 5 min são podados com `ProcessPrunedError` | `lib/solid_queue/supervisor/maintenance.rb:6,26-34`, `app/models/solid_queue/process/prunable.rb:9,24-28` | Run fica `running` (ou `queued`) para sempre |
| Exceção dentro de `perform` | `ClaimedExecution#perform` grava `failed_with(error)`; sem `retry_on` no app não há nova tentativa | `app/models/solid_queue/claimed_execution.rb:65-73`, `app/jobs/application_job.rb:3` (comentado) | O job trata antes de relançar |

Conclusões que o design adota:

- O job **pode ser reentregue** para um run já `running` (parada graciosa). `perform` é idempotente sobre o estado do run e o arquivo **não** é apagado em `ensure` incondicional: um `ensure` rodaria na morte da thread durante a parada graciosa e apagaria o arquivo de que a reentrega precisa.
- Em queda dura o app não é avisado. Só uma reconciliação por tempo, no próprio app, leva o run a estado terminal e apaga o arquivo (TAI-12, TAI-04).
- `enqueue_after_transaction_commit` é `false` no Rails 8.1.4.1 (`activejob-8.1.4.1/lib/active_job/enqueuing.rb:23`) e a fila de produção fica noutro banco (`config/database.yml` `queue`, `config/environments/production.rb:53-54`): o registro é gravado e commitado **antes** do enqueue.
- Ambientes: produção usa `:solid_queue`; desenvolvimento usa o adaptador padrão `:async` (nenhum `queue_adapter` em `config/environments/development.rb`), que roda o job numa thread do Puma e perde o job num reinício; testes usam o adaptador de teste do `ActiveJob::TestHelper`. O job recorrente só existe em produção (`config/recurring.yml`).

> A spec (`## Assumptions & Open Questions`, "Open questions") deixa essa verificação e a política de recuperação para o design. A linha `## External behavior` da spec (Solid Queue, `assumed`) passou a `doc` (fonte do gem lida; o validador não aceita `code`) com a evidência acima, — feito (P3).

### Política de recuperação (TAI-12)

Definida aqui, como a TAI-12 prevê ("política de recuperação definida após a verificação do Solid Queue"); aprovada junto com as tasks.

| Caso | Política |
| --- | --- |
| Reentrega após parada graciosa (run `running`, arquivo presente) | **Reexecuta**: `start!` aceita `queued → running` e `running → running`, renova `started_at`; o importador é idempotente (upsert por identidade, transação revertida na morte da conexão) |
| Queda dura (Solid Queue marca falha sem rodar o job) | `ImportRunReaperJob` marca `failed` com `interrupted` todo run `queued` com `submitted_at` ou `running` com `started_at` mais antigo que `STALE_AFTER` = 30 min, e apaga o arquivo |

Alternativa descartada: marcar `interrupted` já na reentrega (sem reexecutar). Reexecutar aproveita o arquivo ainda presente e a idempotência do importador; confirmada pelo usuário (P1 = A).

Nos dois casos não há sucesso falso: `succeeded` só é gravado por `finish!` depois que `Twda::Importer#call` devolve `success?`. Fica dentro dos quatro estados da Q10 (sem estado "recuperável"); a mensagem `interrupted` diz que a execução foi interrompida e que o arquivo deve ser reenviado.

---

## Code Reuse Analysis

### Existing Components to Leverage

| Component | Location | How to Use |
| --- | --- | --- |
| `Twda::Importer` | `app/models/twda/importer.rb:13-49` | Chamado pelo job com o caminho interno; transação única e `pg_try_advisory_xact_lock(Catalog::Importer::LOCK_KEY)` dão N3 e TAI-07 sem mudança |
| `Twda::Source.read` | `app/models/twda/source.rb:31,40-53` | Validação síncrona do upload (TAI-03) sobre o tempfile do Rack |
| `Twda::ImportResult` / `Catalog::ImportResult` | `app/models/twda/import_result.rb`, `app/models/catalog/import_result.rb` | `success?`, `counts`, `errors`, `warnings`; um método público novo `full_messages` (ver TAI-10) |
| I18n `twda.import.*` | `config/locales/pt-BR.yml:226-247` | Mensagens dos problemas, resumo e `import_in_progress` |
| `Authentication` / `Current.user` | `app/controllers/concerns/authentication.rb`, `app/models/current.rb` | Sessão; não autenticado continua redirecionado ao login (comportamento existente, fora da TAI-14) |
| Padrão de upload | `app/controllers/collection_imports_controller.rb:8-20`, `app/views/collection_imports/new.html.erb` | `params[:file]`, `respond_to?(:read)`, 422 com lista de erros |
| Padrão de rake + teste | `lib/tasks/twda.rake`, `test/integration/twda_import_task_test.rb:4-27` | `users:grant_role`/`users:revoke_role`, saída pt-BR, `exit 1` em erro |
| Componentes | `Components::FormFieldComponent`, `CardComponent`, `BadgeComponent`, `ButtonComponent`, `app/shared/partials/_table.html.erb` | Campo de upload com `aria-describedby`, painel do estado, selos, tabela do histórico |
| Teste de lock | `test/models/twda/importer_test.rb:241-254` | Segunda conexão `PG.connect` segura o lock (TAI-07) |
| Teste de CSRF | `test/controllers/deck_suggestions_controller_test.rb:360-370` | Liga `allow_forgery_protection` só no teste (TAI-09) |
| `stub_const` | `test/models/twda/source_test.rb:96` | Limite de 64 MiB sem gerar arquivo grande (TAI-03) |

### Integration Points

| System | Integration Method |
| --- | --- |
| Banco primário | Tabelas novas `roles`, `user_roles`, `import_runs`, `import_run_counts` (migrations em `db/migrate`) |
| Solid Queue (produção) | `Twda::ImportJob.perform_later(run)`; `ImportRunReaperJob` em `config/recurring.yml` `production:` |
| Volume `storage` | `Rails.configuration.x.import_runs_dir` = `storage/import_runs` (volume Kamal `vtes_storage:/rails/storage`, sobrevive a reinício); teste = `tmp/storage/import_runs` |
| Rotas | `namespace :admin { resources :twda_imports, only: %i[index create] }`; `test/fixtures/files/routes_snapshot.txt` atualizado na mesma fatia (`bootstrap_integration_test.rb:150`) |
| Importmap | `app/javascript/controllers/refresh_controller.js` (pinado por `pin_all_from`, `config/importmap.rb:7`) |

---

## Components

### Role / UserRole / User

- **Purpose**: papéis `admin` e `moderator` concedidos por rake (TAI-15) e consultados na autorização (TAI-01, TAI-13, TAI-14).
- **Location**: `app/models/role.rb`, `app/models/user_role.rb`, `app/models/user.rb`
- **Interfaces**:
  - `Role::NAMES = %w[admin moderator]`
  - `User#role?(name) -> Boolean` — uma consulta (`roles.exists?(name:)`), sem cache entre requisições
  - `User#grant_role!(name) -> :granted | :already_granted` — `Role.create_or_find_by!(name:)` e `user_roles.create_or_find_by!(role:)`; nome fora de `NAMES` levanta `ArgumentError`
  - `User#revoke_role!(name) -> :revoked | :not_granted` — mesmo `ArgumentError`
- **Dependencies**: `users`
- **Reuses**: convenções de `CHECK` e índice único do schema

### Rake `users:grant_role` / `users:revoke_role`

- **Purpose**: concessão operacional (TAI-15), inclusive o primeiro admin depois do primeiro cadastro.
- **Location**: `lib/tasks/users.rake`
- **Interfaces**: `bin/rails users:grant_role EMAIL=... ROLE=admin|moderator`, `bin/rails users:revoke_role EMAIL=... ROLE=...`. E-mail normalizado como em `User` (`strip.downcase`). Usuário inexistente, `EMAIL`/`ROLE` ausentes ou papel fora de `Role::NAMES`: mensagem pt-BR em stderr e `exit 1`, nada gravado. Sucesso e repetição (idempotente): mensagem pt-BR em stdout, `exit 0`.
- **Reuses**: forma de `lib/tasks/twda.rake`

### ImportRun / ImportRunCount

- **Purpose**: registro de cada execução e regras de estado (TAI-02, TAI-04, TAI-06, TAI-08, TAI-12).
- **Location**: `app/models/import_run.rb`, `app/models/import_run_count.rb`
- **Interfaces**:
  - `ImportRun.submit(user:, upload:) -> Submission(success?, run, errors)` — ordem na seção Order of operations; `errors` são linhas pt-BR
  - `ImportRun.recent -> Relation` — `order(submitted_at: :desc, id: :desc).limit(20)` com `includes(:user, :counts)` (TAI-08)
  - `ImportRun.fail_stale!(now: Time.current) -> Integer` — linha "Queda dura" da política (TAI-12)
  - `#start! -> Boolean` — `UPDATE ... SET status='running', started_at=now WHERE id=? AND status IN (<permitidos>)`; `permitidos` = `queued` (+ `running` na R1); `false` quando 0 linhas
  - `#finish!(result) -> Boolean` — `running → succeeded|failed` condicional; grava `finished_at`, `ImportRunCount` de `result.counts` e `messages_text = result.full_messages.join("\n")`; depois do commit apaga o arquivo
  - `#fail!(problem_key) -> Boolean` — `queued|running → failed` condicional, mensagem `I18n.t("import_runs.problems.#{key}")`, `finished_at`; depois do commit apaga o arquivo
  - `#file_path -> Pathname` — `ImportRun.storage_dir.join("#{file_token}.json")`; levanta se `file_token` não casar com o formato UUID (N2)
  - `#active?`, `#messages` (split de `messages_text`)
  - `ImportRun.storage_dir -> Pathname` — `Rails.configuration.x.import_runs_dir`
- **Dependencies**: `Twda::Source`, `Twda::ImportResult`, `Twda::ImportJob`
- **Reuses**: padrão `warnings_text` de `collection_imports` (`db/schema.rb:154-163`); `enum` de string com `CHECK` (`app/models/collection_import.rb:11`)

### Twda::ImportJob

- **Purpose**: executar a importação fora da requisição (TAI-02, TAI-06, TAI-07, TAI-10, TAI-12).
- **Location**: `app/jobs/twda/import_job.rb`
- **Interfaces**: `perform(run)` (GlobalID; runs nunca são apagados)
  1. `return unless run.start!` — run terminal = no-op; `running` (reentrega) reexecuta
  2. `return run.fail!(:file_missing) unless run.file_path.file?` — evita a mensagem `file_not_found`, que mostraria o caminho interno
  3. `result = Twda::Importer.new(run.file_path.to_s).call` — **fora** de qualquer transação do job; o importador abre a sua
  4. `run.finish!(result)`
  5. `rescue StandardError` → `run.fail!(:unexpected_error)` e relança (o Solid Queue registra a falha; sem `retry_on`)
- **Reuses**: `ApplicationJob`

### ImportRunReaperJob

- **Purpose**: levar a estado terminal os runs que nenhum job vai fechar (TAI-12, TAI-04).
- **Location**: `app/jobs/import_run_reaper_job.rb`; `config/recurring.yml` `production:` `import_run_reaper: { class: ImportRunReaperJob, schedule: every 10 minutes }`
- **Interfaces**: `perform` → `ImportRun.fail_stale!`

### Admin::TwdaImportsController

- **Purpose**: tela de envio, estado e histórico (TAI-01, TAI-03, TAI-05, TAI-08, TAI-09, TAI-13, TAI-14).
- **Location**: `app/controllers/admin/twda_imports_controller.rb`; rotas `GET/POST /admin/twda_imports`
- **Interfaces**:
  - `prepend_before_action :authorize_import_access` — roda **antes** do `verify_authenticity_token` registrado no `ActionController::Base` (`protect_from_forgery` usa `prepend: false`; `actionpack-8.1.4.1/lib/action_controller/metal/request_forgery_protection.rb:207,214`), para que moderator ou usuário sem papel recebam 404 e não 422 num POST sem token (Q11 = B). Não grava estado.
  - `authorize_import_access` (privado): `return request_authentication unless resume_session` (mesmo redirecionamento ao login do concern); papéis exigidos = `%i[admin]` em `create`, `%i[admin moderator]` em `index`; sem nenhum deles → `raise ActionController::RoutingError, "Not Found"` — mesma página 404 estática de uma rota inexistente (BSD-44), antes de qualquer leitura ou escrita. O `require_authentication` do concern continua rodando depois (sessão já resolvida, no-op).
  - `load_page` (privado, usado por `index` e pelo `create` com falha): `@runs = ImportRun.recent.to_a`; `@can_submit = Current.user.role?(:admin)`
  - `index`: `load_page`
  - `create`: `ImportRun.submit(user: Current.user, upload: params[:file])`; sucesso → `redirect_to admin_twda_imports_path, notice:`; falha → `@errors = submission.errors`, `load_page`, `render :index, status: :unprocessable_content`
- **Dependencies**: `Authentication` (`resume_session`, `request_authentication`); proteção CSRF do `ActionController::Base`, que roda **depois** do `authorize_import_access` e antes da ação

### Tela (views + Stimulus)

- **Purpose**: TAI-05, TAI-08, TAI-11 no padrão Bootstrap 5.3/ViewComponent (AD-028), pt-BR (AD-007).
- **Location**: `app/views/admin/twda_imports/index.html.erb`, `app/views/admin/twda_imports/_runs.html.erb`, `app/javascript/controllers/refresh_controller.js`, `config/locales/pt-BR.yml` (`admin.twda_imports.*`, `import_runs.*`, `users.roles.*`)
- **Interfaces**:
  - Formulário (só admin) fora do frame: `form_with url: admin_twda_imports_path, multipart: true`; `FormFieldComponent` `type: :file`, `accept: ".json,application/json"`, `description:` (limite de 64 MiB e "a fonte inteira substitui a TWDA"), `error:` ligado por `aria-describedby`/`aria-invalid` (TAI-11); botão `.btn-primary`
  - `turbo_frame_tag "import_runs"` com `aria-live="polite"` e **sem `src`**: a resposta de uma carga do frame traz esse mesmo frame, e o Turbo rejeita um frame cujo `src` é igual à URL pedida ("references itself") e o deixa vazio (achado do Validador, 2026-12-19). Dentro do frame, só quando `@runs.any?(&:active?)`, `<div hidden data-controller="refresh" data-refresh-interval-value="5000" data-refresh-url-value="<%= admin_twda_imports_path %>">`; após o intervalo, o controller define `frame.src = url` na primeira vez e chama `frame.reload()` nas seguintes, e cancela o timer no `disconnect`. Como a carga do frame troca só os filhos (`turbo.js:1612-1617`), o elemento some quando nenhum run está ativo e o polling para sozinho
  - Painel "Execução atual" = `@runs.first`: selo de estado (`BadgeComponent`; texto do estado, nunca só cor), solicitante, `submitted_at`/`started_at`/`finished_at` em `<time datetime>` (`l(..., format: :long)`)
  - Tabela do histórico (`_table`): solicitante, envio, estado, conclusão, contagens, mensagens em `<details>`; vazio → texto pt-BR
- **Reuses**: os componentes listados em Code Reuse; layout e breadcrumb atuais
- Sidebar (TAI-16): em `app/shared/partials/_sidebar.html.erb`, dentro do bloco `if authenticated?`, um grupo com título "Administração" (mesmo padrão `sidebar-heading` + lista dos grupos existentes) e `main_nav_link "Importar TWDA", admin_twda_imports_path`, renderizado só quando `Current.user.role?(:admin) || Current.user.role?(:moderator)` (helper `import_admin_access?` em `ApplicationHelper` ou no helper da navegação). A regra de quem vê roda no helper, coberta por teste de integração; o teste de grupos da sidebar (`design_system_markup_test.rb:98`, usuário sem papel) não muda.


### Controles de autenticação na navegação (TAI-17, TAI-18, TAI-19)

- **Purpose**: entrar e sair pela sidebar e pela barra superior (emenda de 2026-12-19, Q13 = A).
- **Location**: `app/shared/partials/_account_nav.html.erb` (novo, renderizado nos dois lugares com `local: placement`), `app/views/layouts/application.html.erb` (barra superior), `app/shared/partials/_sidebar.html.erb`, `config/locales/pt-BR.yml` (`layouts.application.account_label`, `sign_in`, `sign_up`, `sign_out`), CSS em `app/assets/stylesheets` se o alinhamento pedir (sem estilo inline, DSY-23)
- **Interfaces**:
  - Grupo `<div role="group" aria-label="<%= t("layouts.application.account_label") %>">` ("Conta") dentro do `nav` de cada lugar, para que a tecnologia assistiva identifique o bloco (TAI-19)
  - Autenticado (`authenticated?`): o nome `Current.user.username` em texto (não link) e `button_to t(".sign_out"), session_path, method: :delete, class: "btn btn-outline-secondary btn-sm"` — `button_to` gera `form.button_to` com `_method=delete` e `authenticity_token` quando a proteção está ligada; o `SessionsController#destroy` existente (`app/controllers/sessions_controller.rb:22-24`) encerra a sessão e redireciona com 303 (TAI-18). Nunca `.btn-primary` (DSY-16: um primário por formulário principal).
  - Deslogado: `link_to t(".sign_in"), new_session_path` e `link_to t(".sign_up"), new_registration_path` com classe `nav-link` (a rota `resource :registration, only: %i[new create]` existe, `config/routes.rb:3`)
  - Teclado e foco (TAI-19): só `a` e `button` nativos, na ordem do DOM depois dos links da seção; foco visível pelo estilo global de foco existente (AD-027); nome acessível = texto visível ("Sair", "Entrar", "Cadastrar"), sem `aria-label` que o contradiga
  - Sidebar: o grupo fica **fora** de qualquer `.nav.flex-column` (por exemplo `div.sidebar-account`), no fim do `nav` da sidebar, separado por `hr` como o grupo da coleção
- **Reuses**: `button_to` com `method: :delete` (padrão de `app/views/decks/show.html.erb:16`), `main_nav_link` não é usado (os controles não são destinos de seção e não levam `aria-current`), `SessionsController#destroy`, rota `new_registration_path`
- **Testes existentes que mudam por critério novo (não enfraquecimento)**:
  - `design_system_markup_test.rb:14-24,39-50` (DSY-19) compara **todos** os `a` de `body > nav`: o helper `main_links` passa a incluir `Entrar`/`Cadastrar` quando deslogado; logado não há link novo (nome é texto, Sair é `button`)
  - `design_system_markup_test.rb:98-121` (BSD-13) lê só `.nav.flex-column`: inalterado se o grupo ficar fora dessas listas
  - `design_system_markup_test.rb:445` (DSY-16) e o tour (DSY-23, 26 páginas): o botão Sair não pode ser primário nem ter estilo inline

---

## Data Models

```ruby
# roles
create_table :roles do |t|
  t.string :name, null: false
  t.timestamps
  t.index :name, unique: true
  t.check_constraint "name IN ('admin', 'moderator')", name: "roles_name"
end

# user_roles
create_table :user_roles do |t|
  t.references :user, null: false, foreign_key: { on_delete: :cascade }
  t.references :role, null: false, foreign_key: true
  t.timestamps
  t.index %i[user_id role_id], unique: true
end

# import_runs (nome genérico: a I1 o estende com fonte, gatilho e hash - vtes-intelligence/design.md:231)
create_table :import_runs do |t|
  t.references :user, null: false, foreign_key: true          # RESTRICT: não há exclusão de usuário no app
  t.string :status, null: false, default: "queued"
  t.string :file_token, null: false                            # SecureRandom.uuid, gerado no servidor
  t.string :job_id                                             # ActiveJob job_id, para correlação operacional
  t.datetime :submitted_at, null: false
  t.datetime :started_at
  t.datetime :finished_at
  t.text :messages_text, null: false, default: ""
  t.timestamps
  t.index :file_token, unique: true
  t.index %i[submitted_at id], order: { submitted_at: :desc, id: :desc }
  t.index :status, where: "status IN ('queued', 'running')"
  t.check_constraint "status IN ('queued', 'running', 'succeeded', 'failed')", name: "import_runs_status"
  t.check_constraint "(status IN ('succeeded', 'failed')) = (finished_at IS NOT NULL)", name: "import_runs_finished"
  t.check_constraint "status NOT IN ('running', 'succeeded') OR started_at IS NOT NULL", name: "import_runs_started"
end

# import_run_counts (uma linha por chave de ImportResult#counts)
create_table :import_run_counts do |t|
  t.references :import_run, null: false, foreign_key: { on_delete: :cascade }, index: false
  t.string :name, null: false
  t.integer :value, null: false
  t.index %i[import_run_id name], unique: true
  t.check_constraint "value >= 0", name: "import_run_counts_value"
end
```

**Relationships**: `User has_many :user_roles (dependent: :delete_all)`, `has_many :roles, through: :user_roles`, `has_many :import_runs (dependent: :restrict_with_exception)`. `ImportRun belongs_to :user`, `has_many :counts, class_name: "ImportRunCount"`. Estados em `enum :status, { queued:, running:, succeeded:, failed: }` de string (rótulos pt-BR: enfileirada, em execução, concluída, falhou). Nada em `jsonb` (AD-003, AD-037).

---

## Order of operations

### Submissão (`ImportRun.submit`, TAI-02/03/04/09)

1. `authorize_import_access` (sessão, depois papel `admin`; 404 sem papel) → CSRF (`verify_authenticity_token`, 422 sem token válido) → `require_authentication` (no-op). Nada lido ou gravado antes.
2. `upload` ausente ou sem `tempfile` → erro `file_required`.
3. `upload.size > Twda::Source::MAX_BYTES` → `file_too_large`, sem ler o conteúdo.
4. `Twda::Source.read(upload.tempfile.path)` — o caminho é o do tempfile criado pelo Rack; `original_filename` nunca toca o filesystem nem é guardado. Falha → linhas `Twda::ImportResult.failure(source.errors, source.warnings)` sem a linha de resumo; nenhum registro, nenhum job.
5. `token = SecureRandom.uuid`; `FileUtils.mkdir_p(storage_dir, mode: 0o700)`; `IO.copy_stream` para `storage_dir.join("#{token}.json")` aberto com `File::WRONLY | File::CREAT | File::EXCL`, modo `0o600`.
6. `ImportRun.create!(user:, file_token: token, status: "queued", submitted_at: now)` — commit. Exceção → apaga o arquivo e relança.
7. `job = Twda::ImportJob.perform_later(run)` fora de transação; `run.update_columns(job_id: job.job_id)`. Exceção no enqueue → `run.fail!(:enqueue_failed)` (apaga o arquivo) e a submissão devolve erro pt-BR.

### Execução (job) — ver componente `Twda::ImportJob`. Escritas de estado sempre fora da transação do importador.

### Remoção do arquivo (TAI-04)

Só nas transições terminais (`finish!`, `fail!`), depois do commit do estado; `File.delete` tolera `Errno::ENOENT`. Nunca em `ensure` do job (reentrega, ver Verificação).

---

## Error Handling

- Mensagens novas, só pt-BR em `import_runs.problems`: `file_required`, `enqueue_failed`, `file_missing`, `unexpected_error`, `interrupted`. As demais vêm de `twda.import.problems`.
- `TAI-10`: `Catalog::ImportResult#messages` limita a 50 os avisos de carta não resolvida (`twda/import_result.rb:12-23`). Para não descartar avisos do registro, `Twda::ImportResult` ganha `def full_messages = [summary_line] + error_lines + warnings.map { warning_line(_1) }` (aditivo; `messages` e a saída do rake não mudam). Erros do `Twda::Source` seguem limitados a 50 + `too_many_errors` pelo próprio parser (contrato existente, `twda/source.rb:250-253`).
- Erro inesperado do importador: a transação dele já reverteu (`importer.rb:27`); o run vira `failed` com `unexpected_error`, sem a mensagem da exceção (pode conter SQL ou caminho), que fica no log e no `failed_executions` do Solid Queue.

---

## Must never

| # | Mechanism |
| --- | --- |
| N1 | `authorize_import_access` em `prepend_before_action` de `Admin::TwdaImportsController` (antes do CSRF): `create` exige `admin`; `index` exige `admin` ou `moderator`; qualquer outro → `ActionController::RoutingError` (404) antes de `ImportRun.submit`. O formulário só é renderizado para `admin`. A regra roda no controller, coberta por testes de integração (TAI-13, TAI-14), inclusive com `allow_forgery_protection = true` e POST sem token → 404. |
| N2 | O nome do arquivo é `SecureRandom.uuid` gerado no servidor e guardado em `file_token`; `ImportRun#file_path` recusa token fora do formato UUID e sempre resolve dentro de `storage_dir`; a validação lê o tempfile do Rack; `original_filename` não é usado nem persistido; criação com `O_EXCL` e modo `0600`. Testado com `original_filename` `../../etc/passwd` (TAI-04). |
| N3 | Escrita dos dados TWDA só dentro da transação única de `Twda::Importer#apply` sob `pg_try_advisory_xact_lock(Catalog::Importer::LOCK_KEY)` (`importer.rb:27-30`), inalterada; o job não abre transação própria em volta dela. Carga concorrente recebe `import_in_progress` sem escrever; falha ou morte do processo reverte a transação; `succeeded` só depois do `success?` (TAI-07, TAI-12). |

---

## Risks & Concerns

| Concern | Location (file:line) | Impact | Mitigation |
| --- | --- | --- | --- |
| Validação síncrona custa um parse completo no Puma | `twda/source.rb:40-53` | Medido em 2026-12-16 com o `twda.json` real (30,8 MB, 4.736 decks): `Twda::Source.read` 3,08 s e +266 MiB de RSS no processo web; o job parseia de novo | Exigido pela TAI-03 (rejeitar sem enfileirar). Uso raro e só admin; medição repetida no Check C2. Se inaceitável, a decisão volta ao usuário. |
| Importação no mesmo container do Puma | `config/deploy.yml` `SOLID_QUEUE_IN_PUMA`, `config/queue.yml:6-8` (3 threads) | 589 MiB de RSS por carga; duas cargas simultâneas parseiam as duas antes do lock (o lock vem depois do `Source.read`, `importer.rb:18-28`) | TAI-07 define o resultado (segunda falha). Registrado; sem `limits_concurrency` para não mudar a TAI-07. |
| Corpo de upload sem limite antes do Rack | Rack grava o multipart inteiro em tempfile antes do controller | Upload enorme ocupa disco temporário | Fora do app (limite no proxy). O controller recusa por tamanho antes de ler. Registrado para o deploy. |
| Queda entre o commit da importação e `finish!` | job, passo 3→4 | Run marcado `failed` (`interrupted`) com dados já importados: falha falsa, nunca sucesso falso | Aceito pela TAI-12; a reimportação é idempotente. |
| Arquivo órfão se o processo morrer entre a cópia e o `INSERT` | submissão, passos 5→6 | Arquivo esquecido em `storage/import_runs` | Janela de milissegundos; sem varredura de órfãos (não pedida). Registrado. |
| Desenvolvimento usa `:async` e não tem o job recorrente | `config/environments/development.rb` | Reiniciar o servidor de dev deixa o run `queued`/`running` | Só produção usa Solid Queue (estado atual). Registrado. |
| Rotas e sidebar travadas por testes | `test/integration/bootstrap_integration_test.rb:150`, `design_system_markup_test.rb:98` | Rotas novas quebram o snapshot; o grupo novo pode quebrar o teste de grupos | Atualizar `routes_snapshot.txt` na fatia das rotas; o grupo só aparece com papel, então o teste de grupos (usuário sem papel) segue igual. |
| Controles de conta mudam listas travadas por testes de navegação | `test/integration/design_system_markup_test.rb:14-24,39-50,98-121,445` | DSY-19 falha com os links Entrar/Cadastrar no topo; BSD-13 falha se o grupo entrar num `.nav.flex-column`; DSY-16 falha se Sair for primário | S7 atualiza o `main_links` para o critério TAI-17 (mesmos seletores, nenhuma asserção removida), mantém o grupo fora de `.nav.flex-column` e usa `btn-outline-secondary`. |
| Worktree sem `.bundle/config` | raiz da worktree (BSD-48) | `bin/rails`/`bin/ci` não acham gems; `bootstrap_integration_test.rb:155` falha | Antes da 1ª fatia: `bundle config set --local path vendor/bundle && bundle install` (Handoff do STATE). |
| Brakeman pode acusar acesso a arquivo por atributo | `ImportRun#file_path` | `bin/ci` vermelho | Caminho derivado de UUID validado; se acusar, tratar no código, nunca com `brakeman.ignore` (AD-008). |

---

## Tech Decisions

| Decision | Choice | Rationale |
| --- | --- | --- |
| Validação | `Twda::Source.read` na requisição, de novo no job | TAI-03 exige rejeitar sem enfileirar; o importador não aceita dataset pronto (TAI-10) |
| 404 | `ActionController::RoutingError` | Mesma resposta de rota inexistente (Q11 = B), página estática BSD-44 |
| Mensagens | `messages_text` com todas as linhas (`full_messages`) | Padrão `warnings_text`; TAI-10 sem `jsonb` |
| `STALE_AFTER` | 30 min, reaper a cada 10 min | Carga medida ≤ 38 s; acima dos 5 min do `process_alive_threshold` |

### AD candidatas (não registradas no STATE.md)

- **AD-052 (candidata) — Arquivo de importação em diretório próprio, não Active Storage.** `storage/import_runs/<uuid>.json` (volume Kamal), apagado em toda transição terminal. Motivo: Active Storage não está instalado e traria rotas públicas e jobs para um arquivo efêmero. Reverter = instalar Active Storage e migrar o campo.
- **AD-053 (candidata) — Registro de execuções `import_runs` genérico.** Nome sem `twda_`, contagens em `import_run_counts` (nome/valor) e mensagens em texto, para a I1 acrescentar fonte, gatilho e hash sem renomear. Reverter depois exigiria migrar o histórico.
- **AD-054 (candidata) — Recuperação de execução interrompida.** Reexecutar na reentrega após parada graciosa + reaper por tempo para queda dura. Toca TAI-12 e a I1, que reutiliza o registro.

---

## Traceability

| Requisito | Componentes | Fatia |
| --- | --- | --- |
| TAI-01 | `User#role?`, `authorize_import_access`, `index`/`create` | S1 |
| TAI-02 | `ImportRun.submit` passos 5–7, `Twda::ImportJob` | S1 |
| TAI-03 | `ImportRun.submit` passos 2–4, `create` 422 | S2 |
| TAI-04 | `file_token`, `file_path`, remoção nas transições terminais | S2 |
| TAI-05 | `index`, painel, `turbo-frame` + `refresh_controller.js` | S6 |
| TAI-06 | `finish!`, `ImportRunCount`, `fail!` | S3 |
| TAI-07 | advisory lock do importador, `finish!` com `import_in_progress` | S3 |
| TAI-08 | `ImportRun.recent`, tabela do histórico | S5 |
| TAI-09 | CSRF do `ActionController::Base` | S2 |
| TAI-10 | `Twda::ImportResult#full_messages`, importador sem mudança | S3 |
| TAI-11 | `FormFieldComponent`, selos com texto, `aria-live`, foco | S6 |
| TAI-12 | `start!`, `ImportRun.fail_stale!`, `ImportRunReaperJob`, `config/recurring.yml` | S4 |
| TAI-13 | `authorize_import_access` (só `admin` em `create`); formulário só para admin | S5 |
| TAI-14 | `authorize_import_access` nas duas ações, antes do CSRF | S5 |
| TAI-15 | `Role`, `UserRole`, `User#grant_role!`/`revoke_role!`, `lib/tasks/users.rake` | S1 |
| TAI-16 | `_sidebar.html.erb`, helper `import_admin_access?` | S6 |
| TAI-17 | `_account_nav.html.erb` na barra superior e na sidebar; `authenticated?`, `Current.user.username` | S7 |
| TAI-18 | `button_to ... session_path, method: :delete` (CSRF), `SessionsController#destroy` existente | S7 |
| TAI-19 | grupo `role="group"` com `aria-label`, controles nativos, foco global | S7 |

---

## Confirmed decisions

Emenda de 2026-12-19 (spec.md `## Answers`, Q13 = A, "Aprovar"): TAI-17..19, componente "Controles de autenticação na navegação", fatia S7.

Respostas do usuário em 2026-12-16 (spec.md `## Answers`): P1 = A (reexecutar na reentrega, política acima); P2 = A (link na sidebar, TAI-16); P3 feito (External behavior da spec = `doc`).
