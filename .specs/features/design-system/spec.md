# Design System Specification

> **Nota de vigência (2026-12-15):** documento histórico. O design system vigente é Bootstrap 5.3 (gem `bootstrap`, Sass compilado pelo `dartsass-rails`, tema escuro por `data-bs-theme="dark"`, componentes ViewComponent em `app/shared`), definido em `.specs/features/bootstrap-design-system/` e na AD-028 de `.specs/STATE.md`. As afirmações normativas abaixo sobre CSS puro sem framework, sem Sass ou gem nova, cascata por `@layer` e o kit de componentes ERB anterior (AD-017, AD-024) foram superadas pela AD-028; os requisitos ficam como registro histórico e para a rastreabilidade das demandas.

**Status:** Especificação com decisões do usuário confirmadas em 2026-11-30 ("tudo A": Q0–Q9 nas opções recomendadas). Aprovada pelo usuário em 2026-11-30 (Q3 = A), incluindo os defaults não perguntados. Nada foi implementado.
**Fonte do pedido:** `/home/igo.rodrigues/Downloads/especifica_o_de_design_system.md` (o "documento") e a imagem de referência `Screenshot from 2026-11-30 21-03-59.png` (a "referência"), lidos como material de design. A referência serve como direção de atmosfera. Dela não se copia conteúdo, marca, logotipo nem arte.
**Produto:** `PRODUCT.md` na raiz.

## Problem Statement

A aplicação não tem identidade visual. `app/assets/stylesheets/application.css` só tem o comentário do manifesto. As 38 views HTML de `app/views` (28 páginas e 10 parciais, sem contar e-mails) usam HTML semântico sem classes. A única classe é `.twda-origin-badge`, em `decks_helper.rb:11`. As cores de erro e de aviso vêm de 15 estilos inline: 2 no flash (`layouts/application.html.erb:33-34`) e 13 nas views. O usuário quer um design system escuro, técnico e modular, inspirado no documento e na referência, que siga boas práticas de UX/UI e WCAG 2.2 AA. Hoje não existe autoridade visual a preservar: o visual atual é o padrão do navegador. Pela skill impeccable, o modo da superfície é **Operate**: precisão e contenção, padrões que o usuário já conhece.

**Escopo decidido (Q2 = A):** fundação global. Os tokens e os estilos por seletor de elemento ficam no layout e alcançam as 38 views e as 5 páginas `public/*.html`. Entram também a remoção dos 15 estilos inline e a classe `.button--primary` no envio principal das páginas. Os componentes que exigem classes nas views (switch, badge, painéis, segmented control, paginação) ficam fora.

## Goals

- [ ] Tokens do documento, com os ajustes de contraste confirmados, disponíveis como custom properties CSS servidas pelo Propshaft sem build step.
- [ ] As 38 views e as 5 páginas estáticas renderizam no tema escuro, sem estilo inline e sem mudar texto existente, rota ou comportamento.
- [ ] Todo par de cor obrigatório atinge 4,5:1 para texto e 3:1 para fronteira de controle e foco (WCAG 2.2 AA), conferido por teste automatizado.
- [ ] A suíte existente continua verde sem asserção removida ou afrouxada.

## Out of Scope

