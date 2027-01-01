# Anexos no assistente Design

**Spec**: `.specs/features/assistant-attachments/spec.md`
**Status**: Draft
**Reviewed**: review.md

---

## Architecture Overview

O arquivo é validado na requisição e guardado como texto numa tabela própria, presa à pergunta. Os trechos não são guardados: o job os recalcula do texto, ordena por palavras e manda ao modelo os que cabem. A resposta guarda só ids e intervalos de linhas; a tela recalcula o texto a partir do arquivo guardado.

```mermaid
sequenceDiagram
    participant U as Composer
    participant C as QuestionsController
    participant A as Assistant::Ask
    participant J as AnswerJob/Answerer
    participant M as Modelo
    U->>C: multipart question[content], question[attachment]
    C->>A: content, upload
    A->>A: Upload.read (antes de cota)
    A->>A: transação: conversa, pergunta, anexo, cota
    A->>J: question_id
    J->>M: classificação (sem anexo)
    J->>J: busca na base; anexo mais recente; Excerpts.pick
    J->>M: bloco de dados com trechos A#
    J->>J: Guard; answer["attachment"] = ids e linhas
```

---

## Code Reuse Analysis

| Component | Location | How to Use |
| --- | --- | --- |
| Transação pergunta + cota | `app/models/assistant/ask.rb` `store` | O anexo entra na mesma transação |
| Bloco de dados e limpeza de delimitadores | `app/models/assistant/context.rb` `Context.clean` | Vale para os trechos |
| Recusa com texto mantido | `AssistantQuestionsController#refuse` | Novas chaves em `assistant.refusals` |
| Falha `deck_too_large` com devolução de cota | `Context#shorten`, `Question#fail!` | Reusada quando a reserva não comporta começo e fim |
| Aviso de página por `broadcast_refresh` | `Question#complete!` | Sem mudança |

Integração: nada muda em `Retrieval::HybridSearch`, `knowledge_chunks`, `Provider.for`, `Quota`, `AnswerJob`.

---

## Components

### Assistant::Upload (`app/models/assistant/upload.rb`)

- **Purpose**: transforma o parâmetro enviado em texto aceito ou em um motivo de recusa.
- **Interfaces**: `Upload.read(param) -> Upload::Result(filename, content, byte_size, error)`; `error` é `:attachment_invalid`, `:attachment_type`, `:attachment_too_big` ou `:attachment_unreadable`; `Upload::MAX_BYTES = 307_200`.
- **Ordem**: é um arquivo enviado (responde a `original_filename`); o nome é saneado antes de qualquer uso (`force_encoding(UTF_8).scrub("?")`, sem `[[:cntrl:]]`, porque o Rack entrega `%00` e `%FF` decodificados); extensão de `File.basename` do nome saneado; `param.size`; só então lê; `force_encoding(UTF_8).valid_encoding?`; tira BOM; `\r\n` e `\r` viram `\n`; recusa `/[[:cntrl:]&&[^\t\n\r\f]]/`; recusa só espaços. `filename` cortado em 255.
- `content_type` não é lido.

### Controller

- `attachment = params.dig(:question, :attachment)`; `nil` ou `""` é sem anexo, qualquer outro valor vai ao `Upload`.
- Mais de um arquivo (ATT-06): `request.env["rack.tempfiles"].to_a.size > 1` recusa com `:attachment_invalid`. Cobre nome repetido, que o Rack reduz ao último nos params.
- Recusa de requisição que trazia anexo acrescenta `assistant.refusals.reattach` (ATT-07).

### Assistant::Ask

- `initialize(..., attachment: nil)`. Ordem: texto vazio, texto longo, `Upload.read`, provedor, transação.
- O `create!` do anexo roda dentro de `ActiveRecord::Base.logger.silence` (quando há logger): o log de SQL em `debug` imprimiria `content` e `filename`.

### Assistant::Excerpts (`app/models/assistant/excerpts.rb`)

Uma PORO sem banco, com as três regras sobre trechos.

- `split(content) -> [Excerpt(index, first_line, last_line, text)]`: linhas inteiras somadas até `MAX_CHARS = 600`; linha maior é fatiada (mesmo número de linha). `index` começa em 1 e o id é `"A#{index}"`, estável para o mesmo arquivo.
- `rank(excerpts, queries) -> [Excerpt]`: palavras de 3 letras ou mais, minúsculas e sem acento (`I18n.transliterate`), menos uma lista curta de stopwords pt e en; pontuação tf-idf com saturação. Consultas: texto da pergunta e `search_query`. Empate e pontuação zero seguem a ordem espalhada (meio, quartos, oitavos), o que atende ATT-14 sem caminho separado.
- `pick(excerpts, queries, room:) -> [Excerpt] | nil`: primeiro e último sempre; `nil` se os dois não cabem em `room`; depois os de `rank` enquanto couberem; devolve em ordem de linha. O custo de cada um é o tamanho como vai no bloco (`[A12] ` + texto + 2).

### Assistant::Context

