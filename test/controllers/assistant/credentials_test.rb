require "test_helper"

class Assistant::CredentialsTest < ActionDispatch::IntegrationTest
  KEY = "sk-segredo-abcdef-9876".freeze

  setup do
    @user = users(:one)
    sign_in_as @user
    @model = remote_model
  end

  def register(key = KEY) = post(assistant_credential_path, params: { credential: { llm_model_id: @model.id, api_key: key } })
  def credential = UserLlmCredential.find_by(user_id: @user.id)

  test "AST-34 stores a key only after the provider accepts it, and encrypted" do
    Ai::Chat::Fake.refusal = Ai::Chat::Error.new(:auth)
    register
    assert_response :unprocessable_content
    assert_match "O provedor recusou a sua chave", response.body
    assert_nil credential

    Ai::Chat::Fake.refusal = nil
    register
    assert_redirected_to assistant_credential_path
    assert_equal KEY, credential.api_key
    stored = ApplicationRecord.connection.select_value("SELECT api_key FROM user_llm_credentials")
    assert_not_includes stored, KEY
  end

  test "AST-35 shows only the last four characters" do
    register
    get assistant_credential_path
    assert_select "dd", "•••• 9876"
    assert_no_match "segredo", response.body
  end

  test "AST-36 stops using a deactivated or deleted key for new questions" do
    register
    patch assistant_credential_path, params: { active: "0" }
    assert_nil ask(@user, "uma").question.credential_id
    Assistant::Question.delete_all

    patch assistant_credential_path, params: { active: "1" }
    assert_equal credential.id, ask(@user, "duas").question.credential_id
    Assistant::Question.delete_all

    delete assistant_credential_path
    assert_nil ask(@user, "três").question.credential_id
  end

  test "AST-38 says what is sent to the provider and that it may be charged" do
    get assistant_credential_path
    assert_select "p.alert", /perguntas, o histórico da conversa e o conteúdo dos seus decks são enviados ao provedor.*cobrar/
  end

  test "AST-39 keeps the key out of logs, logged parameters and serialized output" do
    log = StringIO.new
    logger = ActiveSupport::Logger.new(log)
    Rails.logger.broadcast_to(logger)
    register
    Rails.logger.stop_broadcasting_to(logger)

    assert_match "[FILTERED]", log.string
    assert_not_includes log.string, KEY
    assert_not_includes credential.to_json, KEY
    assert_not_includes credential.inspect, KEY
    assert_not_includes response.body.to_s + flash.to_h.to_s, KEY
  end

  test "AST-41 refuses without encryption keys and asks again for an unreadable key" do
    register
    ApplicationRecord.connection.execute("UPDATE user_llm_credentials SET api_key = 'lixo'")
    get assistant_credential_path
    assert_response :success
    assert_match "não pode mais ser lida", response.body

    result = ask(@user, "quantas cartas?")
    assert_equal :credential_unreadable, result.error

    config = ActiveRecord::Encryption.config
    primary = config.primary_key
    begin
      config.primary_key = nil
      register("sk-outra-chave-000000")
      assert_response :unprocessable_content
      assert_match "não está preparado para guardar chaves", response.body
    ensure
      config.primary_key = primary
    end
  end
end
