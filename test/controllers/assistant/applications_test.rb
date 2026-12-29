require "test_helper"

class Assistant::ApplicationsTest < ActionDispatch::IntegrationTest
  setup do
    @user = users(:one)
    sign_in_as @user
    @govern = make_card(100_001, "Govern the Unaligned")
    @deflection = make_card(100_002, "Deflection")
    @wake = make_card(100_003, "Wake with Evening's Freshness")
    @deck = @user.decks.create!(name: "Ventrue")
    DeckCard.add(deck: @deck, card: @govern, quantity: 6)
    DeckCard.add(deck: @deck, card: @deflection, quantity: 4)
  end

  def change(op, card, quantity) = { op:, card: card.respond_to?(:name) ? card.name : card, quantity: }

  def propose(*changes)
    answered(@user, "Ajuste meu deck", intent_name: "deck_building", deck: @deck,
             reply: reply(parts: [ part("Sugiro ajustar.") ], changes:))
  end

  def lines = DeckCard.where(deck_id: @deck.id).pluck(:card_id, :quantity).to_h
  def original = { @govern.id => 6, @deflection.id => 4 }

  def apply(question)
    post assistant_question_application_path(question)
    follow_redirect!
  end

  test "AST-61 shows before and after of each line with an Aplicar button" do
    question = propose(change("add", @wake, 4), change("set", @govern, 8), change("remove", @deflection, 4))
    get assistant_conversation_path(question.conversation)

    rows = css_select("tbody tr").map { |row| row.css("th, td").map { _1.text.strip } }
    assert_equal [ [ @wake.name, "0", "4" ], [ @govern.name, "6", "8" ], [ @deflection.name, "4", "0" ] ], rows
    assert_select "button", "Aplicar"
    assert_select "form[data-turbo-confirm*=?]", "#{@govern.name}: 6 → 8"
    assert_equal original, lines
  end

  test "AST-62 shows a broken proposal only as text, with no button" do
    {
      "fora do formato" => [ { op: "swap", card: @govern.name, quantity: 1 } ],
      "não foi encontrada" => [ change("add", "Carta Inventada", 1) ],
      "quantidade não é válida" => [ change("add", @wake, 1000) ],
      "não está no deck" => [ change("remove", @wake, 1) ],
      "mais de uma vez" => [ change("add", @govern, 1), change("set", @govern, 2) ],
      "alterações demais" => Array.new(41) { change("add", @wake, 1) }
    }.each do |reason, changes|
      reset_assistant!
      question = propose(*changes)
      get assistant_conversation_path(question.conversation)

      assert_equal false, question.proposal["applicable"], reason
      assert_select "p", /#{reason}/
      assert_select "button", text: "Aplicar", count: 0
    end
    assert_equal original, lines
  end

  test "AST-63 withholds the button when the change adds a validation error, not when one already exists" do
    banned = make_card(100_004, "Banned Thing")
    ban!(banned)
    question = propose(change("add", banned, 1))
    get assistant_conversation_path(question.conversation)
    assert_select "p", /problema de validação/
    assert_select "li", /Banned Thing/
    assert_select "button", text: "Aplicar", count: 0

    # The library is already under the minimum: removing more is not a new error.
    assert propose(change("remove", @govern, 1)).proposal["applicable"]
  end

  test "AST-64 applies every change, revalidates and shows it as applied" do
    question = propose(change("add", @wake, 4), change("set", @govern, 8), change("remove", @deflection, 4))
    @deck.update_columns(validated_at: nil)

    apply(question)

    assert_equal({ @govern.id => 8, @wake.id => 4 }, lines)
    assert_not_nil @deck.reload.validated_at
    assert_select "p", /Aplicada no deck em/
    assert_select "button", text: "Aplicar", count: 0
    assert_select "tbody tr", 3
  end

  test "AST-65 refuses a proposal when the deck changed since it was made" do
    question = propose(change("set", @govern, 8))
    DeckCard.add(deck: @deck, card: @wake, quantity: 1)

    apply(question)

    assert_match "O deck mudou desde a proposta", response.body
    assert_equal original.merge(@wake.id => 1), lines
    assert_nil question.reload.applied_at
  end

  test "AST-65 refuses when a card of the proposal was banned after it was made" do
    question = propose(change("add", @wake, 2))
    ban!(@wake)

    apply(question)

    assert_equal original, lines
  end

  test "AST-66 applies once, however many times it is confirmed" do
    question = propose(change("add", @wake, 2))
    apply(question)
    apply(question)

    assert_match "Esta proposta já foi aplicada", response.body
    assert_equal 2, lines[@wake.id]
  end

  test "AST-67 keeps the deck as it was when a write fails" do
    question = propose(change("add", @wake, 2), change("set", @govern, 8))
    proposal = question.proposal
    proposal["lines"].last["after"] = -1
    question.update_columns(proposal:)

    apply(question)

    assert_equal original, lines
    assert_nil question.reload.applied_at
  end

  test "AST-68 answers 404 to whoever is not the owner and changes nothing" do
    question = propose(change("add", @wake, 2))

    sign_in_as users(:two)
    post assistant_question_application_path(question)
    assert_response :not_found

    sign_in_as @user
    @deck.update_columns(user_id: users(:two).id)
    post assistant_question_application_path(question)
    assert_response :not_found
    assert_equal original, lines
  end

  test "AST-17 answers with the refusal when no part remains, proposal or not" do
    question = answered(@user, "mais um", intent_name: "deck_building", deck: @deck,
                        reply: reply(changes: [ change("add", @wake, 1) ]))
    get assistant_conversation_path(question.conversation)

    assert_select "p", "Não há evidência suficiente nas fontes para responder."
    assert_select "button", "Aplicar"
  end
end
