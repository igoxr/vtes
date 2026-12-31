# Layout 0.6.3: melhorias de layout

**Approved**: 2026-12-30 - user: "Aprovo" (melhoria 2, LY3-08..21; transmitida pelo coordenador junto das respostas abaixo, que mudam LY3-11 e LY3-19)

Spec acumulada: um bloco por melhoria, IDs `LY3-NN`. Fechamento (versão, CHANGELOG, Verifier, PR) só depois da última.

## Problem Statement

Os ajustes de layout da 0.6.3 são pedidos um a um pelo dono. O primeiro: a página inteira rola, levando junto topo, menu e rodapé.

## Goals

- [ ] Só o conteúdo (`main#conteudo`) tem barra de rolagem.

- [ ] Melhoria 2: a tela do assistente em duas colunas, com o chat à esquerda e o deck à direita.

## Out of Scope

| Feature | Reason |
| --- | --- |
| Verificação visual em navegador e teste de sistema | AD-014 |
| Impressão | segue como hoje; a moldura vale só para tela |
| Recolhimento da barra de endereço do navegador no celular | só acontece com rolagem da página; efeito esperado do pedido |
| Melhoria 2: mudar prompt, schema de resposta, `Guard`, cota ou o fluxo "Aplicar" | a estrutura fato/inferência/opinião, as cartas sugeridas, o histórico e a proposta já existem; muda só a apresentação |
| Melhoria 2: adicionar carta nova pelo painel, "Adicionar ao Deck", microfone, emoji | o painel só aumenta, diminui e exclui cartas que já estão no deck; o resto continua na página do deck |

## Must never

| # | Must never | Criterion |
| --- | --- | --- |
| N1 | algum conteúdo ficar inalcançável por falta de altura | LY3-03, LY3-04 |
| N2 | o assistente gravar no deck sem confirmação | LY3-12, LY3-16 |
| N3 | fonte não oficial parecer regra oficial, mesmo com as fontes recolhidas | LY3-14 |
| N4 | texto do modelo aparecer numa recusa | LY3-15 |

## External behavior

None - nenhuma chamada a terceiro.

## Assumptions & Open Questions

| Assumption / decision | Chosen default | Rationale | Confirmed? |
| --- | --- | --- | --- |
| Q1: rodapé nas telas de detalhe (LRF-19 o punha depois do conteúdo) | sempre visível, como nas outras telas; substitui essa parte de LRF-19 | "só o conteúdo rola" | y - Q1 |
| Q2: celular e telas baixas | vale em toda largura; abaixo de 30rem (480px) de altura a página rola inteira | nada cortado em celular deitado ou zoom alto | y - Q2 |
| Q3: foco ao abrir uma tela | não mover o foco; `main` recebe foco por clique ou pelo link "Ir para o conteúdo" | o Tab continua começando pelo topo | y - Q3 |
| Sem JavaScript | rolagem da página, como hoje | abaixo de 48rem o menu fica no fluxo e esmagaria o conteúdo | n - decidido pelo executor |
| Melhoria 2, P1: conteúdo do painel do deck | a listagem da página do deck (Cripta e Biblioteca) em uma coluna, com aumentar, diminuir e excluir; sem cabeçalho, resumo, filtros e modos de exibição | resposta do painel | y - painel |
| Melhoria 2, P2: "Destacar" | só para carta que já está no deck; as outras só "Prévia"; sem "Adicionar ao Deck" | resposta P2 | y - P2 |
| Melhoria 2, P3: origem de atalhos e respostas rápidas | textos fixos, com nome do deck ou da carta | resposta P3 | y - P3 |
| Melhoria 2, P4: clicar num atalho | preenche o campo para revisar, sem enviar | resposta P4 | y - P4 |
| Melhoria 2, P5: Histórico | gaveta à esquerda que empurra o conteúdo, aberta ao carregar | respostas P5 e histórico | y - histórico |
| Melhoria 2, P6: celular | abas "Assistente" (primeira, à esquerda) e "Deck" | resposta P6 | y - P6 |
| Enter no campo | envia; Shift+Enter quebra linha | como o protótipo; assumido confirmado (relato do coordenador) | y - relato |
| Visual | vidro fosco translúcido da proposta só nesta tela; fontes e cores do app onde não conflitam | resposta de estilo | y - estilo |
| Rolagem na tela dividida (ajusta LY3-01) | conversa e painel rolam separados, campo sempre visível; em abas ou tela baixa, rola só `main` como em LY3-01 | assumido confirmado (relato do coordenador) | y - relato |
| A1: cor do fundo em gradiente | tons do app (vinho), sem o verde do protótipo | resposta de cor | y - cor |
| A2: resumo e selos no painel | fora: só nome, link e a listagem | "Apenas a listagem das cartas" | y - painel |
| A3: estado da gaveta | abre a cada carregamento, sem lembrar o fechamento; a resposta que chega não a reabre | "aberta ao carregar" | y - histórico |
| A4: onde as abas valem | também em janela estreita no computador (menos de 56rem), sem contador | resposta das abas | y - abas |
| "Salvar revisão" | não existe revisão nem versão de deck no app: hoje cada − / + / × grava na hora | conferido em rotas, schema e textos | n - pergunta R1 |
| Largura com a gaveta aberta | em 1344px, com menu e gaveta abertos, sobram cerca de 50rem, menos que os 56rem de LY3-08 | a tela comum cairia em abas | n - pergunta R2 |
| Gaveta em janela estreita (< 56rem) | começa fechada e abre por cima | aberta empurrando, tomaria a tela toda | n - pergunta R3 |

