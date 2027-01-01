# STATE

## Decisions

### AD-001 — Ruby 4.0.7 e Rails 8.1.4 fixados no projeto
- **Decisão:** Ruby 4.0.7 fixado em `.tool-versions` (asdf) e `.ruby-version`; Rails 8.1.4 fixado em `Gemfile`/`Gemfile.lock`. Nada global.
- **Motivo:** versões mais recentes disponíveis em 2026-10-18; isoladas do resto da máquina.
- **Atualização (G-06):** Rails 8.1.4 → 8.1.4.1 (patch de segurança dentro de 8.1.x, `Gemfile` `~> 8.1.4` inalterado), com puma 8.1.2, rack 3.2.9 e demais gems transitivas corrigidas no `Gemfile.lock`; sem exceção de advisory.

### AD-002 — PostgreSQL como único banco
- **Decisão:** PostgreSQL (ActiveRecord) para todo o domínio e para a infraestrutura do Rails 8 (Solid Queue/Cache/Cable, Active Storage, autenticação gerada). Substitui a escolha inicial por MongoDB e o SQLite gerado pelo `rails new`.
- **Motivo:** escolha do usuário em 2026-10-18; evita banco híbrido e mantém o stack padrão do Rails 8.
- **Ambiente:** PostgreSQL 14.22 local. Credenciais vêm de variáveis de ambiente, nunca versionadas no repositório.

### AD-003 — Modelo totalmente relacional
- **Decisão:** todo o domínio é relacional, com tabelas associativas para relações N:N (ex.: `card_discipline_requirements (card_id, discipline_id, group)`, onde linhas do mesmo grupo são "e" e grupos distintos são "ou"). Sem colunas `jsonb` até F7.
- **Motivo:** escolha do usuário em 2026-10-18; integridade referencial, joins e consultas de sinergia em SQL.
- **Revisitar:** registro de eventos de partida (F8/F9), cujo conteúdo varia por tipo de jogada.
- **Status:** superada em parte pela AD-037 (`jsonb` só para metadados não-domínio); o domínio segue relacional.

### AD-004 — Catálogo a partir do CSV VEKN; TWDA a partir da KRCG
- **Decisão:** CSV oficial VEKN é a fonte canônica de cartas; TWDA importada do JSON da KRCG.
- **Motivo:** confirmado pelo usuário; URLs respondendo em 2026-10-18.
- **Status:** estendida pela AD-035 (KRCG `vtes.json` como L2 e sincronização por rede) e pela AD-041 (VDB condicional).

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

### AD-009 — Impressão em coleção bloqueia a poda do catálogo
- **Decisão:** `collection_items.printing_id` referencia `printings` com `ON DELETE RESTRICT`. Uma reimportação do catálogo (F1) que removeria carta ou impressão presente em alguma coleção falha inteira com `ImportResult.failure(:printing_in_collection)`; catálogo e coleções ficam intactos. Tabelas de rascunho (prévia de importação da coleção) usam `ON DELETE NULLIFY` para não bloquear o catálogo.
- **Motivo:** risco R7 do design da F1; AD-005 exige que o item aponte para uma impressão existente e a posse do usuário não pode ser apagada por efeito colateral de importação. Reverter exigiria migrar dados de coleções já existentes.
- **Status:** reformulada pela AD-036 a partir da I1: a importação deixa de podar, então a falha `:printing_in_collection` deixa de ocorrer; a FK `RESTRICT` fica como guarda contra exclusão manual.

### AD-010 — Linha de deck por carta lógica; carta em deck bloqueia a poda do catálogo
- **Decisão:** `deck_cards` referencia a carta (`card_id`), não a impressão (DKB-01 A), com `UNIQUE (deck_id, card_id)` e seção derivada de `cards.kind` (sem coluna de seção). `deck_cards.card_id` referencia `cards` com `ON DELETE RESTRICT`; uma reimportação do catálogo (F1) que removeria carta presente em algum deck falha inteira com `ImportResult.failure(:card_in_deck)`, estendendo a AD-009. A comparação com a coleção agrega as impressões da carta (AD-005) apenas para leitura.
- **Motivo:** decklists VTES listam cartas por nome, e F5/F6 leem decks por carta lógica; um rascunho do usuário não pode ser apagado por efeito colateral de importação. Reverter exigiria migrar linhas de decks existentes para impressões.
- **Status:** a parte da poda é reformulada pela AD-036 a partir da I1 (a falha `:card_in_deck` deixa de ocorrer; a FK `RESTRICT` fica como guarda); a seção derivada de `cards.kind` segue ativa e ratificada pela AD-039.

### AD-011 — Formato canônico de deck em texto e resolução de nomes
- **Decisão:** exportação em UTF-8 com `Deck Name:`, cabeçalhos `Crypt (N cards)` / `Library (N cards)` e linhas `<q>x <rótulo>`; o rótulo da cripta segue o `full_name` da KRCG: `Nome (G<n>)` ou `Nome (G<n> ADV)` (grupo `ANY`: `Nome` ou `Nome (ADV)`); biblioteca usa o nome. Importação exige o `x` após a quantidade, casa `lower(name_search) = lower(unaccent(nome))` por tipo e filtra pelos qualificadores informados; nome sem qualificador que case com várias cartas é ambíguo e exige escolha explícita (DKB-04). `Catalog::CardReference` é o resolvedor compartilhado (F4 reutiliza para a TWDA).
- **Motivo:** 78 nomes de cripta se repetem (15 diferem só pelo grupo), e `(kind, lower(name_search), crypt_group, advanced)` é único no catálogo de desenvolvimento; sem qualificador o round-trip (DECK-17) falharia. Textos já exportados por usuários dependem do formato, por isso mudar o rótulo depois quebra reimportações.

### AD-012 — Linha de deck TWDA referencia a carta com ON DELETE SET NULL
- **Decisão:** `twda_deck_cards.card_id` é anulável e referencia `cards` com `ON DELETE SET NULL`; a linha preserva o ID VEKN externo, o nome impresso e os sufixos. Diferente de `deck_cards` (AD-010, RESTRICT), a TWDA não bloqueia a poda do catálogo (Q3-A). Cartas não resolvidas são registradas, não derrubam a importação.
- **Motivo:** a TWDA é histórico externo e somente leitura; a F1 é a fonte canônica e não pode falhar para sempre por causa de uma linha histórica. Reverter para RESTRICT exigiria limpar linhas órfãs.
- **Status:** reformulada pela AD-036 a partir da I1: a carta não é mais apagada na importação, então o `SET NULL` deixa de disparar e a linha continua ligada à carta retirada.

### AD-013 — Identidade do evento TWDA por chave composta normalizada
- **Decisão:** o evento é identificado pela combinação normalizada de URL (vazia = ausente), nome, data, local e código do país, guardada em `twda_events.identity_key` (text NOT NULL UNIQUE) e calculada em Ruby por `Twda::Event.identity_key_for` (textos com `I18n.transliterate.downcase.squish`, separador `\u001F`). A URL nunca identifica o evento sozinha. Substitui a leitura "por URL quando presente" da Q1-A/TWDA-03.
- **Motivo:** no arquivo real, 9 URLs são compartilhadas por eventos distintos (ex.: `almadrava.net/damnans`, posts `groups.google.com` de "NAC 2001 Day 1/Day 2/Thursday"); fundi-las perderia nome, data e local (TWDA-01). 2.175 decks não têm URL, e o PostgreSQL 14 não tem `NULLS NOT DISTINCT`, então uma UNIQUE sobre colunas anuláveis não deduplicaria; a coluna calculada serve de `unique_by` do `upsert_all`. Decks do mesmo evento com metadados divergentes geram o aviso `event_conflict` (vale o primeiro `external_id`). Custo de reverter: refundir eventos e recalcular a chave; as tabelas e os `external_id` dos decks não mudam.
- **Status:** aplicada nas T1, T6 e T8; D2 (esta AD) e D1 (nome de deck vazio válido e exibido como "Deck sem nome de <jogador>") ratificadas pelo usuário em 2026-11-29, junto com a AD-012.

### AD-014 — Sem testes de sistema em navegador
- **Decisão:** não criar testes de sistema em navegador. O frame lazy do perfil e do painel de sugestões, os filtros dentro do frame e os links `_top` (F5 e F6) seguem cobertos só por testes de integração.
- **Motivo:** escolha do usuário em 2026-11-29; risco aceito de uma regressão no comportamento em navegador não ser detectada pela suíte.

### AD-015 — Origem da cópia TWDA é um retrato que sobrevive à origem
- **Decisão:** a cópia de um deck TWDA grava, na mesma transação, um registro de origem com nome e ID do deck TWDA e as quantidades de cartas distintas e de cópias não reconhecidas. As contagens não são recalculadas, e o registro permanece quando uma reimportação remove o deck de origem (só o link deixa de existir).
- **Motivo:** escolha do usuário em 2026-11-29. O dado só existe no momento da cópia: cópias sem registro não podem ser reconstruídas depois, e a origem pode sumir da TWDA.

### AD-016 — "Priorizar meu estilo" é uma preferência persistida por usuário
- **Decisão:** a ponderação do painel de sugestões é controlada por `users.prioritize_style` (boolean NOT NULL DEFAULT true), gravada só por `PATCH /decks/:deck_id/suggestions` com token CSRF. O parâmetro de URL `style` deixa de existir para o painel: é ignorado e não aparece em links. O STY-09 passa a ser acionado pela preferência salva.
- **Motivo:** decisão 1 e Q2 = A do usuário (2026-11-29), aprovada como AD em 2026-11-30. Links antigos com `style=0` perdem o efeito, e reverter exigiria remover a coluna e voltar ao parâmetro em view, testes e paginação.

### AD-017 — Design system em CSS puro com custom properties e `@layer` (superseded by AD-028)
- **Decisão:** o design system é CSS puro (`tokens.css`, `base.css`, `controls.css`, `components.css`), com custom properties e `@layer base, controls, components` declarado em `application.css`, aplicado por seletores de elemento sobre o markup semântico, sem framework.
- **Motivo:** o CSS estava vazio e o markup é semântico; evita dependência nova e classes por view (poucas classes: `.button--primary`, `.flash*`, `.error`).

