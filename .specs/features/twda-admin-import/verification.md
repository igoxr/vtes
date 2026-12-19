# TWDA Admin Import verification

verified_sha: ffeb2131a79408c61224e7d25fb0c36e9feab6ed
**Verdict**: PASS (V2-01 fechado em 12da1b2 e confirmado por retest; restam só C1/C3 manuais com o usuário)
**Proofs**: `proofs.md` at 12da1b2
**Verifier**: independent sub-agent (author != verifier); re-verification ordered by the Orchestrator after cf88ee1 and the amendment-4 slices S12–S15, replacing the report of 15a1cbc

## Findings

| Finding | Probe | Fix | Closed |
| --- | --- | --- | --- |
| A foto do avatar de um usuário aparece para o próximo usuário que entra no mesmo navegador (TAI-26, Q21: "privado, só o próprio usuário autenticado"). `AccountAvatarsController#show` serve o avatar de qualquer pessoa na mesma URL (`/account/avatar/sidebar` e `/account/avatar/menu`) com `Cache-Control: private, max-age=300`, então o navegador reaproveita por até 5 min a imagem do usuário anterior. | System test descartável em headless Chrome sobre o banco de teste (sob o flock): avatar vermelho 64×64 anexado a `user_one`, azul a `user_two`; login de `user_one`, `visit /`, Sair pelo ícone do card; login de `user_two`, `visit /`. O card mostra `user_two`, mas o pixel (5,5) do `#sidebar img.avatar-photo` é `255,0,0,255` (foto de `user_one`); o mesmo endpoint buscado com `fetch(..., {cache: "no-store"})` devolve `0,0,255,255` (foto de `user_two`). Esperado: a foto de `user_two`. | Principal: uma URL que varie com o anexo (ex.: chave/checksum do blob na query), pois dentro do mesmo documento (saída e entrada só por Turbo Drive) o navegador pode reaproveitar a imagem pela URL independentemente do `Cache-Control` (risco não sondado); complemento: `Cache-Control: no-store` (ou `private, no-cache`). Teste de regressão: dois usuários com avatar recebem URLs diferentes, ou o percurso Sair → Entrar só por Turbo mostra a foto do segundo. | 12da1b2 — retest em headless Chrome (banco de teste, sob o flock), mesmo documento do início ao fim (marcador `window.__probe` preservado): login de `user_one` por Turbo → sidebar 40×40 e dropdown 64×64 `255,0,0` (`?v=yEi26…`); Sair pelo ícone do card → login de `user_two` por Turbo → sidebar 40×40 e dropdown 64×64 `0,0,255` (`?v=9cVhCl…`); após `visit /` idem azul; resposta 200 `Cache-Control: no-store`, `Vary: Cookie…`; sem `v` ou `v` errado → 404. |

Other probes, cleared (request-level throwaway test with forgery protection on, test DB under the flock):
- Autorização: visitante POST → 302 `/session/new`; sem papel GET/POST sem token → 404/404; moderator GET 200 sem formulário, POST sem token → 404; admin POST sem token → 422; 0 execuções criadas; admin POST com token e `original_filename: "../../etc/passwd"` → 302, 1 execução, 1 arquivo `<uuid>.json`, 1 job.
- Histórico: 25 execuções no banco, 20 linhas na tabela; todas mantidas.
- Recuperação P1=A: execução `running` com arquivo, `start!` de novo → true; `perform_now` → `succeeded` ("Importação concluída: 8 decks, 8 eventos…"), arquivo apagado.
- Avatar: visitante → 302 ao login (nenhum byte servido); sem anexo → 404; tamanho fora de `sidebar|menu` → 404; com PNG → 200 `image/png` 40×40 (sidebar) e 64×64 (menu); página só referencia `/account/avatar/{sidebar,menu}`, sem `rails/active_storage`; rota de blob do Active Storage → 404; PNG corrompido forçado → 404 e iniciais na página; SVG com `<script>` forçado → 404.
- Importação de deck com CSRF ligado e "1x The Coven" (catálogo com "Coven, The"): prévia 200, botão Confirmar habilitado, POST ao `formaction` com o token da prévia → 302 para o deck, cartas gravadas `[[gustaphe, 2], [coven, 1]]`.
- Frame Turbo (headless Chrome): só execução `succeeded` → `#current_run` e 1 linha em t0 e t+6 s, sem `src`; execução `running` → t0 cartão + linha + refresh; t+6 s (um ciclo) idem, `src` definido; mudada para `succeeded` → t+13 s e t+19 s cartão "Concluída" e linha visíveis, refresh ausente (polling parado); nenhum erro SEVERE no console. O achado anterior (frame vazio após a carga) está corrigido em cf88ee1.
- UI (headless Chrome, 1400×900): visitante sem `.account-card`, topo só com Entrar/Cadastrar além das seções, sidebar sem Entrar/Cadastrar; admin com Minha coleção e Meus decks na barra; padding do `nav.bg-body-secondary` 4px 8px 24px 8px; Sair do card `title="Sair da conta"`, `aria-label="Sair"`, sem texto, 32×32 px; dropdown: Enter → `aria-expanded="true"`, foco em "Minha coleção"; Esc → fechado, foco no toggle, sidebar intacta; `/`, `/cards`, `/decks`, `/decks/new`, `/collection`, `/twda`, `/precons`, `/admin/twda_imports`, `/account`: 0 `input[type=submit]`, nenhum botão sem nome acessível, todo `.btn` com SVG exceto o toggle do dropdown (avatar, não ação); breadcrumb "/ Início" só em `/`, "Minha coleção" em `/collection`.

