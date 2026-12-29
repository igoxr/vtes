require "test_helper"

class Assistant::DeckContextTest < ActiveSupport::TestCase
  setup do
    @user = users(:one)
    @govern = make_card(100_001, "Govern the Unaligned")
    @banned = make_card(100_002, "Banned Thing")
    @vampire = make_card(200_001, "Alan Sovereign", kind: :crypt, capacity: 5, crypt_group: "2")
    ban!(@banned)
    @deck = @user.decks.create!(name: "Segredo do Igor")
    { @govern => 8, @banned => 2, @vampire => 4 }.each { DeckCard.add(deck: @deck, card: _1, quantity: _2) }
  end

  def snapshot
    [ Deck.order(:id).pluck(:id, :updated_at, :format_id), DeckCard.order(:id).pluck(:id, :card_id, :quantity),
      CollectionItem.count ]
  end

  test "AST-25 asking about a deck changes no deck and no collection" do
    before = snapshot
    question = answered(@user, "Melhore meu deck", deck: @deck,
                        reply: reply(parts: [ part("Tire a carta.") ], cards: [ "Govern the Unaligned" ],
                                     changes: [ { op: "remove", card: "Govern the Unaligned", quantity: 1 } ]))
    Assistant::Conversation.find(question.conversation_id).questions.to_a

    assert_equal before, snapshot
  end

  test "AST-26 gives the model format, lines, validation, strategy, statistics and draw odds" do
    answered(@user, "Analise", deck: @deck)
    sent = chat_calls.last[:user]

    assert_match "Formato: V:EKN Standard Constructed", sent
    assert_match "Banned Thing", sent
    assert_match(/Problemas de validação: .*Banned Thing/, sent)
    assert_match "8x Govern the Unaligned", sent
    assert_match "4x Alan Sovereign (G2) 100%", sent
    assert_match "Biblioteca: 10 cartas", sent
    assert_match "Estratégia:", sent
    assert_match "chance de vir ao menos uma na compra inicial de 7", sent
  end

  test "AST-26 states no odds for a section smaller than its opening draw" do
    deck = @user.decks.create!(name: "Vazio")
    DeckCard.add(deck:, card: @govern, quantity: 2)

    text = Assistant::DeckContext.new(deck).evidence.map(&:passage).join("\n")

    assert_match "menos de 7 cartas", text
    assert_no_match(/2x Govern the Unaligned \d/, text)
  end

  test "AST-27 sends no account data, no deck name and no other deck" do
    other = @user.decks.create!(name: "Outro deck secreto")
    DeckCard.add(deck: other, card: make_card(100_009, "Carta Exclusiva"), quantity: 3)
    answered(@user, "Analise", deck: @deck)

    sent = chat_calls.map { _1.values_at(:system, :user).join }.join
    [ @user.email_address, @user.username, @user.password_digest, "Segredo do Igor", "Outro deck secreto",
      "Carta Exclusiva" ].each { assert_not_includes sent, _1 }
  end

  def suggest(*names)
    answered(@user, "Sugira", deck: @deck, reply: reply(parts: [ part("Use estas.") ], cards: names)).answer["cards"]
  end

  test "AST-28 links a suggested card to its catalog page" do
    cards = suggest("Govern the Unaligned")

    assert_equal [ { "card" => "Govern the Unaligned", "card_id" => @govern.id, "banned" => false } ], cards
  end

  test "AST-29 removes a suggestion the catalog does not resolve or that is retired" do
    make_card(100_003, "Old Card", retired_at: Time.current)

    assert_empty suggest("Old Card", "Invented Card")
  end

  test "AST-30 flags a banned suggestion" do
    assert_equal [ true ], suggest("Banned Thing").map { _1["banned"] }
  end

  def context_for(limit, hits: [])
    conversation = answered(@user, "primeira " + "h" * 400, deck: @deck).conversation
    question = ask(@user, "segunda", conversation:).question
    provider = Assistant::Provider.for(@user).with(context_max_chars: limit)
    Assistant::Context.new(question:, hits:, provider:, settings: Assistant::Settings.current, deck: @deck)
  end

  def hit(text)
    source = Source.fetch("vekn_rulebook")
    chunk = Knowledge::Chunk.new(source:, title: "T", content: text, metadata: {}, version: 1)
    Retrieval::HybridSearch::Hit.new(chunk:, score: 1.0, ranks: {})
  end

  test "AST-31 drops history first, then the lowest passages, never the deck" do
    context = context_for(2600, hits: [ hit("alta " * 200), hit("baixa " * 200) ])

    assert context.reduced?
    assert_equal %w[S1 D1 D2 D3 D4], context.evidence.map(&:id)
    assert_not_includes context.to_s, "hhhh"
    assert_includes context.to_s, "8x Govern the Unaligned"
  end

  test "AST-31 fails before the model when the deck alone does not fit" do
    context = context_for(300)

    assert_equal :deck_too_large, assert_raises(Ai::Chat::Error) { context.to_s }.kind
  end
end