**Open questions:** Sem JavaScript: aplicado o default da tabela. Melhoria 2: R1 ("salvar revisão"), R2 (largura com a gaveta) e R3 (gaveta em tela estreita), aguardando o dono; nada é implementado antes.

## Answers

- Q1 rodapé nas telas de detalhe (a: sempre visível, substitui LRF-19): "1. A; 2. A; 3. A" - criteria LY3-01
- Q2 celular e telas baixas (a: toda largura, página rola abaixo de 480px de altura): "1. A; 2. A; 3. A" - criteria LY3-01, LY3-03
- Q3 foco do teclado (a: não mover o foco): "1. A; 2. A; 3. A" - criteria LY3-06

Relato do coordenador junto da resposta: as suposições "créditos abertos encolhem o conteúdo; voltar restaura a rolagem; impressão como hoje" valem.
- Melhoria 2, resposta 1: "Quero tudo nesta demanda. Mantenha o layout o mais aderente a identidade visual da aplicação, mas atendendo a todos os elementos estruturais da proposta." - criteria LY3-08 a LY3-21
- Melhoria 2, resposta 2 (conversa sem deck: painel some, chat em largura toda, sem botão): "ok" - criteria LY3-09
- Melhoria 2, resposta 3 (lembrar o painel aberto ou fechado): "Semelhante é salvo o toggle do menu sidebar." - criteria LY3-10
- Melhoria 2, resposta 4: "Não, esquerda o chatbot" - criteria LY3-08, LY3-20
- Melhoria 2, resposta 5 (relato do coordenador): "usar a identidade do app (tokens/classes existentes), chegando o mais perto possível das imagens; o dono achou o resultado das imagens interessante" - criteria LY3-13, LY3-21
- Melhoria 2, P1: "Semelhante é a listagem do Deck na página visualizar meu Deck só que listagem corrida em uma coluna." - criteria LY3-11
- Melhoria 2, P2: "de acordo" (só "Destacar" para carta do deck; sem "Adicionar ao Deck") - criteria LY3-12
- Melhoria 2, P3 e P4: "Ok" (frases fixas; o clique preenche o campo) - criteria LY3-17
- Melhoria 2, P5: "Um toggle que abre do lado esquerdo." - criteria LY3-19
- Melhoria 2, P6: "eu quero as abas; a aba da esquerda é o chatbot, seguindo a mesma disposição da tela grande" - criteria LY3-20
- Melhoria 2, estilo: "façamos conforme proposta com o fundo fosco de vidro translúcido, igual está na proposta" - criteria LY3-21

Relato do coordenador: Enter envia, rolagens separadas, sem microfone e emoji e sem atalhos sem deck ficam confirmados; o vidro é restrito a esta tela, para ser fácil reverter, e o dono revisa depois se padroniza.
- Melhoria 2, cor: "gradiente nos tons do app (vinho), sem o verde do protótipo" - criteria LY3-21
- Melhoria 2, painel: "Apresentar semelhante a visualizar meus decks, só que com a listagem corrida em uma única coluna, sem as opções do reader. Apenas a listagem das cartas para o usuário poder aumentar, diminuir e excluir cartas e salvar revisão." - criteria LY3-11, LY3-22, LY3-23
- Melhoria 2, histórico: "Empurra o conteúdo, aberta ao carregar" - criteria LY3-19
- Melhoria 2, abas: "também em janela estreita (< 56rem), sem contador" - criteria LY3-20
- Melhoria 2, spec: "Aprovo" - criteria LY3-08 a LY3-21