| Feature | Reason |
| ------- | ------ |
| Categorias de estratégia no arquétipo (demanda C) | Fora desta demanda por instrução do Orquestrador. |
| Tela administrativa de importação da TWDA (demanda B) | Fora desta demanda por instrução do Orquestrador. |
| Componentes com classe nas views: switch, badge `--accent-subtle`, painel/card, segmented control nas abas, paginação estilizada, placeholder de turbo-frame | Q2 = A. Eram a opção B. Os checkboxes continuam checkboxes. |
| Tema claro e alternância de tema | Q3 = A: só escuro. |
| Fontes web (Inter, Geist, JetBrains Mono), por CDN ou self-hosted | Q4 = A: pilha de sistema. Diverge do §3 do documento por decisão do usuário. |
| Página de referência/galeria de componentes | Q9 = A: a verificação usa as telas reais com dados reais. |
| Ícones e biblioteca de ícones | Não há necessidade no escopo A. O selo continua "⚠". |
| Logotipo, monograma ou ícone de marca; troca de `public/icon.svg` | Q1 = A: só o texto "VTES". VTES é marca do jogo. |
| Copiar logotipo, nome ("Northwind"), ícones ou textos da referência | Arte de terceiros. A referência dá a direção, não os assets. |
| Stepper / progresso por etapas | Nenhum fluxo da aplicação tem etapas numeradas. |
| Layouts de e-mail (`layouts/mailer.*`, `*_mailer/*`) | Clientes de e-mail ignoram custom properties e tema escuro. |
| Mudança de texto existente, rota, parâmetro, regra de negócio ou ordem de colunas | O design system muda a apresentação. Só entram os textos novos de acessibilidade (DSY-21, DSY-29). |
| Tailwind, Sass, npm, bundler de CSS ou nova gem | O projeto usa Propshaft + importmap. CSS puro basta. |
| Testes de sistema em navegador | AD-014. A verificação visual é manual (DSY-60). |
| `DESIGN.md` | Escrito só ao final, a partir do que foi construído (impeccable, new-work §5). |
| Alterar `STATE.md` ou specs de outras features | Fora da autorização desta fase. As candidatas a AD estão marcadas abaixo. |
| Push, MR, merge ou deploy | Exigem autorização explícita separada. |

---

## Assumptions & Open Questions

As linhas com `y` são decisões do usuário de 2026-11-30. As linhas com `n` são detalhes que o usuário não decidiu explicitamente: são defaults do agente e precisam ser vistos antes da aprovação.

| Assumption / decision | Chosen default | Rationale | Confirmed? |
| --------------------- | -------------- | --------- | ---------- |
| Produto (Q0) | Uso pessoal ou grupo fechado, desktop como uso principal (celular aceitável), WCAG 2.2 AA. Detalhes em `PRODUCT.md` | Decisão do usuário (1a, 1b, 1c = A) | y |
| Marca no cabeçalho (Q1) | Só o texto "VTES" (`t("app.name")`). `public/icon.svg` fica intocado | Decisão do usuário (2m = A) | y |
| Escopo (Q2) | Fundação global: tokens, estilos por elemento, 15 estilos inline removidos, `.button--primary` no envio principal; 38 views e 5 páginas estáticas | Decisão do usuário (2 = A) | y |
| Tema (Q3) | Só escuro, com `color-scheme: dark` | Decisão do usuário (3t = A) | y |
| Fontes (Q4) | Sans `system-ui, -apple-system, "Segoe UI", Roboto, "Helvetica Neue", Arial, sans-serif`; mono `ui-monospace, SFMono-Regular, Menlo, Consolas, monospace` | Decisão do usuário (3f = A). Sem download nem dependência externa | y |
| Texto sobre o acento (Q5) | `--text-on-accent: #0d0d0e` (6,23 sobre `#ff5a1f`; 6,97 sobre `#ff6e38`) | Decisão do usuário (4a = A). O `#ffffff` do documento dá 3,12 e 2,79 | y |
| `--text-muted` (Q6) | `#8a8a93` (4,52–5,68 nos 4 fundos) | Decisão do usuário (4b = A). O `#71717a` dá 3,20–4,02 | y |
| Fronteira de controles (Q7) | Token novo `--border-control: #6d6d71` (3,00–3,77) em `input`, `select`, `textarea` e checkbox. Bordas de layout usam `--border-subtle` | Decisão do usuário (4c = A). O trilho do switch saiu com o switch (Q2 = A) | y |
| Foco (4d) | `:focus-visible` com `outline: 2px solid var(--accent-primary)` e `outline-offset: 2px`. O anel `0 0 0 3px var(--accent-subtle)` é só reforço decorativo em campos | Decisão do usuário (4d = A). O anel sozinho dá 1,20 | y |
| Cores semânticas (Q8) | `--danger: #f87171`, `--success: #4ade80`, `--warning: #fbbf24` | Decisão do usuário (5 = A) | y |
| Verificação visual (Q9) | Screenshots manuais num banco descartável populado com o ZIP da VEKN e o `twda.json` | Decisão do usuário (6 = A) | y |
| Arquivos para a verificação | O usuário ainda não informou os caminhos do ZIP e do `twda.json`. É dependência só de DSY-60, obtida antes dela. Não bloqueia Design nem Execute | Instrução do Orquestrador em 2026-11-30 | y |
| Nome do banco descartável | `vtes_design_review`, criado e apagado só para DSY-60; nunca `vtes_development` | Isola a verificação dos dados de desenvolvimento | n |
| Qual envio é "principal" | No máximo um `.button--primary` por página: o envio do formulário principal (salvar, criar, entrar, buscar, importar, confirmar). Formulários em linha de tabela, `button_to` de excluir e filtros secundários ficam no estilo secundário | O documento reserva o laranja para a ação principal. Várias ações laranja numa tabela quebram a regra de 90% neutro | n |
| Ação destrutiva | `button_to` de excluir: botão secundário com texto `--danger` | Separa o perigo sem gastar o acento | n |
| Links de texto | `--text-primary` sublinhado; `--accent-primary` no hover | Dezenas de links de carta em tabelas. Laranja em todos quebra a regra de 90% neutro | n |
| Barra de navegação | `body > nav` continua filho direto de `body`, com 56px de altura, fundo `--bg-surface` e borda inferior. Rola com a página (não fixa). "VTES" vira o primeiro link, para a página inicial | `cards_controller_test.rb:526,530`. Uma barra fixa cobre conteúdo com zoom de 200% | n |
| Atalho e landmark | `yield` dentro de `<main id="conteudo">`. "Pular para o conteúdo" é o primeiro focável e fica visível no foco | WCAG 2.4.1 (A). Nenhuma asserção com contagem colide com esses textos | n |
| Tabelas largas | `main` com `overflow-x: auto`. A tabela mantém `display: table`, sem wrapper | Um wrapper quebra `table:nth-of-type` nos testes. `display: block` pode apagar a semântica de tabela | n |
| Flash | `div` com classe `flash flash--alert` ou `flash flash--notice` e texto exatamente igual à mensagem. Cor `--danger` ou `--success` e borda à esquerda. Ícone, se houver, só por CSS | 12 asserções comparam o texto exato do `div` | n |
| Selo TWDA | "⚠" inalterado, na cor `--warning` (9,26–11,64), foco conforme DSY-17 | `decks_helper_test.rb:19-20,40` | n |
| Tamanhos | Corpo de 14px (0,875rem), labels de 11px, títulos de 18–22px, em `rem` | Tabela §3 do documento | n |
| Movimento | 150ms ease em cor e borda; zerado em `prefers-reduced-motion: reduce` | Documento §6.4 | n |
| Páginas `public/*.html` | Recebem os tokens e a base copiados num `<style>` próprio. O teste DSY-05 lê também essas cópias | O Rails serve essas páginas sem layout nem pipeline de assets | n |

