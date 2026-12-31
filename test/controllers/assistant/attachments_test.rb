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
end
