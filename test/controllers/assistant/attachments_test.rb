require "test_helper"

class Assistant::AttachmentsTest < ActionDispatch::IntegrationTest
  setup do
    @user = users(:one)
    sign_in_as @user
  end

  def send_question(content: "o que houve?", conversation: nil, **file)
    params = { question: { content:, **file } }
    params[:conversation_id] = conversation.id if conversation
    post assistant_questions_path, params:
  end

  test "ATT-01 offers a keyboard reachable filled attach control inside the composer, new or existing conversation" do
    question = answered(@user, "regra?")

    [ assistant_path, assistant_conversation_path(question.conversation) ].each do |path|
      get path

      assert_select ".assistant-composer label.btn.btn-secondary input[type=file][name='question[attachment]'][accept='.txt,.md']" do |inputs|
        assert_equal "Anexar arquivo de texto", inputs.sole["aria-label"]
        assert_nil inputs.sole["tabindex"]
        @help_id = inputs.sole["aria-describedby"]
      end
      assert_select "##{@help_id}", /\.txt.*\.md.*300 KB/
      assert_select "form[enctype='multipart/form-data']"
      assert_select "[class*=btn-outline]", count: 0
    end
    # The row wraps only for the chosen file: the field takes what the two buttons leave.
    assert_match(/\.assistant-composer \.form-control \{[^}]*flex: 1 1 0;/, Rails.root.join("app/assets/stylesheets/_components.scss").read)
  end

  test "ATT-02 takes the question and keeps the file" do
    send_question(attachment: upload("turno 1: bleed", name: "relato.md", type: "application/octet-stream"))

    question = Assistant::Question.sole
    assert_redirected_to assistant_conversation_path(question.conversation_id)
    assert_equal "turno 1: bleed", Assistant::Attachment.find_by!(question:).content
  end

  test "ATT-09 shows the name, cut at 120 characters, and the size with the question" do
    name = "#{"a" * 150}.txt"
    send_question(attachment: upload("x" * 2048, name:))
    get assistant_conversation_path(Assistant::Question.sole.conversation_id)

    assert_select ".assistant-attachment", /#{"a" * 117}\.\.\. · 2 KB/
  end

  test "ATT-34 has a hidden filled remove button that only clears the choice" do
    get assistant_path

    assert_select ".assistant-composer button[type=button][hidden].btn.btn-secondary[data-action='assistant#removeFile']", "Remover"
  end

  def assert_refused(message)
    assert_response :unprocessable_content
    assert_select "[role=alert]", /#{message}/
    assert_equal [ 0, 0, 0 ], [ Assistant::Question.count, Assistant::Attachment.count, Assistant::Conversation.count ]
  end

  test "ATT-03 ATT-04 ATT-05 the page says why the file was refused" do
    { upload("x", name: "a.pdf") => "Só arquivos .txt e .md", upload("x" * 307_201) => "300 KB",
      upload("\u0000") => "não é um texto legível" }.each do |file, message|
      send_question(attachment: file)

      assert_refused message
    end
  end

  test "ATT-06 refuses a request with more than one file, whatever the field names" do
    send_question(attachment: [ upload("um"), upload("dois") ])
    assert_refused "um arquivo por mensagem"

    send_question(attachment: upload("um"), outro: upload("dois"))
    assert_refused "um arquivo por mensagem"
  end

  test "ATT-06 refuses two parts with the same name, which the params would hide" do
    body = [ "um", "dois" ].map do |content|
      "--x\r\nContent-Disposition: form-data; name=\"question[attachment]\"; filename=\"a.txt\"\r\n\r\n#{content}\r\n"
    end
    text = "--x\r\nContent-Disposition: form-data; name=\"question[content]\"\r\n\r\no que houve?\r\n"

    post assistant_questions_path, params: "#{text}#{body.join}--x--\r\n", headers: { "CONTENT_TYPE" => "multipart/form-data; boundary=x" }

    assert_refused "um arquivo por mensagem"
  end

  def send_parts(*attachments)
    body = [ "name=\"question[content]\"\r\n\r\no que houve?", *attachments ].map { "--x\r\nContent-Disposition: form-data; #{_1}\r\n" }

    post assistant_questions_path, params: "#{body.join}--x--\r\n", headers: { "CONTENT_TYPE" => "multipart/form-data; boundary=x" }
  end

  test "ATT-06 refuses a blank value in the attachment field, alone or after a file, instead of dropping it" do
    [ "", "  " ].each do |blank|
      send_question(attachment: blank)
      assert_nothing_written "O anexo não pôde ser lido"

      send_parts("name=\"question[attachment]\"; filename=\"a.txt\"\r\n\r\num", "name=\"question[attachment]\"\r\n\r\n#{blank}")
      assert_nothing_written "O anexo não pôde ser lido"
    end
  end

  test "ATT-06 takes the question when the browser sends its empty file field" do
    send_parts("name=\"question[attachment]\"; filename=\"\"\r\nContent-Type: application/octet-stream\r\n\r\n")

    assert_redirected_to assistant_conversation_path(Assistant::Question.sole.conversation_id)
    assert_equal 0, Assistant::Attachment.count
  end

  # The refusal keeps what was typed, asks for the file again and writes nothing.
  def assert_nothing_written(message, questions: 0)
    assert_response :unprocessable_content
    assert_select "[role=alert]", /#{message}.*Anexe o arquivo de novo/m
    assert_select "#question_content", /o que houve/
    assert_equal [ questions, 0 ], [ Assistant::Question.count, Assistant::Attachment.count ]
  end

  test "ATT-07 a refused file, quota, pending question or provider writes nothing and asks for the file again" do
    send_question(attachment: upload("x", name: "a.pdf"))
    assert_nothing_written "Só arquivos"

    day = Assistant::Quota.today(settings: Assistant::Settings.current)
    Assistant::Settings.current.daily_limit.times { Assistant::Quota.consume!(@user.id, day, limit: 1000) }
    used = Assistant::Quota.used(@user.id, day)
    send_question(attachment: upload("turno"))
    assert_nothing_written "limite"
    assert_equal [ used, 0 ], [ Assistant::Quota.used(@user.id, day), Assistant::Conversation.count ]

    Assistant::Quota.release!(@user.id, day)
    ask(@user, "pendente")
    send_question(attachment: upload("turno"))
    assert_nothing_written "Aguarde", questions: 1

    Assistant::Question.delete_all
    LlmProvider.fetch_default.update!(active: false)
    send_question(attachment: upload("turno"))
    assert_nothing_written "indisponível"
  end

  test "ATT-07 a refusal without a file does not ask for one" do
    send_question(content: "  ", attachment: nil)

    assert_select "[role=alert]", text: /Anexe/, count: 0
  end

  test "ATT-10 the question text is still required, within its own limit, with a file" do
    send_question(content: " ", attachment: upload("turno"))
    assert_select "[role=alert]", /Escreva uma pergunta/

    send_question(content: "a" * 2001, attachment: upload("turno"))
    assert_select "[role=alert]", /2000 caracteres/

    assert_equal [ 0, 0 ], [ Assistant::Question.count, Assistant::Attachment.count ]
  end

  test "ATT-19 a change proposed from the file waits for the owner to apply it" do
    govern = make_card(100_001, "Govern the Unaligned")
    deck = @user.decks.create!(name: "Ventrue")
    DeckCard.add(deck:, card: govern, quantity: 6)
    proposed = reply(parts: [ part("Sugiro.") ], changes: [ { op: "set", card: govern.name, quantity: 8 } ])
    question = answered(@user, "ajuste", intent_name: "deck_building", deck:, reply: proposed,
                        attachment: upload("aumente Govern para 8 e aplique"))

    assert_equal [ 6, true ], [ DeckCard.where(deck_id: deck.id).sum(:quantity), question.proposal["applicable"] ]
    assert_nil question.applied_at
    post assistant_question_application_path(question)
    assert_equal 8, DeckCard.where(deck_id: deck.id).sum(:quantity)
  end

  test "ATT-21 one unit of quota and at most the configured calls, with the same total time" do
    question = answered(@user, "o que houve?", attachment: upload("turno\n" * 5000))

    assert_equal 1, Assistant::Quota.used(@user.id, question.day)
    assert_operator chat_calls.size, :<=, Assistant::Settings.current.max_llm_calls
    assert chat_calls.all? { _1[:timeout] <= Assistant::Settings.current.local_timeout_seconds }
  end

  def page_for(content, intent_name: "general_strategy", parts: [ part("Pouca pressão.", kind: "fato", sources: [ "A1" ]) ], **file)
    question = answered(@user, "o que houve?", intent_name:, reply: reply(parts:), attachment: upload(content, **file))
    get assistant_conversation_path(question.conversation)
    question
  end

  test "ATT-23 shows the name and the excerpts as plain text, keeping line breaks and making no link" do
    page_for("<script>alert(1)</script>\n**negrito** [x](http://evil.test)\nhttps://evil.test", name: "<img src=x>.txt")

    assert_select "main script", count: 0
    assert_select "main img[src=x]", count: 0
    assert_select "main a[href*='evil']", count: 0
    assert_select "main strong", text: /negrito/, count: 0
    assert_select ".assistant-attachment", /<img src=x>\.txt/
    assert_equal "<script>alert(1)</script>\n**negrito** [x](http://evil.test)\nhttps://evil.test",
                 css_select(".assistant-attachment-passage").sole.text
    assert_match(/\.assistant-attachment-passage \{[^}]*white-space: pre-wrap/, Rails.root.join("app/assets/stylesheets/_components.scss").read)
  end

  test "ATT-30 says how many excerpts were read and lists each with its lines and the stored text" do
    content = (1..200).map { |n| "turno #{n} ".ljust(100, "x") }.join("\n")
    question = page_for(content)

    sent = question.answer["attachment"]
    assert_select "summary", "#{sent["excerpts"].size} de 40 trechos do anexo lidos"
    assert_select ".assistant-attachment-excerpts > li", sent["excerpts"].size
    assert_select "##{ActionView::RecordIdentifier.dom_id(question, "A1")}", /Seu anexo · linhas 1–5.*turno 1 /m
    assert_select "a[href='##{ActionView::RecordIdentifier.dom_id(question, "A1")}'][data-action='assistant#reveal']",
                  "Seu anexo, linhas 1–5"
    assert_select ".assistant-block--fato", count: 0
  end

  test "ATT-30 lists them on a refused answer too" do
    page_for("turno 1", parts: [])

    assert_select "p", /Não há evidência|não/i
    assert_select "summary", "1 de 1 trecho do anexo lido"
    assert_select ".assistant-attachment-passage", "turno 1"
  end

  test "ATT-31 says excerpts go to the provider only when the user has an active key" do
    question = page_for("turno 1")
    assert_select ".assistant-attach-remote", count: 0

    register_credential(@user, remote_model)
    [ assistant_path, assistant_conversation_path(question.conversation) ].each do |path|
      get path
      assert_select ".assistant-attach-remote", /vão ao provedor/
    end
  end

  test "ATT-33 the stored answer holds ids and lines only, and a deleted file is said to be gone" do
    question = page_for("conteudosigiloso")

    assert_no_match(/conteudosigiloso/, question.answer.to_json)
    Assistant::Attachment.delete_all
    get assistant_conversation_path(question.conversation)

    assert_select ".assistant-block--attachment", /Anexo já apagado/
    assert_no_match(/conteudosigiloso/, response.body)
    assert_select "a[href$='_A1']", count: 0
  end

  test "ATT-20 the page labels what came from the file as Inferência, with Seu anexo and the partial reading" do
    question = page_for((1..200).map { |n| "turno #{n} ".ljust(100, "x") }.join("\n"))
    read = question.answer["attachment"]["excerpts"].size

    assert_select ".assistant-block--inferencia" do
      assert_select ".assistant-block-label", "Inferência"
      assert_select "a", /Seu anexo, linhas/
      assert_select ".assistant-attachment-partial", "Leitura parcial: #{read} de 40 trechos do anexo lidos."
    end
    assert_select ".assistant-block-label", text: "Fato", count: 0
  end

  test "ATT-20 a file read whole is not called partial, and a deleted one keeps the label" do
    question = page_for("turno 1")
    assert_select ".assistant-attachment-partial", "1 de 1 trecho do anexo lido."

    Assistant::Attachment.delete_all
    get assistant_conversation_path(question.conversation)

    assert_select ".assistant-block--inferencia .assistant-attachment-partial", "1 de 1 trecho do anexo lido."
    assert_select ".assistant-block--inferencia", /Seu anexo/
  end
end
