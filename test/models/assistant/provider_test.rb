require "test_helper"

class Assistant::ProviderTest < ActiveJob::TestCase
  setup do
    @user = users(:one)
    @model = remote_model
  end

  def answer(question)
    Assistant::AnswerJob.perform_now(question.id)
    question.reload
  end

  test "AST-33 answers through the local model, with no credential, whoever has no active key" do
    question = answer(ask(@user, "uma pergunta").question)

    assert_equal [ "ollama", "qwen3:4b", nil ], [ question.provider, question.model, question.credential_id ]
    assert_equal [ [ false, nil, "qwen3:4b" ] ], chat_calls.map { [ _1[:choice].remote, _1[:choice].api_key, _1[:choice].model ] }.uniq
  end

  test "AST-37 sends the questions of whoever has a key to that provider and model" do
    credential = register_credential(@user, @model, key: "sk-segredo-abcdef-9876")
    question = answer(ask(@user, "uma pergunta").question)

    assert_equal [ "gateway", "modelo-x", credential.id ], [ question.provider, question.model, question.credential_id ]
    assert_equal [ [ "gateway", "sk-segredo-abcdef-9876" ] ], chat_calls.map { [ _1[:choice].name, _1[:choice].api_key ] }.uniq
    assert_equal :fake, Rails.configuration.x.ai.embeddings
    assert_not_includes question.attributes.to_json, "sk-segredo"
  end

  test "AST-37 leaves a remote model room to think while classifying, and forgets an old error" do
    credential = register_credential(@user, @model)
    credential.update_columns(last_error: "quota")

    answer(ask(@user, "uma pergunta").question)

    assert_equal 16_000, chat_calls.first[:max_tokens]
    assert_nil credential.reload.last_error
  end

  test "AST-39 puts only the question id in the job" do
    register_credential(@user, @model, key: "sk-segredo-abcdef-9876")
    question = nil
    assert_enqueued_jobs(1) { question = ask(@user, "uma").question }
    assert_equal [ question.id ], enqueued_jobs.last["arguments"]
  end

  test "AST-40 fails, records it, gives the quota back and calls no other provider" do
    credential = register_credential(@user, @model)
    question = ask(@user, "uma").question
    script(Ai::Chat::Error.new(:quota))
    answer(question)

    assert_equal [ "failed", "quota" ], [ question.status, question.error_kind ]
    assert_equal "quota", credential.reload.last_error
    assert_equal 0, Assistant::Quota.used(@user.id, question.day)
    assert_equal [ "gateway" ], chat_calls.map { _1[:choice].name }.uniq
  end

  test "AST-40 refuses when the provider of the key was deactivated, and never changes provider" do
    register_credential(@user, @model)
    pending = ask(@user, "uma").question
    @model.llm_provider.update!(active: false)

    answer(pending)
    assert_equal "provider_unavailable", pending.error_kind
    assert_equal :provider_unavailable, ask(@user, "duas").error
    assert_empty chat_calls
  end

  test "AST-45 takes the address and model of the local provider from the environment" do
    LlmProvider.fetch_default.update_columns(api_base_url: "http://do-banco:1")
    settings = Assistant::Settings.from_env({ "ASSISTANT_OLLAMA_URL" => "http://do-ambiente:2", "ASSISTANT_OLLAMA_MODEL" => "outro" })

    choice = Assistant::Provider.for(@user, settings:)

    assert_equal [ "http://do-ambiente:2", "outro" ], [ choice.base_url, choice.model ]
  end

  test "AST-46 says the assistant is unavailable and takes no quota when the local provider is off" do
    LlmProvider.fetch_default.update!(active: false)

    result = ask(@user, "uma")

    assert_equal :unavailable, result.error
    assert_equal 0, Assistant::Question.count
    assert_equal 0, Assistant::Quota.used(@user.id, Assistant::Quota.today(settings: Assistant::Settings.current))
  end
end
