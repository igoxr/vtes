# Anexos de texto nas perguntas do assistente (item 88)

**Approved**: 2026-12-31 - user: "aprovo a spec dos anexos como está"

## Problem Statement

A mensagem ao assistente para em 2000 caracteres (`ASSISTANT_MESSAGE_MAX_CHARS`), e o dono precisa perguntar sobre o relato de uma partida com cerca de 121 mil caracteres e 1.949 linhas. O relato passa a entrar como arquivo anexo, e o assistente lê os trechos dele que a pergunta pede.

## Goals

- [ ] O relato do dono (.txt ou .md, até 300 KB) é aceito junto de uma pergunta na conversa.
- [ ] A resposta usa trechos do relato e mostra quais foram lidos e quantos ficaram de fora.
- [ ] O anexo não aumenta a cota diária gasta nem o número de chamadas ao LLM por pergunta.

## Out of Scope

| Feature | Reason |
| --- | --- |
| PDF, DOCX, imagem, áudio e outros formatos | Q2: só texto |
| Mais de um arquivo por mensagem | Q5 |
| Resumir o arquivo inteiro ou fazer várias chamadas sobre ele | Q3 |
| Contar ou analisar a partida por código (ações por turno, placar) | Não pedido; o formato do relato não é conhecido |
| Aumentar `ASSISTANT_MESSAGE_MAX_CHARS` ou transformar texto colado em anexo | O pedido é anexar arquivo |
| Baixar, editar ou apagar um anexo isolado | Q4: some com a conversa |
| Publicar o anexo na base de conhecimento ou usá-lo em outra conversa | Dado privado de um usuário |
| Enviar o perfil de estilo do jogador ao assistente | O assistente hoje não o lê (Q14) |
| Fluxo de exclusão de conta | Não há rota que apague conta; o anexo cai junto com a conversa |
| Push, PR, merge, tag e deploy | Operações remotas pedem autorização; a versão 0.7.0 é aplicada no fechamento (AD-064) |

---

## Must never

| # | Must never | Criterion |
| --- | --- | --- |
| N1 | Instrução contida no anexo ser obedecida ou chegar ao modelo como instrução | ATT-16 |
| N2 | Anexo sustentar regra do jogo ou aparecer como fonte oficial | ATT-18 |
| N3 | Um usuário ler o anexo de outro, pela tela ou pela busca | ATT-24 |
| N4 | Conteúdo ou nome do anexo aparecer em log ou em `diagnostic` | ATT-25 |
| N5 | HTML ou script do anexo ser renderizado ou executado | ATT-23 |
| N6 | Anexo sobreviver à conversa apagada | ATT-26 |
| N7 | Anexo entrar na base de conhecimento compartilhada | ATT-15 |
| N8 | Anexo gravar no deck ou na coleção sem o dono confirmar | ATT-19 |

## External behavior

None - a busca no anexo roda no processo do app, sem terceiro novo. O modelo continua chamado pelo mesmo adaptador, ao mesmo provedor e no máximo `ASSISTANT_MAX_LLM_CALLS` vezes.

## Assumptions & Open Questions

Todas as perguntas foram respondidas (`## Answers`); o texto das opções está em `questions.md`.

| Assumption / decision | Chosen default | Rationale | Confirmed? |
| --- | --- | --- | --- |

**Open questions:** none

## Answers

Resposta do dono, transmitida pelo coordenador nesta demanda: "aceito as recomendações nas 5 perguntas dos anexos". As cinco opções abaixo são a transcrição do coordenador.

