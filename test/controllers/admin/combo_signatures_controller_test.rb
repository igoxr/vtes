require "test_helper"

class Admin::ComboSignaturesControllerTest < ActionDispatch::IntegrationTest
  setup do
    reset_strategy_config!
    @admin = users(:one)
    @admin.grant_role!("admin")
    @engine = Card.create!(id: 900_301, kind: "library", name: "Engine", card_type: "Master")
    @piece = Card.create!(id: 900_302, kind: "library", name: "Piece", card_type: "Action")
    @vampire = Card.create!(id: 900_303, kind: "crypt", name: "Vampire", card_type: "Vampire")
  end

  def signatures
    Strategy::ComboSignature.order(:id).map do |signature|
      [ signature.attributes.except("created_at", "updated_at"),
        signature.signature_cards.order(:id).pluck(:card_id, :min_quantity, :alternative_group),
        signature.crypt_requirements.order(:id).pluck(:kind, :value) ]
    end
  end

  def feedback_for(field) = field.ancestors.find { _1.at_css(".invalid-feedback") }.at_css(".invalid-feedback").text.squish

  def card_fields(index, card_id, min_quantity, group)
    prefix = "strategy_combo_signature[signature_cards_attributes][#{index}]"
    { "#{prefix}[card_id]" => card_id, "#{prefix}[min_quantity]" => min_quantity, "#{prefix}[alternative_group]" => group }
  end

  def crypt_fields(index, kind, value)
    prefix = "strategy_combo_signature[crypt_requirements_attributes][#{index}]"
    { "#{prefix}[kind]" => kind, "#{prefix}[value]" => value }
  end

  test "STRAT-23 STRAT-26 an admin creates a signature with alternative cards and a crypt card through the form, audited as create" do
    sign_in_as @admin
    get admin_strategies_path
    link = css_select("a[href='#{new_admin_combo_signature_path}']").first
    assert_equal "Nova assinatura", link.text.squish
    get link["href"]

    assert_difference -> { Strategy::ComboSignature.count } => 1, -> { Strategy::ConfigAudit.count } => 1 do
      submit_form admin_combo_signatures_path, { "strategy_combo_signature[name]" => "Engine Combo" }
        .merge(card_fields(0, @engine.id, 2, 1), card_fields(1, @piece.id, 1, 2), crypt_fields(0, "card", @vampire.id))
    end

    assert_redirected_to admin_strategies_path
    signature = Strategy::ComboSignature.find_by!(name: "Engine Combo")
    assert_equal [ strategy("combo"), true, 7 ], [ signature.strategy, signature.active, signature.position ]
    assert_equal [ [ 900_301, 2, 1 ], [ 900_302, 1, 2 ] ], signature.signature_cards.order(:id).pluck(:card_id, :min_quantity, :alternative_group)
    assert_equal [ [ "card", "900303" ] ], signature.crypt_requirements.pluck(:kind, :value)
    audit = Strategy::ConfigAudit.recent.first
    assert_equal [ @admin.id, "Strategy::ComboSignature", signature.id, "create" ], [ audit.actor_id, audit.subject_type, audit.subject_id, audit.operation ]
    follow_redirect!
    assert_select "div.alert.alert-success", text: "Assinatura criada."
    assert_includes css_select("table tbody tr").map { |row| row.css("td").map { _1.text.squish } },
                    [ "7", "Engine Combo", "Combo", "Ativa", "2", "card 900303", "Editar" ]
  end

  test "STRAT-23 an admin edits cards and crypt requirements, removes rows and deactivates a signature" do
    signature = strategy("combo").combo_signatures.create!(name: "Engine Combo", position: 7)
    first = signature.signature_cards.create!(card_id: @engine.id, min_quantity: 1, alternative_group: 1)
    signature.signature_cards.create!(card_id: @piece.id, min_quantity: 1, alternative_group: 2)
    signature.crypt_requirements.create!(kind: "any")
    sign_in_as @admin

    get edit_admin_combo_signature_path(signature)
    submit_form admin_combo_signature_path(signature),
                { "strategy_combo_signature[signature_cards_attributes][0][min_quantity]" => "3",
                  "strategy_combo_signature[signature_cards_attributes][1][_destroy]" => "1",
                  "strategy_combo_signature[crypt_requirements_attributes][0][_destroy]" => "1",
                  "strategy_combo_signature[active]" => "0" }.merge(crypt_fields(1, "clan", "Tremere"))

    assert_redirected_to admin_strategies_path
    signature.reload
    assert_not signature.active
    assert_equal [ [ first.id, @engine.id, 3, 1 ] ], signature.signature_cards.pluck(:id, :card_id, :min_quantity, :alternative_group)
    assert_equal [ [ "clan", "Tremere" ] ], signature.crypt_requirements.pluck(:kind, :value)
    assert_equal "deactivate", Strategy::ConfigAudit.recent.first.operation
  end

  test "STRAT-26 an invalid signature is rejected atomically with field errors" do
    signature = strategy("combo").combo_signatures.create!(name: "Engine Combo", position: 7)
    signature.signature_cards.create!(card_id: @engine.id, min_quantity: 1, alternative_group: 1)
    before = signatures
    sign_in_as @admin
    get edit_admin_combo_signature_path(signature)

    assert_no_difference -> { Strategy::ConfigAudit.count } do
      submit_form admin_combo_signature_path(signature),
                  { "strategy_combo_signature[name]" => "Chameleon", "strategy_combo_signature[strategy_id]" => strategy("bleed").id,
                    "strategy_combo_signature[signature_cards_attributes][0][min_quantity]" => "0" }
                    .merge(card_fields(1, @vampire.id, 1, 2), card_fields(2, 999_999, 1, 3),
                           crypt_fields(0, "card", @piece.id), crypt_fields(1, "clan", ""), crypt_fields(2, "any", "x"))
    end

    assert_response :unprocessable_content
    assert_equal before, signatures
    { "strategy_combo_signature[name]" => "Nome já está em uso",
      "strategy_combo_signature[strategy_id]" => "Estratégia precisa ser uma estratégia do tipo Combo",
      "strategy_combo_signature[signature_cards_attributes][0][min_quantity]" => "Quantidade mínima deve ser maior ou igual a 1",
      "strategy_combo_signature[signature_cards_attributes][1][card_id]" => "ID da carta não é uma carta de biblioteca do catálogo",
      "strategy_combo_signature[signature_cards_attributes][2][card_id]" => "ID da carta não é uma carta de biblioteca do catálogo",
      "strategy_combo_signature[crypt_requirements_attributes][0][value]" => "Valor não é o ID de uma carta de cripta do catálogo",
      "strategy_combo_signature[crypt_requirements_attributes][1][value]" => "Valor não pode ficar em branco",
      "strategy_combo_signature[crypt_requirements_attributes][2][value]" => "Valor deve ficar em branco" }.each do |name, message|
      field = css_select("[name='#{name}']").first
      assert_includes field["class"], "is-invalid", name
      assert_equal message, feedback_for(field), name
    end
  end

  test "STRAT-26 an active signature needs at least one card, without repeating a card" do
    signature = strategy("combo").combo_signatures.create!(name: "Engine Combo", position: 7)
    signature.signature_cards.create!(card_id: @engine.id, min_quantity: 1, alternative_group: 1)
    before = signatures
    sign_in_as @admin

    get edit_admin_combo_signature_path(signature)
    submit_form admin_combo_signature_path(signature), "strategy_combo_signature[signature_cards_attributes][0][_destroy]" => "1"
    assert_response :unprocessable_content
    assert_select ".invalid-feedback", text: "Cartas precisam ter ao menos uma carta numa assinatura ativa"

    get edit_admin_combo_signature_path(signature)
    submit_form admin_combo_signature_path(signature), card_fields(1, @engine.id, 2, 2)
    assert_response :unprocessable_content
    assert_select ".invalid-feedback", text: "Cartas não podem repetir a mesma carta"
    assert_equal before, signatures

    get edit_admin_combo_signature_path(signature)
    submit_form admin_combo_signature_path(signature), "strategy_combo_signature[signature_cards_attributes][0][_destroy]" => "1",
                "strategy_combo_signature[active]" => "0"
    assert_redirected_to admin_strategies_path
    assert_equal [ false, [] ], [ signature.reload.active, signature.signature_cards.to_a ]
  end

  test "SRC-24 an integer outside the 4-byte range on the edit form is a 422 with a field error and nothing written or audited" do
    signature = strategy("combo").combo_signatures.create!(name: "Engine Combo", position: 7)
    signature.signature_cards.create!(card_id: @engine.id, min_quantity: 1, alternative_group: 1)
    signature.crypt_requirements.create!(kind: "card", value: @vampire.id.to_s)
    before = signatures
    sign_in_as @admin

    card = "strategy_combo_signature[signature_cards_attributes][0]"
    [ [ "strategy_combo_signature[position]", 2_147_483_648 ],
      [ "strategy_combo_signature[position]", -2_147_483_649 ],
      [ "#{card}[card_id]", 2_147_483_648 ],
      [ "#{card}[min_quantity]", 2_147_483_648 ],
      [ "#{card}[alternative_group]", 2_147_483_648 ],
      [ "#{card}[alternative_group]", -2_147_483_649 ],
      [ "strategy_combo_signature[crypt_requirements_attributes][0][value]", 2_147_483_648 ] ].each do |name, value|
      get edit_admin_combo_signature_path(signature)
      assert_no_difference -> { Strategy::ConfigAudit.count }, name do
        submit_form admin_combo_signature_path(signature), "strategy_combo_signature[name]" => "Renamed", name => value
      end

      assert_response :unprocessable_content, name
      assert_equal before, signatures, name
      field = css_select("[name='#{name}']").first
      assert_includes field["class"], "is-invalid", name
      assert_predicate feedback_for(field), :present?, name
    end
  end

  test "SRC-24 an integer outside the 4-byte range on the new form creates nothing and records no audit" do
    before = signatures
    sign_in_as @admin

    get new_admin_combo_signature_path
    assert_no_difference -> { Strategy::ConfigAudit.count } do
      submit_form admin_combo_signatures_path,
                  { "strategy_combo_signature[name]" => "Engine Combo", "strategy_combo_signature[position]" => "99999999999999999999" }
                    .merge(card_fields(0, @engine.id, 1, 1))
    end

    assert_response :unprocessable_content
    assert_equal before, signatures
    field = css_select("[name='strategy_combo_signature[position]']").first
    assert_includes field["class"], "is-invalid"
    assert_equal "Ordem deve ser menor ou igual a 2147483647", feedback_for(field)
  end

  test "SRC-24 the limits of the 4-byte range are still accepted" do
    sign_in_as @admin
    get new_admin_combo_signature_path
    submit_form admin_combo_signatures_path,
                { "strategy_combo_signature[name]" => "Engine Combo", "strategy_combo_signature[position]" => "-2147483648" }
                  .merge(card_fields(0, @engine.id, 2_147_483_647, -2_147_483_648), card_fields(1, @piece.id, 1, 2_147_483_647))

    assert_redirected_to admin_strategies_path
    signature = Strategy::ComboSignature.find_by!(name: "Engine Combo")
    assert_equal(-2_147_483_648, signature.position)
    assert_equal [ [ 2_147_483_647, -2_147_483_648 ], [ 1, 2_147_483_647 ] ],
                 signature.signature_cards.order(:id).pluck(:min_quantity, :alternative_group)
  end

  test "STRAT-26 a visitor is sent to sign in and a non-admin, moderator included, gets 404 with nothing changed" do
    signature = Strategy::ComboSignature.find_by!(name: "Chameleon")
    before = [ signatures, Strategy::ConfigAudit.count ]
    params = { strategy_combo_signature: { name: "Hacked", strategy_id: strategy("combo").id, position: 1 } }
    routes = [ [ :get, new_admin_combo_signature_path ], [ :post, admin_combo_signatures_path ],
               [ :get, edit_admin_combo_signature_path(signature) ], [ :patch, admin_combo_signature_path(signature) ] ]

    routes.each do |verb, path|
      send(verb, path, params:)
      assert_redirected_to new_session_path, "#{verb} #{path}"
    end

    user = users(:two)
    [ nil, "moderator" ].each do |role|
      user.grant_role!(role) if role
      sign_in_as user
      routes.each do |verb, path|
        send(verb, path, params:)
        assert_response :not_found, "#{role.inspect} #{verb} #{path}"
      end
      sign_out
    end

    assert_equal before, [ signatures, Strategy::ConfigAudit.count ]
  end
end