## User Stories

### P1: Só o conteúdo rola ⭐ MVP

**User Story**: As a pessoa usuária, I want a barra de rolagem só no conteúdo so that topo, menu e rodapé fiquem sempre no lugar.

**Acceptance Criteria**:

1. **LY3-01** WHILE a janela de tela tem ao menos 30rem de altura e há JavaScript, the system SHALL dar ao `body` a altura da janela e rolar somente `main#conteudo`, com topo, barra da trilha e rodapé fora da rolagem, inclusive nas telas de detalhe.
2. **LY3-02** WHILE a moldura de LY3-01 vale a partir de 48rem de largura, the system SHALL dar ao menu lateral a altura da linha do conteúdo, com rolagem própria, sem barra falsa quando os créditos abrem.
3. **LY3-03** IF a janela tem menos de 30rem de altura, não há JavaScript ou a saída é impressão THEN the system SHALL manter a rolagem da página como antes, sem cortar conteúdo.
4. **LY3-04** WHEN os créditos estão abertos THEN the system SHALL encolher o conteúdo e limitar o painel a `min(50vh, 100vh - 22rem)`, com rolagem própria.
5. **LY3-05** WHEN a pessoa volta ou avança no histórico THEN the system SHALL restaurar a posição de rolagem do conteúdo; uma navegação nova ou a página redesenhada por erro de formulário (422) SHALL começar no topo.
6. **LY3-06** The system SHALL deixar `main#conteudo` focável (`tabindex="-1"`) como destino do link de pular, sem receber foco ao carregar.
7. **LY3-07** WHILE a moldura de LY3-01 vale, the system SHALL manter o rodapé como aprovado em `footer-layout` (FTR-01..05, com o ajuste Q4): aviso e botão na linha 1, painel abaixo em duas colunas, versão alinhada e no estilo do botão, sem barra de rolagem no rodapé.

**Independent Test**: abrir o catálogo e uma carta, rolar, abrir os créditos, voltar.

### P2: Assistente em tela dividida

**User Story**: As a pessoa usuária, I want conversar vendo o deck ao lado so that eu não precise trocar de tela.

**Acceptance Criteria** (valem em `/assistant`, na conversa e na tela redesenhada por erro de envio):

