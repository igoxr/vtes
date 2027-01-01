# Scripted chat answers and the records the assistant tests need.
module AssistantHelper
  # A catalog card as the importer leaves it, name_search included.
  def make_card(id, name, kind: :library, **attributes)
    type = kind.to_s == "crypt" ? "Vampire" : "Action"
    Card.create!(id:, kind:, name:, name_search: name, card_type: type, **attributes)
  end

  def reset_assistant!
    Ai::Chat::Fake.reset!
  end

  def script(*items) = Ai::Chat::Fake.script(*items)
  def chat_calls = Ai::Chat::Fake.calls

  def intent(name = "general_strategy", query: "vtes") = { intent: name, query: }

  def reply(parts: [], conflicts: [], quotes: [], cards: [], changes: [])
    { parts:, conflicts:, quotes:, cards:, changes: }
  end

  def part(text, kind: "opiniao", rule: false, sources: [])
    { kind:, text:, rule:, sources: }
  end

  # A file as the browser sends it; the declared type is whatever the test says.
  def upload(content, name: "partida.txt", type: "text/plain")
    Rack::Test::UploadedFile.new(StringIO.new(content.b), type, original_filename: name)
  end

  def ask(user, content = "Como começo um deck?", **options)
    Assistant::Ask.new(user:, content:, **options).call
  end

  # The question answered by the job, with the scripted replies.
  def answered(user, content = "Como começo um deck?", intent_name: "general_strategy", reply: self.reply, **options)
    script(intent(intent_name), reply)
    question = ask(user, content, **options).question
    Assistant::AnswerJob.perform_now(question.id)
    question.reload
  end
end

ActiveSupport.on_load(:active_support_test_case) do
  include AssistantHelper
  setup { reset_assistant! }

  def remote_model
    provider = LlmProvider.create!(name: "Gateway", adapter_key: "openai_compatible", api_base_url: "https://llm.example")
    provider.llm_models.create!(name: "Modelo X", slug: "modelo-x", context_window: 128_000)
  end

  def register_credential(user, model, key: "sk-teste-0000000000")
    UserLlmCredential.create!(user:, llm_model: model, api_key: key, key_last4: key.last(4), validated_at: Time.current)
  end
end
