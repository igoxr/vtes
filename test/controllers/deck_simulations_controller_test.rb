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
    named!
  end

  def named! = Card.update_all("name_search = unaccent(name)")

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
  def assert_refused(message, **params)
    simulate(**params)

    assert_response :unprocessable_entity
    assert_select "ul.error li", message
    assert_select ".simulation-result", 0
  end

  def with_env(values)
    previous = values.keys.to_h { [ _1, ENV[_1] ] }
    values.each { |name, value| ENV[name] = value }
    yield
  ensure
    previous.each { |name, value| ENV[name] = value }
  end

  test "SIM-01 the same address gives the same page result" do
    sign_in_as @one
    results = 2.times.map do
      simulate
      css_select(".simulation-monte-carlo").text
    end

    assert_equal 1, results.uniq.size
  end

  test "SIM-04 rejects more samples than the maximum, naming it" do
    sign_in_as @one

    assert_refused "Amostras: o máximo é 100000.", samples: 100_001
    with_env("DECK_SIM_SAMPLES_MAX" => "20000") { assert_refused "Amostras: o máximo é 20000.", samples: 20_001 }
  end

  test "SIM-10 rejects an invalid sample count, seed, n, k or card choice, naming the field" do
    sign_in_as @one

    assert_refused(/\AAmostras inválidas/, samples: 999)
    assert_refused(/\AAmostras inválidas/, samples: "abc")
    assert_refused(/\AAmostras inválidas/, samples: [ "1000" ])
    assert_refused(/\ASeed inválida/, seed: -1)
    assert_refused(/\ASeed inválida/, seed: "1" * 19)
    assert_refused(/\ACompras \(n\)/, n: 0)
    assert_refused(/\ACompras \(n\)/, n: 61)
    assert_refused(/\APelo menos \(k\)/, k: 0)
    assert_refused(/\APelo menos \(k\)/, n: 3, k: 4)
    assert_refused "Escolha ao menos uma carta.", cards: []
    assert_refused "Cartas inválidas: escolha cartas da lista.", cards: [ 999 ]
    assert_refused "Cartas inválidas: escolha cartas da lista.", cards: "1"
    assert_refused "As cartas escolhidas devem ser todas da cripta ou todas da biblioteca.", cards: [ @action.id, @vampire.id ]
  end

  test "SIM-11 shows 0% when k exceeds the copies" do
    sign_in_as @one
    simulate cards: [ @vampire.id ], n: 4, k: 4
    assert_response :success

    @deck.deck_cards.find_by!(card: @vampire).update!(quantity: 2)
    @deck.deck_cards.create!(card: Card.create!(id: 200_002, kind: :crypt, name: "Bruno", card_type: "Vampire", crypt_group: "3", capacity: 3), quantity: 10)
    simulate cards: [ @vampire.id ], n: 4, k: 3

    assert_select ".simulation-exact", "0,0%"
    assert_select ".simulation-monte-carlo", "0,0%"
  end

  test "SIM-12 generates a seed when blank and puts it in the address" do
    sign_in_as @one
    simulate seed: ""

    assert_response :redirect
    seed = Rack::Utils.parse_query(URI(response.location).query).fetch("seed")
    assert_match(/\A\d+\z/, seed)

    follow_redirect!
    assert_select ".simulation-seed", /Seed #{seed},/
  end

  test "SIM-13 runs for an illegal deck and warns" do
    sign_in_as @one
    simulate

    assert_select ".simulation-illegal", 1
    assert_select ".simulation-result", 1
  end

  test "SIM-23 shows the tolerance and warns when the estimate differs by more" do
    sign_in_as @one
    simulate
    assert_select ".simulation-tolerance", /2 ponto/
    assert_select ".simulation-off", 0

    off = Deck::Simulator::Estimate.new(monte_carlo: 0.9, exact: 0.5)
    original = Deck::Simulator.instance_method(:draw_probability)
    Deck::Simulator.define_method(:draw_probability) { |**| off }
    begin
      simulate
      assert_select ".simulation-off", 1
    ensure
      Deck::Simulator.define_method(:draw_probability, original)
    end
  end

  test "SIM-24 refuses a section over 200 cards, without the form" do
    sign_in_as @one
    @deck.deck_cards.find_by!(card: @doll).update!(quantity: 189)

    get deck_simulation_path(@deck)
    assert_select ".simulation-blocked", /até 200 cartas/
    assert_select "input[name='cards[]']", 0

    simulate
    assert_select ".simulation-result", 0
  end

  test "SIM-24 refuses more than 200 different cards" do
    sign_in_as @one
    now = Time.current
    library = (300_000...300_150).to_a
    crypt = (400_000...400_060).to_a
    rows = library.map { { id: _1, kind: "library", card_type: "Action" } } + crypt.map { { id: _1, kind: "crypt", card_type: "Vampire" } }
    Card.insert_all!(rows.map { _1.merge(name: "Filler #{_1[:id]}", name_search: "filler #{_1[:id]}", created_at: now, updated_at: now) })
    @deck.replace_lines!((library + crypt).to_h { [ _1, 1 ] })

    get deck_simulation_path(@deck)

    assert_select ".simulation-blocked", 1
  end
  def exact_values = css_select(".simulation-exact").map(&:text)

  test "SIM-03 shows the saved deck and the variant side by side with the same seed" do
    sign_in_as @one
    simulate qty: { @action.id => "16", @doll.id => "44" }

    assert_response :success
    assert_select ".simulation-result thead th", text: "Deck salvo"
    assert_select ".simulation-result thead th", text: "Variante"
    assert_select ".simulation-monte-carlo", 2
    saved, variant = exact_values.map { _1.tr(",", ".").to_f }
    assert_operator variant, :>, saved
    assert_select ".simulation-seed", /Seed 7,/
  end

  test "SIM-03 shows one column when nothing changes" do
    sign_in_as @one
    simulate

    assert_equal 1, exact_values.size
  end

  test "SIM-16 applies quantities and added lines only to the variant" do
    sign_in_as @one
    extra = Card.create!(id: 100_003, kind: :library, name: "Extra Card", card_type: "Action")
    named!
    state = -> { [ @deck.reload.updated_at, @deck.deck_cards.order(:id).pluck(:card_id, :quantity) ] }

    assert_no_changes state do
      simulate cards: [ extra.id ], add: "10x extra card", qty: { @doll.id => "38" }
    end

    assert_equal "0,0%", exact_values.first
    assert_not_equal "0,0%", exact_values.last

    simulate qty: { @action.id => "0" }
    assert_equal "0,0%", exact_values.last
  end

  test "SIM-16 adds to the line already in the deck, and resubmitting the form does not add twice" do
    sign_in_as @one
    simulate add: "4x Abactor"
    once = exact_values

    assert_select "textarea[name=add]", "4x Abactor"
    assert_select "input[name='qty[#{@action.id}]'][value=?]", "12"

    simulate add: "4x Abactor", qty: { @action.id => "12" }
    assert_redirected_to(/add=4x\+Abactor/)
    follow_redirect!
    assert_equal once, exact_values
  end

  test "SIM-16 drops unchanged quantities from the address" do
    sign_in_as @one
    simulate qty: { @action.id => "12", @doll.id => "40" }

    assert_response :redirect
    query = Rack::Utils.parse_nested_query(URI(response.location).query)
    assert_equal({ @doll.id.to_s => "40" }, query["qty"])
  end

  test "SIM-17 rejects a bad quantity or added line, naming it" do
    sign_in_as @one
    Card.create!(id: 100_004, kind: :library, name: "Gone", card_type: "Action", retired_at: Time.current)
    named!

    assert_refused(/\AQuantidade inválida para Abactor/, qty: { @action.id => "1000" })
    assert_refused(/\AQuantidade inválida para Abactor/, qty: { @action.id => "-1" })
    assert_refused(/\AQuantidades inválidas/, qty: "3")
    assert_refused(/\ALinha "Abactor": use o formato/, add: "Abactor")
    assert_refused(/\ALinha "0x Abactor": use o formato/, add: "0x Abactor")
    assert_refused(/\ALinha "1x Nothing": carta não encontrada/, add: "1x Nothing")
    assert_refused(/\ALinha "1x Gone": carta não encontrada/, add: "1x Gone")
    assert_refused(/\ALinha "999x Abactor": a carta passaria/, add: "999x Abactor")
    assert_refused "Acrescente no máximo 50 linhas.", add: "1x Abactor\n" * 51
    assert_refused "O texto das cartas acrescentadas é inválido.", add: [ "1x Abactor" ]
  end

  test "SIM-24 refuses a variant over 200 cards in a section" do
    sign_in_as @one

    assert_refused(/até 200 cartas/, qty: { @doll.id => "189" })
  end
  def crypt_rows = css_select(".simulation-crypt tbody tr").map { |row| row.css("th, td").map { _1.text.strip } }

  def vampire(id, capacity)
    Card.create!(id:, kind: :crypt, name: "Vampire #{id}", card_type: "Vampire", crypt_group: "3", capacity:).tap { named! }
  end

  test "SIM-06 shows each capacity of the crypt draw with estimate and exact value" do
    sign_in_as @one
    @deck.deck_cards.create!(card: vampire(200_002, 3), quantity: 4)
    simulate mode: "crypt"

    assert_response :success
    assert_equal %w[3 5], crypt_rows.map(&:first)
    assert_match(/\A\d,\d\d \(exato 2,00\)\z/, crypt_rows.first[1])
    assert_match(/exato 98,6%/, crypt_rows.first[2])
    assert_select ".simulation-disclaimer", 1
  end

  test "SIM-18 labels cards without capacity" do
    sign_in_as @one
    @deck.deck_cards.create!(card: vampire(200_002, nil), quantity: 4)
    simulate mode: "crypt"

    assert_equal [ "5", "Sem capacidade" ], crypt_rows.map(&:first)
  end

  test "SIM-19 shows a message and no distribution for a crypt under 4 cards, saved or variant" do
    sign_in_as @one

    assert_refused(/\AA distribuição da cripta precisa de pelo menos 4 cartas/, mode: "crypt", qty: { @vampire.id => "3" })
    assert_select ".simulation-crypt", 0

    @deck.deck_cards.find_by!(card: @vampire).update!(quantity: 3)
    assert_refused(/\AA distribuição da cripta/, mode: "crypt", add: "2x Alan Sovereign")
  end

  test "SIM-25 shows both distributions side by side, a capacity absent from one side as 0" do
    sign_in_as @one
    vampire(200_002, 3)
    simulate mode: "crypt", add: "4x Vampire 200002"

    assert_select ".simulation-crypt thead th", 5
    saved_three = crypt_rows.first
    assert_equal "3", saved_three.first
    assert_equal "0,00 (exato 0,00)", saved_three[1]
    assert_equal "0,0% (exato 0,0%)", saved_three[2]
    assert_match(/exato 2,00/, saved_three[3])
  end
  test "SIM-26 applies the configured section maximum" do
    sign_in_as @one

    with_env("DECK_SIM_MAX_SECTION_CARDS" => "50") do
      get deck_simulation_path(@deck)
      assert_select ".simulation-blocked", /até 50 cartas/
    end
  end

  test "SIM-27 applies the configured distinct cards maximum" do
    sign_in_as @one

    with_env("DECK_SIM_MAX_DISTINCT_CARDS" => "2") do
      get deck_simulation_path(@deck)
      assert_select ".simulation-blocked", /2 cartas diferentes/
    end
  end

  test "SIM-28 applies the configured crypt minimum" do
    sign_in_as @one

    with_env("DECK_SIM_CRYPT_MIN_CARDS" => "12") do
      assert_refused(/pelo menos 12 cartas na cripta/, mode: "crypt")
    end
  end

  test "SIM-29 says the section has no cards instead of a range up to 0" do
    sign_in_as @one

    assert_refused(/\AA seção das cartas escolhidas fica sem cartas/, qty: { @action.id => "0", @doll.id => "0" })
    assert_select "ul.error li", 1
  end
end
