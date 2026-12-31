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

  # Everything the app writes while the block runs, at the most talkative level.
  def logs
    out = StringIO.new
    logger = ActiveSupport::Logger.new(out, level: :debug)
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
end