**Open questions:** none. Q0–Q9 foram respondidas pelo usuário. Os itens `n` acima são defaults do agente para aprovação junto com a spec.

### Candidatas a AD (registrar em `STATE.md` só após aprovação, pelo Orquestrador)

- **AD-cand-1:** o design system é CSS puro em custom properties, aplicado por seletores de elemento sobre o markup semântico existente, sem framework de CSS. Reverter exige reestilizar todas as telas.
- **AD-cand-2:** os tokens divergem do documento para cumprir WCAG 2.2 AA: `--text-on-accent #0d0d0e`, `--text-muted #8a8a93`, novo `--border-control #6d6d71`, foco por contorno de 2px. Voltar aos valores do documento reprova AA.
- **AD-cand-3:** a tipografia usa a pilha de sistema, sem fonte web. Trocar por Inter ou Geist depois exige baixar, hospedar e revisar a CSP.
- **AD-cand-4:** as cores semânticas (`--danger`, `--success`, `--warning`) ficam separadas do acento laranja.

---

## Contrast Matrix (calculada)

Método: razão WCAG 2.x `(L1 + 0,05) / (L2 + 0,05)`, com luminância relativa sRGB linearizada (limiar 0,04045, expoente 2,4). Cores com alfa são compostas sobre cada fundo antes do cálculo (`C = α·cor + (1−α)·fundo`, arredondado ao inteiro de 8 bits). Na execução, o mesmo cálculo vira teste (DSY-05).

### Texto (mínimo 4,5:1)