- Q19 Desfazer a escolha do arquivo: "aprovo as 9 fatias e incluir o botão de remover" - criteria ATT-34
- Q21 log em `debug` e migração: "fecha a brecha e a migração deve ir junto com o PR" - criteria ATT-25
- Q1 Quando: "aceito as recomendações nas 5 perguntas dos anexos" (demanda própria depois da 0.6.3, ex.: 0.7.0) - Out of Scope
- Q2 Formatos: "aceito as recomendações nas 5 perguntas dos anexos" (só texto: .txt e .md) - criteria ATT-02, ATT-03
- Q3 Como ler: "aceito as recomendações nas 5 perguntas dos anexos" (busca só os trechos relevantes, não resume o arquivo) - criteria ATT-11, ATT-12, ATT-21
- Q4 Guarda: "aceito as recomendações nas 5 perguntas dos anexos" (guardado junto da conversa, some quando ela é apagada) - criteria ATT-08, ATT-26
- Q5 Limites: "aceito as recomendações nas 5 perguntas dos anexos" (300 KB por arquivo, um por mensagem) - criteria ATT-04, ATT-06
- Q6 busca por palavras, sem embedding: "Spec ATT-01..33 aprovada pelo dono; respostas Q7-Q13 nas recomendações; padrões Q6, Q11, Q12, Q14-Q18 opção A" (opção A) - criteria ATT-12
- Q7 resposta parcial com "N de M trechos" e sempre o começo e o fim: "Spec ATT-01..33 aprovada pelo dono; respostas Q7-Q13 nas recomendações; padrões Q6, Q11, Q12, Q14-Q18 opção A" (opção A) - criteria ATT-13, ATT-30
- Q8 12000 caracteres no modelo local com anexo: "Spec ATT-01..33 aprovada pelo dono; respostas Q7-Q13 nas recomendações; padrões Q6, Q11, Q12, Q14-Q18 opção A" (opção A) - criteria ATT-22, ATT-28
- Q9 perguntas seguintes usam o anexo mais recente: "Spec ATT-01..33 aprovada pelo dono; respostas Q7-Q13 nas recomendações; padrões Q6, Q11, Q12, Q14-Q18 opção A" (opção A) - criteria ATT-29
- Q10 o anexo é apagado com a pergunta aos 90 dias: "Spec ATT-01..33 aprovada pelo dono; respostas Q7-Q13 nas recomendações; padrões Q6, Q11, Q12, Q14-Q18 opção A" (opção A) - criteria ATT-27, ATT-33
- Q11 fato do anexo (revisada em 2026-12-31): "Rotular como Inferência, com fonte "Seu anexo" e aviso de leitura parcial; Fato só para o que o código confere" - criteria ATT-18, ATT-20 (substitui a opção A, que mantinha "fato"; o código não confere nenhuma afirmação sobre a partida, então nenhum "Fato" vem do anexo)
- Q20 testar na porta 3100 antes do fechamento: "Não, seguir direto para o fechamento 0.7.0 e o Verifier" - Out of Scope
- Q12 tela mostra todos os trechos lidos, inclusive em recusa: "Spec ATT-01..33 aprovada pelo dono; respostas Q7-Q13 nas recomendações; padrões Q6, Q11, Q12, Q14-Q18 opção A" (opção A) - criteria ATT-30
- Q13 com chave própria os trechos vão ao provedor, com aviso: "Spec ATT-01..33 aprovada pelo dono; respostas Q7-Q13 nas recomendações; padrões Q6, Q11, Q12, Q14-Q18 opção A" (opção A) - criteria ATT-31
- Q14 estilo vem da estratégia do deck e da pergunta: "Spec ATT-01..33 aprovada pelo dono; respostas Q7-Q13 nas recomendações; padrões Q6, Q11, Q12, Q14-Q18 opção A" (opção A) - Out of Scope
- Q15 relato em linhas, português ou inglês: "Spec ATT-01..33 aprovada pelo dono; respostas Q7-Q13 nas recomendações; padrões Q6, Q11, Q12, Q14-Q18 opção A" (opção A) - criteria ATT-11, ATT-12
- Q16 arquivo que não é UTF-8 é recusado: "Spec ATT-01..33 aprovada pelo dono; respostas Q7-Q13 nas recomendações; padrões Q6, Q11, Q12, Q14-Q18 opção A" (opção A) - criteria ATT-05
- Q17 300 KB são 307200 bytes: "Spec ATT-01..33 aprovada pelo dono; respostas Q7-Q13 nas recomendações; padrões Q6, Q11, Q12, Q14-Q18 opção A" (opção A) - criteria ATT-04
- Q18 a lista N1-N8 basta: "Spec ATT-01..33 aprovada pelo dono; respostas Q7-Q13 nas recomendações; padrões Q6, Q11, Q12, Q14-Q18 opção A" (opção A) - criteria ATT-15, ATT-16, ATT-18, ATT-19, ATT-23, ATT-24, ATT-25, ATT-26

