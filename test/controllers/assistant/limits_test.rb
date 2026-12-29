require "test_helper"

class Assistant::LimitsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = users(:one)
    sign_in_as @user
  end

  test "AST-49 tells the limit and keeps the card search available" do
    day = Assistant::Quota.today(settings: Assistant::Settings.current)
    30.times { Assistant::Quota.consume!(@user.id, day, limit: 30) }

    post assistant_questions_path, params: { question: { content: "mais uma" } }
    assert_response :unprocessable_content
    assert_select ".alert", /limite de 30 perguntas/

    get cards_path
    assert_response :success
  end

  test "AST-50 fails a stale question when the page reads it" do
    question = ask(@user, "uma").question
    travel 901.seconds
    sign_in_as @user

    get assistant_conversation_path(question.conversation)

    assert_equal "queue_timeout", question.reload.error_kind
  end
end
