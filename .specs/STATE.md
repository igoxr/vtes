# STATE

## Decisions

### AD-001 — Ruby 4.0.7 e Rails 8.1.4 fixados no projeto
- **Decisão:** Ruby 4.0.7 fixado em `.tool-versions` (asdf) e `.ruby-version`; Rails 8.1.4 fixado em `Gemfile`/`Gemfile.lock`. Nada global.
- **Motivo:** versões mais recentes disponíveis em 2026-10-18; isoladas do resto da máquina.

### AD-002 — PostgreSQL como único banco
- **Decisão:** PostgreSQL (ActiveRecord) para todo o domínio e para a infraestrutura do Rails 8 (Solid Queue/Cache/Cable, Active Storage, autenticação gerada). Substitui a escolha inicial por MongoDB e o SQLite gerado pelo `rails new`.
- **Motivo:** escolha do usuário em 2026-10-18; evita banco híbrido e mantém o stack padrão do Rails 8.
- **Ambiente:** PostgreSQL 14.22 local. Credenciais vêm de variáveis de ambiente, nunca versionadas no repositório.

### AD-003 — Modelo totalmente relacional
- **Decisão:** todo o domínio é relacional, com tabelas associativas para relações N:N (ex.: `card_discipline_requirements (card_id, discipline_id, group)`, onde linhas do mesmo grupo são "e" e grupos distintos são "ou"). Sem colunas `jsonb` até F7.
- **Motivo:** escolha do usuário em 2026-10-18; integridade referencial, joins e consultas de sinergia em SQL.
- **Revisitar:** registro de eventos de partida (F8/F9), cujo conteúdo varia por tipo de jogada.

### AD-004 — Catálogo a partir do CSV VEKN; TWDA a partir da KRCG
- **Decisão:** CSV oficial VEKN é a fonte canônica de cartas; TWDA importada do JSON da KRCG.
- **Motivo:** confirmado pelo usuário; URLs respondendo em 2026-10-18.

### AD-005 — Coleção por impressão
- **Decisão:** item de coleção referencia a impressão (carta × expansão), não a carta.
- **Motivo:** confirmado pelo usuário; preserva expansão e arte.

### AD-006 — Motor de regras adiado
- **Decisão:** o simulador terá motor que aplica as regras, mas só na última fase (F9). Até lá nada de modelos de partida.
- **Motivo:** prioridade é o deckbuilder inteligente.

### AD-007 — Código em inglês, interface em pt-BR
- **Decisão:** código, rotas, tabelas, colunas e chaves I18n em inglês; todo texto exibido vem do locale `pt-BR`.
- **Motivo:** decisão do usuário em 2026-10-18.

### AD-008 — Ruby atualizado para 4.0.10 por correção de segurança
- **Decisão:** Ruby 4.0.7 → 4.0.10 em `.tool-versions`, `.ruby-version`, `Dockerfile` e `config/deploy.yml`. Supera o patch fixado na AD-001; Rails 8.1.4 e o isolamento (asdf, nada global) permanecem.
- **Motivo:** Brakeman 8.1.1 (Ruby2Shell) aponta CVE-2026-132825, execução remota de código no Ruby 4.0.7, corrigida na 4.0.10. Usuário mandou corrigir a vulnerabilidade, sem `brakeman.ignore`, em 2026-11-20.

## Handoff

- **Fase atual:** F0 `foundation` — Fases 1 (T1–T5) e 2 (T6–T8) concluídas; `bin/ci` verde (EXIT=0; 31 runs, 95 assertions, 0 failures, 0 errors, 0 skips).
- **Próximo passo:** executar a Fase 3 (T9–T12: cadastro, confirmação e reenvio, regras de login/logout, regras de reset).
- **Git:** branch `feature/foundation`; T2 `4c8a2c5`, T3 `fbcbdeb`, T4 `4523c26`, Ruby 4.0.10 (AD-008) `72a7ddc`, T5 `6fc55eb`, T6 `ce95b44`, T7 `147b72a`, T8 `318572c`.
- **Desvios da Fase 2:** `root "home#show"` e `HomeController` mínimo entraram em T6 (o gerador redireciona para `root_url`); senha do `passwords_controller_test.rb` gerado trocada de `"new"` para `"new_password"` (regra de 8 caracteres, asserts intactos).
- **Pendências para a Fase 3:** views e flashes gerados de sessions/passwords ainda em inglês (lacuna temporária da AD-007, T11/T12); AUTH-02..04 cobertos só no modelo (422 e formulário em T9); fixtures `users.yml` estão confirmadas, e T11 precisa de uma fixture não confirmada.
- **Ambiente:** Ruby 4.0.10 via asdf. TCP em `localhost:5432` trava no sandbox; usar `PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root` na sessão.