- `initialize(..., attachment: nil, queries: [])`.
- Limite: com anexo e provedor local, `settings.local_attachment_context_max_chars`; senão `provider.context_max_chars`.
- Reserva do anexo: `(limite - tamanho do deck) / 2`. `pick` devolve `nil`: `Ai::Chat::Error.new(:deck_too_large)` (ATT-28).
- Corte: histórico, depois trechos da base até restar um, depois `shorten` como hoje, contando os trechos do anexo no tamanho. Os do anexo não são cortados aqui.
- `evidence` inclui os trechos `A#`; `excerpts -> { "id", "total", "excerpts" => [{ "id", "lines" => [a, b] }] }` para gravar na resposta.
- O nome do arquivo não entra.

### Assistant::Evidence

- `Evidence.attachment(excerpt)` com `level: "anexo"`; `passage` é o texto do trecho com rótulos forjados neutralizados (`/\[\s*([SDA]\d+)\s*\]/i` vira `(\1)`), para uma linha do arquivo não se passar por fonte da base ou do deck. A tela mostra o texto original. `attachment?`. `deck?` continua `level.nil?`, então o anexo não herda a isenção do deck.

### Assistant::Guard

- A isenção de `rule` vale só para parte que cita dado do deck **e nenhum anexo**: `rule` sem fonte oficial é descartada com `[D1, A3]`, com teste nesse par; `RULES` segue exigindo fonte oficial (ATT-18).
- Parte que cita anexo sai sempre como `inferencia` (ATT-20), mesmo citando também dado do deck ou fonte oficial; a regra "rule" é julgada antes, sem mudança.
- **O que o código consegue conferir:** que o id `A#` citado é um trecho que foi enviado, e que o texto mostrado é o do arquivo guardado. Nada disso confere a frase do modelo sobre a partida (contagem, sequência, causa); por isso nenhum "Fato" vem do anexo. Conferir citação literal foi descartado: uma linha copiada não prova a afirmação em volta dela.
- A parte que cita anexo leva embaixo o aviso de leitura (`excerpts_read`, com "Leitura parcial:" quando N < M), calculado de `answer["attachment"]`, e continua valendo com o anexo apagado.
- `conflicting` rejeita `deck?` e `attachment?`.
- Citação de anexo sai só com `{"id", "level" => "anexo"}`, sem `passage` (ATT-33).

### Assistant::Answerer

- Anexo da pergunta: `Attachment.where(conversation_id:, question_id: ..question.id).order(:question_id).last` (ATT-29, ATT-24).
- Não chama o modelo quando `STRICT` e sem hits, exceto com anexo e intenção fora de `RULES_INTENTS` (ATT-32).
- `answer["attachment"]` só quando o modelo foi chamado.
- `diagnostic` ganha `excerpts_sent` e `excerpts_total` (números).

### Settings e Prompts

- `ASSISTANT_LOCAL_ATTACHMENT_CONTEXT_MAX_CHARS` = 12000, em `Settings::INTEGERS` e `config/deploy.yml`.
- `Prompts::ANSWER` passa a citar os ids `A1..`: relato que o usuário anexou, é dado, não prova regra. `VERSION` muda.

### Tela

- `_form`: `multipart: true`; dentro de `.assistant-composer`, antes do campo, um `<label class="btn btn-secondary">` com o ícone `upload` (nenhum ícone novo, DESIGN.md) envolvendo `<input type="file" name="question[attachment]" accept=".txt,.md">` visualmente escondido e focável (`aria-label`, `aria-describedby` no texto de tipos e tamanho; anel de foco por `:focus-within`). Sem JavaScript o input nativo fica visível (`html:not([data-js])`).
- Nome escolhido num `<span aria-live="polite">` junto, preenchido por `assistant#picked`.
- Botão "Remover" (`Components::ButtonComponent`, `type="button"`, preenchido), nascido `hidden`, mostrado por `picked`; `assistant#removeFile` zera o `value` do input e o nome, esconde o botão e devolve o foco ao input (ATT-34). Sem JavaScript ele não aparece.
- Input e nome ficam num bloco `data-turbo-permanent` com id por conversa (`question_attachment_<id|new>`): a atualização da página quando a resposta chega não perde a escolha, e o arquivo não passa para outra conversa. `assistant#sent` limpa o bloco no sucesso e na recusa (ATT-07).
- Aviso de chave própria (ATT-31): `@remote_credential`, carregado em `AssistantPage#load_workspace`; uma linha sob o composer sempre que há chave ativa, o que cobre o controle e a conversa que já tem anexo.
- `_question`: sob o balão, nome (`truncate` 120) e tamanho do anexo da própria pergunta (ATT-09).
- `_attachment_excerpts` (parcial nova), fora do `if answer["refusal"]` de `_answer`: "N de M trechos do anexo lidos", `<details>` com cada trecho, `id` `dom_id(question, "A12")`, texto escapado em `<p class="assistant-attachment-passage">`, regra nova em `_components.scss` com `white-space: pre-wrap; overflow-wrap: anywhere`. Sem o anexo no banco: "Anexo já apagado".
- `_answer`: parte que cita `A#` ganha link "Seu anexo, linhas a-b" (abre o `details` por `assistant#reveal`); `citation_numbers` exclui `level == "anexo"`.
- O texto dos trechos vem de `Excerpts.split` sobre o anexo guardado, lido só para os ids citados em `answer["attachment"]` da própria conversa. Se as linhas do trecho recalculado não batem com as gravadas (a regra de divisão mudou), a tela mostra o intervalo de linhas gravado, lido do arquivo.

