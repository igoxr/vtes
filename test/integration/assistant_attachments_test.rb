require "test_helper"

class AssistantAttachmentsTest < ActionDispatch::IntegrationTest
  setup do
    @user = users(:one)
    sign_in_as @user
  end

  test "ATT-02 a file sent with the question is stored with it and named on the page" do
    post assistant_questions_path, params: { question: { content: "o que houve?", attachment: upload("turno 1: bleed") } }
    follow_redirect!

    attachment = Assistant::Attachment.sole
    assert_equal [ @user.id, Assistant::Question.sole.id, "partida.txt" ], [ attachment.user_id, attachment.question_id, attachment.filename ]
    assert_select ".assistant-attachment", /partida\.txt/
  end
end
