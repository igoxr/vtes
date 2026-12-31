require "test_helper"

class Assistant::LimitsTest < ActiveJob::TestCase
  setup { @user = users(:one) }

  def settings(env = {}) = Assistant::Settings.from_env(env.transform_keys(&:to_s))
  def used = Assistant::Quota.used(@user.id, Assistant::Quota.today(settings:))

  def answer(question)
    Assistant::AnswerJob.perform_now(question.id)
    question.reload
  end

  test "AST-48 fails with the cause and keeps the question for resending" do
    script(Ai::Chat::Error.new(:network))
    question = answer(ask(@user, "uma").question)

    assert_equal [ "failed", "network", "uma" ], [ question.status, question.error_kind, question.content ]
  end

  test "AST-48 counts the total time from the start of the job, across calls" do
    script(lambda {
      travel 601.seconds
      intent("general_strategy")
    })
    question = answer(ask(@user, "uma").question)

    assert_equal "timeout", question.error_kind
    assert_equal 1, chat_calls.size
  end

  test "AST-48 makes no more model calls than ASSISTANT_MAX_LLM_CALLS" do
    question = ask(@user, "uma").question
    question.start!

    record = Assistant::Answerer.new(question, settings: settings(ASSISTANT_MAX_LLM_CALLS: "1")).call

    assert_equal "unknown", record[:intent]
    assert chat_calls.size <= 1
  end

  test "AST-48 fails an answer that arrives after the total time, and AST-51 returns its quota" do
    script(intent("general_strategy"), lambda {
      travel 700.seconds
      reply(parts: [ part("tarde") ])
    })
    question = answer(ask(@user, "uma").question)

    assert_equal [ "failed", "timeout", nil ], [ question.status, question.error_kind, question.answer ]
    assert_equal 0, used
  end

  test "AST-53 counts the tokens of an answer that was cut" do
    script(intent("general_strategy"), Ai::Chat::Error.new(:invalid_output, input_tokens: 5000, output_tokens: 16_000))
    question = answer(ask(@user, "uma").question)

    assert_equal [ 5010, 16_005 ], [ question.input_tokens, question.output_tokens ]
  end

  test "AST-49 counts the day in the default zone when the configured one does not exist" do
    assert_equal "America/Sao_Paulo", settings(ASSISTANT_LIMIT_TIME_ZONE: "Lua/Base").limit_time_zone
  end

  test "AST-48 fails a question that cannot be queued" do
    original = Assistant::AnswerJob.method(:perform_later)
    Assistant::AnswerJob.define_singleton_method(:perform_later) { |*| raise "fila fora" }
    question = ask(@user, "uma").question

    assert_equal [ "failed", "enqueue" ], [ question.reload.status, question.error_kind ]
  ensure
    Assistant::AnswerJob.define_singleton_method(:perform_later, original)
  end

  test "AST-49 refuses past the daily limit of the configured zone, saying the limit" do
    one = settings(ASSISTANT_DAILY_LIMIT: "1")
    answer(ask(@user, "uma", settings: one).question)

    assert_equal :limit, ask(@user, "duas", settings: one).error
    assert_equal 1, Assistant::Question.count
    travel 25.hours
    assert ask(@user, "três", settings: one).ok?
  end

  test "AST-50 fails what waited too long in the queue or ran past its time" do
    waiting = ask(@user, "uma").question
    travel 901.seconds
    Assistant::Retention.new.expire
    assert_equal "queue_timeout", waiting.reload.error_kind

    running = ask(@user, "duas").question
    running.start!
    travel 659.seconds
    Assistant::Retention.new.expire
    assert running.reload.pending?
    travel 2.seconds
    Assistant::Retention.new.expire
    assert_equal "timeout", running.reload.error_kind
  end

  test "AST-51 gives the quota back exactly once" do
    answer(ask(@user, "uma").question)
    question = ask(@user, "duas").question
    assert_equal 2, used

    2.times { question.fail!(:timeout) }
    answer(question)

    assert_equal 1, used
  end

  test "AST-52 runs on its own queue, with its own worker" do
    assert_equal "assistant", Assistant::AnswerJob.new.queue_name
    workers = ActiveSupport::ConfigurationFile.parse(Rails.root.join("config/queue.yml"))["production"]["workers"]
    # As the worker reads them: a list, or one literal queue name.
    queues = workers.map { SolidQueue::Worker.new(**_1.symbolize_keys).queues }

    assert_includes queues, [ "assistant" ]
    assert_includes queues, %w[default solid_queue_recurring]
    assert_equal 1, queues.flatten.count("assistant")
    assert_not_includes queues.flatten, "*"
  end

  test "AST-53 records how a completed and a failed question were produced" do
    register_credential(@user, remote_model.tap { _1.update!(input_price_per_mtok: 100_000, output_price_per_mtok: 200_000) })
    done = answer(ask(@user, "uma").question)

    assert_equal [ @user.id, "general_strategy", "deck", "gateway", "modelo-x", Assistant::Prompts::VERSION ],
                 done.values_at(:user_id, :intent, :search_query, :provider, :model, :prompt_version)
    assert_equal [ 20, 10, 4 ], [ done.input_tokens, done.output_tokens, done.estimated_cost.to_i ]
    assert [ done.retrieved, done.retrieval_ms, done.generation_ms ].none?(&:nil?)

    script(intent("general_strategy"), Ai::Chat::Error.new(:quota))
    failed = answer(ask(@user, "duas").question)
    assert_equal [ "failed", "quota", "general_strategy", 10, 2 ],
                 [ failed.status, failed.error_kind, failed.intent, failed.input_tokens, failed.estimated_cost.to_i ]
  end

  test "AST-54 writes no question or answer text to the log" do
    log = StringIO.new
    logger = ActiveSupport::Logger.new(log)
    logger.level = :info
    Rails.logger.broadcast_to(logger)
    script(intent("general_strategy"), reply(parts: [ part("resposta-sigilosa", kind: "opiniao") ]))
    perform_enqueued_jobs { ask(@user, "pergunta-sigilosa") }
    script(Ai::Chat::Error.new(:timeout))
    perform_enqueued_jobs { ask(@user, "outra-sigilosa") }
    Rails.logger.stop_broadcasting_to(logger)

    assert_equal %w[completed failed], Assistant::Question.order(:id).map(&:status)
    assert_match "Assistant::AnswerJob", log.string
    assert_no_match "sigilosa", log.string
  end

  test "AST-56 has every parameter passed by the deploy and by the local stack" do
    deploy = Rails.root.join("config/deploy.yml").read
    Assistant::Settings::Values.members.each { assert_match "ASSISTANT_#{_1.upcase}:", deploy }
    %w[PRIMARY_KEY DETERMINISTIC_KEY KEY_DERIVATION_SALT].each { assert_match "ACTIVE_RECORD_ENCRYPTION_#{_1}", deploy }
    assert_match "ASSISTANT_|ACTIVE_RECORD_ENCRYPTION_", Rails.root.join("bin/stack").read
  end

  test "AST-57 purges old questions and the conversations left empty" do
    old = answer(ask(@user, "antiga").question)
    travel 89.days
    recent = answer(ask(@user, "recente").question)
    travel 2.days

    Assistant::PurgeJob.perform_now

    assert_equal [ recent.id ], Assistant::Question.pluck(:id)
    assert_equal [ recent.conversation_id ], Assistant::Conversation.pluck(:id)
    assert_not Assistant::Question.exists?(old.id)
    tasks = ActiveSupport::ConfigurationFile.parse(Rails.root.join("config/recurring.yml"))["production"]
    assert_equal [ "Assistant::PurgeJob", "every day at 4am" ], tasks["assistant_purge"].values_at("class", "schedule")
  end

  test "ATT-22 the local limit with a file is a parameter, 12000 by default, passed to production" do
    assert_equal 12_000, Assistant::Settings.from_env({}).local_attachment_context_max_chars
    assert_equal 9000, Assistant::Settings.from_env({ "ASSISTANT_LOCAL_ATTACHMENT_CONTEXT_MAX_CHARS" => "9000" }).local_attachment_context_max_chars
    assert_match "ASSISTANT_LOCAL_ATTACHMENT_CONTEXT_MAX_CHARS", Rails.root.join("config/deploy.yml").read
  end
end
