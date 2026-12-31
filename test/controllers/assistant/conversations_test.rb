require "test_helper"

class Assistant::ConversationsTest < ActionDispatch::IntegrationTest
  include ActiveJob::TestHelper

  setup do
    @user = users(:one)
    @other = users(:two)
    sign_in_as @user
  end

  test "AST-01 a visitor is sent to sign-in from every assistant page and action" do
    conversation = answered(@user).conversation
    sign_out

    [ -> { get assistant_path }, -> { get assistant_conversation_path(conversation) },
      -> { post assistant_questions_path, params: { question: { content: "oi" } } },
      -> { delete assistant_conversation_path(conversation) } ].each do |request|
      request.call
      assert_redirected_to new_session_path
    end
    assert_equal 1, Assistant::Question.count
  end

  test "AST-02 lists the user's conversations newest first, with the field and the empty text" do
    get assistant_path
    assert_select "textarea[name='question[content]']"
    assert_select "p", /Pergunte sobre regras, cartas, rulings/

    answered(@user, "Primeira pergunta")
    answered(@user, "Segunda pergunta")
    answered(@other, "Pergunta alheia")
    get assistant_path

    assert_equal [ "Segunda pergunta", "Primeira pergunta" ], css_select("ul.list-unstyled a").map { _1.text.strip }
  end

  test "AST-03 the owner's deck page opens a conversation linked to that deck" do
    deck = @user.decks.create!(name: "Meu Lasombra")
    get deck_path(deck)
    assert_select "a[href=?]", assistant_path(deck_id: deck.id, panel: "deck"), "Perguntar ao assistente"

    get assistant_path(deck_id: deck.id)
    assert_select "input[name=deck_id][value=?]", deck.id.to_s
    assert_select "a[href=?]", deck_path(deck), "Meu Lasombra"

    post assistant_questions_path, params: { deck_id: deck.id, question: { content: "Como melhorar?" } }
    conversation = Assistant::Conversation.sole
    assert_equal deck, conversation.deck
    follow_redirect!
    assert_select "a[href=?]", deck_path(deck), "Meu Lasombra"
  end

  test "AST-03 the button is not offered to who does not own the deck" do
    deck = @other.decks.create!(name: "Público", public: true)
    get deck_path(deck)

    assert_select "a[href^=?]", assistant_path, count: 0, text: "Perguntar ao assistente"
  end

  test "AST-04 stores the question, queues a job with ids only and replaces the waiting state" do
    assert_enqueued_jobs 1, only: Assistant::AnswerJob do
      post assistant_questions_path, params: { question: { content: "Quantas cartas?" } }
    end
    question = Assistant::Question.sole
    assert_equal [ question.id ], enqueued_jobs.sole["arguments"]
    follow_redirect!
    assert_select "#assistant_question_#{question.id} .assistant-waiting"
    assert_select "turbo-cable-stream-source"

    script(intent, reply(parts: [ part("Comece pela cripta.") ]))
    stream = question.conversation.to_gid_param
    assert_broadcasts(stream, 1) { perform_enqueued_jobs only: Assistant::AnswerJob }

    get assistant_conversation_path(question.conversation)
    assert_select ".assistant-waiting", count: 0
    assert_select "p", /Comece pela cripta\./
  end

  test "AST-05 refuses a blank or too long question, keeping the text and the quota" do
    post assistant_questions_path, params: { question: { content: "   " } }
    assert_response :unprocessable_content
    assert_select "[role=alert]", "Escreva uma pergunta."

    long = "a" * 2001
    post assistant_questions_path, params: { question: { content: long } }
    assert_response :unprocessable_content
    assert_select "[role=alert]", "A pergunta passa do máximo de 2000 caracteres."
    assert_select "textarea", text: long

    assert_equal 0, Assistant::Question.count
    assert_equal 0, Assistant::Quota.used(@user.id, Assistant::Quota.today)
  end

  test "AST-06 refuses a second question while one is pending" do
    post assistant_questions_path, params: { question: { content: "Primeira" } }
    post assistant_questions_path, params: { question: { content: "Segunda" } }

    assert_response :unprocessable_content
    assert_select "[role=alert]", "Aguarde a resposta da pergunta anterior."
    assert_equal [ "Primeira" ], Assistant::Question.pluck(:content)
    assert_equal 1, Assistant::Quota.used(@user.id, Assistant::Quota.today)
  end

  test "AST-07 another user's conversation and deck are not found" do
    theirs = answered(@other).conversation
    deck = @other.decks.create!(name: "Alheio", public: true)

    get assistant_conversation_path(theirs)
    assert_response :not_found
    delete assistant_conversation_path(theirs)
    assert_response :not_found
    post assistant_questions_path, params: { conversation_id: theirs.id, question: { content: "oi" } }
    assert_response :not_found
    post assistant_questions_path, params: { deck_id: deck.id, question: { content: "oi" } }
    assert_response :not_found
    get assistant_path(deck_id: deck.id)
    assert_response :not_found
    assert_equal 1, Assistant::Question.count
  end

  test "AST-08 deleting a conversation removes its questions and keeps the daily count" do
    conversation = answered(@user).conversation
    get assistant_conversation_path(conversation)
    assert_select "form[data-turbo-confirm]"

    delete assistant_conversation_path(conversation)

    assert_redirected_to assistant_path
    assert_equal [ 0, 0 ], [ Assistant::Conversation.count, Assistant::Question.count ]
    assert_equal 1, Assistant::Quota.used(@user.id, Assistant::Quota.today)
  end

  test "AST-10 a conversation outlives its deck and says it is gone" do
    deck = @user.decks.create!(name: "Efêmero")
    conversation = answered(@user, deck:).conversation
    deck.destroy!

    get assistant_conversation_path(conversation)

    assert_response :success
    assert_select ".alert-warning", /O deck desta conversa foi apagado/
    assert answered(@user, "E agora?", conversation: conversation.reload).completed?
  end
end