### AD-018 — Tokens divergem do documento para cumprir WCAG 2.2 AA
- **Decisão:** `--text-on-accent` (`#0d0d0e`), `--text-muted`, `--border-control` e foco de 2px diferem do documento de design, para atingir contraste AA. Testado em `test/integration/design_tokens_contrast_test.rb`.
- **Motivo:** o `#ffffff` do documento sobre o acento dá 3,12:1; decisão do usuário (Q5 = A), 2026-11-30.

### AD-019 — Pilha tipográfica do sistema, sem fonte web
- **Decisão:** sem fonte web nem asset externo; tamanhos em `rem`.
- **Motivo:** decisão do usuário na spec; sem rede, sem custo de carga.

### AD-020 — Cores semânticas separadas do acento
- **Decisão:** sucesso, erro, aviso e destrutivo usam tokens próprios, distintos da mandarina (acento = ação principal, foco e lugar atual).
- **Motivo:** o acento não pode significar estado; evita confusão em erro/sucesso.

### AD-021 — `public/*.html` carregam cópia dos tokens, guardada por teste de paridade (superseded by AD-033)
- **Decisão:** as 5 páginas estáticas substituem o `<style>` por uma cópia dos tokens; o teste de paridade com `tokens.css` falha se divergirem. Mudar um token exige atualizar as 5 cópias.
- **Motivo:** páginas de erro não passam pelo pipeline de assets. Registro: o 404 segue em inglês (DSY-30 exige texto e `lang` intactos).

### AD-033 — Páginas públicas de erro usam Bootstrap com CSS estático
- **Decisão:** todas as páginas HTML estáticas de erro em `public/` usam markup Bootstrap e `public/bootstrap-errors.css`, compilado de Sass e publicado/servido estaticamente, independente de `app/assets`/Propshaft em runtime. Sem CSS inline ou JavaScript; tema escuro, `lang="pt-BR"`, status HTTP, links e conteúdo útil preservados.
- **Risco/condição:** `/bootstrap-errors.css` depende de `config.public_file_server.enabled` ou do servidor frontal servir `public/`; publicar o HTML sem o CSS deixa a página sem estilo. A fatia S13 deve verificar a resposta HTML e a folha estática com o build de `app/assets` ausente.
- **Motivo:** resposta do usuário Q1=B em 2026-12-15, que supera AD-021 (relayed).

### AD-022 — Ícones de disciplinas e clãs por fonte do KRCG servida localmente
- **Decisão:** `ankha2.otf` e `vtes-clans.otf` (static.krcg.org, acordo Dark Pack) ficam em `app/assets/fonts/` e são carregadas por `icons.css`; os glifos vêm de `CardsHelper::DISCIPLINE_ICONS` e `CLAN_ICONS` (mapa do `krcg-blogger.js`), decorativos (`aria-hidden`), com o texto como nome acessível. O rodapé exibe o aviso de direitos exigido. Oblivion e Hecata não têm glifo: só texto. Abre exceção em AD-019 (sem fonte web) apenas para esses dois arquivos locais.
- **Motivo:** pedido e escolha do usuário em 2026-12-14 (referências VDB e KRCG); sem requisição de terceiros em tempo de execução.

### AD-023 — Paleta vinho e carmesim substitui grafite e mandarina
- **Decisão:** a base passa a vinho escuro (`--bg-*` `#0a0708`→`#2a1418`), texto em pergaminho (`#f3e8d4`), acento carmesim claro `#ff5e6f` (foco, sublinhado, chips) e preenchimento do botão primário em `--action-primary` `#d60f35` com `--text-on-action` branco (5,28:1). Medida de uma referência do usuário (2026-12-14); `--danger` virou `#ff9a7a` para não colidir com o acento. Raios: botão 10px, fieldset 16px. Revisa os valores de AD-018; o teste de contraste e as 5 páginas estáticas acompanham.
- **Motivo:** pedido do usuário. O `.impeccable/design.json` teve só os tokens-base trocados; as rampas derivadas ainda são as antigas.

### AD-024 — Componentes shadcn em ERB, sem Node (superseded by AD-028)
- **Decisão:** a linguagem de componentes do shadcn (button, card, badge, input, toggle group, tabs, separator, sidebar/sheet) é reimplementada em partials ERB, `UiHelper` e classes `ui-*` com os `data-slot` do shadcn; interação por Stimulus via importmap. Sem React, Tailwind, Node nem `components.json`; preserva AD-017.
- **Motivo:** escolha do usuário em 2026-12-14; o shadcn exige projeto React e o app é Rails/ERB.

### AD-025 — Fundo em gradiente do usuário e texto sobre o gradiente
- **Decisão:** o `body` usa o gradiente fornecido pelo usuário (radial teal + linear `#1B6E64`→`#2B1B11`, fixo); nenhum painel cobre o `main`. Barra, sidebar e rodapé são opacos. O texto de página usa `--text-on-wash` e `--text-on-wash-secondary`, medidos no ponto mais claro; o texto mudo só aparece dentro de caixas. O vidro (`backdrop-filter`) fica restrito às caixas de filtro da TWDA (a partir de 48rem), por custo de rolagem medido.
- **Motivo:** pedido do usuário; revisa a lavagem translúcida de alfa 0,18 do plano inicial.

### AD-026 — Menu duplo, rodapé fixo e tema por tipo
- **Decisão:** barra superior fixa como `body > nav` único; sidebar recolhível em `<aside>`; rodapé fixo compacto com créditos expansíveis; Biblioteca antes de Cripta; grupo Decks (Vencedores, Meus decks); `data-kind="library|crypt"` troca os realces para verde ou marrom, com ação e foco carmesim.
- **Motivo:** pedidos do usuário em 2026-12-14.

### AD-027 — Logo v2 com backup e foco sobre o gradiente
- **Decisão:** logo e favicon v2 (moeda `#360511`, anel verde-azulado e âmbar, emblema carmesim); a v1 fica em `public/branding/v1/` com `REVERTER.md`. O foco `#ff5e6f` dá 1,72:1 sobre o gradiente: mantido por decisão do usuário (P5) com halo escuro de 6px (6,77:1).
- **Motivo:** pedido do usuário; o halo cumpre WCAG 2.4.11/1.4.11 sem trocar a cor.

### AD-028 — Design system em Bootstrap 5.3 com ViewComponent e `app/shared`
- **Decisão:** design system em Bootstrap 5.3 (gem `bootstrap`), Sass por `dartsass-rails`, CSS em `app/assets/builds` servido por Propshaft, JS por importmap; componentes reutilizáveis em ViewComponent (`Components::*`) e partials em `app/shared`; telas web escuras por `data-bs-theme="dark"`, com exceção clara dos mailers; ação principal da página marcada por `.btn-primary`. Substitui AD-017 e AD-024.
- **Motivo:** pedido do usuário em 2026-12-15 de trocar o kit de componentes anterior pelo Bootstrap e criar `app/shared` (spec `bootstrap-design-system` aprovada em 2026-12-15). A identidade visual v2 (AD-018 a AD-020, AD-022, AD-023, AD-025 a AD-027) continua valendo.

### AD-029 — Cascata sem `@layer`, tokens como literais Sass com teste de paridade
- **Decisão:** cascata sem `@layer`: Bootstrap primeiro, depois `tokens.css` e parciais do app. `tokens.css` continua CSS puro e fonte das custom properties; `_bootstrap_variables.scss` repete os valores como literais Sass, guardados por teste de paridade. Substitui a parte de cascata da AD-017.
- **Motivo:** com o CSS antigo em camadas e o Bootstrap fora delas, o Bootstrap venceria todo o app; com o Bootstrap numa camada anterior, regras de elemento venceriam `.btn`. Sem camadas vale a personalização padrão do Bootstrap por especificidade e ordem; as funções de cor do Bootstrap precisam de literais, não de `var()`.

### AD-030 — Sidebar com classes Bootstrap e comportamento só no Stimulus
- **Decisão:** sidebar com classes Bootstrap (`.offcanvas-md`, `.nav`) e comportamento só no `sidebar_controller.js`; o JS Offcanvas do Bootstrap não é usado nela. Complementa AD-026.
- **Motivo:** um só dono do foco, do Esc, do `inert` e da escolha recolhida, e a sidebar sem JS continua no fluxo.

### AD-031 — E-mail com CSS do Sass compilado aplicado inline
- **Decisão:** e-mail: `mailer.scss` compilado pelo dartsass em regras planas `.email-*`, aplicadas inline por `EmailHelper#email_style`; sem `<style>` como única fonte, sem `var()`, sem JS, sem gem nova; superfície clara no e-mail.
- **Motivo:** clientes de e-mail descartam `<style>` e `var()`; a superfície clara é a resposta Q3 = A do usuário em 2026-12-15, exceção ao tema só escuro.

### AD-032 — `app/shared` para componentes e partials reutilizáveis
- **Decisão:** `app/shared`: `components/` = namespace Zeitwerk `Components`; `partials/` no view path (após `app/views`) e ignorado pelo Zeitwerk; `app/views/shared` migra para lá.
- **Motivo:** pedido do usuário de um diretório `app/shared` para os componentes e partials reutilizados; o namespace evita colisão com nomes de modelos.

### AD-034 — PostgreSQL com pgvector em Docker só para o projeto
- **Decisão:** PostgreSQL com a extensão `vector` em Docker (imagem `pgvector/pgvector`), só para o projeto, em dev e test; produção decidida quando houver implantação real (acessório Kamal com a mesma imagem). Catálogo e TWDA são reimportados nesse banco. Porta, socket e `config/database.yml` saem do spike SP-7 na entrada da I4, porque o TCP em `localhost:5432` trava no sandbox.
- **Motivo:** Q7 = B (spec `vtes-intelligence`, 2026-12-15). Altera o "Ambiente" do Handoff; preserva o "nada global" da AD-001/AD-008.
- **Status:** aprovada na spec em 2026-12-15; aplica-se na I4.