| Texto | canvas `#0d0d0e` | surface `#141416` | elevated `#1c1c1f` | hover `#242428` | Veredito |
| ----- | ---------------- | ----------------- | ------------------ | --------------- | -------- |
| primary `#f4f4f6` | 17,68 | 16,75 | 15,48 | 14,08 | Passa |
| secondary `#a1a1aa` | 7,58 | 7,18 | 6,63 | 6,03 | Passa |
| muted do documento `#71717a` | 4,02 | 3,81 | 3,52 | 3,20 | Reprova (substituído) |
| **muted adotado `#8a8a93`** | 5,68 | 5,38 | 4,97 | 4,52 | Passa |
| danger `#f87171` | 7,02 | 6,65 | 6,15 | 5,59 | Passa |
| success `#4ade80` | 11,15 | 10,56 | 9,76 | 8,87 | Passa |
| warning `#fbbf24` | 11,64 | 11,02 | 10,18 | 9,26 | Passa |

### Texto sobre o acento

| Texto / fundo | `#ff5a1f` | `#ff6e38` (hover) | Veredito |
| ------------- | --------- | ----------------- | -------- |
| `#ffffff` (documento) | 3,12 | 2,79 | Reprova (substituído) |
| **`#0d0d0e` (adotado)** | 6,23 | 6,97 | Passa |

### Não-texto (mínimo 3:1 contra a cor adjacente)

| Elemento | canvas | surface | elevated | hover | Veredito |
| -------- | ------ | ------- | -------- | ----- | -------- |
| border-subtle `#26262a` | 1,29 | 1,22 | 1,13 | 1,03 | Só decorativo (divisores de layout e tabela) |
| border-strong `#38383e` | 1,67 | 1,58 | 1,46 | 1,33 | Só decorativo |
| **border-control `#6d6d71`** | 3,77 | 3,57 | 3,30 | 3,00 | Passa |
| accent `#ff5a1f` (foco, checkbox marcado) | 6,23 | 5,90 | 5,45 | 4,96 | Passa |

Pares registrados, fora do teste: preenchimento elevated × surface 1,08 e surface × canvas 1,06 (camadas só por borda, decorativo). O anel `--accent-subtle` de 14% sobre elevated dá 1,20 (decorativo). Na troca de estado de um campo, a borda `#ff5a1f` contra `#6d6d71` é reforço; o indicador que conta é o contorno de DSY-17.

### Pares obrigatórios (testados por DSY-05)

| Frente | Fundo | Mínimo |
| ------ | ----- | ------ |
| `--text-primary`, `--text-secondary`, `--text-muted` | `--bg-canvas`, `--bg-surface`, `--bg-surface-elevated`, `--bg-surface-hover` | 4,5 |
| `--danger`, `--success`, `--warning` | os 4 fundos | 4,5 |
| `--text-on-accent` | `--accent-primary`, `--accent-primary-hover` | 4,5 |
| `--border-control` | os 4 fundos | 3 |
| `--accent-primary` (contorno de foco, checkbox marcado) | os 4 fundos | 3 |

---

## User Stories

### P1: Fundação de tokens ⭐ MVP

**User Story**: Como desenvolvedor, quero os tokens num lugar só para estilizar qualquer tela sem repetir valores.

**Why P1**: Toda a base global depende dos tokens.

**Acceptance Criteria**:

1. The system SHALL declarar em `:root`, num arquivo de tokens em `app/assets/stylesheets/`, as custom properties do documento §2 com os mesmos nomes e os valores da Contrast Matrix (`--text-on-accent: #0d0d0e`, `--text-muted: #8a8a93`), mais `--border-control: #6d6d71`, `--danger: #f87171`, `--success: #4ade80` e `--warning: #fbbf24` (DSY-01).
2. The system SHALL declarar tokens de espaçamento 4, 8, 12, 16, 24 e 32px, de raio 6, 8, 10, 12, 16px e 9999px, de duração 150ms e das pilhas tipográficas sans e mono da decisão Q4 (DSY-02).
3. The system SHALL servir o CSS por `stylesheet_link_tag :app` (Propshaft), sem npm, Sass, Tailwind nem gem nova (DSY-03).
4. The system SHALL definir os tamanhos de fonte em `rem`, com corpo de 0,875rem e mínimo de 0,6875rem (11px) (DSY-04).
5. The test suite SHALL conter um teste Minitest que lê o arquivo de tokens e o `<style>` de cada `public/*.html`, calcula pelo método da Contrast Matrix cada par da tabela "Pares obrigatórios" e falha se algum ficar abaixo do mínimo indicado (DSY-05).

