require "test_helper"

class Retrieval::HybridSearchTest < ActiveSupport::TestCase
  Search = Retrieval::HybridSearch

  class Down < Ai::Embeddings::Fake
    def embed_query(_) = raise(Ai::Embeddings::Error, "down")
  end

  class Untouched < Ai::Embeddings::Fake
    def embed_query(_) = raise("the provider was called")
  end

  setup do
    @adapter = Ai::Embeddings.current
    @card = Card.create!(id: 200_001, kind: :library, name: "Invented Deflection", card_type: "Reaction", text: "x")
    @section = chunk("document", "rulebook:3", "3.1. Deflection", "A redirected bleed stops at the new target.",
                     source: "vekn_rulebook", section: "3. Bleeding > 3.1. Deflection")
    @text = chunk("card", "card:200001", "Invented Deflection", "Redirect a bleed to another player.",
                  source: "vekn_cards", metadata: { "card_id" => 200_001 })
    @deck = chunk("twda_deck", "twda:d1", "Bleed deck", "A deck about redirect and bleed bleed bleed.", source: "krcg_twda")
  end

  def chunk(kind, reference, title, content, source:, model: @adapter.model, **attributes)
    Knowledge::Chunk.create!(kind:, reference:, title:, content:, source: Source.fetch(source), language: "en",
                             collected_at: Time.current, content_hash: reference, current: true,
                             embedding: @adapter.embed_documents([ "#{title}\n#{content}" ]).first,
                             embedding_model: model, embedding_dimensions: @adapter.dimensions, **attributes)
  end

  def search(query, **options) = Search.new(query, **options).call

  def references(result) = result.hits.map { _1.chunk.reference }

  test "KNW-05 the three lists are merged by reciprocal rank fusion" do
    result = search("Invented Deflection bleed")

    top = result.hits.first
    assert_equal "card:200001", top.chunk.reference
    assert_equal %i[lexical structured vector], top.ranks.keys.sort
    assert_in_delta top.ranks.values.sum { 1.0 / (60 + _1) }, top.score, 1e-9
    assert_equal result.hits.map(&:score).sort.reverse, result.hits.map(&:score)
    assert_not result.degraded?
  end

  test "KNW-05 fusion adds what each list gives" do
    fused = Retrieval::Fusion.call({ a: [ 1, 2 ], b: [ 2, 3 ] }, k: 60)

    assert_equal [ 2, 1, 3 ], fused.map(&:key)
    assert_in_delta 1.0 / 62 + 1.0 / 61, fused.first.score, 1e-12
  end

  test "KNW-05 a section number named in the query is a structured match" do
    assert_includes search("what does 3.1 say").hits.find { _1.chunk == @section }.ranks.keys, :structured
    assert_nil search("what does 3 say").hits.find { _1.ranks.key?(:structured) }
  end

  test "KNW-05 a card name is found whatever its case" do
    assert_includes search("invented deflection").hits.first.ranks.keys, :structured
  end

  test "KNW-06 in a rules question official text comes before every L3 to L5 chunk" do
    community = chunk("document", "forum:1", "Deflection bleed", "deflection bleed redirect", source: "vekn_rulebook")
    community.source = Source.create!(slug: "forum", name: "Forum", url: "https://example.test", source_type: "community",
                                      reliability_level: "L4", license: "-", attribution: "-")
    community.save!
    query = "deflection bleed redirect"

    general = references(search(query, include_twda: true))
    rules = search(query, include_twda: true, intent: :rules).hits.map { _1.chunk.source.reliability_level }

    assert_equal "forum:1", general.first
    assert_equal rules, rules.sort_by { %w[L1 L2].include?(_1) ? 0 : 1 }
    assert_equal %w[L1 L1 L3 L4], rules.sort
  end

  test "KNW-06 many matching decks do not push the official text out of a rules answer" do
    45.times { |index| chunk("twda_deck", "twda:many#{index}", "bleed redirect", "bleed redirect", source: "krcg_twda") }

    result = search("bleed redirect", include_twda: true, intent: :rules)

    levels = result.hits.map { _1.chunk.source.reliability_level }
    assert_includes references(result), "rulebook:3"
    assert_equal levels, levels.sort_by { %w[L1 L2].include?(_1) ? 0 : 1 }
  end

  test "KNW-07 a failing provider leaves the full-text and structured results, marked degraded" do
    result = search("Invented Deflection bleed", adapter: Down.new(Knowledge::Settings.current))

    assert result.degraded?
    assert_includes references(result), "card:200001"
    assert result.hits.none? { _1.ranks.key?(:vector) }
  end

  test "KNW-17 TWDA decks are returned only when the query asks for them" do
    assert_not_includes references(search("bleed deck redirect")), "twda:d1"
    assert_includes references(search("bleed deck redirect", include_twda: true)), "twda:d1"
  end

  test "KNW-18 a blank or too long query is refused before the provider" do
    adapter = Untouched.new(Knowledge::Settings.current)

    [ "", "   ", nil, "a" * 501 ].each do |query|
      assert_raises(Retrieval::InvalidQuery) { search(query, adapter:) }
    end
  end

  test "KNW-03 only published chunks of the current model are searched" do
    chunk("card", "card:other", "Other bleed", "Redirect a bleed.", source: "vekn_cards", model: "another-model")
    old = chunk("card", "card:old", "Old bleed", "Redirect a bleed.", source: "vekn_cards")
    old.update!(current: false)

    found = references(search("redirect bleed", include_twda: true))

    assert_not_includes found, "card:other"
    assert_not_includes found, "card:old"
    assert_includes found, "card:200001"
  end

  test "KNW-03 an index with no chunk of the configured model answers as degraded" do
    Knowledge::Chunk.update_all(embedding_model: "another-model")

    result = search("redirect bleed")

    assert result.degraded?
    assert_empty result.hits
  end
end
