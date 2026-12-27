require "test_helper"

class Admin::StrategySettingsControllerTest < ActionDispatch::IntegrationTest
  setup do
    reset_strategy_config!
    @admin = users(:one)
    @admin.grant_role!("admin")
  end

  def values = Strategy::Setting.current.attributes.values_at("min_coverage", "toolbox_margin")

  test "STRAT-23 STRAT-26 an admin edits coverage and Toolbox margin from the strategies page, audited per field" do
    sign_in_as @admin
    get admin_strategies_path
    link = css_select("a[href='#{edit_admin_strategy_settings_path}']").first
    assert_equal "Editar configuração global", link.text.squish
    get link["href"]

    assert_difference -> { Strategy::ConfigAudit.count } => 1 do
      submit_form admin_strategy_settings_path, "strategy_setting[min_coverage]" => "0.85", "strategy_setting[toolbox_margin]" => "0.3"
    end

    assert_redirected_to admin_strategies_path
    assert_equal [ BigDecimal("0.85"), BigDecimal("0.3") ], values
    audit = Strategy::ConfigAudit.recent.first
    assert_equal [ @admin.id, "Strategy::Setting", 1, "update" ], [ audit.actor_id, audit.subject_type, audit.subject_id, audit.operation ]
    assert_equal [ [ "min_coverage", "0.9", "0.85" ], [ "toolbox_margin", "0.25", "0.3" ] ],
                 audit.field_changes.order(:field).pluck(:field, :before_value, :after_value)
    follow_redirect!
    assert_select "div.alert.alert-success", text: "Configuração global salva."
  end

  test "STRAT-26 values outside 0..1 are rejected with field errors and nothing is saved" do
    before = values
    sign_in_as @admin
    get edit_admin_strategy_settings_path

    assert_no_difference -> { Strategy::ConfigAudit.count } do
      submit_form admin_strategy_settings_path, "strategy_setting[min_coverage]" => "0.5", "strategy_setting[toolbox_margin]" => "1.5"
    end

    assert_response :unprocessable_content
    assert_equal before, values
    field = css_select("[name='strategy_setting[toolbox_margin]']").first
    assert_includes field["class"], "is-invalid"
    assert_equal "Margem do Toolbox deve ser menor ou igual a 1", css_select("##{field["id"]}-error").first.text.squish
  end

  test "SRC-24 an integer outside the 4-byte range is a 422 with a field error and nothing saved or audited" do
    before = values
    sign_in_as @admin

    %w[min_coverage toolbox_margin].each do |attribute|
      get edit_admin_strategy_settings_path
      assert_no_difference -> { Strategy::ConfigAudit.count } do
        submit_form admin_strategy_settings_path, "strategy_setting[#{attribute}]" => "2147483648"
      end

      assert_response :unprocessable_content, attribute
      assert_equal before, values, attribute
      assert_includes css_select("[name='strategy_setting[#{attribute}]']").first["class"], "is-invalid", attribute
    end
  end

  test "STRAT-26 a visitor is sent to sign in and a non-admin, moderator included, gets 404 with nothing changed" do
    before = values
    params = { strategy_setting: { toolbox_margin: "0.9" } }
    get edit_admin_strategy_settings_path
    assert_redirected_to new_session_path
    patch admin_strategy_settings_path, params: params
    assert_redirected_to new_session_path

    user = users(:two)
    [ nil, "moderator" ].each do |role|
      user.grant_role!(role) if role
      sign_in_as user
      get edit_admin_strategy_settings_path
      assert_response :not_found
      patch admin_strategy_settings_path, params: params
      assert_response :not_found
      sign_out
    end

    assert_equal before, values
  end
end
