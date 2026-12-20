require "test_helper"

class TwdaDeckStrategiesControllerTest < ActionDispatch::IntegrationTest
  setup do
    reset_strategy_config!
    @admin = users(:one)
    @admin.grant_role!("admin")
    event = Twda::Event.create!(identity_key: "e1", name: "Event", date: Date.new(2022, 1, 1))
    @deck = Twda::Deck.create!(external_id: "d1", event:, name: "Deck", auto_strategy: strategy("bleed"))
  end

  def cells(selector) = css_select(selector).map { _1.text.squish }

  # LAY-24: the effective strategy is the last badge above the title.
  def effective_cell = css_select(".deck-detail-kicker .badge").last.text.squish

  def state = [ Twda::StrategyCorrection.pluck(:external_id, :strategy_id), Strategy::CorrectionAudit.count ]

  # Submits the correction form of the detail page with the chosen option.
  def submit_correction(option_text)
    get twda_deck_path("d1")
    form = css_select("form[action='#{twda_deck_strategy_path("d1")}']").first
    option = form.css("select[name=strategy] option").find { _1.text.squish == option_text }
    assert option, "option #{option_text} in the form"
    patch form["action"], params: { strategy: option["value"] }
  end

  test "STRAT-10 an admin picks an active strategy or Sem estratégia definida in the detail form and removes the correction" do
    sign_in_as @admin
    get twda_deck_path("d1")
    options = cells("form select[name=strategy] option")
    assert_equal [ "Sem estratégia definida", "Bleed", "Combo", "Rush", "Toolbox", "Vote", "Wall" ], options

    submit_correction("Vote")
    assert_redirected_to twda_deck_path("d1")
    follow_redirect!
    assert_equal "Vote", effective_cell
    assert_select "div.alert.alert-success", text: "Correção da estratégia salva."
    assert_select "select[name=strategy] option[selected]", text: "Vote"

    submit_correction("Sem estratégia definida")
    follow_redirect!
    assert_equal "Sem estratégia definida", effective_cell

    form = css_select("form[action='#{twda_deck_strategy_path("d1")}'] input[name=_method][value=delete]").first
    assert form, "remove button"
    delete twda_deck_strategy_path("d1")
    follow_redirect!
    assert_equal "Bleed", effective_cell
    assert_empty css_select("form[action='#{twda_deck_strategy_path("d1")}'] input[name=_method][value=delete]")
  end

  test "STRAT-10 a deactivated strategy is not offered and is refused with 422 without writes" do
    strategy("rush").update!(active: false)
    sign_in_as @admin

    get twda_deck_path("d1")
    assert_not_includes cells("form select[name=strategy] option"), "Rush"

    patch twda_deck_strategy_path("d1"), params: { strategy: "rush" }

    assert_response :unprocessable_content
    assert_select "[role=alert]", text: "Escolha uma estratégia ativa ou \"Sem estratégia definida\"."
    assert_equal [ [], 0 ], state
    assert_equal "Bleed", effective_cell
  end

  test "STRAT-11 the admin sees each correction in the history with actor, action and values" do
    sign_in_as @admin
    submit_correction("Vote")
    delete twda_deck_strategy_path("d1")
    get twda_deck_path("d1")

    rows = css_select("#twda-strategy-audits ~ table tbody tr").map { |tr| tr.css("td").map { _1.text.squish } }
    assert_equal [ [ "user_one", "removida", "Bleed", "Vote", "Bleed" ], [ "user_one", "criada", "Bleed", "Bleed", "Vote" ] ],
                 rows.map { _1.drop(1) }
    assert_equal [ "Data", "Administrador", "Ação", "Automática anterior", "Efetiva anterior", "Efetiva resultante" ],
                 cells("#twda-strategy-audits ~ table thead th")
  end

  test "STRAT-13 a visitor is sent to sign in and a non-admin gets 404, with or without CSRF token, and nothing changes" do
    Strategy::Correction.set!(@deck, "vote", actor: @admin)
    before = state
    user = users(:two)
    previous = ActionController::Base.allow_forgery_protection
    ActionController::Base.allow_forgery_protection = true

    patch twda_deck_strategy_path("d1"), params: { strategy: "wall" }
    assert_redirected_to new_session_path
    delete twda_deck_strategy_path("d1")
    assert_redirected_to new_session_path

    [ nil, "moderator" ].each do |role|
      user.grant_role!(role) if role
      sign_in_as user
      get twda_deck_path("d1")
      token = css_select("meta[name=csrf-token]").first&.[]("content")
      [ {}, { authenticity_token: token } ].each do |extra|
        patch twda_deck_strategy_path("d1"), params: { strategy: "wall" }.merge(extra)
        assert_response :not_found
        delete twda_deck_strategy_path("d1"), params: extra
        assert_response :not_found
      end
      sign_out
    end

    assert_equal before, state
    assert_equal strategy("vote"), Twda::Deck.find(@deck.id).effective_strategy
  ensure
    ActionController::Base.allow_forgery_protection = previous
  end

  test "STRAT-13 only an admin sees the correction form and history" do
    moderator = users(:two)
    moderator.grant_role!("moderator")

    get twda_deck_path("d1")
    assert_empty css_select("form[action='#{twda_deck_strategy_path("d1")}']")
    sign_in_as moderator
    get twda_deck_path("d1")
    assert_empty css_select("form[action='#{twda_deck_strategy_path("d1")}']")
    assert_empty css_select("#twda-strategy-audits")
    sign_out

    sign_in_as @admin
    get twda_deck_path("d1")
    assert_select "form[action='#{twda_deck_strategy_path("d1")}']"
    assert_select "#twda-strategy-audits", text: "Histórico de correções"
  end

  # --- STRAT-29: Identificar estratégia ---------------------------------------------

  def add_lines(deck)
    bleeder = Card.create!(id: 900_001, kind: "library", name: "Bleeder", card_type: "Action", text: "+1 bleed.")
    filler = Card.create!(id: 900_002, kind: "library", name: "Filler", card_type: "Master")
    [ [ bleeder, 20 ], [ filler, 20 ] ].each_with_index do |(card, count), position|
      deck.deck_cards.create!(card:, external_card_id: card.id, kind: "library", count:, position:, printed_name: card.name)
    end
  end

  test "STRAT-29 an admin's Identificar estratégia recomputes the automatic value with the current parameters" do
    add_lines(@deck)
    @deck.update!(auto_strategy: strategy("wall"))
    Strategy::Correction.set!(@deck, "vote", actor: @admin)
    sign_in_as @admin

    get twda_deck_path("d1")
    form = css_select("form[action='#{classify_twda_deck_strategy_path("d1")}']").first
    assert_equal "Identificar estratégia", form.text.squish
    post form["action"]

    assert_redirected_to twda_deck_path("d1")
    assert_equal [ strategy("bleed").id, strategy("vote") ], [ @deck.reload.auto_strategy_id, @deck.effective_strategy ]
    follow_redirect!
    assert_select "div.alert.alert-success", text: "Estratégia automática identificada com a configuração atual."

    strategy("bleed").update!(min_points: 25)
    post classify_twda_deck_strategy_path("d1")
    assert_nil @deck.reload.auto_strategy_id
    assert_equal 1, Strategy::CorrectionAudit.count
  end

  test "STRAT-29 Identificar estratégia during an import writes nothing and says why" do
    add_lines(@deck)
    @deck.update!(auto_strategy: strategy("wall"))
    config = ActiveRecord::Base.connection_db_config.configuration_hash
    other = PG.connect(dbname: config[:database], host: config[:host], user: config[:username],
                       password: config[:password], port: config[:port])
    assert_equal "t", other.exec("SELECT pg_try_advisory_lock(#{Catalog::Importer::LOCK_KEY})").getvalue(0, 0)
    sign_in_as @admin

    post classify_twda_deck_strategy_path("d1")

    assert_redirected_to twda_deck_path("d1")
    assert_equal strategy("wall").id, @deck.reload.auto_strategy_id
    follow_redirect!
    assert_select "div.alert.alert-danger", text: "Há uma importação em andamento; a estratégia não foi identificada. Tente de novo em instantes."
  ensure
    other&.close
  end

  test "STRAT-29 only an admin has Identificar estratégia: others do not see it and cannot trigger it" do
    add_lines(@deck)
    @deck.update!(auto_strategy: strategy("wall"))
    user = users(:two)

    get twda_deck_path("d1")
    assert_empty css_select("form[action='#{classify_twda_deck_strategy_path("d1")}']")
    post classify_twda_deck_strategy_path("d1")
    assert_redirected_to new_session_path

    [ nil, "moderator" ].each do |role|
      user.grant_role!(role) if role
      sign_in_as user
      get twda_deck_path("d1")
      assert_empty css_select("form[action='#{classify_twda_deck_strategy_path("d1")}']")
      post classify_twda_deck_strategy_path("d1")
      assert_response :not_found
      sign_out
    end
    assert_equal strategy("wall").id, @deck.reload.auto_strategy_id
  end
end