**Independent Test**: `bin/rails test` roda DSY-05. Para provar que o teste discrimina, trocar `--text-muted` por `#71717a` numa cópia descartável deve fazê-lo falhar.

---

### P1: Base global e acessibilidade nas telas ⭐ MVP

**User Story**: Como jogador, quero que todas as telas tenham a mesma aparência escura, legível e navegável por teclado, sem perder nada do que já funciona.

**Why P1**: É a entrega visível da opção A: cobre as 38 views pelo layout.

**Acceptance Criteria**:

1. The system SHALL renderizar `<html lang="pt-BR">` no layout da aplicação (WCAG 3.1.1) (DSY-10).
2. The system SHALL declarar `color-scheme: dark` em `:root` e aplicar `--bg-canvas` ao `body`, `--text-primary` ao texto padrão e a pilha sans do sistema (DSY-11).
3. The system SHALL estilizar `h1`–`h3`, `p`, `a`, `code`, `dl`/`dt`/`dd`, `ul`/`li`, `fieldset`/`legend` e `details`/`summary` pela tabela de hierarquia do documento §3, com `code` na pilha mono (DSY-12).
4. The system SHALL estilizar `table`, `th` e `td` com cabeçalho em micro-label `--text-muted`, divisores `--border-subtle` e algarismos tabulares, sem mudar a ordem das colunas nem envolver tabelas em novos elementos (DSY-13).
5. The system SHALL estilizar `input` de texto, busca, e-mail, senha, número e arquivo, `select` e `textarea` pelo documento §5.2, com fundo `--bg-surface-elevated`, altura mínima de 40px e borda 1px `--border-control` (DSY-14).
6. The system SHALL manter todo checkbox como `input[type=checkbox]` nativo, com `accent-color: var(--accent-primary)` e fronteira de pelo menos 3:1 (DSY-15).
7. The system SHALL estilizar `button` e `input[type=submit]` como botão secundário (§5.3) e aplicar o primário laranja, com texto `--text-on-accent`, só à classe `.button--primary`, em no máximo um elemento por página (DSY-16).
8. WHEN um elemento recebe foco por teclado THEN the system SHALL exibir um contorno `:focus-visible` de 2px `--accent-primary` com afastamento de 2px (DSY-17).
9. The system SHALL nunca aplicar `outline: none` sem um substituto que cumpra DSY-17 (DSY-18).
10. The system SHALL manter `nav` como filho direto de `body` e estilizá-lo como barra superior de 56px, com "VTES" como primeiro link (para a página inicial) seguido dos links atuais (DSY-19).
11. WHEN a página atual corresponde a um link da navegação principal ou à aba Cripta/Biblioteca selecionada THEN the system SHALL marcar esse item com `aria-current="page"` e com um destaque que não dependa só de cor (DSY-20).
12. The system SHALL envolver o conteúdo da página em `<main id="conteudo">` e oferecer, como primeiro elemento focável, o link "Pular para o conteúdo", visível ao receber foco (DSY-21).
13. The system SHALL exibir o flash de alerta e o de aviso como `div` com as classes `flash flash--alert` e `flash flash--notice`, texto exatamente igual à mensagem e cores `--danger` e `--success`, sem `style=` inline (DSY-22).
14. The system SHALL substituir os 13 estilos inline `color:red` das views por uma classe de erro com `--danger` (DSY-23).
15. The system SHALL exibir o selo `.twda-origin-badge` com o caractere "⚠" inalterado, na cor `--warning`, e foco conforme DSY-17 (DSY-24).
16. The system SHALL dar aos alvos interativos pelo menos 24×24 CSS px de área ou espaçamento equivalente (WCAG 2.5.8) (DSY-25).
17. WHEN o usuário ativa `prefers-reduced-motion: reduce` THEN the system SHALL zerar as transições (DSY-26).
18. WHEN a janela tem 320 CSS px de largura ou o zoom está em 400% THEN the system SHALL refluir todo texto fora de tabelas na largura da janela, e só uma tabela mais larga que a janela pode gerar rolagem horizontal, dentro de `main` (WCAG 1.4.10) (DSY-27).
19. The system SHALL manter inalterados os textos, rotas, parâmetros e a ordem dos elementos existentes que os testes de controller verificam, e textos novos vêm só de `pt-BR.yml` (AD-007) (DSY-28).
20. The system SHALL dar a cada um dos 7 elementos `nav` (layout, abas do catálogo, resultados do catálogo, coleção, prévia da importação de coleção, sugestões e TWDA) um `aria-label` distinto vindo do locale (DSY-29).
21. The system SHALL aplicar às 5 páginas `public/*.html` os mesmos tokens e a mesma base (fundo, texto, tipografia, links), num `<style>` próprio, sem mudar o texto delas (DSY-30).