### AD-035 — Sincronização agendada das fontes por rede
- **Decisão:** um job do Solid Queue (`config/recurring.yml`, só produção) baixa o ZIP da VEKN e o `vtes.json`/`twda.json` da KRCG com timeout, compara o hash e só importa se mudou. Uma falha registra a execução e mantém os dados publicados; nunca apaga histórico. Desligada em dev e test, onde os testes usam um downloader falso. O upload manual da demanda B continua.
- **Motivo:** Q11 = B. Supera a exclusão de download e sincronização da KRCG em `twda-ingest/spec.md:20` e o descarte do download pelo servidor na UA-Q8 da demanda B.
- **Status:** aprovada na spec em 2026-12-15; aplica-se na I1.

### AD-036 — Retirada em vez de poda
- **Decisão:** carta ou impressão ausente de uma importação fica `retired`, com todas as versões de texto e ruling preservadas, e sai da busca, das sugestões e da geração; continua visível em decks, coleções e TWDA que já a têm.
- **Motivo:** Q11 = B (inclui a A). Reformula a AD-009, a parte de poda da AD-010 e a AD-012.
- **Status:** aprovada na spec em 2026-12-15; aplica-se na I1.

### AD-037 — `jsonb` só para metadados não-domínio
- **Decisão:** `jsonb` liberado só para metadados de chunk, metadados de execução de IA e resultados de avaliação. Rulesets, banlists, relações entre cartas e fontes seguem relacionais.
- **Motivo:** Q12 = A. Supera em parte a AD-003.
- **Status:** aprovada na spec em 2026-12-15; aplica-se a partir da I4.

### AD-038 — LLM atrás de adaptadores, Ollama como padrão, credencial própria opcional
- **Decisão:** registro de adaptadores no padrão do copa26 (`anthropic`, `openai`, `openai_compatible`). Provedor padrão: Ollama local/Docker, sem credencial, modelo de chat multilíngue de 7–8B em CPU. O usuário pode cadastrar a própria credencial (Anthropic ou OpenAI-compatível), cifrada com Active Record encryption e mostrada só pelos 4 últimos caracteres; falha dela mostra erro, sem fallback silencioso. Embeddings sempre num único modelo aberto multilíngue no Ollama, qualquer que seja a credencial. Sem teto mensal de custo; só o limite diário de 30 perguntas por usuário. Testes com adaptadores falsos, sem rede.
- **Motivo:** Q5 = A complementada pelo ajuste do usuário, Q6 = C, Q18, Q20, Q21. Substitui a premissa "Anthropic como padrão" e o teto de US$ 20/mês da Q8.
- **Status:** aprovada na spec em 2026-12-15; embeddings na I4, chat e credencial na I5.

### AD-039 — Fases I1–I8 e estruturas mantidas
- **Decisão:** fases novas numeradas I1–I8, sem usar F7–F9. Mantidos Minitest com fixtures, namespaces em `app/models/`, uma tabela `cards` com `kind` e seção derivada (AD-010), e nenhum Redis.
- **Motivo:** Q16. Ratifica AD-002, AD-006, AD-007, AD-010 (seção), AD-011, AD-013–AD-016, AD-018–AD-020, AD-022, AD-023, AD-025–AD-027 e o design system em Bootstrap 5.3 da AD-028 a AD-033 (que superaram AD-017, AD-021 e AD-024).
- **Status:** aprovada na spec em 2026-12-15; ativa.

### AD-040 — Demandas B e C antes da I1
- **Decisão:** as demandas B (admin de importação da TWDA) e C (categoria de estratégia) são feitas antes da I1, como demandas próprias. A I1 parte do papel admin e do registro de execuções de B; a I6 e a I7 consomem a categoria de estratégia de C.
- **Motivo:** Q4 = B.
- **Status:** aprovada na spec em 2026-12-15; ativa (B e C ainda não iniciadas).

### AD-041 — VDB condicionado aos termos de uso
- **Decisão:** a I1 verifica os termos do VDB. Se permitirem, importa decks públicos de torneio como L3, com atribuição; se não, o produto mostra só links para o vdb.im e não guarda dados de deck do VDB.
- **Motivo:** Q9 = B. Estende a AD-004.
- **Status:** aprovada na spec em 2026-12-15; aplica-se na I1.

### AD-042 — Telas admin de provedores e modelos de LLM
- **Decisão:** `admin/llm_providers` e `admin/llm_models` no padrão do copa26: CRUD, ativar e desativar, preço por milhão de tokens, só para admin (papel da demanda B), sem exibir credenciais.
- **Motivo:** Q19.
- **Status:** aprovada na spec em 2026-12-15; aplica-se na I5.

### AD-043 — Assistente em job, só a resposta final na página
- **Decisão:** perguntas ao assistente rodam em job do Solid Queue; a página recebe só a resposta final por Turbo Stream (Solid Cable), sem streaming de tokens. Falha de enfileiramento devolve a cota; interação `pending` vencida vira `failed` por timeout.
- **Motivo:** o Ollama 7–8B em CPU (Q20) prenderia um processo Puma por dezenas de segundos, e o RAG-09 proíbe resposta parcial. Reverter exige trocar controller, página e testes. Toca o risco da AD-014 (sem teste em navegador).
- **Status:** aprovada pelo usuário em 2026-12-15 ("Aprovar (Recomendada)"); aplica-se na I5.

### AD-044 — Texto corrente em `cards`, histórico em tabelas de versão
- **Decisão:** `cards` mantém o texto corrente nas colunas atuais; o histórico fica em `card_versions` (e equivalentes para rulings e traduções), com uma versão `current` por carta, gravadas pelo importador na mesma transação.
- **Motivo:** F1–F6 leem `cards.text` e `text_search`; mover o texto reescreveria busca, deck e TWDA. Reverter depois exige migrar o histórico. Complementa a AD-036.
- **Status:** aprovada pelo usuário em 2026-12-15 ("Aprovar (Recomendada)"); aplica-se na I1.

### AD-045 — Omitir rulings sem dados na página da carta
- **Decisão:** a página da carta omite a seção “Arbitragens / Rulings” quando não há dados carregados; a implementação futura de rulings fica registrada no roadmap.
- **Motivo:** a captura da página mostra a seção, mas a aplicação não possui dados atuais de rulings. Pergunta: como tratar a seção da captura quando faltam dados? Resposta do usuário: “Registre no backlog para implementação futura.”
- **Status:** AD-045 active; resposta do usuário em 2026-12-15; aplica-se à diferença aprovada na spec `layout-refinements` (LRF-03).