## Gate

Gate: fim de feature | base main..37b9b69 (código de d6a2e12) | nível exigido N3 | executado N3 (seleção manual: o projeto não tem script de seleção; todos os passos do `bin/ci` exceto `bin/setup`; `test:system` não existe no projeto)
Ambiente: PGHOST=/var/run/postgresql PGUSER=postgres RAILS_ENV=test PARALLEL_WORKERS=2 sob `flock /tmp/vtes-test-db.lock`, Ruby 4.0.10; HEAD e `git status --short` iguais antes e depois (só `verification.md` modificado).

- rubocop: 306 files inspected, no offenses, EXIT=0
- brakeman: 0 security warnings, 0 errors, EXIT=0
- bundler-audit: no vulnerabilities, EXIT=0
- importmap audit: no vulnerable packages, EXIT=0
- dartsass:build: EXIT=0
- db:test:prepare: EXIT=0
- bin/rails test: 1242 runs, 10206 assertions, 0 failures, 0 errors, 0 skips, EXIT=0
- db:seed:replant: EXIT=0

Retest do conserto (12da1b2, HEAD ffeb213): nível exigido N2 para o recorte do avatar (o diff desde d6a2e12 só toca o avatar; o N3 acima vale para o restante) | executado N2 — rubocop 306 files, no offenses, EXIT=0; brakeman 0 warnings, EXIT=0; `account_avatars_controller_test`, `account_helper_test`, `account_nav_test`, `bootstrap_integration_test`, `user/avatar_test`, `accounts_controller_test`, `sessions_controller_test`: 57 runs, 558 assertions, 0 failures, 0 errors, 0 skips, EXIT=0; TAI-24/25/26 pass no `proofs.md` de 12da1b2; HEAD e status iguais antes e depois.

Não coberto: C1 e C3 (percursos manuais no navegador com o usuário; C1 aprovado em 2026-12-19 antes de S12–S15, C3 pendente); leitor de tela real; viewport estreito do toggle (TAI-22) não sondado no navegador; lock/atomicidade (TAI-07) não ressondado nesta rodada (sem suspeita; repousa na prova verde do TAI-07 e nas sondagens da rodada anterior).

## Notes

- A bateria deixa arquivos do Active Storage em `tmp/storage` (causa provável, não conferida: variantes que o `purge` do `AvatarHelper` não alcança); os 37 arquivos criados por esta rodada foram removidos, 25 anteriores a ela permanecem.
- Avatar com `max-age=300`: mesmo para o próprio usuário, uma troca futura de foto só aparece após até 5 min (relevante quando existir o upload); a correção do achado resolve os dois.
- Visitante em `/account/avatar/:size` recebe 302 ao login, não 404; nenhum dado é servido e o TAI-26 não fixa o código.
- `User has_many :import_runs, dependent: :restrict_with_exception`: excluir a conta de quem já importou levanta exceção; não há exclusão de conta nesta demanda, mas o "apagar o anexo junto à conta" (TAI-26) depende de o `destroy` passar.
- Notas da verificação anterior que seguem válidas (não reprobadas): reaper x importação que passa de 30 min; mensagem "os dados TWDA publicados não foram alterados" falsa se a gravação das contagens falhar após o commit do importador; `queued` expira em 30 min; `aria-live` no frame inteiro reanuncia o conteúdo a cada 5 s; selo `secondary` igual para Concluída e Falhou; `import_admin_access?` faz até duas consultas por página; `ImportJob` sem `retry_on`.
