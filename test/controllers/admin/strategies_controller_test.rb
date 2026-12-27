require "test_helper"

class Admin::StrategiesControllerTest < ActionDispatch::IntegrationTest
  setup do
    reset_strategy_config!
    @admin = users(:one)
    @admin.grant_role!("admin")
  end

  def configuration
    Strategy.order(:id).map { [ _1.attributes.except("created_at", "updated_at"), _1.signals.order(:id).pluck(:source, :pattern, :weight) ] }
  end

  # The error shown under a field: the feedback of its column or table cell.
  def feedback_for(field) = field.ancestors.find { _1.at_css(".invalid-feedback") }.at_css(".invalid-feedback").text.squish

  def rows = css_select("table tbody tr").map { |row| row.css("td").map { _1.text.squish } }

  test "STRAT-23 STRAT-26 an admin creates a strategy with signals through the form, audited as create" do
    sign_in_as @admin
    get admin_strategies_path
    click = css_select("a[href='#{new_admin_strategy_path}']").first
    assert_equal "Nova estratégia", click.text.squish
    get click["href"]

    assert_difference -> { Strategy.count } => 1, -> { Strategy::ConfigAudit.count } => 1 do
      submit_form admin_strategies_path,
                  "strategy[name]" => "Stealth", "strategy[key]" => "stealth", "strategy[kind]" => "score",
                  "strategy[min_points]" => "8", "strategy[ratio_threshold]" => "0.15", "strategy[tie_break_position]" => "5",
                  "strategy[signals_attributes][0][source]" => "text", "strategy[signals_attributes][0][pattern]" => "\\+1 stealth",
                  "strategy[signals_attributes][0][weight]" => "2"
    end

    assert_redirected_to admin_strategies_path
    stealth = strategy("stealth")
    assert_equal [ "Stealth", "score", true, 8, BigDecimal("0.15"), 5 ],
                 stealth.attributes.values_at("name", "kind", "active", "min_points", "ratio_threshold", "tie_break_position")
    assert_equal [ [ "text", "\\+1 stealth", 2 ] ], stealth.signals.pluck(:source, :pattern, :weight)
    audit = Strategy::ConfigAudit.recent.first
    assert_equal [ @admin.id, "create", stealth.id ], [ audit.actor_id, audit.operation, audit.subject_id ]
    assert_equal [ "Stealth", nil ], audit.field_changes.find_by!(field: "name").values_at(:after_value, :before_value)

    follow_redirect!
    assert_select "div.alert.alert-success", text: "Estratégia criada."
    assert_includes rows, [ "Stealth", "stealth", "Pontos", "Ativa", "8", "0.15", "5", "1", "Editar" ]
  end

  test "STRAT-23 STRAT-26 an admin edits Bleed's threshold and signal and deactivates Rush through the edit form; nothing is deleted" do
    bleed = strategy("bleed")
    signal = bleed.signals.first
    sign_in_as @admin

    get edit_admin_strategy_path(bleed)
    assert_select "input[name='strategy[key]'][disabled]"
    submit_form admin_strategy_path(bleed), "strategy[ratio_threshold]" => "0.3",
                "strategy[signals_attributes][0][pattern]" => "bleed|steal",
                "strategy[signals_attributes][1][source]" => "type", "strategy[signals_attributes][1][pattern]" => "action modifier",
                "strategy[signals_attributes][1][weight]" => "1"
    assert_redirected_to admin_strategies_path
    assert_equal BigDecimal("0.3"), bleed.reload.ratio_threshold
    assert_equal [ [ "text", "bleed|steal", 1 ], [ "type", "action modifier", 1 ] ], bleed.signals.order(:id).pluck(:source, :pattern, :weight)
    assert_equal signal.id, bleed.signals.order(:id).first.id

    rush = strategy("rush")
    get edit_admin_strategy_path(rush)
    assert_no_difference -> { Strategy.count } do
      submit_form admin_strategy_path(rush), "strategy[active]" => "0"
    end
    assert_not rush.reload.active
    assert_equal "deactivate", Strategy::ConfigAudit.recent.first.operation
    follow_redirect!
    assert_includes rows, [ "Rush", "rush", "Pontos", "Inativa", "10", "0.2", "4", "2", "Editar" ]

    delete admin_strategy_path(rush)
    assert_response :not_found
    assert Strategy.exists?(rush.id)
  end

  test "STRAT-23 an admin removes a signal with its Remover box" do
    wall = strategy("wall")
    sign_in_as @admin
    get edit_admin_strategy_path(wall)
    submit_form admin_strategy_path(wall), "strategy[signals_attributes][1][_destroy]" => "1"

    assert_equal [ [ "text", "intercept" ] ], wall.reload.signals.pluck(:source, :pattern)
  end

  test "STRAT-24 a parameter change and a deactivation leave stored decks untouched until they are reclassified" do
    event = Twda::Event.create!(identity_key: "e1", name: "Event", date: Date.new(2022, 1, 1))
    deck = Twda::Deck.create!(external_id: "d1", event:, name: "Deck", auto_strategy: strategy("rush"))
    other = Twda::Deck.create!(external_id: "d2", event:, name: "Other", auto_strategy: strategy("bleed"))
    combat = Card.create!(id: 900_201, kind: "library", name: "Punch", card_type: "Combat", text: "Strike: 2R.")
    filler = Card.create!(id: 900_202, kind: "library", name: "Filler", card_type: "Master")
    [ [ combat, 20 ], [ filler, 20 ] ].each_with_index do |(card, count), position|
      deck.deck_cards.create!(card:, external_card_id: card.id, kind: "library", count:, position:, printed_name: card.name)
    end
    sign_in_as @admin

    get edit_admin_strategy_path(strategy("bleed"))
    submit_form admin_strategy_path(strategy("bleed")), "strategy[min_points]" => "30"
    get edit_admin_strategy_path(strategy("rush"))
    submit_form admin_strategy_path(strategy("rush")), "strategy[active]" => "0"

    assert_equal [ strategy("rush").id, strategy("bleed").id ], [ deck.reload.auto_strategy_id, other.reload.auto_strategy_id ]
    get twda_deck_path("d1")
    assert_equal "Rush", css_select(".deck-detail-kicker .badge").last.text.squish

    assert_equal :ok, Twda::StrategyClassification.reclassify!(deck)
    assert_nil deck.reload.auto_strategy_id
    assert_equal strategy("bleed").id, other.reload.auto_strategy_id
  end

  test "STRAT-26 an invalid submission is rejected atomically with field errors" do
    bleed = strategy("bleed")
    before = configuration
    sign_in_as @admin
    get edit_admin_strategy_path(bleed)

    assert_no_difference -> { Strategy::ConfigAudit.count } do
      submit_form admin_strategy_path(bleed), "strategy[name]" => "Vote", "strategy[ratio_threshold]" => "1.5",
                  "strategy[min_points]" => "-1", "strategy[tie_break_position]" => strategy("vote").tie_break_position,
                  "strategy[signals_attributes][0][weight]" => "2",
                  "strategy[signals_attributes][1][source]" => "text", "strategy[signals_attributes][1][pattern]" => "bleed(",
                  "strategy[signals_attributes][1][weight]" => "1"
    end

    assert_response :unprocessable_content
    assert_equal before, configuration
    assert_select "div.alert.alert-danger", text: "Corrija os campos indicados."
    { "strategy[name]" => "Nome já está em uso", "strategy[ratio_threshold]" => "Limiar (proporção da biblioteca) deve ser menor ou igual a 1",
      "strategy[min_points]" => "Pontos mínimos deve ser maior ou igual a 0", "strategy[tie_break_position]" => "Ordem de desempate já está em uso",
      "strategy[signals_attributes][1][pattern]" => "Padrão não é uma expressão regular válida" }.each do |name, message|
      field = css_select("[name='#{name}']").first
      assert_includes field["class"], "is-invalid", name
      assert_equal message, feedback_for(field)
    end
  end

  test "SRC-24 an integer outside the 4-byte range on the edit form is a 422 with a field error and nothing written or audited" do
    bleed = strategy("bleed")
    before = configuration
    sign_in_as @admin

    { [ "strategy[min_points]", 2_147_483_648 ] => "Pontos mínimos deve ser menor ou igual a 2147483647",
      [ "strategy[tie_break_position]", 2_147_483_648 ] => "Ordem de desempate deve ser menor ou igual a 2147483647",
      [ "strategy[tie_break_position]", -2_147_483_649 ] => "Ordem de desempate deve ser maior ou igual a -2147483648",
      [ "strategy[signals_attributes][0][weight]", 2_147_483_648 ] => "Peso deve ser menor ou igual a 2147483647" }.each do |(name, value), message|
      get edit_admin_strategy_path(bleed)
      assert_no_difference -> { Strategy::ConfigAudit.count }, name do
        submit_form admin_strategy_path(bleed), "strategy[name]" => "Sangria", name => value
      end

      assert_response :unprocessable_content, name
      assert_equal before, configuration, name
      field = css_select("[name='#{name}']").first
      assert_includes field["class"], "is-invalid", name
      assert_equal message, feedback_for(field), name
    end
  end

  test "SRC-24 an integer outside the 4-byte range on the new form creates nothing and records no audit" do
    before = configuration
    sign_in_as @admin

    %w[strategy[min_points] strategy[tie_break_position] strategy[signals_attributes][0][weight]].each do |name|
      get new_admin_strategy_path
      assert_no_difference [ -> { Strategy.count }, -> { Strategy::Signal.count }, -> { Strategy::ConfigAudit.count } ] do
        submit_form admin_strategies_path,
                    { "strategy[name]" => "Stealth", "strategy[key]" => "stealth", "strategy[kind]" => "score",
                      "strategy[min_points]" => "8", "strategy[ratio_threshold]" => "0.15", "strategy[tie_break_position]" => "5",
                      "strategy[signals_attributes][0][source]" => "text", "strategy[signals_attributes][0][pattern]" => "stealth",
                      "strategy[signals_attributes][0][weight]" => "2" }.merge(name => "99999999999999999999")
      end

      assert_response :unprocessable_content, name
      assert_equal before, configuration, name
      assert_includes css_select("[name='#{name}']").first["class"], "is-invalid", name
    end
  end

  test "SRC-24 the limits of the 4-byte range are still accepted" do
    bleed = strategy("bleed")
    sign_in_as @admin
    get edit_admin_strategy_path(bleed)
    submit_form admin_strategy_path(bleed), "strategy[min_points]" => "2147483647", "strategy[tie_break_position]" => "-2147483648",
                "strategy[signals_attributes][0][weight]" => "2147483647"

    assert_redirected_to admin_strategies_path
    assert_equal [ 2_147_483_647, -2_147_483_648, 2_147_483_647 ],
                 [ bleed.reload.min_points, bleed.tie_break_position, bleed.signals.order(:id).first.weight ]
  end

  test "STRAT-26 the key none is refused on the form because it is the value of Sem estratégia definida" do
    sign_in_as @admin
    get new_admin_strategy_path

    assert_no_difference -> { Strategy.count } do
      submit_form admin_strategies_path, "strategy[name]" => "Nenhuma", "strategy[key]" => "none", "strategy[kind]" => "toolbox"
    end
    assert_response :unprocessable_content
    field = css_select("[name='strategy[key]']").first
    assert_equal "Chave não está disponível", feedback_for(field)
  end

  test "STRAT-26 a visitor is sent to sign in and a non-admin, moderator included, gets 404 with nothing changed" do
    before = [ configuration, Strategy::ConfigAudit.count ]
    bleed = strategy("bleed")
    params = { strategy: { name: "Hacked", key: "hacked", kind: "toolbox" } }
    previous = ActionController::Base.allow_forgery_protection
    ActionController::Base.allow_forgery_protection = true

    [ [ :get, admin_strategies_path ], [ :get, new_admin_strategy_path ], [ :post, admin_strategies_path ],
      [ :get, edit_admin_strategy_path(bleed) ], [ :patch, admin_strategy_path(bleed) ] ].each do |verb, path|
      send(verb, path, params:)
      assert_redirected_to new_session_path, "#{verb} #{path}"
    end

    user = users(:two)
    [ nil, "moderator" ].each do |role|
      user.grant_role!(role) if role
      sign_in_as user
      [ [ :get, admin_strategies_path ], [ :get, new_admin_strategy_path ], [ :post, admin_strategies_path ],
        [ :get, edit_admin_strategy_path(bleed) ], [ :patch, admin_strategy_path(bleed) ] ].each do |verb, path|
        send(verb, path, params:)
        assert_response :not_found, "#{role.inspect} #{verb} #{path}"
      end
      sign_out
    end

    assert_equal before, [ configuration, Strategy::ConfigAudit.count ]
  ensure
    ActionController::Base.allow_forgery_protection = previous
  end
end