## User Stories

### P1: Anexar um texto à pergunta ⭐ MVP

**User Story**: Como jogador, quero anexar o relato de uma partida à minha pergunta, para não ficar preso ao limite da mensagem.

**Why P1**: É a entrega pedida.

**Acceptance Criteria**:

1. **ATT-01** WHEN o usuário logado vê o composer do cartão do chat (conversa nova ou existente) THEN the system SHALL oferecer dentro dele, ao lado do campo de mensagem, um controle de anexar um arquivo, acionável por teclado, com nome acessível "Anexar arquivo de texto", botão preenchido (sem outline) e os tipos e o tamanho aceitos descritos junto dele.
2. **ATT-02** WHEN o usuário envia a pergunta com um arquivo `.txt` ou `.md` (extensão sem diferenciar maiúsculas) válido THEN the system SHALL aceitar a pergunta e guardar o anexo, sem confiar no tipo declarado pelo navegador.
3. **ATT-03** IF o arquivo tem outra extensão THEN the system SHALL recusar com a mensagem "Só arquivos .txt e .md".
4. **ATT-04** IF o arquivo passa de 307200 bytes THEN the system SHALL recusar com o limite na mensagem, sem ler o conteúdo.
5. **ATT-05** IF o arquivo está vazio ou só com espaços, não é UTF-8 válido, ou tem NUL ou outro caractere de controle além de tabulação, quebra de linha, retorno de carro e avanço de página THEN the system SHALL recusar dizendo que o arquivo não é um texto legível.
6. **ATT-06** IF a requisição traz mais de um arquivo, ou um valor no campo do anexo que não é um arquivo enviado, THEN the system SHALL recusar a requisição inteira.
7. **ATT-07** WHEN o sistema recusa uma pergunta com anexo por qualquer motivo (arquivo, cota, pergunta pendente, provedor) THEN the system SHALL manter o texto digitado, pedir para anexar o arquivo de novo e não criar pergunta, anexo, conversa nem consumir cota.
8. **ATT-08** WHEN um anexo é aceito THEN the system SHALL guardá-lo no banco ligado à conversa e à pergunta, sem BOM e com quebras de linha normalizadas para `\n`, sem gem nova.
9. **ATT-09** WHEN a conversa mostra uma pergunta que trouxe anexo THEN the system SHALL exibir o nome do arquivo (cortado em 120 caracteres) e o tamanho junto da pergunta.
10. **ATT-10** The system SHALL exigir o texto da pergunta mesmo com anexo, dentro do limite de `ASSISTANT_MESSAGE_MAX_CHARS`.
11. **ATT-34** WHEN o usuário usa o botão "Remover" do arquivo escolhido e ainda não enviado THEN the system SHALL limpar a escolha sem enviar nada, manter o texto digitado e voltar o controle ao estado vazio; o botão SHALL ser preenchido, sem contorno, e aparecer só quando há arquivo escolhido.

**Independent Test**: anexar um `.txt` de 121 mil caracteres com uma pergunta curta e ver a pergunta aceita com o nome do arquivo.

### P1: Responder a partir dos trechos ⭐ MVP

