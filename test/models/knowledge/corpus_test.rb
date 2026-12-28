require "test_helper"

class Knowledge::CorpusTest < ActiveSupport::TestCase
  include ActiveJob::TestHelper

  setup do
    @card = Card.create!(id: 200_001, kind: :library, name: "Invented Deflection", card_type: "Reaction",
                         text: "Redirect a bleed. " * 20)
    @retired = Card.create!(id: 200_002, kind: :library, name: "Gone Card", card_type: "Master", text: "Old.",
                            retired_at: Time.current)
    krcg = Source.fetch("krcg_vtes")
    [ @card, @retired ].each do |card|
      CardRuling.create!(card:, source: krcg, external_id: "r1", content_hash: "h#{card.id}", collected_at: Time.current,
                         language: "en", version: 1, group_name: "LSJ", text: "The new target may block.", current: true)
    end
    strategy = Strategy.create!(key: "invented", name: "Invented Stealth Bleed", kind: "combo", active: true)
    country = Twda::Country.first || Twda::Country.create!(code: "BR", name: "Brazil")
    event = Twda::Event.create!(identity_key: "k", name: "Invented Open", date: Date.new(2026, 1, 1), country:)
    @deck = Twda::Deck.create!(event:, external_id: "d1", name: "Night Bleeders", player: "Someone",
                               comment: "A long comment. " * 1000, auto_strategy: strategy, archetype_clan: "Ventrue",
                               archetype_label: "Ventrue", raven: 1, source: Source.fetch("krcg_twda"),
                               collected_at: Time.current)
    @deck.deck_cards.create!(card: @card, external_card_id: @card.id, kind: "library", count: 4, position: 1,
                             printed_name: "Invented Deflection", card_types: "Reaction")
  end

  def index
    run = nil
    perform_enqueued_jobs { run = Knowledge::Indexing.submit }
    run.reload
  end

  def chunks(kind) = Knowledge::Chunk.current.where(kind:)

  test "KNW-02 each current card text is one whole chunk" do
    assert index.succeeded?

    chunk = chunks("card").sole
    assert_equal [ "card:200001", "Invented Deflection", @card.text ], [ chunk.reference, chunk.title, chunk.content ]
    assert_equal "vekn_cards", chunk.source.slug
  end

  test "KNW-28 each current ruling of a card is one chunk of level L2" do
    index

    chunk = chunks("ruling").sole
    assert_equal [ "ruling:200001:r1", "The new target may block.", "L2" ],
                 [ chunk.reference, chunk.content, chunk.source.reliability_level ]
  end

  test "KNW-14 each TWDA deck is one chunk, and only the comment is cut to the limit" do
    index

    chunk = chunks("twda_deck").sole
    [ "Night Bleeders", "Ventrue", "Invented Stealth Bleed", "4x Invented Deflection", "Comment: A long comment." ].each do
      assert_includes chunk.content, _1
    end
    assert_operator chunk.content.size, :<=, 4000
    assert_equal "L3", chunk.source.reliability_level
  end

  test "KNW-14 a corrected strategy is the one indexed" do
    other = Strategy.create!(key: "other", name: "Invented Wall", kind: "combo", active: true)
    Twda::StrategyCorrection.create!(external_id: "d1", strategy: other, actor_id: users(:one).id)

    index

    assert_includes chunks("twda_deck").sole.content, "Strategy: Invented Wall"
  end

  test "KNW-10 the index reads no table of a user, a user deck or a collection" do
    statements = []
    subscriber = ActiveSupport::Notifications.subscribe("sql.active_record") { statements << _1.payload[:sql] }

    Knowledge::Corpus::KINDS.each { Knowledge::Corpus.new.items(_1) }

    ActiveSupport::Notifications.unsubscribe(subscriber)
    assert statements.any?
    assert_empty statements.grep(/"?\b(users|user_roles|sessions|decks|deck_cards|collection_\w+)\b"?/)
  end

  test "KNW-10 only documents, cards, rulings and TWDA decks can be stored" do
    assert_raises(ActiveRecord::StatementInvalid) do
      Knowledge::Chunk.connection.execute(<<~SQL)
        INSERT INTO knowledge_chunks (source_id, kind, reference, title, language, collected_at, content, content_hash,
          embedding, embedding_model, embedding_dimensions, created_at, updated_at)
        VALUES (#{Source.fetch("vekn_cards").id}, 'user_deck', 'x', 'x', 'en', now(), 'x', 'x', '[1]', 'x', 1, now(), now())
      SQL
    end
  end

  test "KNW-15 indexing twice creates nothing the second time" do
    index

    assert_no_difference -> { Knowledge::Chunk.count } do
      assert_equal 0, index.counts.where("name LIKE '%_embedded'").sum(:value)
    end
  end
end
