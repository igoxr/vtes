require "test_helper"

class Ai::ChatAdaptersTest < ActiveSupport::TestCase
  SCHEMA = { type: "object", properties: { a: { type: "string" } } }.freeze
  KEY = "sk-segredo-abcdef-9876".freeze

  Sent = Data.define(:verb, :url, :headers, :body, :timeout)

  def choice(adapter_key, base_url: nil, key: KEY)
    Assistant::Provider::Choice.new(name: adapter_key, model: "m", adapter_key:, base_url:, api_key: key, credential_id: 1,
                                    remote: true, timeout_seconds: 60, context_max_chars: 1000, max_output_tokens: 50,
                                    context_window: 8192)
  end

  def adapter(klass, adapter_key, *replies, **options)
    @sent = []
    transport = lambda do |verb, uri, headers, json, timeout|
      @sent << Sent.new(verb:, url: uri.to_s, headers:, body: json && JSON.parse(json), timeout:)
      status, body = replies.shift
      Ai::Chat::Http::Reply.new(status:, body: body.to_json)
    end
    klass.new(choice(adapter_key, **options), transport:)
  end

  def complete(client) = client.complete(system: "s", user: "u", schema: SCHEMA, max_tokens: 50, timeout: 30)

  test "AST-33 speaks to the local model with its context size, the format and no key" do
    client = adapter(Ai::Chat::Ollama, "ollama", [ 200, { message: { content: "{}" }, prompt_eval_count: 3, eval_count: 2 } ],
                     base_url: "http://127.0.0.1:11434", key: nil)

    response = complete(client)

    assert_equal [ "{}", 3, 2 ], [ response.text, response.input_tokens, response.output_tokens ]
    sent = @sent.sole
    assert_equal "http://127.0.0.1:11434/api/chat", sent.url
    assert_equal({ "num_ctx" => 8192, "num_predict" => 50, "temperature" => 0.2 }, sent.body["options"])
    assert_equal [ false, false ], sent.body.values_at("think", "stream")
    assert_empty sent.headers
  end

  test "AST-39 sends an OpenAI key only in the authorization header" do
    client = adapter(Ai::Chat::OpenaiCompatible, "openai",
                     [ 200, { choices: [ { message: { content: "{}" } } ], usage: { prompt_tokens: 4, completion_tokens: 1 } } ])

    complete(client)

    sent = @sent.sole
    assert_equal "https://api.openai.com/v1/chat/completions", sent.url
    assert_equal({ "Authorization" => "Bearer #{KEY}" }, sent.headers)
    assert_equal 50, sent.body["max_completion_tokens"]
    assert_not_includes sent.body.to_json + sent.url, KEY
  end

  test "AST-37 asks a compatible service without the schema when it refuses it" do
    client = adapter(Ai::Chat::OpenaiCompatible, "openai_compatible", [ 400, {} ],
                     [ 200, { choices: [ { message: { content: "{}" } } ] } ], base_url: "https://llm.example/v1")

    complete(client)

    assert_equal [ "https://llm.example/v1/chat/completions" ] * 2, @sent.map(&:url)
    assert_equal [ true, false ], @sent.map { _1.body.key?("response_format") }
    assert_equal 50, @sent.last.body["max_tokens"]
  end

  test "AST-37 speaks the Anthropic protocol and refuses a cut answer" do
    client = adapter(Ai::Chat::Anthropic, "anthropic",
                     [ 200, { content: [ { type: "text", text: "{}" } ], stop_reason: "end_turn", usage: { input_tokens: 7, output_tokens: 2 } } ],
                     [ 200, { content: [], stop_reason: "max_tokens", usage: { input_tokens: 9, output_tokens: 50 } } ])

    assert_equal 7, complete(client).input_tokens
    assert_equal "https://api.anthropic.com/v1/messages", @sent.sole.url
    assert_equal KEY, @sent.sole.headers["x-api-key"]
    error = assert_raises(Ai::Chat::Error) { complete(client) }
    assert_equal [ :invalid_output, 9, 50 ], [ error.kind, error.input_tokens, error.output_tokens ]
  end

  test "RSN-04 marks an answer cut at the output limit in the three protocols" do
    cuts = {
      [ Ai::Chat::Ollama, "ollama" ] => { message: { content: "{}" }, done_reason: "length" },
      [ Ai::Chat::Anthropic, "anthropic" ] => { content: [], stop_reason: "max_tokens" },
      [ Ai::Chat::OpenaiCompatible, "openai" ] => { choices: [ { message: { content: "{}" }, finish_reason: "length" } ] }
    }
    cuts.each do |(klass, key), body|
      error = assert_raises(Ai::Chat::Error) { complete(adapter(klass, key, [ 200, body ])) }
      assert_equal [ :invalid_output, "output_limit" ], [ error.kind, error.code ], key
    end
  end

  test "AST-40 names authentication, quota and provider failures without echoing what came back" do
    { 401 => :auth, 429 => :quota, 500 => :provider }.each do |status, kind|
      client = adapter(Ai::Chat::OpenaiCompatible, "openai", [ status, { error: "chave #{KEY} inválida" } ])
      error = assert_raises(Ai::Chat::Error) { client.validate! }

      assert_equal kind, error.kind
      assert_not_includes error.full_message, KEY
      assert_equal :get, @sent.sole.verb
    end
  end

  test "AST-48 turns a slow or unreachable provider into a named failure" do
    { Net::ReadTimeout => :timeout, Errno::ECONNREFUSED => :network }.each do |exception, kind|
      client = Ai::Chat::Ollama.new(choice("ollama"), transport: ->(*) { raise exception })

      assert_equal kind, assert_raises(Ai::Chat::Error) { complete(client) }.kind
    end
  end
end