**Independent Test**: `bin/rails test` verde. Um teste de integração verifica `html[lang=pt-BR]`, `main#conteudo`, o link de atalho, `aria-current`, os `aria-label` dos `nav`, no máximo um `.button--primary` por página e nenhum `[style]` nas views. A aparência é conferida por DSY-60.

---

### P1: Verificação visual manual ⭐ MVP

**User Story**: Como usuário, quero ver as telas reais com dados reais antes de aprovar o visual, já que não há teste em navegador.

**Why P1**: AD-014 deixa a aparência sem cobertura automática.

**Acceptance Criteria**:

1. WHEN uma fase de execução que altera CSS ou layout termina THEN the Verifier SHALL capturar screenshots manuais (Orca ou navegador local) das telas de catálogo, carta, coleção, deck, sugestões, TWDA, login e uma página de erro, em 1440px e 390px, nos estados normal e foco por teclado. Por decisão do usuário (Q4 da verificação = A, 2026-11-30), o Verifier SHALL capturar também: as mesmas 8 telas em 320px no estado normal; hover em 1440px de um botão primário, um botão secundário, um link de tabela e um campo (telas de login, catálogo e deck); e `forced-colors: active` em 1440px nas telas de login e catálogo, no estado normal e com foco num campo. Todas as capturas vão anexadas ao `validation.md` (DSY-60).
2. The Verifier SHALL fazer as capturas só sobre o banco descartável `vtes_design_review`, populado com o ZIP da VEKN e o `twda.json` fornecidos pelo usuário, e nunca sobre `vtes_development` (DSY-61).
3. IF os caminhos do ZIP da VEKN ou do `twda.json` não foram informados quando DSY-60 começar THEN the Verifier SHALL pedi-los ao usuário e marcar DSY-60 como pendente, sem bloquear as tarefas de implementação (DSY-62).

**Independent Test**: o `validation.md` lista as capturas por tela, largura e estado, com o banco usado.

---

## Edge Cases

- IF um nome de carta ou deck é longo demais para a célula THEN the system SHALL quebrar a linha dentro da célula, sem cortar o texto (DSY-28).
- IF uma tabela é mais larga que a janela THEN the system SHALL permitir a rolagem horizontal de `main`, mantendo `nav` e o texto fora da tabela refluídos em 320px (DSY-27).
- IF o usuário força cores do sistema (`forced-colors: active`) THEN the system SHALL manter visíveis as bordas dos controles e o contorno de foco (DSY-17).
- WHEN uma página não tem formulário principal THEN the system SHALL não exibir nenhum `.button--primary` (DSY-16).

---

## Implicit-Requirement Dimensions

| Dimension | Coverage |
| --------- | -------- |
| Input validation & bounds | N/A: não há entrada nova. Os formulários mantêm a validação atual (DSY-28). |
| Failure / partial-failure states | O estilo de erro cobre flash, listas de erro e `[role=alert]` (DSY-22, DSY-23). Sem novo estado de falha. |
| Idempotency / retry / duplicate handling | N/A: não há escrita nova. |
| Auth boundaries & rate limits | N/A: a navegação continua condicionada a `authenticated?` como hoje. |
| Concurrency / ordering | N/A: só CSS e markup estático. |
| Data lifecycle / expiry | N/A, exceto o banco `vtes_design_review`, criado e apagado só para DSY-61. |
| Observability | N/A: sem lógica de servidor nova. |
| External-dependency failure | N/A: pilha de fontes do sistema, sem CDN (Q4 = A). |
| State-transition integrity | Estados visuais (hover, foco, marcado, desabilitado, erro) por elemento; `aria-current` reflete a página real (DSY-20). |

---

## Test Contract (markup congelado pelos testes)

A suíte tem cerca de 500 `assert_select`. As restrições abaixo valem para toda tarefa de execução. Qualquer teste alterado entra no commit com o motivo, e nenhuma asserção é removida ou afrouxada.

