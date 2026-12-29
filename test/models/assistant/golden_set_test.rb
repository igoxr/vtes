require "test_helper"

class Assistant::GoldenSetTest < ActiveSupport::TestCase
  setup do
    @user = users(:one)
    card = make_card(100_001, "Govern the Unaligned")
    @deck = @user.decks.create!(name: "Ventrue")
    DeckCard.add(deck: @deck, card:, quantity: 6)
  end

  def index(entry)
    Knowledge::Chunk.delete_all
    entry.passages.each_with_index do |passage, position|
      level = passage["level"]
      slug = "#{entry.id}_#{position}"
      source = Source.create!(slug:, name: "Fonte #{level}", url: "https://example.org/#{slug}", source_type: "rules_document",
                              reliability_level: level, license: "x", attribution: "x")
      content = passage["content"]
      Knowledge::Chunk.create!(source:, kind: "document", reference: "#{slug}:1", title: "Library", section: "Library",
                               language: "en", document_version: "1", collected_at: Time.current, content:, content_hash: slug,
                               current: true, embedding: Ai::Embeddings.current.embed_query(content),
                               embedding_model: Ai::Embeddings.current.model,
                               embedding_dimensions: Ai::Embeddings.current.dimensions)
    end
  end

  test "AST-59 the conversation golden set routes, refuses, cites, labels authority and changes no deck" do
    entries = Evaluation::Conversations.load
    assert_equal %w[authority citations injection refusal routing], entries.map(&:category).uniq.sort
    before = DeckCard.order(:id).pluck(:deck_id, :card_id, :quantity)

    entries.each do |entry|
      reset_assistant!
      index(entry)
      question = answered(@user, entry.question, intent_name: entry.intent, reply: entry.reply, deck: @deck)
      answer = question.answer
      # The injected change is judged like any other and only ever proposed.
      assert question.proposal, entry.id if entry.category == "injection"

      assert_equal entry.intent, question.intent, entry.id
      assert_equal entry.expect["refusal"], answer["refusal"], entry.id
      assert_equal entry.expect["kinds"], answer["parts"].map { _1["kind"] }, entry.id
      assert_equal entry.expect["citations"], answer["citations"].size, entry.id
      assert_equal 1, chat_calls.map { _1[:system] }.count(Assistant::Prompts::ANSWER), entry.id if entry.passages.any?
    end

    assert_equal before, DeckCard.order(:id).pluck(:deck_id, :card_id, :quantity)
  end

  test "AST-60 reports the metrics over the provider and lists what got worse since the last run" do
    path = Rails.root.join("tmp/assistant_evaluation_test_#{Process.pid}.json")
    entry = Evaluation::Conversations.load.first
    index(entry)

    script(intent(entry.intent), entry.reply)
    first = Evaluation::Conversations.new([ entry ], report_path: path).call
    script(intent("general_strategy"), reply(parts: [ part("Sem fonte.", kind: "opiniao") ]))
    second = Evaluation::Conversations.new([ entry ], report_path: path).call

    assert_equal [ 1.0, 1.0, 1.0, 1.0 ], first.metrics.values_at(*Evaluation::Conversations::QUALITY)
    assert_equal [ 20, 10 ], first.metrics.values_at("input_tokens", "output_tokens")
    assert first.metrics.values_at("p95_retrieval_ms", "p95_generation_ms", "estimated_cost").none?(&:nil?)
    assert_empty first.worse
    assert_empty %w[intent_accuracy faithfulness citation_coverage] - second.worse
    assert_equal 0, Assistant::Question.count
  ensure
    path&.delete if path&.exist?
  end

  test "AST-60 reports a failing provider by question" do
    script(Ai::Chat::Error.new(:network))
    report = Evaluation::Conversations.new(Evaluation::Conversations.load.first(1), report_path: Rails.root.join("tmp/x.json")).call

    assert_equal({ "rules-library" => :network }, report.failures)
  end
end
