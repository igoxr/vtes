require "test_helper"

class Assistant::GuardTest < ActiveSupport::TestCase
  def evidence(id, level)
    Assistant::Evidence.new(id:, level:, source: "Fonte #{level}", version: "1", section: "2", title: "T", url: nil,
                            passage: "texto")
  end

  setup do
    @evidence = [ evidence("S1", "L1"), evidence("S2", "L4"), Assistant::Evidence.deck_datum("D1", "2x Govern") ]
  end

  def guard(parts, intent: "general_strategy", **reply_options)
    parsed = Assistant::Reply.parse(reply(parts:, **reply_options).to_json)
    Assistant::Guard.new(parsed, intent:, evidence: @evidence).call
  end

  def texts(result) = result["parts"].map { _1.values_at("kind", "text") }

  test "AST-13 drops a fact that cites nothing retrieved and keeps marked parts" do
    result = guard([ part("inventado", kind: "fato", sources: [ "S9" ]), part("sem fonte", kind: "fato"),
                     part("do deck", kind: "fato", sources: [ "D1" ]), part("acho", kind: "inferencia") ])

    assert_equal [ [ "fato", "do deck" ], [ "inferencia", "acho" ] ], texts(result)
  end

  test "AST-14 shows a fact resting only on community sources as opinion, with the level of the record" do
    result = guard([ part("guia diz", kind: "fato", sources: [ "S2" ]), part("regra", kind: "fato", sources: [ "S1", "S2" ]) ])

    assert_equal [ [ "opiniao", "guia diz" ], [ "fato", "regra" ] ], texts(result)
    assert_equal({ "S2" => "L4", "S1" => "L1" }, result["citations"].to_h { _1.values_at("id", "level") })
  end

  test "AST-15 drops a rule without an official source under any intent and label" do
    result = guard([ part("regra do guia", kind: "opiniao", rule: true, sources: [ "S2" ]),
                     part("regra solta", kind: "inferencia", rule: true),
                     part("regra do deck", kind: "fato", rule: true, sources: [ "D1" ]),
                     part("regra oficial", kind: "fato", rule: true, sources: [ "S1" ]) ])

    assert_equal [ [ "fato", "regra do deck" ], [ "fato", "regra oficial" ] ], texts(result)
  end

  test "AST-16 drops a part resting only on the deck in rules and ruling questions" do
    parts = [ part("do deck", kind: "fato", sources: [ "D1" ]) ]

    %w[rules_question ruling_question].each { assert_empty texts(guard(parts, intent: _1)), _1 }
  end

  test "AST-16 is strict in rules, card and unknown questions" do
    parts = [ part("solta"), part("guia", sources: [ "S2" ]), part("oficial", sources: [ "S1" ]) ]

    assert_equal [ [ "opiniao", "oficial" ] ], texts(guard(parts, intent: "rules_question"))
    assert_equal [ [ "opiniao", "oficial" ] ], texts(guard(parts, intent: "ruling_question"))
    assert_equal [ [ "opiniao", "guia" ], [ "opiniao", "oficial" ] ], texts(guard(parts, intent: "card_search"))
    assert_equal [ [ "opiniao", "guia" ], [ "opiniao", "oficial" ] ], texts(guard(parts, intent: "unknown"))
    assert_equal 3, guard(parts)["parts"].size
  end

  test "AST-17 refuses when nothing is left" do
    result = guard([ part("inventado", kind: "fato") ])

    assert result["refusal"]
    assert_empty result["parts"]
    assert_empty result["citations"]
  end

  test "AST-19 lists the conflicting sources with the higher authority first" do
    result = guard([ part("x", sources: [ "S1" ]) ], conflicts: [ [ "S2", "S1" ], [ "S1", "S9" ] ])

    assert_equal [ [ "S1", "S2" ] ], result["conflicts"]
    assert_equal %w[S1 S2], result["citations"].map { _1["id"] }.sort
  end

  test "AST-20 replaces a divergent card quote with the catalog text" do
    card = make_card(100_001, "Govern the Unaligned", text: "+1 bleed.")
    result = guard([ part("x", sources: [ "S1" ]) ],
                   quotes: [ { card: card.name, text: "+9 bleed." }, { card: "Carta Inventada", text: "x" } ])

    assert_equal [ { "card" => card.name, "card_id" => card.id, "text" => "+1 bleed.", "replaced" => true } ], result["quotes"]
  end

  def with_file
    @evidence << Assistant::Evidence.attachment(Assistant::Excerpts::Excerpt.new(index: 3, first_line: 1, last_line: 2, text: "turno 1"))
  end

  test "ATT-18 drops a rule with no official source even when it cites the file, alone or with the deck" do
    with_file
    %w[general_strategy deck_analysis].each do |intent|
      result = guard([ part("regra do anexo", kind: "fato", rule: true, sources: [ "A3" ]),
                       part("regra deck e anexo", kind: "fato", rule: true, sources: [ "D1", "A3" ]),
                       part("regra guia e anexo", rule: true, sources: [ "S2", "A3" ]),
                       part("regra oficial", kind: "fato", rule: true, sources: [ "S1", "A3" ]) ], intent:)

      assert_equal [ [ "inferencia", "regra oficial" ] ], texts(result), intent
    end
    assert_empty guard([ part("pela partida", kind: "fato", sources: [ "A3" ]) ], intent: "rules_question")["parts"]
  end

  test "ATT-18 never puts the file in a conflict between sources" do
    with_file

    assert_empty guard([ part("x") ], conflicts: [ [ "A3", "S1" ] ])["conflicts"]
  end

  test "ATT-20 shows anything drawn from the file as an inference, never as a fact" do
    with_file
    result = guard([ part("você bloqueou pouco", kind: "fato", sources: [ "A3" ]),
                     part("acho pouco", kind: "opiniao", sources: [ "A3" ]),
                     part("com o deck", kind: "fato", sources: [ "D1", "A3" ]),
                     part("com fonte oficial", kind: "fato", sources: [ "S1", "A3" ]) ], intent: "deck_analysis")

    assert_equal [ "inferencia" ] * 4, result["parts"].map { _1["kind"] }
    assert_equal({ "id" => "A3", "level" => "anexo" }, result["citations"].find { _1["id"] == "A3" })
  end

  test "ATT-20 leaves a fact that cites no excerpt as it was" do
    with_file

    assert_equal [ [ "fato", "do deck" ] ], texts(guard([ part("do deck", kind: "fato", sources: [ "D1" ]) ]))
  end
end