| Seletor / asserção | Onde | Restrição |
| ------------------ | ---- | --------- |
| `body > nav a[href=?]` | `cards_controller_test.rb:526,530` | `nav` continua filho direto de `body`. |
| `assert_select "div", "<mensagem>"` (12×) | `sessions`, `confirmations`, `registrations` e `passwords_controller_test.rb` | O flash continua um `div` com texto exatamente igual à mensagem. |
| `table:nth-of-type(N)`, `td:nth-child(N)` | `decks_controller_test.rb:244-249`, `deck_cards_controller_test.rb:43-44` e outros | Tabelas continuam irmãs, sem wrapper; ordem de colunas intacta. |
| `input[type=checkbox][name=…][checked]` | `deck_suggestions`, `cards` | Checkboxes continuam nativos. |
| `p[role=alert]`, `[role=alert]` | `cards`, `twda_decks`, `twda_deck_copies` | Elemento e papel mantidos. |
| Texto "⚠", `title`, `aria-label`, `tabindex` do selo | `test/helpers/decks_helper_test.rb:19-20,40` | Glifo e atributos inalterados. |
| `nav a` com "Anterior"/"Próxima" | `deck_suggestions_controller_test.rb:221-228` | Paginação continua `nav` com `a`. |
| `title` da página | `cards_controller_test.rb:107,509` | `content_for :title` intacto. |

As asserções com contagem (`count: 0`, `, 2`) sobre `a`, `p`, `li`, `strong` e `nav a` filtram por texto (`decks_controller_test.rb:277,426`, `deck_comparisons_controller_test.rb:130`, `deck_suggestions_controller_test.rb:222,228,521`). O link de atalho e o link "VTES" não colidem com elas.

---

## Requirement Traceability

| Requirement ID | Story | Phase | Status |
| -------------- | ----- | ----- | ------ |
| DSY-01 | P1: Fundação de tokens | - | Implemented |
| DSY-02 | P1: Fundação de tokens | - | Implemented |
| DSY-03 | P1: Fundação de tokens | - | Implemented |
| DSY-04 | P1: Fundação de tokens | - | Implemented |
| DSY-05 | P1: Fundação de tokens | - | Implemented |
| DSY-10 | P1: Base global | - | Implemented |
| DSY-11 | P1: Base global | - | Implemented |
| DSY-12 | P1: Base global | - | Implemented |
| DSY-13 | P1: Base global | - | Implemented |
| DSY-14 | P1: Base global | - | Implemented |
| DSY-15 | P1: Base global | - | Implemented |
| DSY-16 | P1: Base global | - | Implemented |
| DSY-17 | P1: Base global | - | Implemented |
| DSY-18 | P1: Base global | - | Implemented |
| DSY-19 | P1: Base global | - | Implemented |
| DSY-20 | P1: Base global | - | Implemented |
| DSY-21 | P1: Base global | - | Implemented |
| DSY-22 | P1: Base global | - | Implemented |
| DSY-23 | P1: Base global | - | Implemented |
| DSY-24 | P1: Base global | - | Implemented |
| DSY-25 | P1: Base global | - | Implemented |
| DSY-26 | P1: Base global | - | Implemented |
| DSY-27 | P1: Base global | - | Implemented |
| DSY-28 | P1: Base global | T6–T9, T12 | Implemented |
| DSY-29 | P1: Base global | - | Implemented |
| DSY-30 | P1: Base global | - | Implemented |
| DSY-60 | P1: Verificação visual | - | Implemented |
| DSY-61 | P1: Verificação visual | - | Implemented |
| DSY-62 | P1: Verificação visual | - | Implemented |

**ID format:** `DSY-NN`. Faixas: 01–09 tokens, 10–39 base global, 60–69 verificação.

**Coverage:** 29 total, 29 mapeados a tarefas (ver `design.md`, Rastreabilidade), 0 sem mapeamento.

---

## Success Criteria

- [ ] DSY-05 verde para todos os pares obrigatórios.
- [ ] `bin/ci` (N3) verde ao final da fase, sem asserção removida ou afrouxada.
- [ ] Nenhum `style=` inline em `app/views`.
- [ ] Navegação completa por teclado nas telas de DSY-60, com foco sempre visível.
- [ ] O usuário aprova as capturas de DSY-60.