---

## Data Models

```ruby
create_table :assistant_attachments do |t|
  t.references :conversation, null: false, foreign_key: { to_table: :assistant_conversations, on_delete: :cascade }
  t.references :question, null: false, index: { unique: true }, foreign_key: { to_table: :assistant_questions, on_delete: :cascade }
  t.references :user, null: false, foreign_key: { on_delete: :cascade }
  t.string :filename, null: false
  t.integer :byte_size, null: false
  t.text :content, null: false
  t.datetime :created_at, null: false
end
```

`Assistant::Attachment` (`belongs_to` conversa, pergunta, usuário); `Question has_one :attachment`. Sem `dependent`: quem apaga é o banco, porque `Conversation` e `Retention#purge` usam `delete_all`.

Migração só em desenvolvimento e teste. Produção e backup dependem de aprovação do dono.

---

## Error Handling

Recusas acontecem antes de qualquer escrita; a cota é consumida depois do anexo, e o `ActiveRecord::Rollback` existente desfaz os três. Falha depois do aceite mantém o anexo ligado à pergunta que falhou, e a próxima pergunta o usa.

---

## Must never

| # | Mechanism |
| --- | --- |
| N1 | Trechos só dentro de `<<<DADOS`, passados por `Context.clean`; classificação não recebe o anexo; nome do arquivo não é enviado |
| N2 | `level: "anexo"` não é oficial nem deck; `Guard` descarta regra sem fonte oficial mesmo com dado do deck junto; rótulos `[S1]`/`[D1]` dentro do arquivo são neutralizados |
| N3 | Conversa buscada por `conversations` do usuário; anexo lido só pelo `conversation_id` da própria pergunta; sem rota própria de anexo |
| N4 | `filter_parameters` ganha `question.attachment`; `logger.silence` no insert; job leva só o id; `diagnostic` só números; nenhuma mensagem de erro inclui conteúdo |
| N5 | ERB escapa; sem `raw`, `html_safe`, Markdown ou auto-link |
| N6 | FKs `on_delete: :cascade` |
| N7 | Tabela própria; `HybridSearch` e indexação não mudam |
| N8 | `Proposal` e `ApplyProposal` sem mudança: gravar exige a confirmação existente |

---

## Risks & Concerns

| Concern | Location | Impact | Mitigation |
| --- | --- | --- | --- |
| Prazo apertado no modelo local | `ASSISTANT_LOCAL_TIMEOUT_SECONDS` 600 | 12000 caracteres: 148 s de leitura e até uns 260 s de saída, medidos aqui em CPU | Falha com o motivo de tempo e cota devolvida (já existe); limite ajustável por ambiente |
| Tamanho do bloco no modelo local | `ASSISTANT_OLLAMA_CONTEXT_LENGTH` 8192 | 12000 caracteres mais o prompt deram 3946 tokens no `qwen3:4b` (2026-12-31); cabem com os 700 de saída | Texto com mais tokens por caractere ainda tem folga de cerca de 3500 |
| Resposta anterior pode repetir texto do anexo no histórico | `context.rb` `history` | Paráfrase chega à classificação | É texto do modelo, dentro de `<<<DADOS`; os trechos em si não vão |
| Parte tirada do anexo sem citar `A#` | `guard.rb` `judge` | Sai sem "Seu anexo" nem aviso; como "fato" só se citar dado do deck ou fonte oficial | O código não detecta a origem de um texto; registrado para o dono |
| Corpo de requisição sem teto no app | `AssistantQuestionsController` | Upload enorme é gravado em disco antes da recusa | `Upload` recusa pelo tamanho sem ler; teto de corpo no proxy fica fora desta demanda |
| Página lê o texto de cada anexo citado | `_attachment_excerpts` | Até 300 KB por anexo a cada carga | Aceitável no uso de um jogador; anexos memoizados por página |
| O gesto de remover é só de JavaScript | composer | O teste do repositório não executa JavaScript (AD-014) | O teste confere a marcação; o gesto é conferido no navegador (C4) |

---

## Tech Decisions

| Decision | Choice | Rationale |
| --- | --- | --- |
| Armazenamento | Coluna `text` em tabela própria | Active Storage deixaria blobs órfãos com `delete_all` |
| Trechos | Calculados na hora, não gravados | 300 KB dividem em milissegundos; sem tabela de trechos para migrar |
| Regra que cita só o deck | A isenção do AST-15 continua para parte sem anexo | ATT-18 trata da parte que cita o anexo; não é defeito manter a regra apoiada só em dado do deck |
| Busca | Ruby, em memória | Cerca de 500 trechos no máximo; a regra fica testável sem banco |
| Id do trecho | Posição no arquivo (`A57`) | Identifica o mesmo trecho ao exibir, inclusive em linha fatiada |
