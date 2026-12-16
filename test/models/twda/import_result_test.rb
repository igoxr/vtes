require "test_helper"

class Twda::ImportResultTest < ActiveSupport::TestCase
  def unresolved(count, key: :card_missing)
    (1..count).map { |i| Twda::ImportError.new(key:, card_id: 100_000 + i, value: "Carta #{i}", count: 2) }
  end

  test "failure returns the subclass, unsuccessful, with errors and warnings" do
    error = Twda::ImportError.new(key: :missing_field, deck_id: "10008", field: "name")
    result = Twda::ImportResult.failure([ error ], [ unresolved(1).first ])

    assert_instance_of Twda::ImportResult, result
    assert_not result.success?
    assert_equal [ error ], result.errors
    assert_equal 1, result.warnings.size
  end

  test "success message summarizes every count in pt-BR" do
    counts = { decks: 8, events: 6, countries: 5, lines: 312, resolved: 300, unresolved: 12, removed: 2 }
    result = Twda::ImportResult.new(success: true, counts:, errors: [], warnings: [])

    assert_equal [ "Importação concluída: 8 decks, 6 eventos, 5 países e 312 linhas (300 resolvidas, 12 não resolvidas); 2 decks removidos." ],
                 result.messages
  end

  test "failure message states that published data was not changed" do
    assert_equal "Importação rejeitada; os dados TWDA publicados não foram alterados.",
                 Twda::ImportResult.failure([]).messages.first
  end

  test "each problem key renders with its fields" do
    cases = {
      { key: :file_not_found, value: "/x/twda.json" } => "arquivo /x/twda.json não encontrado",
      { key: :file_too_large, value: 67_108_864 } => "arquivo excede o limite de 67108864 bytes",
      { key: :invalid_encoding } => "arquivo não está em UTF-8 válido",
      { key: :invalid_json, value: "unexpected token" } => "JSON inválido: unexpected token",
      { key: :not_a_deck_object } => "o arquivo deve conter um objeto JSON não vazio com um deck por chave",
      { key: :missing_field, deck_id: "10008", field: "name" } => "deck 10008: campo obrigatório name ausente",
      { key: :invalid_field, deck_id: "10008", field: "cards.0.count", value: "2" } => "deck 10008: campo cards.0.count inválido (2)",
      { key: :id_mismatch, deck_id: "10008", value: "10009" } => "deck 10008: id 10009 diferente da chave",
      { key: :duplicate_card, deck_id: "10008", card_id: 100_866 } => "deck 10008: carta 100866 repetida",
      { key: :too_many_errors, count: 10 } => "mais 10 erros omitidos",
      { key: :import_in_progress } => "importação em andamento; tente novamente mais tarde",
      { key: :card_missing, card_id: 7, value: "Abactor", count: 3 } => "carta 7 (Abactor) não existe no catálogo; 3 linha(s) sem vínculo",
      { key: :kind_mismatch, card_id: 7, value: "Abactor", count: 3 } => "carta 7 (Abactor) tem seção diferente no catálogo; 3 linha(s) sem vínculo",
      { key: :more_unresolved, count: 10 } => "e mais 10 cartas não resolvidas",
      { key: :event_conflict, deck_id: "10009", field: "place" } => "deck 10009: metadados do evento divergem de outro deck do mesmo evento (place); vale o primeiro deck"
    }

    cases.each do |attrs, expected|
      result = Twda::ImportResult.failure([ Twda::ImportError.new(**attrs) ])
      assert_equal "Erro: #{expected}", result.messages.last, attrs[:key]
    end
  end

  test "a warning renders with the warning prefix" do
    result = Twda::ImportResult.new(success: true, counts: {}, errors: [], warnings: [ Twda::ImportError.new(key: :event_conflict, deck_id: "1", field: "url") ])
    # counts are interpolated by the success message; give it a complete hash
    result = result.with(counts: { decks: 0, events: 0, countries: 0, lines: 0, resolved: 0, unresolved: 0, removed: 0 })

    assert_match(/\AAviso: deck 1: metadados do evento divergem/, result.messages.last)
  end

  test "60 unresolved warnings print 50 plus the more line while warnings keep all 60 (TWDA-04, TWDA-07)" do
    conflict = Twda::ImportError.new(key: :event_conflict, deck_id: "1", field: "url")
    result = Twda::ImportResult.new(success: true, errors: [], warnings: unresolved(55) + [ conflict ] + unresolved(5, key: :kind_mismatch),
                                    counts: { decks: 1, events: 1, countries: 1, lines: 1, resolved: 0, unresolved: 60, removed: 0 })

    assert_equal 61, result.warnings.size
    lines = result.messages
    assert_equal 1 + 50 + 1 + 1, lines.size
    assert_equal 50, lines.count { _1.include?("sem vínculo") }
    assert_equal 1, lines.count { _1.include?("metadados do evento divergem") }
    assert_equal "Aviso: e mais 10 cartas não resolvidas", lines.last
  end

  test "exactly 50 unresolved warnings print without the more line" do
    result = Twda::ImportResult.new(success: true, errors: [], warnings: unresolved(50),
                                    counts: { decks: 1, events: 1, countries: 1, lines: 1, resolved: 0, unresolved: 50, removed: 0 })

    assert_equal 51, result.messages.size
    assert_not result.messages.any? { _1.include?("e mais") }
  end

  test "import error defaults every optional field to nil" do
    error = Twda::ImportError.new(key: :invalid_json)

    assert_equal [ :invalid_json, nil, nil, nil, nil, nil ], error.to_h.values
  end

  test "full_messages keeps every unresolved-card warning that messages caps at 50 (TAI-10)" do
    counts = { decks: 1, events: 1, countries: 1, lines: 60, resolved: 0, unresolved: 60, removed: 0 }
    warnings = unresolved(60)
    result = Twda::ImportResult.new(success: true, counts:, errors: [], warnings:)

    assert_equal 1 + 50 + 1, result.messages.size
    assert_equal "Aviso: e mais 10 cartas não resolvidas", result.messages.last
    assert_equal 1 + 60, result.full_messages.size
    assert_equal result.messages.first, result.full_messages.first
    assert_equal "Aviso: carta 100060 (Carta 60) não existe no catálogo; 2 linha(s) sem vínculo", result.full_messages.last
  end

  test "full_messages of a failure lists the summary, the errors and the warnings (TAI-06)" do
    error = Twda::ImportError.new(key: :import_in_progress)
    result = Twda::ImportResult.failure([ error ], unresolved(1))

    assert_equal [ "Importação rejeitada; os dados TWDA publicados não foram alterados.",
                   "Erro: importação em andamento; tente novamente mais tarde",
                   "Aviso: carta 100001 (Carta 1) não existe no catálogo; 2 linha(s) sem vínculo" ], result.full_messages
  end
end