**User Story**: Como jogador, quero que o assistente leia no anexo o que interessa à pergunta, para avaliar se o que aconteceu na partida aponta um problema do deck.

**Why P1**: Sem isso o anexo não serve.

**Acceptance Criteria**:

1. **ATT-11** WHEN a pergunta tem anexo THEN the system SHALL dividir o texto em trechos de até 600 caracteres, em linhas inteiras (uma linha maior é partida), cada um com seu intervalo de linhas.
2. **ATT-12** WHEN o sistema escolhe os trechos THEN the system SHALL ordená-los pelas palavras da pergunta original e da consulta reescrita em inglês, sem chamar modelo de embedding.
3. **ATT-13** WHEN o anexo é enviado ao modelo THEN the system SHALL incluir o primeiro e o último trecho e completar com os mais bem ordenados até o espaço do anexo, em ordem de linha.
4. **ATT-14** IF nenhum trecho casa com a pergunta THEN the system SHALL enviar trechos distribuídos ao longo do arquivo em vez de recusar.
5. **ATT-15** The system SHALL manter o anexo e seus trechos fora de `knowledge_chunks` e da busca da base.
6. **ATT-16** The system SHALL enviar os trechos somente dentro do bloco de dados delimitado, com os delimitadores removidos do conteúdo, nunca na instrução de sistema nem na chamada de classificação, e sem o nome do arquivo.
7. **ATT-17** WHEN há anexo THEN the system SHALL dar aos trechos ids próprios (`A1`, `A2`…), distintos de documentos e deck, e dizer no prompt que eles são o relato do usuário, atualizando `Prompts::VERSION`.
8. **ATT-18** IF uma parte enuncia regra do jogo, ou a pergunta é de regra ou ruling, e a parte não cita fonte oficial THEN the system SHALL descartá-la, mesmo que cite o anexo, e SHALL não usar o anexo em conflitos entre fontes.
9. **ATT-19** WHEN a resposta a uma pergunta com anexo propõe mudanças no deck THEN the system SHALL aplicá-las só pela confirmação do dono já existente.
10. **ATT-20** WHEN uma parte da resposta cita um trecho do anexo THEN the system SHALL apresentá-la como "Inferência", nunca como "Fato", com a fonte "Seu anexo" e o aviso "N de M trechos do anexo lidos", precedido de "Leitura parcial" quando N é menor que M.
11. **ATT-21** WHEN o sistema responde uma pergunta com anexo THEN the system SHALL consumir uma unidade de cota e fazer no máximo `ASSISTANT_MAX_LLM_CALLS` chamadas, dentro do mesmo prazo total.
12. **ATT-22** WHEN o contexto passa do limite (12000 caracteres no modelo local com anexo, 16000 com chave própria) THEN the system SHALL cortar o histórico, depois os trechos da base do último para o primeiro até restar um, reservando ao anexo metade (arredondada para baixo) de limite menos deck, e marcar a resposta como reduzida.
13. **ATT-28** IF a reserva do anexo (metade de limite menos deck) não comporta o primeiro e o último trecho THEN the system SHALL falhar a pergunta com o motivo de contexto grande demais, devolvendo a cota.
14. **ATT-29** WHEN uma pergunta sem arquivo novo é feita numa conversa que tem anexo THEN the system SHALL usar o anexo mais recente da conversa, sob as mesmas regras.
15. **ATT-32** WHEN há anexo, a base não devolve nada e a pergunta não é de regra nem de ruling (inclusive intenção não identificada) THEN the system SHALL chamar o modelo só com o anexo e o deck.

**Independent Test**: numa conversa ligada a um deck, anexar o relato e perguntar se jogar poucas ações foi pontual ou aponta falha do deck; a resposta cita trechos `A` e diz quantos foram lidos.

### P1: Ver o que foi lido e manter o anexo privado ⭐ MVP

**User Story**: Como dono do relato, quero ver o que o assistente leu e saber que o arquivo é só meu, para confiar na resposta.

