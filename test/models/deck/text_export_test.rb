require "test_helper"

class Deck::TextExportTest < ActiveSupport::TestCase
  setup do
    @deck = Deck.create!(user: users(:one), name: "Nosferatu Bleed")
  end

  def crypt(id, name, group:, advanced: false)
    Card.create!(id:, kind: :crypt, name:, card_type: "Vampire", crypt_group: group, advanced:, capacity: 5)
  end

  def library(id, name)
    Card.create!(id:, kind: :library, name:, card_type: "Master")
  end

  def add(card, quantity)
    @deck.deck_cards.create!(card:, quantity:)
  end

  def export
    Deck::TextExport.new(@deck).to_s
  end

  test "canonical text with headers, totals, ordered lines and a trailing newline (DECK-16)" do
    add(crypt(200_001, "Gustaphe Brunnelle", group: "2"), 3)
    add(crypt(200_002, "Alan Sovereign", group: "3", advanced: true), 2)
    add(library(100_001, "Blood Doll"), 4)
    add(library(100_002, "Abactor"), 1)

    assert_equal <<~TEXT, export
      Deck Name: Nosferatu Bleed

      Crypt (5 cards)
      2x Alan Sovereign (G3 ADV)
      3x Gustaphe Brunnelle (G2)

      Library (5 cards)
      1x Abactor
      4x Blood Doll
    TEXT
  end

  test "an empty deck still prints both sections with zero cards (DECK-16)" do
    assert_equal "Deck Name: Nosferatu Bleed\n\nCrypt (0 cards)\n\nLibrary (0 cards)\n", export
  end

  test "accented names are exported unchanged as UTF-8 (DECK-16)" do
    add(crypt(200_001, "Corine Marcón", group: "3"), 1)
    add(library(100_001, "Pentex™ Subversion"), 1)

    text = export
    assert_equal Encoding::UTF_8, text.encoding
    assert text.valid_encoding?
    assert_includes text, "1x Corine Marcón (G3)\n"
    assert_includes text, "1x Pentex™ Subversion\n"
  end

  # Ordered by label, case-insensitive: "(G2 ADV)" sorts before "(G2)" (space < ")").
  test "homonyms use their canonical labels, one line per card (DECK-16, DECK-17)" do
    add(crypt(200_001, "Theo Bell", group: "2"), 1)
    add(crypt(200_002, "Theo Bell", group: "2", advanced: true), 2)
    add(crypt(200_003, "Theo Bell", group: "6"), 3)
    add(crypt(200_004, "Anarch Free Agent", group: "ANY"), 4)
    add(crypt(200_005, "Lodin (Olaf Holte)", group: "4"), 1)

    crypt_block = export.split("\n\n")[1]
    assert_equal <<~TEXT.chomp, crypt_block
      Crypt (11 cards)
      4x Anarch Free Agent
      1x Lodin (Olaf Holte) (G4)
      2x Theo Bell (G2 ADV)
      1x Theo Bell (G2)
      3x Theo Bell (G6)
    TEXT
  end
end
