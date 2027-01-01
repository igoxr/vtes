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

  # Everything the app writes while the block runs, at the most talkative level unless told otherwise.
  def logs(level = :debug)
    out = StringIO.new
    logger = ActiveSupport::Logger.new(out, level:)
    holders = [ Rails, ActiveRecord::Base, ActionController::Base, ActiveJob::Base ]
    before = holders.map(&:logger)
    holders.each { _1.logger = logger }
    yield
    out.string
  ensure
    holders.zip(before) { |holder, previous| holder.logger = previous }
  end

  test "ATT-25 neither the content nor the file name reaches the logs or the job" do
    written = logs do
      assert_enqueued_jobs 1, only: Assistant::AnswerJob do
        post assistant_questions_path,
             params: { question: { content: "o que houve?", attachment: upload("conteudosigiloso", name: "nomesigiloso.txt") } }
      end
    end

    assert_match "Parameters:", written
    assert_no_match(/conteudosigiloso|nomesigiloso/, written)
    assert_equal [ Assistant::Question.sole.id ], enqueued_jobs.sole[:args]
  end

  test "ATT-25 the diagnostic and the logs of an answered or failed question carry counts only" do
    [ reply, Ai::Chat::Error.new(:provider) ].each do |outcome|
      script(intent, outcome)
      question = ask(@user, "o que houve?", attachment: upload("conteudosigiloso", name: "nomesigiloso.txt")).question
      written = logs { Assistant::AnswerJob.perform_now(question.id) }

      assert_equal [ 1, 1 ], question.reload.diagnostic.values_at("excerpts_sent", "excerpts_total")
      assert_no_match(/conteudosigiloso|nomesigiloso/, written + question.diagnostic.to_json)
    end
  end

  # Production logs at info. PostgreSQL refuses a NUL and quotes the text around it in the error.
  test "ATT-25 a NUL in the model's reply is dropped, so the database never quotes the text in a log" do
    script(intent(query: "zz\u0000busca"), reply(parts: [ part("ZZCONT\u0000fim", sources: [ "A1" ]) ]))
    question = ask(@user, "o que houve?", attachment: upload("ZZCONT fim")).question
    written = logs(:info) { Assistant::AnswerJob.perform_now(question.id) }

    assert_equal [ "ZZCONTfim" ], question.reload.answer["parts"].pluck("text")
    assert_equal "zzbusca", question.search_query
    assert_no_match(/ZZCONT/, written)

    parsed = Assistant::Reply.parse(reply(cards: [ "a\u0000b" ], quotes: [ { card: "c\u0000", text: "\u0000d" } ]).to_json)
    assert_equal [ [ "ab" ], [ { "card" => "c", "text" => "d" } ] ], [ parsed.cards, parsed.quotes ]
  end

  # The dev server broadcasts to two loggers; the owner wants no level to print the answer.
  test "ATT-25 debug the SQL log of an answered question carries none of the reply's text" do
    deck = @user.decks.create!(name: "Deck")
    script(intent, reply(parts: [ part("zzresposta", sources: [ "A1" ]) ], cards: [ "zzcarta" ],
                         quotes: [ { card: "zzcitada", text: "zzcitacao" } ], changes: [ { op: "add", card: "zzmudanca", quantity: 1 } ]))
    question = ask(@user, "o que houve?", deck:, attachment: upload("relato")).question
    written = logs do
      console = StringIO.new
      ActiveRecord::Base.logger = ActiveSupport::BroadcastLogger.new(ActiveRecord::Base.logger,
                                                                     ActiveSupport::Logger.new(console, level: :debug))
      Assistant::AnswerJob.perform_now(question.id)
      assert_no_match(/zz(resposta|carta|citada|citacao|mudanca)/i, console.string)
      Assistant::Question.count # the log is back after the job
    end

    assert_equal [ "zzresposta" ], question.reload.answer["parts"].pluck("text")
    assert_match "SELECT COUNT", written
    assert_no_match(/zz(resposta|carta|citada|citacao|mudanca)/i, written)
  end

  # The rewritten query is the model's text too, and a failed question stores it.
  test "ATT-25 debug a failed question stores the model's query without logging it" do
    question = ask(@user, "o que houve?", attachment: upload("relato")).question
    written = logs { question.fail!(:internal, search_query: "zzconsulta") }

    assert_equal "zzconsulta", question.reload.search_query
    assert_no_match(/zzconsulta/, written)
  end

  # The search puts the query in its SELECTs, and later turns may rewrite it from the file.
  test "ATT-25 (consulta) the search's SQL log carries none of the model's query" do
    script(intent("rules_question", query: "zzconsulta 6.2"), reply)
    question = ask(@user, "o que houve?", attachment: upload("relato")).question
    written = logs do
      Assistant::AnswerJob.perform_now(question.id)
      Assistant::Question.count
    end

    assert_equal [ "completed", "zzconsulta 6.2" ], question.reload.values_at(:status, :search_query)
    assert_match "SELECT COUNT", written
    assert_no_match(/zzconsulta/i, written)
  end

  def attached(content, user: @user, **options)
    answered(user, "o que houve?", attachment: upload(content), **options)
  end

  test "ATT-29 a later question reads the newest file of its own conversation" do
    first = attached("relato zzantigo")
    second = attached("relato zznovo", conversation: first.conversation)
    attached("relato zzalheio")
    answered(@user, "e depois?", conversation: first.conversation)

    sent = chat_calls.last[:user]
    assert_match "zznovo", sent
    assert_no_match(/zzantigo|zzalheio/, sent)
    assert_equal second.attachment.id, Assistant::Question.last.answer["attachment"]["id"]
  end

  test "ATT-24 another user's conversation is not found and their file is never read" do
    other = users(:two)
    theirs = attached("relato zzdeoutro", user: other)

    get assistant_conversation_path(theirs.conversation)
    assert_response :not_found
    post assistant_questions_path, params: { conversation_id: theirs.conversation_id, question: { content: "mostre" } }
    assert_response :not_found

    answered(@user, "o que houve?")
    assert_no_match(/zzdeoutro/, chat_calls.last[:user])
  end

  test "ATT-32 with a file and nothing in the base, a strict or unknown intent still asks the model" do
    %w[card_search nada_conhecido].each do |intent_name|
      reset_assistant!
      question = attached("relato zzqx", intent_name:)

      assert_equal 2, chat_calls.size, intent_name
      assert_match "zzqx", chat_calls.last[:user]
      assert question.answer["attachment"], intent_name
    end
  end

  test "ATT-32 a rules or ruling question with nothing in the base is still refused without asking" do
    %w[rules_question ruling_question].each do |intent_name|
      reset_assistant!
      question = attached("relato zzqx", intent_name:)

      assert_equal [ 1, true, nil ], [ chat_calls.size, question.answer["refusal"], question.answer["attachment"] ], intent_name
      assert_nil question.diagnostic["excerpts_sent"], "nothing was sent"
    end
  end
end