### AD-046 — Bundles/precons derivados dos segmentos do `Set` na carga
- **Decisão:** produto = par (sigla da expansão, código de segmento) da coluna `Set` do CSV VEKN, fora das raridades de booster `C U R V` e fora da expansão de impressão sob demanda `POD` (`DTC`, 1000 cartas, nem precon nem conteúdo fixo). A carga (`Catalog::Precons` + `Catalog::Importer`) grava `precons` (upsert por `card_set_id, code`, slug estável `"<sigla>-<código>".parameterize`; colisão de slug rejeita a carga) e `precon_cards` (substituídas a cada carga, quantidade somada por carta), com FKs `on_delete: cascade` para cartas e expansões. Quantidade ausente = 1 cópia; quantidade não inteira (`½`) deixa o produto sem lista identificável: não é publicado e vira aviso `unpublished_precon`. Rótulo = nome completo da expansão (ou sigla) + "·" + código; nenhum nome de deck é derivado do código (Q9). O link da carta para o produto fica no código do segmento em "Impressões".
- **Motivo:** o CSV não traz nome nem classificação por segmento; a página https://www.vekn.net/card-lists (lida em 2026-12-15) define as raridades de booster C/U/R/V, diz que letra "not followed by a number" significa uma cópia e que "for bundles (fixed content), the rarity number indicates the number of copies". Verificado no ZIP oficial de 2026-11-01: 104 produtos; todos os starters somam 12 cripta + 77 biblioteca (First Blood/New Blood 6+49 e 6+48), KoT:A = 87+33 como o "Keepers of Tradition Reprint Bundle 1", V5A:PBh igual à lista de "Fifth Edition: Banu Haqim". Nomes de card-lists exigiriam uma tabela manual código→nome, fora da regra "nome da carga ou código".
- **Status:** active (Arquiteto, 2026-12-15). Inclusões discutíveis publicadas com o código: `BSC:X`, `Anthology:LARP`, `Promo-20181004:HB`, `Promo-20230531:Chapters`, `TU:A/B`, `Tenth:A/B`, `Third:SK*` (Player's Kit; `SKM` soma 48 cartas na fonte), `V5:SoNY/NBr`. Reverter = trocar a regra de inclusão e reimportar.

### AD-047 — Preservar as ações existentes na lateral do detalhe da carta
- **Decisão:** a caixa lateral “Coleção / Decks” mantém o formulário atual para adicionar a carta aos decks da pessoa autenticada; a inclusão na coleção continua nos formulários por impressão. A seção nova “Decks Relacionados” apenas lista precons da carta e decks da própria pessoa que já contêm a carta; não introduz ações novas.
- **Motivo:** emenda pós-aprovação da spec `layout-refinements` (Q13, 2026-12-15); a captura agrupa ações existentes na lateral, mas a página atual mantém a coleção nas linhas de impressão.
- **Status:** AD-047 active; decisão registrada pela instrução do usuário em 2026-12-15; aplica-se à diferença visual e aos critérios LRF-12/13.

### AD-048 — Detalhe compartilhado de TWDA e precon nesta branch
- **Decisão:** R4 padroniza `/twda/:id` e `/precons/:slug` usando um componente compartilhado de detalhe de deck, com badges e listas de cripta/biblioteca; cada página mantém seus próprios dados e links.
- **Motivo:** resposta Q14 = “Sim, R4 nesta branch (Recomendado)” e Q15 = “Componente compartilhado de detalhe de deck (Recomendado)”; campos visuais equivalentes passam a badges conforme Q16. A alteração reabre a verificação ao fim.
- **Status:** AD-048 active; aprovada pelo usuário em 2026-12-16; aplica-se à emenda pós-aprovação da spec `layout-refinements` (LRF-14..18).

### AD-049 — Sidebar nos detalhes centralizados de carta, precon e TWDA
- **Decisão:** os detalhes de carta (cripta e biblioteca), precon e deck TWDA usam a mesma moldura: sidebar, navbar enxuta, conteúdo centralizado com largura máxima de 66rem e barra de página com voltar; a sidebar conserva o comportamento responsivo existente. Supera a interpretação anterior de que a moldura enxuta excluía a sidebar, mantendo sua navbar compacta.
- **Motivo:** item 7 e respostas Q18/Q19 da emenda `layout-refinements`, em 2026-12-16: “Detalhe da carta de cripta e de biblioteca (Recomendado)” e “Sim, as três seguem o mesmo layout (Recomendado)”. A captura original não tem sidebar; a diferença foi aprovada pelo usuário. Reverte a decisão visual anterior “Reintroduzir navbar enxuta” apenas quanto à exclusão da sidebar.
- **Status:** AD-049 active; aprovada pelo usuário em 2026-12-16; supersede a interpretação anterior da moldura nos critérios LRF-01/LRF-19.

### AD-050 — Breadcrumb restrito à coluna de conteúdo
- **Decisão:** o breadcrumb sticky fica restrito à coluna de conteúdo logo abaixo da navbar; a sidebar expandida começa logo abaixo da navbar e ocupa a altura disponível, sem ficar abaixo nem ser coberta pelo breadcrumb. Esta decisão supersede a parte da LRF-24 que posicionava a sidebar abaixo da barra do breadcrumb.
- **Motivo:** item 11 da emenda pós-aprovação `layout-refinements`, 2026-12-16: o usuário definiu que a trilha não deve ficar acima da sidebar e que, ao expandi-la, o breadcrumb aparece somente sobre o conteúdo.
- **Status:** AD-050 active; decisão registrada pela instrução do usuário em 2026-12-16; aplica-se às LRF-24 e LRF-26.

### AD-051 — Rótulos de atributos em caixa alta
- **Decisão:** rótulos dos chips/cartões de atributo de cartas, precons e decks usam caixa alta e o estilo global `dt, legend` (`--text-xs`, peso 500, espaçamento 0,06em, `--text-muted`, família herdada `--font-sans`). No detalhe compartilhado, `.deck-detail-badge-label` segue o mesmo estilo.
- **Motivo:** item 12 da emenda pós-aprovação `layout-refinements`, 2026-12-16. O usuário supera a decisão da rodada 2 que acompanhava os rótulos em caixa de frase da captura. O estilo anterior está identificado em `_base.scss` antes de `c3707f5`; `efcb987` introduz a regra de caixa de frase.
- **Status:** AD-051 active; decisão registrada pela instrução do usuário em 2026-12-16; aplica-se à LRF-28 e à diferença aprovada da captura.

### AD-052 — Categoria de estratégia: correção TWDA por `external_id` e leitura única
- **Decisão:** a correção e a auditoria de estratégia dos decks TWDA são chaveadas por `external_id`, sem chave estrangeira para `twda_decks`, e as análises (I6/I7) leem a categoria efetiva só por `Twda::Deck.with_effective_strategy`.
- **Motivo:** a correção manual precisa sobreviver à saída e à volta do deck na fonte (STRAT-12), e a categoria efetiva tem uma única definição.
- **Status:** ativa.


### AD-053 — Capturas de layout são referência visual; dados e regras do sistema prevalecem
- **Decisão:** as capturas da feature `layout-adjustments` orientam composição visual, mas não substituem dados, contratos, regras, autorizações, ações ou destinos que já existem no sistema. As diferenças listadas em `.specs/features/layout-adjustments/spec.md` são resolvidas pelos critérios LAY-01–LAY-41 e pelas respostas do usuário registradas em `## Answers`: manter moldura e estrutura acessível vigentes; derivar números dos dados reais; preservar CSV, paginação, edição, remoção, tabela de decks e painel/auditoria TWDA; aplicar as escolhas de interação aprovadas, incluindo alterações conforme a alternativa escolhida em Q24. Ícones e imagem aparecem somente conforme os critérios da feature.
- **Motivo:** resposta do usuário em 2026-12-20: “Q2: recomendadas, exceto Q24 B. De acordo quanto aos itens que ficam fora da spec. Quanto aos 13 erros em relacionados às capturas, considere que os prototipos são referências de design e que a fonte da verdade é o sistema, adequar ou respeitar os dados existentes no sistema. NOTA: onde for indicado os elementos das disciplina (pot ofb pre ...) apresente os icones da mesma conforme fonte da KRCG. Bem como os icones relacionado ao tipo das cartas (Master, Ação, Reação ...).”
- **Status:** AD-053 active; aplica-se a todas as diferenças enumeradas na tabela `Differences from the source` da spec `layout-adjustments`.


### AD-054 — SVGs KRCG locais para disciplinas e tipos; fontes mantidas para clãs
- **Decisão:** substituir o uso de glifos de fonte para disciplinas e tipos de carta por SVGs oficiais da KRCG copiados para assets locais do repositório, sem hotlink nem requisição externa em runtime, em todas as páginas e componentes listados por LAY-38 da spec `layout-adjustments`. Usar os caminhos KRCG `svg/disc/inf`, `svg/disc/sup` e `svg/icon`; a distinção inferior/superior segue o dado de catálogo. Os ícones de clã, o mapa `CLAN_ICONS`, a fonte `vtes-clans.otf` e seus créditos permanecem como estão. Manter e atualizar a atribuição/legal notices para os SVGs sob o Dark Pack.
- **Motivo:** resposta do usuário em 2026-12-20: “Q27. B; Q28. B e Aprovo a spec”, esclarecida como “trocar tudo por SVGs copiados para o repositório” (sem hotlink, sem usar as fontes para disciplina e tipo) e “todas as páginas do app que mostram disciplina ou tipo”.
- **Status:** AD-054 active; supersedes only the discipline/type rendering and corresponding attribution portion of AD-022; AD-022 remains active for clan icons.

### AD-055 — Imagens das cartas copiadas da KRCG para `public/card-images`
- **Decisão:** as imagens das cartas usadas na prévia (LAY-39) são copiadas de `static.krcg.org/card/` para `public/card-images/<nome>.jpg` por uma tarefa manual reproduzível (`catalog:card_images`, LAY-44) e versionadas no repositório, fora do Propshaft e sem Git LFS; o runtime nunca acessa a KRCG; carta sem arquivo mostra a prévia sem imagem. A pasta vai para a imagem Docker. As imagens entram num commit isolado, descartável antes de um push.
- **Motivo:** resposta do usuário em 2026-12-20: "B1. B; Q3. C; Q4. B; Q5. A; Q6. A; Q7. A; Q8. A; Q9. A", com B1 B relayed como “copiar as imagens das cartas (~340 MB, ~4200 JPG) para o repositório; prévia sem hotlink”. Custo aceito: ~340 MB no histórico, no clone e em cada imagem de deploy.
- **Status:** AD-055 active; aplica-se a LAY-39, LAY-44 e LAY-45 da spec `layout-adjustments`.

### AD-056 — Diferenças aceitas das telas e formato no resumo de decks
- **Decisão:** em `layout-adjustments`, manter a pílula “Todos” no filtro por tipo, exibir “Standard” (nome do formato já usado nos dados TWDA) no cartão “Legalidade” de `/decks` e aceitar as diferenças restantes entre as telas e as capturas listadas em `## Differences from the source` da spec.
- **Motivo:** resposta do usuário em 2026-12-20, relayed pelo Orquestrador: “Q11. A; Q12. A; Q13. A” (inbox da demanda, Q11–Q13).
- **Status:** AD-056 active; aplica-se a LAY-15, LAY-23 e às linhas AD-056 da tabela de diferenças.

### AD-057 — Todos os botões preenchidos, sem contorno em repouso
- **Decisão:** em todo o app, controles com cara de botão (botões, links com cara de botão, chips e filtros, seletores de modo, steppers −/+, paginação) têm preenchimento opaco e borda de 1px transparente em repouso; o carmim de ação continua só na ação principal (DSY-16, no máximo um `.btn-primary` por página); os demais usam o preenchimento neutro do `.btn-secondary`; destrutivos ganham fundo de perigo próprio com contraste testado; chip selecionado em `--selected-bg` com texto `--accent-primary`; o contorno de foco de 2px e `Highlight` em `forced-colors` ficam; bordas de caixas e campos ficam; links de texto, da navbar e da sidebar continuam links. Os selos “N cartas”/“N decks” levam texto rosa e borda carmim da captura, em tokens. Supera: em `DESIGN.md`, a descrição de Outline (sem fundo), Ghost (link sublinhado), Destrutivo (“sem preenchimento coral”), paginação sem preenchimento e chip com borda, e a Decision Rule do carmim quanto aos dois selos; a borda do “Histórico” pedida em Q14 (LAY-26); o fundo transparente em repouso do “Sair” (TAI-30); a parte “outline button” de BSD-23 e os testes que fixam `btn-outline-*`/`btn-link`. `DESIGN.md` é alinhado a esta decisão na execução.
- **Motivo:** pedido do usuário em 2026-12-21 (ajuste 7 de `layout-adjustments`): “Todos os botões devem ser filled (retire o outline dos atuais)”; às perguntas F1–F8 (spec Q29–Q36) — botão inclui links com cara de botão, chips, filtros, modos, steppers e paginação; ghosts de ação com preenchimento neutro; carmim só na ação principal e demais cinza preenchido; destrutivas com preenchimento de perigo; foco mantido; selecionado claramente diferente e bordas de caixas/campos mantidas; Cancelar e Meu estilo preenchidos apesar das capturas; selos com texto rosa e borda carmim — o usuário respondeu “recomendadas”.
- **Status:** AD-057 active; aplica-se a LAY-46–LAY-57 e às linhas AD-057 de `## Differences from the source` da spec `layout-adjustments`.

### AD-058 — Página do deck: sugestões compactas no lugar do painel, modal de remoção e edição no visual da criação
- **Decisão:** em `/decks/:id`, a lista compacta da proposta (6 primeiras candidatas da ordem atual de `Deck::Suggestions`, abas Todas/Cripta/Biblioteca, “+ Adicionar” de 1 cópia pela rota existente) substitui o painel lazy de sugestões. Saem da página do deck: o select de seção (trocado pelas abas), os filtros “excluir as já presentes”, “grupos legais”, “destacar possuídas” e “só possuídas”, a paginação de 50, o controle “Priorizar meu estilo”, a coluna de par e os demais pares, a afinidade, as cópias possuídas e os avisos de cripta ilegal e de explicação do estilo. A preferência `users.prioritize_style` (AD-016) continua pesando a ordem. A página `/decks/:id/suggestions` continua com tudo isso, acessível pelo link “Ver todas as sugestões”, e continua sendo o único lugar que grava a preferência. As quantidades mudam por steppers −/+ que gravam pela rota atual e recarregam; a remoção do deck passa de `turbo_confirm` a modal; `/decks/:id/edit` ganha o painel de `/decks/new` sem os chips de nome. O que a proposta omite e o sistema tem (estatísticas, mensagens de legalidade, correção de estratégia, “Meu estilo”, permissões dono/visitante/autenticado) fica, por AD-053.
- **Motivo:** pedido do usuário em 2026-12-21 (ajuste 8): “Melhore também o layout da página de visualização do deck a exemplo, /decks/8-nosferatu-primogens”, e respostas “D1. A; D2. B; D3. B; D4. B; D5. B”. D2 B troca o painel, em conflito com a parte de AD-053 que preserva ações existentes; o link para a página completa evita perder filtros, paginação, estilo e pares. O número 6 vem da proposta.
- **Complemento (2026-12-24):** D6 = B, a página do deck é composta com `DeckSectionComponent` e `CardPreviewComponent`, extraídos de `DeckDetailComponent`, que passa a usá-los em precon e TWDA (AD-048 mantida); D7 = A, a lista compacta inclui cartas já presentes no deck; D8 = B, o `[N]` é o total de candidatas da aba; D9 = A, a falha do “+ Adicionar” aparece na página da carta. Resposta relayed pelo Orquestrador: "D6 B (extrair subcomponentes do componente do deck e reutilizar nas páginas), D7 A (a lista compacta inclui as cartas já presentes), D8 B (o N é o total de candidatas), D9 A (falha do + Adicionar na página da carta). Critérios e tarefas APROVADOS."
- **Status:** AD-058 active; aplica-se a LAY-58–LAY-78 e às linhas AD-058 de `## Differences from the source` da spec `layout-adjustments`; supera AD-053 só quanto ao painel de sugestões na página do deck.

### AD-059 — Página do deck em coluna única, composição em barras e prévia com modo texto
- **Decisão:** `/decks/:id` usa a moldura centralizada de TWDA e precons (`page_frame` `lean`, 66rem), com Biblioteca abaixo da Cripta em toda largura e “Estatísticas” entre a Biblioteca e as sugestões, para todos. O perfil “Meu estilo” sai da página do deck e fica só em `/style_profile`, aberto por `/decks`. Estatísticas e perfil mostram cada dimensão no padrão da “Distribuição por Tipo de Carta”, por um componente comum (`DistributionComponent`) que a caixa da Biblioteca também usa. Clã, grupo e disciplina não têm cor própria: os segmentos reutilizam as cores `--type-*` por posição, sem token novo, e todo valor aparece em texto. Remover deck e remover linha usam a lixeira. A prévia da carta abre sempre na imagem, com um botão que alterna para o texto, em todas as telas com `CardPreviewComponent`, sem lembrar o modo; sem imagem local, abre no texto.
- **Motivo:** pedidos dos ajustes 9 e 10 de `layout-adjustments` e respostas M1–M5 e P1–P5 (spec `## Answers`), relayed pelo Orquestrador em 2026-12-24. M4 A previa “Meu estilo” ao dono na página do deck; prevalece M1 C (“não apresente o frame de meu estilo na página do Meu deck”).
- **Status:** AD-059 active; aplica-se a LAY-79–LAY-89 da spec `layout-adjustments`; supera AD-058 quanto às colunas lado a lado, ao “Meu estilo” na página do deck e ao × da linha.

### AD-060 — “Meu estilo” e “Estatísticas” em caixas com badges, telas corrigidas e rodadas contadas por incremento
- **Decisão:** `/style_profile` e a caixa “Estatísticas” do deck seguem as propostas do usuário, com um componente comum de caixa com badges; a badge com o total substitui os colchetes só nessa caixa; a assinatura do jogador usa o clã com mais cópias e seus empates, dois tipos e três disciplinas; não há rótulo de faixa de capacidade nem destaque ao passar o ponteiro. Os desvios da página do deck contra `captures/deck.html` são corrigidos, salvo os que dados e regras do sistema impõem, listados em `## Differences from the source`. “Salvar correção” da TWDA fica neutro (AD-057, DSY-16). Rodadas de telas contam por incremento aprovado: a passada sobre S19–S34 foi a primeira desse incremento, embora fosse a terceira do arquivo; a que julga as correções é a segunda e última. `screens.md` traz `**Round**: 2` com nota que diz isso, e o que ainda divergir vai ao usuário.
- **Motivo:** resposta do usuário em 2026-12-25 aos pacotes Q20 e Q21, relayed pelo Orquestrador: "aprovado, seguir com as recomendações.". `validate_verification.py` recusa rodada acima de 2 e lê um só número por arquivo, mas a feature ganhou escopo novo depois da segunda rodada; o limite existe para não repetir correções sem o usuário, e aqui foi ele quem as pediu.
- **Complemento (2026-12-25):** a rodada final (commit `ae31f9c`) ainda divergiu e foi ao usuário, que respondeu "R1. A, R2. A, R3. A" (relayed pelo Orquestrador): botões −/+ de 24px em vez dos 22px da captura; corrigir os defeitos e todas as divergências de estilo (S44–S48); e, depois delas, uma última rodada de fotos, a terceira passada do incremento. `screens.md` continua com `**Round**: 2`, porque o script recusa número maior, e a nota do arquivo declara a passada extra autorizada. O que ainda divergir depois dela vai ao usuário, sem nova correção por conta própria.
- **Complemento (2026-12-25, Q23/Q24):** depois da terceira passada, o usuário respondeu "Q23, S1 - A" (corrigir D1–D3 sem fotos, S49) e, após a verificação, "1. C; 2. corrija" (mais uma rodada de fotos e corrigir a nota “Avançada”, S50). Esta é a quarta passada do incremento e a última; `**Round**` segue em 2 com nota, e o que ainda divergir vai ao usuário.
- **Complemento (2026-12-26, U4):** o usuário autorizou mais uma passada de fotos ("U1 B, U2 A, U3 C, U4 A, aprovo"), a quinta do incremento, depois da Fase 12 e só de `deck`, `precons`, `twda` e `twda-admin`; as outras fotos valem como estão. `**Round**` segue em 2, com a nota em `screens.md` a cargo do subagente de telas; o que divergir vai ao usuário.
- **Status:** AD-060 active; aplica-se a LAY-90–LAY-124 da spec `layout-adjustments`.

### AD-061 — Biblioteca igual em decks, TWDA e precons, em duas colunas
- **Decisão:** a biblioteca agrupada por tipo de `/decks/:id`, `/twda/:id` e `/precons/:id` usa o mesmo componente (`DeckSectionComponent`) com a mesma regra de colunas: duas no máximo, uma quando a seção não comporta duas de 19rem. Sai a regra própria da página do deck, de 26rem por coluna (`37fbae0`). A linha do dono passa a caber na coluna estreita: nome e controles numa fileira, badges de dois tipos na fileira de baixo, e controles abaixo só quando a palavra mais longa não cabe ao lado deles. A cripta não muda (LAY-111, LAY-124).
- **Motivo:** resposta do usuário à Q25 em 2026-12-26, relayed pelo Orquestrador: "Biblioteca em 2 colunas como é em Meus Decks (/decks/:deckname). Padronize também a exibição da biblioteca em Vencedores (/twda/:tdwdaid) e Precons (/precons/:preconname). Inclusive entendo que deveria ser o mesmo componente/partial.". Os 26rem existiam porque a coluna do nome reservava 12rem para as badges; com fileira própria para elas, a reserva perde a razão.
- **Complemento (2026-12-26):** resposta "U1 B, U2 A, U3 C, U4 A, aprovo", relayed pelo Orquestrador. A ordem dos tipos passa a ser a do precon nas três telas, e a linha da TWDA deixa de repetir em texto o tipo que o grupo diz; emenda AD-056, que mantinha a ordem da TWDA. As três telas oferecem os mesmos modos, “Agrupada por Tipo”, “Lista Única Original” e “Faixas Ilustradas (VTES)”, pelo parâmetro `view`, sem preferência gravada; “Lista Tática (VDB)” some como nome, porque desenhava o mesmo que a agrupada. O dono também tem os três modos, com os controles em todos, e volta ao modo e ao tipo em que estava depois de mudar a quantidade ou remover uma carta (resposta "W1. A, W2.A").
- **Status:** AD-061 active; aplica-se a LAY-125–LAY-134 da spec `layout-adjustments`. Emenda AD-058 (linha do dono) e AD-059 (coluna central: as seções seguem empilhadas, os grupos da biblioteca vão a duas colunas).

### AD-062 — A sincronização agendada copia imagens da KRCG em produção
- **Decisão:** o `Sources::SyncJob` copia em produção as imagens faltantes de cartas ativas. A página continua servindo só arquivos locais.
- **Motivo:** resposta P8 A da spec `sources-provenance` ("Aceito todas as A"). Supera em parte a AD-055 ("o runtime nunca acessa a KRCG").
- **Status:** active (2026-12-26); aplica-se na I1.

### AD-063 — Publicar uma versão é criar a tag anotada
- **Decisão:** a versão `X.Y.Z` é publicada quando a tag anotada `vX.Y.Z` é criada na `main`. A versão atual fica sem data no `CHANGELOG.md`; no bump seguinte, a anterior recebe a data e hora da tag dela (horário de Brasília). Tag e push exigem autorização nomeada do dono, a cada vez.
- **Motivo:** não há hospedagem real; `/revision`, a tabela `releases` e a publicação automática ficaram fora de escopo. Reverter exige trocar a origem das datas já registradas.
- **Status:** active; aprovada pelo dono em 2026-12-28 (Q2, Q3 e Q6 da spec `version-routine`).

### AD-064 — Toda entrega na `main` sobe a versão, conferida fora do `bin/ci`
- **Decisão:** toda entrega mesclada na `main`, inclusive só de documentação, roda `bin/bump` no fechamento, depois do rebase, e confere com `bin/check-version --base main`. A conferência não entra no `bin/ci`. Passos em `docs/versioning.md`.
- **Motivo:** worktrees paralelos podem escolher o mesmo número; no CI, a própria `main` e toda branch sem bump falhariam.
- **Status:** active; aprovada pelo dono em 2026-12-28 (Q4 e Q5 da spec `version-routine`).

### AD-065 — `CHANGELOG.md` é a única fonte da página pública de versões
- **Decisão:** `/changelog`, aberta sem login, mostra só o que está no `CHANGELOG.md`: texto para quem usa o sistema, sem link, número de issue ou PR nem identificador de vulnerabilidade, cobrado pela suíte.
- **Motivo:** commits são técnicos e o leitor é quem usa; como a página é pública, o texto não pode expor detalhe de falha.
- **Status:** active; aprovada pelo dono em 2026-12-28 (Q7 e Q9 da spec `version-routine`).

### AD-066 — As entregas anteriores à 0.1.0 entram no histórico com data de commit e sem tag
- **Decisão:** o `CHANGELOG.md` tem uma seção `0.0.N` por entrega anterior à rotina de versões, datada pelo último commit visível dela (horário de Brasília). Não há tag retroativa. É exceção à AD-063. A entrega é absorvida pela 0.1.1, ainda não publicada, sem bump próprio (exceção à AD-064, só desta vez).
- **Motivo:** essas entregas nunca tiveram tag e, marcadas "Sem publicação", sumiriam da página.
- **Status:** active; aprovada pelo dono em 2026-12-28 (spec `changelog-backfill`).

### AD-067 — Banlist única em tabelas, alimentada pelo CSV

- **Data:** 2026-12-28. **Status:** ativa.
- **Decisão:** `banlists`/`banlist_entries` são a única fonte de cartas banidas; a coluna `Banned` do CSV VEKN as alimenta na importação do catálogo, com versões que só acrescentam. Rulesets (limites) são arquivos em `db/rulesets/`, versionados à parte. `cards.banned` e o trait `banned` saem depois da prova de paridade.
- **Motivo:** dono (I2, Q2 e Q13): fonte única, e o CSV deve alimentar a tabela.
- **Altera:** `vtes-intelligence/design.md` (I2: `banlist_entries` por ruleset).

### AD-068 — Simulação reproduzível por seed sobre cartas em ordem canônica
- **Decisão:** `Deck::Simulator` amostra com `Random.new(seed)` sobre a seção expandida e ordenada por `card_id`; o resultado é igual para o mesmo conteúdo, seed, amostras e versão do Ruby.
- **Motivo:** SIM-01; `Deck#lines` não tem ordem.
- **Status:** AD-068 active; aplica-se à spec `deck-simulator`.

### AD-069 — A variante do simulador vive só no endereço
- **Decisão:** a simulação é um GET sem persistência; o endereço leva a seed e só as diferenças da variante para o deck salvo. Versões salvas chegam na I6.
- **Motivo:** Q3, Q7 e Must never N1 da spec `deck-simulator`.
- **Status:** AD-069 active.

### AD-070 — Dev e test usam o pgvector em Docker na porta 5433
- **Decisão:** o PostgreSQL de desenvolvimento e teste é o container `pgvector/pgvector:pg17` em `127.0.0.1:5433`, criado por `bin/db-up`; `vtes_development` é copiado por `bin/db-copy`, que nunca escreve na origem. O gate usa `PGHOST=127.0.0.1 PGPORT=5433`.
- **Motivo:** dono (I4, Q1, Q2); o PostgreSQL do host não tem `vector`.
- **Status:** active; realiza a AD-034.

### AD-071 — Embeddings no Ollama em Docker com `qwen3-embedding:4b`
- **Decisão:** `qwen3-embedding:4b` (q4), 1024 dimensões, num Ollama em container; cada trecho grava modelo e dimensão, e a busca só lê os do índice corrente.
- **Motivo:** dono (I4, Q3, Q4, Q13).
- **Status:** active; troca o modelo único da AD-038 para este.

### AD-072 — Busca vetorial exata, sem índice aproximado
- **Decisão:** nenhuma coluna `vector` tem HNSW ou IVFFlat enquanto o índice tiver cerca de 10 mil trechos.
- **Motivo:** exatidão e simplicidade nesse volume.
- **Status:** active.

### AD-073 — O índice só tem fontes públicas
- **Decisão:** documentos oficiais, cartas, rulings e decks TWDA; nunca dado de usuário. Texto oficial integral não vai ao repositório nem a página pública.
- **Motivo:** dono (I4, Q7, Q12).
- **Status:** superseded by AD-076 no texto oficial no repositório; o resto vale.

### AD-074 — Todos os serviços containerizados por `docker run`
- **Decisão:** `bin/stack` sobe banco, Ollama e aplicação em containers; `config/deploy.yml` declara os acessórios. Desenvolvimento e `bin/ci` seguem com Ruby no host. Sem `docker compose`.
- **Motivo:** dono (I4, Q4, Q14).
- **Status:** active; estende a AD-034.

### AD-075 — Gem `neighbor` para o tipo `vector`
- **Decisão:** `neighbor` registra o tipo e dá a busca por distância; o `schema.rb` continua sendo o dump.
- **Motivo:** dono (I4, Q5).
- **Status:** active.

### AD-076 — A pasta de fontes é versionada e vai na imagem
- **Decisão:** `resources/knowledge/` entra no git e na imagem Docker: os três documentos oficiais (só o texto que o parser lê), guias e listas. Nada dela é servido por rota ou diretório público. Substitui, na AD-073 e na Q7 da I4, "texto oficial integral não vai ao repositório".
- **Motivo:** dono (I4.1, Q1): os documentos são públicos e o servidor precisa se reconstruir do código versionado.
- **Status:** active.

### AD-077 — Guias da comunidade no índice como L4, não oficiais
- **Decisão:** guias e listas da comunidade são indexados com nível `L4`, abaixo do oficial em pergunta de regra, com autor e "não oficial" na citação. `retired: true` no manifesto só os esconde da busca. Revê a Q10 da spec guarda-chuva e o KNW-10 da I4.
- **Motivo:** dono (I4.1, Q5 a Q7 e Q11).
- **Status:** active.

### AD-078 — Uma rotina agendada mantém o índice
- **Decisão:** `Knowledge::Routine` roda de hora em hora no Solid Queue, em janelas retomáveis, com advisory lock; com banco vazio ela pede o `Sources::SyncJob`. Ela nunca baixa modelo, imagem ou documento.
- **Motivo:** dono (I4.1, Q2, Q8, Q9): sem operador em staging e reconstrução do zero.
- **Status:** active.


### AD-081 — Só o conteúdo principal rola
- **Decisão:** em telas com 30rem de altura ou mais e com JavaScript, a moldura (topo, menu, rodapé) fica fixa e a rolagem é a de `main#conteudo`; a posição é restaurada ao voltar ou avançar no histórico. No assistente rolam ainda a conversa e os painéis. Sem JavaScript, ou abaixo dessa altura, rola a página.
- **Motivo:** pedido do dono (0.6.3, melhoria 1). Código que dependa da rolagem da janela precisa usar a do `main`.
- **Status:** active.

### AD-082 — O estado dos painéis fica no endereço, não no navegador
- **Decisão:** histórico, painel do deck, aba e carta destacada do assistente vão em parâmetros (`panel`, `tab`, `highlight`); o estado do botão de exibir/ocultar não é guardado em `localStorage` nem em cookie. O histórico começa fechado; o deck começa aberto só quando se chega pelo botão da página do deck.
- **Motivo:** resposta R2 do dono (0.6.3, melhoria 2): o estado inicial depende de por onde se chega.
- **Status:** active.

### AD-083 — Disciplinas sem moldura e ícones KRCG sem margem em todo o app
- **Decisão:** `.deck-chip` não tem borda nem fundo (a superior se distingue pela cor e pela forma) e `svg.icon-krcg` não tem margem; o vão entre ícone e texto vem do contêiner (`.icon-label` onde não há outro).
- **Motivo:** dono (0.6.3): "aplica em todo o app também". AD-057 (controles preenchidos) continua valendo para o que tem cara de botão.
- **Status:** active.

### AD-084 — O anexo da pergunta é texto em tabela própria, apagado pelo banco
- **Decisão:** o arquivo vira texto em `assistant_attachments`, preso à pergunta, à conversa e ao usuário por chaves com `on_delete: :cascade`; sem Active Storage, sem tabela de trechos e fora de `knowledge_chunks`. Os trechos são recalculados do texto a cada uso, e a resposta guarda só id e intervalo de linhas.
- **Motivo:** `Conversation` e `Retention#purge` usam `delete_all`, que deixaria blobs órfãos; o arquivo é dado privado (spec `assistant-attachments`, Q4 e Q10). Trocar o armazenamento exige migrar os anexos.
- **Status:** active.

### AD-085 — O que o modelo tira do anexo é Inferência, nunca Fato
- **Decisão:** parte que cita trecho do anexo é mostrada como "Inferência", com "Seu anexo" e a contagem de trechos lidos; o anexo nunca sustenta regra do jogo. "Fato" só para o que o código confere, e hoje ele não confere nenhuma afirmação sobre o anexo.
- **Motivo:** dono (item 88), Q11 revisada: "Rotular como Inferência, com fonte "Seu anexo" e aviso de leitura parcial; Fato só para o que o código confere". Na caminhada o modelo local afirmou como fato uma contagem falsa.
- **Status:** active.

### AD-086 — Limites do anexo: 307200 bytes, um por mensagem, leitura parcial
- **Decisão:** só `.txt` e `.md` em UTF-8, até 307200 bytes, um por mensagem. O modelo lê trechos de até 600 caracteres escolhidos por palavras, com o primeiro e o último, em até metade do espaço que o deck deixa; o contexto local sobe para 12000 caracteres quando há anexo. Sem embedding do anexo e sem chamada extra ao modelo.
- **Motivo:** dono (item 88), Q2, Q3, Q5 e Q6 a Q8. Embedding do relato levaria cerca de 8 min na CPU medida, contra 10 min de prazo da pergunta.
- **Status:** active.

## Testing

> De `config/ci.rb`, `test/test_helper.rb` e das suítes existentes (F0–F6, mais de 900 runs); confirmado pelo usuário em 2026-12-15 ("Confirmar (Recomendada)").

| Code layer | Test type | Depth | Location | Command |
| --- | --- | --- | --- | --- |
| Model e PORO de domínio (`Catalog::`, `Deck::`, `Twda::`, `User::` e os namespaces novos) | unit (Minitest + fixtures) | todos os ramos; 1:1 com os critérios; cada caso de borda | `test/models/<namespace>/*_test.rb` | `bin/rails test <arquivo> -v` |
| Controller e rota | integration | cada rota: caminho feliz, borda, erro e autorização | `test/controllers/*_test.rb` | `bin/rails test <arquivo> -v` |
| Tarefa rake, importação ponta a ponta, round-trip | integration | caminho feliz e falha inteira | `test/integration/*_test.rb` | `bin/rails test <arquivo> -v` |
| Job | unit chamando `perform` | sucesso, falha e idempotência | `test/jobs/<namespace>/*_test.rb` | `bin/rails test <arquivo> -v` |
| Navegador | nenhum (AD-014) | — | — | — |
| Migration, config | nenhum | só o `bin/ci` | — | `bin/ci` |

Execução: `PGHOST=127.0.0.1 PGPORT=5433 PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PARALLEL_WORKERS=2 flock /tmp/vtes-test-db.lock bin/rails test …` (banco no container, AD-070: `POSTGRES_PASSWORD=… bin/db-up` antes; o PostgreSQL do host não tem `vector`). Gate completo: `bin/ci`. Testes nomeados pelo ID do requisito (`test "SRC-03 keeps the previous text version"`). IA e rede só por adaptadores falsos (A-06).

### AD-079 — Chat local com modelo pequeno pela API nativa do Ollama
- **Decisão:** o modelo padrão é `qwen3:4b`, chamado por `POST /api/chat` (`num_ctx`, `format`, `think: false`); os adaptadores `openai`, `openai_compatible` e `anthropic` ficam para as chaves do usuário. `qwen3:8b` é teste futuro. Emenda a AD-038 no porte do modelo e acrescenta um quarto adaptador, só do provedor padrão.
- **Motivo:** dono (item 79): "vamos seguir com o modelo atual (pequeno)". SP-5 (2026-12-29): a API nativa fixa o contexto sem recriar o container e prende a saída ao esquema.
- **Status:** active.

### AD-080 — O assistente só grava no deck pela confirmação do dono
- **Decisão:** a resposta pode trazer uma proposta, conferida por regras do sistema; o dono vê antes e depois e confirma; a gravação é atômica, por `Deck#replace_lines!`, recusada se o deck mudou ou se já foi aplicada. Não há desfazer antes das versões da I6.
- **Motivo:** dono (item 79), Q1: "ressalva em Q1. botão de aplicar".
- **Status:** active.

## Handoff

- **layout-0-6-3 (`feature/layout-refinements-2`):** LY3-01..31 implementadas e versão 0.6.3 preparada localmente em 2026-12-31; aguarda Verifier independente e conferência no navegador. Sem push, PR, merge ou tag. Junto, só em documento: `deck-revisions` (V1–V9) e `layout-standardization` (Q1–Q12), sem implementação.
- **layout-adjustments (`feature/layout-adjustments`):** S1–S57 implementadas; Verifier PASS em `8edc706` (N3 1688 runs, 0 falhas). Em 2026-12-26 o usuário aceitou as duas diferenças de `deck` (S57 não refotografada) e aprovou merge em `main`, push e encerramento. Pendências só de navegador: altura da linha do dono e espaço do seletor; controles que descem ficam a 0px do nome.
- **Bootstrap design system (`feature/bootstrap-design-system`, worktree `.worktrees/feature/bootstrap-design-system`, spec `.specs/features/bootstrap-design-system/`):** S1-S13 implementadas e commitadas localmente em 2026-12-15 (13 fatias em 7 fases; 48 BSD `Implemented`). Decisões: AD-028 a AD-033 registradas; AD-017 e AD-024 superseded by AD-028; AD-021 superseded by AD-033. `DESIGN.md`, `.impeccable/design.json` e o brief do layout descrevem o Bootstrap (rampas tonais do sidecar recalculadas para a paleta vinho/carmesim, pendência citada na AD-023); as specs `design-system` e `design-system-v2` ganharam nota de vigência. Gate final N3 (`zeitwerk:check` + `bin/ci`, S12): 1085 runs, 7479 assertions, 0 failures, 0 errors, 0 skips, EXIT=0. Próximo passo: `check_proofs.py bootstrap-design-system`, Verifier independente (e screens), depois decisão do usuário sobre merge local e encerramento. Riscos: páginas de erro dependem de `public/bootstrap-errors.css` publicado e servido por `public_file_server` ou servidor frontal, com cache de 1 ano sem hash no nome (S13); depois do merge, o checkout da raiz precisa de `bundle config set --local path vendor/bundle` e `bundle install` (BSD-48); comportamento em navegador só por Checks manuais (AD-014). Sem push, MR, merge ou deploy.
- **VtES Intelligence (feature/vtes-intelligence-plan):** spec guarda-chuva aprovada em 2026-12-15 (`.specs/features/vtes-intelligence/spec.md`, Q1–Q21); `design.md` e `tasks.md` escritos (uma fase-feature por fase I1–I8, só a I1 com fatias detalhadas); ROADMAP atualizado com I1–I8 e as demandas B e C como pré-requisitos; AD-034–AD-044 registradas acima (AD-043 e AD-044 aprovadas pelo usuário em 2026-12-15). Emenda pós-aprovação da spec: SRC-15 (guarda de encolhimento do `twda.json`, resposta R3 = A). **Próximo passo:** demanda B, depois C, depois a spec da I1. Nada de push, MR ou deploy.
- **Design system v2 (feature/design-system):** T1–T14 implementadas e commitadas localmente (spec `design-system-v2`); aguarda Verifier final e UAT. **Design system v1:** T1–T15 implementadas e commitadas localmente; aguarda Verifier independente e UAT do usuário (inclui revisão da linguagem do `DESIGN.md`, P3). Sem push; merge `--ff-only` em `main` só com aprovação nomeada. Ver `.specs/features/design-system/` e AD-017 a AD-021.
- **Fase atual:** `usability-adjustments` (demanda A: itens 1, 2, 5, 6, 7 e 8) **implementada** (T1–T12; 40 USA `Implemented`), validada **PASS** por Verifier independente em `b885dc4` (`.specs/features/usability-adjustments/validation.md`; N3 `bin/ci` 925 runs, 0 falhas/erros/skips; sensor 13/13 mutantes mortos; 4 gaps Baixos L1–L4; reteste PASS em `090e305`, com L1 e L3 fechados). Branch `feature/usability-adjustments`, worktree `.worktrees/feature/usability-adjustments`. Os lotes B1 (T1–T6) e B2 (T7–T11) terminaram com `bin/ci` verde (925 runs) em `8930d30`; T12 (medição e este registro) é só documentação. Sem push.
- **Anterior:** F6 `player-style` concluída (T1–T5; 13 STY implementados, rastreabilidade em `.specs/features/player-style/spec.md`), validada **PASS** (`.specs/features/player-style/validation.md`; N3 `bin/ci` EXIT=0 em `a68c495`: 855 runs, 0 falhas; sensor 7/7 mutantes mortos) e integrada em `main` por ff-only local (`4733022`). Depois dela, `main` recebeu por ff-only `chore/test-hardening` (`7580009`) e `fix/residual-gaps` (`ae22a64`). F5 `suggestions` já está em `main` (`fd8da76`), validada PARTIAL. Na branch `fix/pending-adjustments` (base `ae22a64`) foram corrigidos V-01 (`955966c`: fator com no mínimo 2 e no máximo 4 casas; N2 de seleção manual: 100 runs, 0 falhas/erros/skips) e F5 G-07 (`7e56e2a`: citações de linha de T2–T4, só docs). Validação independente de `36e327a`: **PASS** (N2 107 runs e N3 `bin/ci` 869 runs, 0 falhas/erros/skips; sensor 7/7 mutantes mortos), registrada em `.specs/features/suggestions/validation.md` (commit `504520d`).
- **Próximo passo:** nenhum nesta demanda. Em 2026-11-30 o usuário aprovou o merge local ff-only em `main` e o encerramento (a presença em `main` se confere com `git branch --contains 5320047`). As demandas B e C seguem adiadas e não iniciadas. Nada de push, MR ou deploy sem autorização.
- **Demandas futuras (adiadas, não iniciadas):** **B**, tela administrativa de importação da TWDA (item 3), e **C**, categoria de estratégia somada ao arquétipo (item 4). Palavras do usuário, pesquisa e perguntas abertas (Q7–Q9 para B; Q10–Q13 para C) em `.specs/features/usability-adjustments/context.md`, "Deferred Ideas" e "Perguntas ao usuário". Cada uma vira uma demanda própria, com spec nova.
- **Git:** `usability-adjustments`: design/tarefas `558ee1a`; T1 `121a336`, T2 `eff7900`, T3 `37e4095`, T4 `321438f`, T5 `12dee5b`, T6 `d6bb41d`, T7 `d453ef5`, T8 `7926943`, T9 `ddd46b7`, T10 `7a67c49`, T11 `8930d30`; T12 é o commit deste registro. Nenhum push. Retrato anterior: retrato da base `ae22a64` (2026-11-29): `main` apontava para ela, 168 commits à frente de `origin/main`. Branch `fix/pending-adjustments`, criada dessa base: V-01 `955966c`, G-07 `7e56e2a`, Handoff e AD-014 `36e327a`, validação `504520d`; presença em `main` se confere com `git branch --contains <sha>`. F6: spec/design/tarefas `7c5d25f`; T1 `3da8e00`, T2 `3b0fbfd`, T3 `2bfabae`, T4 `0070ea9`, T5 `a68c495`, validação `4733022`. Nenhum push foi feito nestas entregas até este registro.
- **Ambiente:** Ruby 4.0.10 via asdf (AD-008). TCP em `localhost:5432` trava no sandbox; usar `PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root`. Testes com `flock /tmp/vtes-test-db.lock`, `RAILS_ENV=test`, `PARALLEL_WORKERS=2`. O banco `vtes_development` tem o catálogo (4.212 cartas) e a TWDA (4.709 decks, 174.112 linhas, 0 não resolvidas; importada em 2026-11-29 com autorização do usuário), sem usuário nem deck. O `twda.json` usado ficou no scratchpad da sessão, fora do repositório (não versionado, pode sumir).
- **Operação:** o perfil de estilo (`GET /style_profile`, só o usuário logado; frame lazy na página do deck só para o dono) é calculado sob demanda, sem tabela derivada nem cache (STY-05). A ponderação segue `users.prioritize_style` (AD-016), gravada pelo painel. O painel abre com grupos legais ligado e "Somente cartas que tenho" desligado, e mostra todos os pares semente-candidata. Cópias TWDA gravam `deck_twda_origins` (AD-015). A TWDA entra por `bin/rails twda:import FILE=/caminho/twda.json`, rodado depois de cada `catalog:import` (R3 da F4).
- **Medição (T12 de `usability-adjustments`, 2026-11-30):** clone descartável `vtes_usa_measure` (`createdb -T vtes_development`, migrado só no clone, guard `current_database`, removido com `dropdb`; `vtes_development` conferido igual antes e depois). Cenário da F6 (cópias de `2k6munduko` e `0bbf344e-…`) mais 1.888 itens de coleção. HTTP do painel: estilo ligado 501–778 ms e 23–28 consultas; desligado 300–581 ms e 10–14 consultas. HTML de até 519.425 B, com 3.065–3.514 pares por página e até 77 numa candidata. Modelo: 186–504 ms. `GET /decks` 10–17 ms e 7 consultas. Pior caso abaixo de 1 s e de 1 MB, sem otimização. Risco: o HTML cresce com o número de sementes do deck, porque todos os pares vão no `<details>`; se passar de 1 MB, a decisão vai ao usuário. Detalhe no Evidence da T12 em `.specs/features/usability-adjustments/tasks.md`.
- **Medição (T5, STY-05):** banco descartável `vtes_pst_measure` clonado de `vtes_development` (`createdb -T`) e removido ao final (`dropdb`; `vtes_development` conferido intacto: 0 decks TWDA, 0 decks, 0 usuários). TWDA real importada no clone: 4.709 decks, 174.112 linhas, 0 não resolvidas, em 14,4 s. Mesmo cenário do T8 da F5: deck copiado do deck TWDA `2k6munduko` (78 linhas, 12 cripta + 89 biblioteca); o perfil do dono soma esse deck e o deck TWDA `0bbf344e-f63e-41bf-9b74-0fc82e91ae61`. `base_total` 4.660, 3.660 candidatas (`total_count` igual com `style=1` e `style=0`). Sem `ANALYZE` explícito após a importação. Resultado no modelo (`Deck::Suggestions#results`, 5 execuções): página 1 com `style=1` em 626–639 ms na 1ª rodada (logo após a importação) e 427–450 ms na 2ª, com 20 consultas; com `style=0`, 221–236 ms e 7 consultas (as da F5); página 2 com `style=1` 367–400 ms e 21 consultas; `User::StyleProfile` 13–27 ms e 8 consultas. Em requisição HTTP (sessão de integração, dono logado): `/decks/:id/suggestions` 437–449 ms e 23 consultas; com `style=0` 226–229 ms e 10 consultas; `/style_profile` 17–28 ms e 10 consultas; `decks#show` 31–35 ms e 11 consultas. `EXPLAIN ANALYZE`: a consulta ponderada da página leva 243–288 ms (contra 87–90 ms sem ponderação), dominada pelo `Index Scan` em `cards` que calcula o fator por candidata (~152 ms em 4.098 linhas) no `Merge Join` com a agregação das candidatas (`GroupAggregate` sobre `Sort` de 172.634 linhas, ~79 ms) e o `Sort` top-50 por `support * affinity_factor`; o planejador estimou 1.436 linhas contra 3.660 reais. O par leva 135–141 ms, a contagem 39–49 ms e o `base_total` 7–8 ms. Pior caso medido (639 ms) abaixo do limite de 1 s: sem índice novo nem tabela derivada.
- **Riscos residuais (usability-adjustments):** sem navegador (AD-014), ficam sem cobertura o envio automático do controle de estilo (Stimulus), o tooltip do selo no toque e o foco e o contraste do ícone; o HTML do painel cresce com o número de sementes (medido até 0,52 MB e 778 ms); L1 e L3 foram fechados em `090e305` e `ed50ef4`, com reteste **PASS** em `090e305` (N3 `bin/ci` 926 runs, 0 falhas/erros/skips). L2 (selo não volta a ter link se a origem retornar) foi decidido pelo usuário: manter. L4 (edição de `context.md` de outras features) é a ratificação pedida pelo usuário.
- **Riscos residuais anteriores:** (1) A ponderação dobra o tempo da página (~230 ms → ~440–640 ms), porque o fator é calculado para toda candidata antes do `LIMIT` (R4 do design). Se o corpus crescer, a proposta é pré-calcular os baldes por carta ou uma tabela derivada, com nova medição e decisão do usuário; nada implementado. (2) `style` padrão `"1"` muda a ordem padrão da F5 para quem tem perfil; pela AD-016 o parâmetro `style=` é ignorado, e a ordem da F5 (STY-09) só volta desligando a preferência salva. (3) Sem teste de sistema em navegador: o frame lazy do perfil e do painel, os filtros dentro do frame e os links `_top` só têm testes de integração (vale para F5 e F6); risco aceito pelo usuário (AD-014). (4) `.specs/features/player-style/tasks.md` foi editado depois do `bin/ci` da T4 (marcações e Evidence da T4 e da T5); só documentação, sem bateria nova. (5) Gaps Baixos da F5: G-01..G-05 fechados no endurecimento de testes (G-02 já estava coberto, M06 morto) e G-06 ("1 de 1 decks" sem plural) fechado em `2ae94a0`; o G-07 (citações de linha em `suggestions/tasks.md`) foi corrigido em `fd8da76`, voltou a defasar após a F6 e foi corrigido de novo em `7e56e2a` (branch `fix/pending-adjustments`); as citações podem defasar a cada mudança nos arquivos citados. (6) Pendências da F4 seguem valendo: G-03 residual (fronteira de ano), D1/D2/AD-013 sem confirmação do usuário, R2 (arquivo parcial poda decks), R5 (pico de memória do `JSON.parse`). (7) P-01 (Baixo, docs): as Evidence de T5 em diante em `.specs/features/suggestions/tasks.md` tinham citações de linha defasadas, e as de T2–T4 voltaram a defasar depois de `usability-adjustments`; T2–T7 corrigidas em `a0a864e`/`f0d55ad` (branch `chore/p01-evidence-lines`), conferidas contra `ed50ef4`.
- **Endurecimento de testes (`chore/test-hardening`):** fecha os gaps de teste das validações F2 (M24/M25 mortos; M08b/M08c já mortos por `8a6871a`), F5 (G-01, G-03, G-04, G-05; M02/M10/M11/M25/M28 mortos) e F6 (G-01..G-03), só com testes e docs. Resíduos fechados em `fix/residual-gaps`: F5 G-06 (plural do par, `2ae94a0`), F6 G-04 (fator com até 4 casas, `2ae94a0`) e F2 G4–G6 (docs, já feitos em `28f62b3`). Detalhes na seção "Endurecimento" de cada `validation.md`. Validação independente de `2ae94a0` em 2026-11-29: **PASS** (N2 105 runs e N3 `bin/ci` 867 runs, 0 falhas/erros/skips; 7/7 mutantes mortos; só gaps Baixos: V-01, `strip_insignificant_zeros` faz 1,00 virar "1", não pedido; V-02, contradição neste Handoff, corrigida em `ae22a64`; V-03 = F5 G-07), registrada nos `validation.md` de `suggestions` e `player-style` (commit `7000291`). Em seguida, integração local ff-only em `main` (`ae22a64`), sem push. Em `fix/pending-adjustments`, V-01 foi corrigido em `955966c` e V-03/G-07 em `7e56e2a`; o fechamento está registrado nos `validation.md` de `suggestions` e `player-style` (commit `504520d`).
