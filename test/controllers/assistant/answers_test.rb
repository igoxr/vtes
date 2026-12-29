require "test_helper"

class Assistant::AnswersTest < ActionDispatch::IntegrationTest
  setup do
    @user = users(:one)
    sign_in_as @user
  end

  def passage(level:, content:, url: "https://www.vekn.net/rulebook", slug: "src_#{level}")
    source = Source.create!(slug:, name: "Fonte #{level}", url:, source_type: "rules_document", reliability_level: level,
                            license: "x", attribution: "x")
    Knowledge::Chunk.create!(source:, kind: "document", reference: "#{slug}:1", title: "Library", section: "1.2 Library",
                             language: "en", document_version: "1.1", collected_at: Time.current, content:,
                             content_hash: slug, current: true, embedding: Ai::Embeddings.current.embed_query(content),
                             embedding_model: Ai::Embeddings.current.model,
                             embedding_dimensions: Ai::Embeddings.current.dimensions)
  end

  def show(intent_name: "rules_question", **answer)
    question = answered(@user, "library size", intent_name:, reply: reply(**answer))
    get assistant_conversation_path(question.conversation)
    question
  end

  test "AST-12 cites source, version, section, level and the unofficial label, with link and passage" do
    passage(level: "L1", content: "The library holds 60 to 90 cards.")
    passage(level: "L4", content: "A library of 75 cards is common.", url: "https://example.org/guide")
    show(intent_name: "general_strategy",
         parts: [ part("De 60 a 90.", kind: "fato", sources: [ "S1" ]), part("75 é comum.", sources: [ "S2" ]) ])

    items = css_select("ol.small > li").map { _1.text.squish }
    assert_match(/Fonte L1 · versão 1\.1 · 1\.2 Library · L1 Trecho/, items.grep(/Fonte L1/).sole)
    assert_match(/Fonte L4 · versão 1\.1 · 1\.2 Library · L4 · não oficial/, items.grep(/Fonte L4/).sole)
    assert_select "a[href='https://example.org/guide']", "Fonte L4"
    assert_select "details p.assistant-passage", /60 to 90|75 cards/
  end

  test "AST-18 refuses a rules question with no passage, without asking the model to answer" do
    show(parts: [ part("Inventado.", kind: "fato", sources: [ "S1" ]) ])

    assert_select "p", "Não há evidência suficiente nas fontes para responder."
    assert_select "p", text: /Inventado/, count: 0
    assert_equal 1, chat_calls.size
  end

  test "AST-23 fails a malformed answer, shows no part of it and returns the quota" do
    [ "não é json", { parts: "x" }, { parts: [ { kind: "outro", text: "t" } ] } ].each do |bad|
      reset_assistant!
      question = answered(@user, "regra?", reply: bad)

      assert_equal [ "failed", "invalid_output", nil ], [ question.status, question.error_kind, question.answer ]
      get assistant_conversation_path(question.conversation)
      assert_select "[role=alert]", /resposta fora do formato/
      assert_equal 0, Assistant::Quota.used(@user.id, question.day)
    end
  end

  test "AST-24 escapes answer and passage text and links only catalog and http sources" do
    passage(level: "L1", content: "<script>alert(1)</script> library", url: "javascript:alert(1)")
    show(parts: [ part("<img src=x onerror=alert(1)> [link](http://evil.test)", sources: [ "S1" ]) ])

    assert_select "main script", count: 0
    assert_select "main img[src=x]", count: 0
    assert_select "main a[href^='javascript']", count: 0
    assert_select "main a[href^='http://evil']", count: 0
    assert_includes response.body, "&lt;img src=x"
  end

  test "AST-32 answers from a search without vectors and says so" do
    broken = Object.new
    def broken.model = "fake"
    def broken.dimensions = 8
    def broken.embed_query(_) = raise(Ai::Embeddings::Error, "fora")
    stub_current = Ai::Embeddings.method(:current)
    Ai::Embeddings.define_singleton_method(:current) { |**| broken }

    show(intent_name: "general_strategy", parts: [ part("Sem vetores.") ])

    assert_select "p", /sem comparação por significado/
    assert_select "p", /Sem vetores/
  ensure
    Ai::Embeddings.define_singleton_method(:current, stub_current) if stub_current
  end
end
