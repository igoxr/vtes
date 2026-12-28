require "test_helper"

class DeckSimulationsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @one = users(:one)
    @two = users(:two)
    @deck = Deck.create!(user: @one, name: "Blood Bleed")
    @vampire = Card.create!(id: 200_001, kind: :crypt, name: "Alan Sovereign", card_type: "Vampire", crypt_group: "3", capacity: 5)
    @action = Card.create!(id: 100_001, kind: :library, name: "Abactor", card_type: "Action")
    @doll = Card.create!(id: 100_002, kind: :library, name: "Blood Doll", card_type: "Master")
    @deck.deck_cards.create!(card: @vampire, quantity: 4)
    @deck.deck_cards.create!(card: @action, quantity: 12)
    @deck.deck_cards.create!(card: @doll, quantity: 48)
  end

  def simulate(**params) = get(deck_simulation_path(@deck, { mode: "probability", cards: [ @action.id ], seed: 7 }.merge(params)))

  test "SIM-02 shows the estimate and the exact value" do
    sign_in_as @one
    simulate

    assert_response :success
    assert_select ".simulation-monte-carlo", /%/
    assert_select ".simulation-exact", /%/
  end

  test "SIM-05 states that it does not simulate turns, combat, decisions or win probability" do
    sign_in_as @one
    simulate

    assert_select ".simulation-disclaimer", "A simulação não considera turnos, combate, decisões dos jogadores nem chance de vitória."
  end

  test "SIM-07 leaves the deck, its lines and its update time unchanged" do
    sign_in_as @one
    state = -> { [ @deck.reload.updated_at, @deck.deck_cards.order(:id).pluck(:card_id, :quantity, :updated_at) ] }

    assert_no_changes state do
      simulate
    end
  end

  test "SIM-08 answers not found for another user's private deck" do
    sign_in_as @two
    simulate

    assert_response :not_found
  end

  test "SIM-08 lets another user simulate a public deck" do
    @deck.update!(public: true)
    sign_in_as @two
    simulate

    assert_response :success
  end

  test "SIM-14 redirects a visitor to sign-in" do
    @deck.update!(public: true)
    simulate

    assert_redirected_to new_session_path
  end

  test "SIM-15 the deck header leads a signed-in user to the form" do
    sign_in_as @one
    get deck_path(@deck)
    assert_select ".deck-page-actions a[href=?]", deck_simulation_path(@deck), "Simular"

    get deck_simulation_path(@deck)
    assert_response :success
    assert_select "input[name='cards[]']", 3
  end

  test "SIM-15 a visitor sees no simulate button" do
    @deck.update!(public: true)
    get deck_path(@deck)

    assert_select "a[href=?]", deck_simulation_path(@deck), 0
  end
end
