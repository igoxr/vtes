# Layout 0.6.3: melhorias de layout

**Approved**: 2026-12-30 - user: "Aprovo" (melhoria 2; transmitida pelo coordenador; as respostas R1, R2 e do celular, dadas depois, ajustam LY3-10, 11, 19, 20 e 22)

Spec acumulada: um bloco por melhoria, IDs `LY3-NN`. Fechamento (versão, CHANGELOG, Verifier, PR) só depois da última.

## Problem Statement

Os ajustes de layout da 0.6.3 são pedidos um a um pelo dono. O primeiro: a página inteira rola, levando junto topo, menu e rodapé.

## Goals

- [x] Só o conteúdo (`main#conteudo`) tem barra de rolagem.

- [x] Melhoria 2: a tela do assistente em duas colunas, com o chat à esquerda e o deck à direita.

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
| Sem JavaScript | rolagem da página, como hoje | abaixo de 48rem o menu fica no fluxo e esmagaria o conteúdo | y - aprovação da spec |
| Melhoria 2, P1: conteúdo do painel do deck | a listagem da página do deck (Cripta e Biblioteca) em uma coluna, com aumentar, diminuir e excluir; sem cabeçalho, resumo, filtros e modos de exibição | resposta do painel | y - painel |
| Melhoria 2, P2: "Destacar" | só para carta que já está no deck; as outras só "Prévia"; sem "Adicionar ao Deck" | resposta P2 | y - P2 |
| Melhoria 2, P3: origem de atalhos e respostas rápidas | textos fixos, com nome do deck ou da carta | resposta P3 | y - P3 |
| Melhoria 2, P4: clicar num atalho | preenche o campo para revisar, sem enviar | resposta P4 | y - P4 |
| Melhoria 2, P5: Histórico | gaveta à esquerda que empurra o conteúdo, fechada ao carregar; só as conversas do deck no contexto de um deck, senão todas; abrir o histórico fecha a lista do deck e vice-versa | resposta R2 | y - R2 |
| Melhoria 2, P6: celular | abas "Assistente" (primeira, à esquerda) e "Deck" | resposta P6 | y - P6 |
| Enter no campo | envia; Shift+Enter quebra linha | como o protótipo; assumido confirmado (relato do coordenador) | y - relato |
| Visual | vidro fosco translúcido da proposta só nesta tela; fontes e cores do app onde não conflitam | resposta de estilo | y - estilo |
| Rolagem na tela dividida (ajusta LY3-01) | conversa e painel rolam separados, campo sempre visível; em abas ou tela baixa, rola só `main` como em LY3-01 | assumido confirmado (relato do coordenador) | y - relato |
| A1: cor do fundo em gradiente | tons do app (vinho), sem o verde do protótipo | resposta de cor | y - cor |
| A2: resumo e selos no painel | fora: só nome, link e a listagem | "Apenas a listagem das cartas" | y - painel |
| A3: estado inicial | histórico fechado; lista do deck aberta só quando se chega pelo botão de conversar com o assistente na página do deck; o estado fica no endereço (`panel`), não no navegador | resposta R2 | y - R2 |
| A4: onde as abas valem | também em janela estreita no computador (menos de 56rem), sem contador | resposta das abas | y - abas |
| "Salvar revisão" | feature própria em `.specs/features/deck-revisions/`; até lá cada − / + / × grava na hora | resposta R1 e decisão do coordenador | y - R1 |
| Largura com a gaveta aberta | histórico e lista do deck nunca abrem juntos, então não há conflito | resposta R2 | y - R2 |
| Celular (R3) | as mesmas regras de histórico e lista da tela grande, mantidas as abas | resposta do celular | y - celular |

