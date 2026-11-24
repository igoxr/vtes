require "test_helper"

class DeckComparisonsControllerTest < ActionDispatch::IntegrationTest
  include ProductionErrorPagesHelper

  setup do
    @one = users(:one)
    @two = users(:two)
    @deck = Deck.create!(user: @one, name: "Blood Bleed")
    @vampire = Card.create!(id: 200_001, kind: :crypt, name: "Alan Sovereign", card_type: "Vampire", crypt_group: "3")
    @action = Card.create!(id: 100_001, kind: :library, name: "Abactor", card_type: "Action")
    @doll = Card.create!(id: 100_002, kind: :library, name: "Blood Doll", card_type: "Master")
    @old_set = CardSet.create!(abbrev: "Jyhad", vekn_id: 1, release_date: Date.new(1994, 8, 16))
    @new_set = CardSet.create!(abbrev: "V5", vekn_id: 2, release_date: Date.new(2020, 11, 30))
    @deck.deck_cards.create!(card: @vampire, quantity: 2)
    @deck.deck_cards.create!(card: @action, quantity: 5)
    @deck.deck_cards.create!(card: @doll, quantity: 3)
  end

  def own(card, set, quantity, user: @one)
    CollectionItem.create!(user:, printing: Printing.find_or_create_by!(card:, card_set: set), quantity:)
  end

  def cells(card)
    css_select("tbody tr").find { _1.at_css("td a")&.text == card.name }.css("td").map { _1.text.strip }
  end

  def query_count
    count = 0
    counter = ->(*, payload) { count += 1 unless %w[SCHEMA TRANSACTION].include?(payload[:name]) }
    ActiveSupport::Notifications.subscribed(counter, "sql.active_record") { yield }
    count
  end

  test "shows required, owned summed over printings and missing, never negative (DECK-21)" do
    own(@action, @old_set, 2)
    own(@action, @new_set, 1)
    own(@vampire, @new_set, 4)
    sign_in_as @one

    get deck_comparison_path(@deck)

    assert_response :success
    assert_select "h1", "Tenho × falta: Blood Bleed"
    assert_equal [ "Abactor", "5", "3", "2" ], cells(@action).first(4)
    assert_equal [ "Alan Sovereign", "2", "4", "0" ], cells(@vampire).first(4)
    assert_equal [ "Blood Doll", "3", "0", "3" ], cells(@doll).first(4)
  end

  test "shows each section's totals with owned capped at required (DECK-21)" do
    own(@action, @old_set, 2)
    own(@vampire, @new_set, 4)
    sign_in_as @one

    get deck_comparison_path(@deck)

    crypt, library = css_select("tfoot tr").map { |row| row.css("td").first(3).map { _1.text.strip } }
    assert_equal %w[2 2 0], crypt
    assert_equal %w[8 2 6], library
  end

  test "lists each printing with its set and quantity (DECK-22)" do
    own(@action, @old_set, 2)
    own(@action, @new_set, 1)
    sign_in_as @one

    get deck_comparison_path(@deck)

    assert_equal "Jyhad: 2, V5: 1", cells(@action).last
    assert_equal "", cells(@doll).last
  end

  test "another user compares a public deck with their own collection only (DECK-21)" do
    @deck.update!(public: true)
    own(@action, @old_set, 9, user: @one)
    own(@action, @new_set, 1, user: @two)
    sign_in_as @two

    get deck_comparison_path(@deck)

    assert_response :success
    assert_equal [ "Abactor", "5", "1", "4", "V5: 1" ], cells(@action)
    assert_no_match "Jyhad", response.body
  end

  test "another user gets 404 for a private deck, like a missing one (DECK-20)" do
    sign_in_as @two

    with_production_error_pages do
      get deck_comparison_path(@deck)
      assert_response :not_found
      private_body = response.body

      get deck_comparison_path(0)
      assert_response :not_found
      assert_equal private_body, response.body
      assert_no_match "Blood Bleed", private_body
    end
  end

  test "a visitor is sent to sign-in with no collection data, for public and private decks (DECK-23)" do
    own(@action, @old_set, 2)
    [ false, true ].each do |public|
      @deck.update!(public:)

      get deck_comparison_path(@deck)

      assert_redirected_to new_session_path
      assert_no_match(/Jyhad|Abactor/, response.body)
    end
  end

  test "the deck page links to the comparison only for signed-in readers" do
    @deck.update!(public: true)
    get deck_path(@deck)
    assert_select "a[href=?]", deck_comparison_path(@deck), 0

    sign_in_as @two
    get deck_path(@deck)
    assert_select "a[href=?]", deck_comparison_path(@deck), "Comparar com minha coleção"
  end

  test "an empty deck shows empty sections" do
    empty = Deck.create!(user: @one, name: "Empty")
    sign_in_as @one

    get deck_comparison_path(empty)

    assert_response :success
    assert_select "p", text: "Nenhuma carta nesta seção.", count: 2
  end

  test "the number of queries does not grow with the deck size" do
    own(@action, @old_set, 1)
    sign_in_as @one
    get deck_comparison_path(@deck) # warm up the session and caches
    small = query_count { get deck_comparison_path(@deck) }

    20.times do |i|
      card = Card.create!(id: 100_100 + i, kind: :library, name: "Filler #{i}", card_type: "Action")
      @deck.deck_cards.create!(card:, quantity: 1)
      own(card, @new_set, 1)
    end
    large = query_count { get deck_comparison_path(@deck) }

    assert_equal small, large
  end
end
