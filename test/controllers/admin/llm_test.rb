require "test_helper"

class Admin::LlmTest < ActionDispatch::IntegrationTest
  setup do
    @admin = users(:one)
    @admin.grant_role!(:admin)
    sign_in_as @admin
  end

  def provider_params(**attributes)
    { llm_provider: { name: "Gateway", adapter_key: "openai_compatible", api_base_url: "https://llm.example/v1", active: "1", **attributes } }
  end

  def model_params(provider, slug: "modelo-x", **attributes)
    { llm_model: { llm_provider_id: provider.id, name: "Modelo X", slug:, context_window: 128_000, input_price_per_mtok: "1.5",
                   output_price_per_mtok: "6", active: "1", **attributes } }
  end

  test "AST-42 an admin creates, edits and deactivates providers and models, and only active ones are offered" do
    post admin_llm_providers_path, params: provider_params
    provider = LlmProvider.find_by!(slug: "gateway")
    post admin_llm_models_path, params: model_params(provider)
    model = provider.llm_models.sole
    assert_equal [ 128_000, 1.5, 6 ], [ model.context_window, model.input_price_per_mtok, model.output_price_per_mtok ]
    assert_equal [ model ], LlmModel.offered.to_a

    patch admin_llm_model_path(model), params: { llm_model: { name: "Outro nome" } }
    assert_equal "Outro nome", model.reload.name

    patch admin_llm_provider_path(provider), params: provider_params(active: "0")
    assert_empty LlmModel.offered.to_a
    patch admin_llm_provider_path(provider), params: provider_params(active: "1")
    patch admin_llm_model_path(model), params: { llm_model: { active: "0" } }
    assert_empty LlmModel.offered.to_a

    get admin_llm_providers_path
    assert_select "h2", "Gateway"
  end

  test "AST-43 refuses a compatible provider without URL, one without https and a repeated model slug" do
    post admin_llm_providers_path, params: provider_params(api_base_url: "")
    assert_response :unprocessable_content
    post admin_llm_providers_path, params: provider_params(api_base_url: "http://llm.example")
    assert_response :unprocessable_content
    assert_not LlmProvider.exists?(slug: "gateway")

    post admin_llm_providers_path, params: provider_params
    provider = LlmProvider.find_by!(slug: "gateway")
    2.times { post admin_llm_models_path, params: model_params(provider) }
    assert_response :unprocessable_content
    assert_equal 1, provider.llm_models.count
  end

  test "AST-44 keeps the default provider and any provider with models or keys" do
    default = LlmProvider.fetch_default
    delete admin_llm_provider_path(default)
    assert LlmProvider.exists?(default.id)

    model = remote_model
    delete admin_llm_provider_path(model.llm_provider)
    assert LlmProvider.exists?(model.llm_provider_id)

    register_credential(users(:two), model)
    patch admin_llm_provider_path(model.llm_provider), params: provider_params(api_base_url: "https://other.example")
    assert_response :unprocessable_content
    assert_equal "https://llm.example", model.llm_provider.reload.api_base_url

    empty = LlmProvider.create!(name: "Vazio", adapter_key: "openai")
    delete admin_llm_provider_path(empty)
    assert_not LlmProvider.exists?(empty.id)
  end

  test "AST-47 refuses whoever is not an admin and shows no key to the admin" do
    model = remote_model
    register_credential(users(:two), model, key: "sk-segredo-1234567890")

    get admin_llm_providers_path
    assert_no_match "sk-segredo", response.body
    assert_no_match "7890", response.body

    sign_in_as users(:two)
    [ -> { get admin_llm_providers_path }, -> { get new_admin_llm_model_path(llm_provider_id: model.llm_provider_id) },
      -> { post admin_llm_providers_path, params: provider_params(name: "Intruso") },
      -> { delete admin_llm_provider_path(model.llm_provider) } ].each do |request|
      request.call
      assert_redirected_to root_path
      assert_equal "Acesso restrito.", flash[:alert]
    end
    assert_not LlmProvider.exists?(slug: "intruso")
  end

  def refused_and_failed
    other = users(:two)
    reset_assistant!
    refused = answered(other, "pergunta secreta do outro", intent_name: "rules_question")
    reset_assistant!
    failed = ask(other, "outra pergunta secreta").question
    script(intent, Ai::Chat::Error.new(:provider, "mensagem secreta do provedor", code: "http_500"))
    Assistant::AnswerJob.perform_now(failed.id)
    [ refused, failed.reload ]
  end

  test "RSN-10 lists the refused and failed questions with their technical detail" do
    refused_and_failed
    get admin_llm_providers_path

    rows = css_select("tbody tr").map { _1.css("td").map { |cell| cell.text.squish } }
    assert_equal [ "provider_unavailable", "generation", "provider · http_500" ], rows.first[1..3]
    assert_equal [ "no_source", "validation", "-", "0 / 0", "0 / 0" ], rows.last[1..5]
    assert_match(/ollama · /, rows.first.last)
    assert_match(%r{\A\d+ / \d+ / \d+\z}, rows.first[6])

    20.times { Assistant::Question.insert!(Assistant::Question.last.attributes.except("id")) }
    get admin_llm_providers_path
    assert_select "tbody tr", 20
  end

  test "RSN-11 says when there is no refusal or failure" do
    answered(@admin, reply: reply(parts: [ part("Jogue.") ]))
    get admin_llm_providers_path

    assert_select "p", "Nenhuma recusa ou falha registrada."
    assert_select "tbody tr", 0
  end

  test "RSN-12 shows no question, answer, user or key there, and only to an admin" do
    register_credential(users(:two), remote_model, key: "sk-segredo-do-outro-1234")
    refused_and_failed
    get admin_llm_providers_path

    assert_select "tbody tr", 2
    assert_no_match(/secret[ao]|sk-segredo|1234|#{Regexp.escape(users(:two).email_address)}/, response.body)

    other = users(:two)
    other.grant_role!(:moderator)
    sign_in_as other
    get admin_llm_providers_path
    assert_redirected_to root_path
  end
end
