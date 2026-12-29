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
end
