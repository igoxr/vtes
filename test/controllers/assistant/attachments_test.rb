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
end