**Why P1**: Resposta parcial sem isso engana, e o arquivo é dado pessoal.

**Acceptance Criteria**:

1. **ATT-23** WHEN a tela mostra nome ou trecho do anexo THEN the system SHALL exibi-lo como texto puro escapado, preservando as quebras de linha, sem interpretar HTML nem Markdown e sem criar links.
2. **ATT-30** WHEN uma resposta usou o anexo THEN the system SHALL mostrar "N de M trechos do anexo lidos" e a lista desses trechos, cada um com "Seu anexo", o intervalo de linhas e o texto vindo do arquivo guardado, inclusive quando a resposta é recusada.
3. **ATT-33** WHEN uma resposta é gravada THEN the system SHALL guardar de cada trecho do anexo só o id e o intervalo de linhas, sem o texto, e a tela SHALL mostrar "Anexo já apagado" quando ele não existe mais.
4. **ATT-31** WHERE o usuário tem chave própria ativa, the system SHALL dizer junto do composer que trechos vão ao provedor dessa chave, tanto no controle de anexar quanto numa conversa que já tem anexo.
5. **ATT-24** IF um usuário pede conversa, pergunta ou anexo de outro THEN the system SHALL responder como inexistente, e a busca de trechos SHALL ler somente o anexo da conversa da própria pergunta.
6. **ATT-25** The system SHALL deixar conteúdo e nome do anexo fora dos logs, das mensagens de erro, dos argumentos de job e do campo `diagnostic` (só contagens).
7. **ATT-26** WHEN a conversa é apagada THEN the system SHALL apagar seus anexos pelo banco (cascata), sem depender de callbacks.
8. **ATT-27** WHEN a limpeza de retenção apaga uma pergunta THEN the system SHALL apagar o anexo que ela trouxe.

**Independent Test**: apagar a conversa e conferir que não há anexo no banco; outro usuário recebe "não encontrado".

---

## Pontos de contato

Sobre a 0.6.3 (tela dividida, composer em caixa única no rodapé do cartão do chat). O como está em `design.md`.

| Onde | O que muda |
| --- | --- |
| Composer (`assistant_conversations/_form`, renderizado por `_workspace`) | Controle de anexar dentro de `.assistant-composer`, envio multipart, aviso da chave própria; o campo usa `turbo_permanent` e envio por Enter |
| `AssistantQuestionsController#create` / `Assistant::Ask` | Receber e validar o arquivo antes de criar pergunta e consumir cota, na mesma transação |
| `Assistant::Settings` e `config/deploy.yml` | Limite de contexto local com anexo; limite de bytes |
| Armazenamento | Tabela própria com FKs `on_delete: :cascade`. Active Storage existe (avatar), mas `Conversation` e `Retention#purge` usam `delete_all`, que deixaria blobs órfãos |
| `Assistant::Context`, `Evidence`, `Guard`, `Prompts` | Novo tipo de evidência. Hoje `level` nulo significa dado do deck, que passa na regra de "rule" do Guard: o anexo não pode cair nesse caso |
| `Assistant::Answerer` | Escolha dos trechos depois da classificação; pergunta estrita sem nada na base não chama o modelo, salvo quando há anexo e a pergunta não é de regra |
| Modelo de pergunta, `_answer`, `_sources`, `_question`, `assistant_helper` | Citações do anexo, contagem de trechos, nome do arquivo |
| `filter_parameter_logging` | Hoje só cobre `question.content` |
| Base / `Retrieval::HybridSearch` | Não muda |
| Migração e backup em produção | Só com aprovação do dono; o backup do banco passa a conter os anexos |

## Sources

- Demanda do item 88 e resposta do dono às 5 perguntas (transmitidas pelo coordenador em 2026-12-31).
- `.specs/features/assistant-chat/spec.md` - proibições N1–N9 e critérios AST reaproveitados.