**Open questions:** none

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
- Melhoria 2, R1: "Deve existir um botão onde se ao clicar cria uma nova revisão, como se fosse uma nova versão, e todas essas alterações passam a persistir nesta nova revisão. A versão anterior continua com o snapshot dela salvo para o cara poder voltar ou poder ver várias versões do deck. [...] para eu poder ver o deck como o deck foi evoluindo com as modificações. Mas seria uma ação que cria, a partir dali, todas as mudanças são aplicadas na nova versão. Os dados anteriores continuariam." - criteria LY3-22 (entregue em `deck-revisions`)
- Melhoria 2, R2: "Histórico começa fechado. A listagem do deck começa aberto se vier pelo clique do botão de conversar com assistente saindo do deck. Se não, também começa fechado. Esse histórico de conversas são as conversas associadas apenas àquele deck, se estiver dentro do contexto de deck. Se não estiver no contexto do deck, são todas as conversas. [...] Se abre o histórico, fecha as cartas. Se abre as cartas, fecha o histórico." - criteria LY3-10, LY3-19
- Melhoria 2, celular: "No Celular deve acompanhar o comportamento da tela grande, como há pouco foi descrito." - criteria LY3-20 (R3 sem resposta própria; o coordenador aplicou R2)
- Melhoria 2, ajuste da estrutura: "Ajuste o painel do deck no assistente, analise os elementos na imagem, e tente deixar estruturalmente mais próximo da proposta." - criteria LY3-13, LY3-17, LY3-18, LY3-24 (a imagem é um recorte da proposta; "Adicionar ao Deck" segue fora pela resposta P2)
- Melhoria 2, rolagem do chat: "a section .assistant-chat .card .assistant-glass não deveria ter scroll, pois está tendo dois scrolls (div.assistant-scroll)." - criteria LY3-25
- Melhoria 3, painel do deck: "As sections .card .deck-detail-section .deck-detail-section--crypt e .card .deck-detail-section .deck-detail-section--library de dentro de aside .assistant-deck .card .assistant-glass deveriam estar dentro de uma div com scroll, semelhante a div.assistant-scroll" - criteria LY3-26
- Melhoria 3, largura das mensagens: "a class a seguir está limitando a apresentação das mensagens no chatbot, que deveriam preencher o espaço completo - ao invés de ficar limitado ao tamanho indicado. Ou não sei se seria a largura de a exemplo assistant_question_3: p,li,dd { max-width: 72ch; }" - criteria LY3-27
- Melhoria 3, respiro da conversa: "coloque um padding à direita, semelhante ao utilizado na esquerda, a caixa de texto está ficando muito colada na barra de rolagem" - criteria LY3-28
- Melhoria 4, carta sugerida: "Na mensagem que sugere a carta, é possível se aproximar do layout proposto na imagem?" - criteria LY3-29
- Melhoria 5, disciplinas no painel: "Nas classes .deck-chip--superior e .deck-chip, retire as bordas e o background." - criteria LY3-30
- Melhoria 5, margem dos ícones: "Remova esse espaçamento nos ícones das disciplinas: svg.icon-krcg { margin-inline-end: var(--space-1); }" - criteria LY3-31
- Melhoria 5, em todo o app: "aplica em todo o app também" - criteria LY3-30, LY3-31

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
10. **LY3-10** The system SHALL abrir a lista do deck ao chegar pelo botão de conversar com o assistente na página do deck e deixá-la fechada nos outros caminhos; "Exibir deck" / "Ocultar deck" SHALL alternar, informando o estado em `aria-expanded`, e o estado SHALL acompanhar o envio de perguntas e a resposta que chega.
11. **LY3-11** The painel SHALL mostrar o nome do deck com link para a página dele e a listagem da página do deck (Cripta e Biblioteca, com as contagens), corrida em uma coluna, com "Prévia" e, em cada carta, os controles existentes de diminuir, quantidade, aumentar e excluir (com a confirmação atual), sem cabeçalho de ações, resumo, filtros ou modos de exibição.
12. **LY3-12** WHEN uma resposta sugere cartas THEN the system SHALL mostrar cada uma num bloco com nome, link, marca de banida e "Prévia", mais "Destacar" só quando a carta está no deck, que mostra o painel (ou a aba "Deck"), leva à linha e a marca; nada disso grava no deck.
13. **LY3-13** The system SHALL mostrar cada parte da resposta num bloco próprio com o rótulo escrito "Fato", "Inferência" ou "Opinião", além da cor, mantendo os números das fontes e os avisos já existentes (conflito, busca degradada, contexto reduzido, citação de carta). O rótulo SHALL ficar numa linha própria acima do texto, com borda e fundo na cor do tipo.
14. **LY3-14** The system SHALL recolher as fontes sob "N fontes citadas", indicando no título, com elas fechadas, quando há fonte não oficial; clicar num número de fonte SHALL abrir a lista na fonte (altera AST-12: antes a lista ficava aberta).
15. **LY3-15** IF a resposta é recusa ou falha THEN the system SHALL mostrar só o motivo do sistema, sem blocos, cartas sugeridas, respostas rápidas nem texto do modelo.
16. **LY3-16** The system SHALL manter a proposta de mudança e o botão "Aplicar" com a confirmação atual.
17. **LY3-17** WHILE há deck, the system SHALL oferecer acima das mensagens quatro atalhos por tema em cartões com título e descrição, em duas colunas quando couber, e, sob a última resposta, até duas respostas rápidas, todos de texto fixo que preenche o campo; WHILE há pergunta pendente SHALL desabilitar os atalhos; sem deck não aparecem.
18. **LY3-18** The system SHALL manter na tela "Nova conversa" (para o mesmo deck, quando houver) e o campo de pergunta com botão de enviar no pé do chat, com Enter para enviar e Shift+Enter para quebrar linha; WHEN a resposta chega SHALL deixar a resposta nova à vista, sem perder o texto digitado nem o estado do painel, da aba e da gaveta. O campo e o botão de enviar (ícone, com nome acessível) SHALL formar uma só caixa, com a ajuda "Enter envia · Shift+Enter quebra linha" abaixo.
19. **LY3-19** The system SHALL manter o histórico fechado ao carregar; "Histórico" SHALL abri-lo e fechá-lo numa gaveta à esquerda que empurra o conteúdo, com as conversas da mais nova para a mais antiga (só as do deck no contexto de um deck, senão todas); abrir o histórico SHALL fechar a lista do deck e abrir a lista SHALL fechar o histórico.
20. **LY3-20** WHILE há deck e a área de conteúdo tem menos de 56rem, the system SHALL mostrar as abas "Assistente" (primeira, à esquerda, aberta por padrão, mesmo vindo do botão do deck) e "Deck", com um painel visível por vez e a aba atual anunciada, sem o botão "Exibir deck"; o histórico segue LY3-19.
21. **LY3-21** The system SHALL dar a esta tela o fundo em gradiente e os cartões de vidro fosco translúcido com desfoque, em classes próprias `assistant-glass*` que não afetem outra tela, com texto em contraste AA e superfície opaca sem suporte a desfoque, com transparência reduzida, contraste alto ou cores forçadas.
22. **LY3-22** WHEN o dono aumenta, diminui ou exclui uma carta no painel THEN the system SHALL usar as mesmas rotas e validações da página do deck, voltar para a mesma conversa com a lista atualizada e mostrar o erro no painel quando a mudança for recusada.
23. **LY3-23** The system SHALL gravar no deck só por ação do usuário (controles do painel ou "Aplicar"), sem gastar cota do assistente na edição manual; a pergunta seguinte usa o deck atualizado e uma proposta feita sobre o deck antigo é recusada como desatualizada.
24. **LY3-24** The system SHALL dar ao painel do chat um cabeçalho com selo, "Assistente", "Contexto: <deck>", "Nova conversa" e "Histórico" lado a lado e as ações secundárias (apagar, chave de provedor) num menu; mostrar a pergunta como balão à direita e a resposta assinada "Assistente"; a carta sugerida com nome, tipo e botões, e as fontes num bloco "Fontes"; o painel do deck SHALL ter o mesmo cabeçalho, visível ao rolar a lista.
25. **LY3-25** WHILE chat e painéis rolam separados, the system SHALL rolar no cartão do chat só a conversa, sem rolagem no próprio cartão nem, com altura suficiente, em `main`.
26. **LY3-26** WHILE o painel do deck rola separado, the system SHALL manter o cabeçalho do painel fixo e rolar cripta e biblioteca numa caixa própria, sem rolagem no cartão do painel.
27. **LY3-27** The system SHALL apresentar as mensagens da conversa na largura útil do painel do chat, mantendo a pergunta como balão limitado à direita e a medida de leitura das demais telas.
28. **LY3-28** WHILE a conversa e a lista do deck rolam, the system SHALL deixar entre o conteúdo e a barra de rolagem o mesmo respiro do lado esquerdo.
29. **LY3-29** WHEN uma resposta sugere cartas THEN the system SHALL mostrar cada uma com miniatura da imagem local (ou quadro neutro sem arquivo), nome em destaque, subtítulo com tipo e clã ou clã e grupo, e os botões de LY3-12 em linha, com ícone.
30. **LY3-30** The system SHALL mostrar as disciplinas, em todas as telas, sem borda nem fundo, distinguindo a superior pela cor e forma do ícone.
31. **LY3-31** The system SHALL mostrar os ícones de disciplina e de tipo, em todas as telas, sem margem à direita, mantendo-os separados do texto e uns dos outros por espaço ou pelo vão do contêiner.