8. **LY3-08** WHEN a conversa tem um deck do usuário e a área de conteúdo tem ao menos 56rem THEN the system SHALL mostrar o chat à esquerda, com cerca de 70% da largura, e o painel do deck à direita.
9. **LY3-09** IF a conversa não tem deck, ou o deck foi excluído, THEN the system SHALL mostrar o chat em largura toda, sem painel e sem botão, mantendo o aviso de deck excluído (AST-10).
10. **LY3-10** WHILE há ao menos 56rem, WHEN a pessoa usa "Exibir deck" / "Ocultar deck" THEN the system SHALL alternar o painel, informar o estado em `aria-expanded` e lembrar a escolha no navegador como o menu lateral, aplicada antes da primeira pintura; sem JavaScript o painel aparece e o botão some.
11. **LY3-11** The painel SHALL mostrar o nome do deck com link para a página dele e a listagem da página do deck (Cripta e Biblioteca, com as contagens), corrida em uma coluna, com "Prévia" e, em cada carta, os controles existentes de diminuir, quantidade, aumentar e excluir (com a confirmação atual), sem cabeçalho de ações, resumo, filtros ou modos de exibição.
12. **LY3-12** WHEN uma resposta sugere cartas THEN the system SHALL mostrar cada uma num bloco com nome, link, marca de banida e "Prévia", mais "Destacar" só quando a carta está no deck, que mostra o painel (ou a aba "Deck"), leva à linha e a marca; nada disso grava no deck.
13. **LY3-13** The system SHALL mostrar cada parte da resposta num bloco próprio com o rótulo escrito "Fato", "Inferência" ou "Opinião", além da cor, mantendo os números das fontes e os avisos já existentes (conflito, busca degradada, contexto reduzido, citação de carta).
14. **LY3-14** The system SHALL recolher as fontes sob "N fontes citadas", indicando no título, com elas fechadas, quando há fonte não oficial; clicar num número de fonte SHALL abrir a lista na fonte (altera AST-12: antes a lista ficava aberta).
15. **LY3-15** IF a resposta é recusa ou falha THEN the system SHALL mostrar só o motivo do sistema, sem blocos, cartas sugeridas, respostas rápidas nem texto do modelo.
16. **LY3-16** The system SHALL manter a proposta de mudança e o botão "Aplicar" com a confirmação atual.
17. **LY3-17** WHILE há deck, the system SHALL oferecer quatro atalhos por tema (sinergia da cripta, pontos fortes e fracos, otimizar lista, matchups) e, sob a última resposta, até duas respostas rápidas, todos de texto fixo que preenche o campo; WHILE há pergunta pendente SHALL desabilitá-los; sem deck não aparecem.
18. **LY3-18** The system SHALL manter na tela "Nova conversa" (para o mesmo deck, quando houver) e o campo de pergunta com botão de enviar no pé do chat, com Enter para enviar e Shift+Enter para quebrar linha; WHEN a resposta chega SHALL deixar a resposta nova à vista, sem perder o texto digitado nem o estado do painel, da aba e da gaveta.
19. **LY3-19** WHILE há ao menos 56rem, the system SHALL mostrar ao carregar o histórico aberto numa gaveta à esquerda que empurra o conteúdo, com as conversas salvas da mais nova para a mais antiga, e o botão "Histórico" SHALL fechá-la e reabri-la informando `aria-expanded`; sem JavaScript ela fica visível.
20. **LY3-20** WHILE há deck e a área de conteúdo tem menos de 56rem, the system SHALL mostrar as abas "Assistente" (primeira, à esquerda, aberta por padrão) e "Deck", com um painel visível por vez, operáveis por teclado e com o estado anunciado, sem o botão "Exibir deck"; sem JavaScript SHALL empilhar os dois, o chat primeiro.
21. **LY3-21** The system SHALL dar a esta tela o fundo em gradiente e os cartões de vidro fosco translúcido com desfoque, em classes próprias `assistant-glass*` que não afetem outra tela, com texto em contraste AA e superfície opaca sem suporte a desfoque, com transparência reduzida, contraste alto ou cores forçadas.
22. **LY3-22** WHEN o dono aumenta, diminui ou exclui uma carta no painel THEN the system SHALL usar as mesmas rotas e validações da página do deck, voltar para a mesma conversa com a lista atualizada e mostrar o erro no painel quando a mudança for recusada.
23. **LY3-23** The system SHALL gravar no deck só por ação do usuário (controles do painel ou "Aplicar"), sem gastar cota do assistente na edição manual; a pergunta seguinte usa o deck atualizado e uma proposta feita sobre o deck antigo é recusada como desatualizada.

**Independent Test**: abrir o assistente por um deck, perguntar, ocultar o deck, destacar uma carta sugerida, abrir o histórico; em tela estreita, alternar as abas.

---

## Sources

- Melhoria 1, pedido do dono: "Em outras telas, a exemplo: gostaria da barra de rolagem apenas dentro do elemento <main id=\"conteudo\"> e não na página toda."
- Melhoria 1, retorno do dono: "atualiza a branch com o código main. não estou mais vendo as melhorias do rodapé". Causa: `b2400d9` e `5465735` (ajuste Q4 de `footer-layout`) ficaram fora do PR 73; trazidos por cherry-pick. O Q4 substitui o pedido anterior de não tocar na versão.
- Melhoria 2: protótipo `/tmp/lt-proto-assistente.html` e imagens `/tmp/lt-proto-img1.jpeg` (celular) e `/tmp/lt-proto-img2.jpeg` (computador). Diferença pedida: chat à esquerda (~70%), deck à direita com botão exibir/ocultar.

---

**Run footer**: `flock /tmp/vtes-test-db.lock env PGHOST=127.0.0.1 PGPORT=5433 PGUSER=postgres PGPASSWORD="$(docker inspect vtes-db --format '{{range .Config.Env}}{{println .}}{{end}}' | sed -n 's/^POSTGRES_PASSWORD=//p')" RAILS_ENV=test PARALLEL_WORKERS=2 bin/rails test test/integration/layout_0_6_3_test.rb -v | sed "s/#test_/# /; s/_/ /g"`
**Build**: `flock /tmp/vtes-test-db.lock env PGHOST=127.0.0.1 PGPORT=5433 PGUSER=postgres PGPASSWORD="$(docker inspect vtes-db --format '{{range .Config.Env}}{{println .}}{{end}}' | sed -n 's/^POSTGRES_PASSWORD=//p')" RAILS_ENV=test PARALLEL_WORKERS=2 bin/ci`
