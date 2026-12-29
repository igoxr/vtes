require "test_helper"

class Assistant::AnswerJobTest < ActiveJob::TestCase
  setup { @user = users(:one) }

  test "AST-09 a job for a deleted or already failed question writes nothing" do
    deleted = ask(@user).question
    deleted.conversation.destroy!
    Assistant::AnswerJob.perform_now(deleted.id)
    assert_equal 0, Assistant::Question.count

    failed = ask(@user).question
    script(intent, lambda {
      failed.fail!(:timeout)
      reply(parts: [ part("tarde demais") ])
    })
    Assistant::AnswerJob.perform_now(failed.id)

    assert_equal [ "failed", nil ], failed.reload.then { [ _1.status, _1.answer ] }
  end

  test "AST-11 classifies the question and searches with a standalone query before generating" do
    question = answered(@user, "E essa carta?", intent_name: "deck_building")

    assert_equal [ "deck_building", "vtes" ], [ question.intent, question.search_query ]
    assert_equal 2, chat_calls.size
    assert chat_calls.first[:schema][:properties].key?(:intent)
    assert_includes chat_calls.first[:user], "E essa carta?"
  end

  test "AST-11 an unknown intent takes the strict path and a blank query falls back to the question" do
    script({ intent: "poetry", query: " " }, reply)
    question = ask(@user, "Qual a regra?").question
    Assistant::AnswerJob.perform_now(question.id)

    assert_equal [ "unknown", "Qual a regra?" ], question.reload.then { [ _1.intent, _1.search_query ] }
  end

  test "AST-55 keeps the assistant records in PostgreSQL alone" do
    answered(@user)

    assert_equal "PostgreSQL", ActiveRecord::Base.connection.adapter_name
    %w[assistant_conversations assistant_questions assistant_daily_usages].each do |table|
      assert ActiveRecord::Base.connection.table_exists?(table), table
    end
    assert_not Gem.loaded_specs.key?("redis")
  end

  test "AST-58 the test environment uses the fake chat and embedding adapters" do
    assert_equal [ :fake, :fake ], [ Rails.configuration.x.ai.chat, Rails.configuration.x.ai.embeddings ]
    assert_instance_of Ai::Chat::Fake, Ai::Chat.for(Assistant::Provider.for(@user))
  end
end