**Independent Test**: abrir o assistente por um deck, perguntar, ocultar o deck, destacar uma carta sugerida, abrir o histórico; em tela estreita, alternar as abas.

---

## Fechamento

- Melhorias declaradas concluídas pelo dono em 2026-12-31; requisitos finais: LY3-01 a LY3-31. Versão 0.6.3.
- Decisões registradas em `.specs/STATE.md`: AD-081 (só o conteúdo rola), AD-082 (estado dos painéis no endereço, não no navegador), AD-083 (disciplinas sem moldura e ícones sem margem em todo o app).

## Sources

- Melhoria 1, pedido do dono: "Em outras telas, a exemplo: gostaria da barra de rolagem apenas dentro do elemento <main id=\"conteudo\"> e não na página toda."
- Melhoria 1, retorno do dono: "atualiza a branch com o código main. não estou mais vendo as melhorias do rodapé". Causa: `b2400d9` e `5465735` (ajuste Q4 de `footer-layout`) ficaram fora do PR 73; trazidos por cherry-pick. O Q4 substitui o pedido anterior de não tocar na versão.
- Melhoria 2: protótipo `/tmp/lt-proto-assistente.html` e imagens `/tmp/lt-proto-img1.jpeg` (celular) e `/tmp/lt-proto-img2.jpeg` (computador). Diferença pedida: chat à esquerda (~70%), deck à direita com botão exibir/ocultar.

---

**Run footer**: `flock /tmp/vtes-test-db.lock env PGHOST=127.0.0.1 PGPORT=5433 PGUSER=postgres PGPASSWORD="$(docker inspect vtes-db --format '{{range .Config.Env}}{{println .}}{{end}}' | sed -n 's/^POSTGRES_PASSWORD=//p')" RAILS_ENV=test PARALLEL_WORKERS=2 bin/rails test test/integration/layout_0_6_3_test.rb test/integration/layout_0_6_3_assistant_test.rb -v | sed "s/#test_/# /; s/_/ /g"`
**Build**: `flock /tmp/vtes-test-db.lock env PGHOST=127.0.0.1 PGPORT=5433 PGUSER=postgres PGPASSWORD="$(docker inspect vtes-db --format '{{range .Config.Env}}{{println .}}{{end}}' | sed -n 's/^POSTGRES_PASSWORD=//p')" RAILS_ENV=test PARALLEL_WORKERS=2 bin/ci`
