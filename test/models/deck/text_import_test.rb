require "test_helper"

class Deck::TextImportTest < ActiveSupport::TestCase
  setup do
    @gustaphe = crypt(200_001, "Gustaphe Brunnelle", group: "2")
    @corine = crypt(200_002, "Corine Marcón", group: "3")
    @alan = crypt(200_003, "Alan Sovereign", group: "3")
    @alan_adv = crypt(200_004, "Alan Sovereign", group: "3", advanced: true)
    @theo_g2 = crypt(200_005, "Theo Bell", group: "2")
    @theo_g6 = crypt(200_006, "Theo Bell", group: "6")
    @blood_doll = library(100_001, "Blood Doll", "Master")
    @abactor = library(100_002, "Abactor", "Action Modifier/Reaction")
    @operation = library(100_003, "419 Operation", "Action")
    Card.update_all("name_search = unaccent(name)")
  end

  def crypt(id, name, group:, advanced: false)
    Card.create!(id:, kind: :crypt, name:, card_type: "Vampire", crypt_group: group, advanced:, capacity: 5)
  end

  def library(id, name, card_type)
    Card.create!(id:, kind: :library, name:, card_type:)
  end

  def import(text, resolutions: {})
    Deck::TextImport.call(text, resolutions:)
  end

  def deck_text(crypt: "", library: "")
    "Crypt\n#{crypt}\nLibrary\n#{library}\n"
  end

  def line(result, number)
    result.lines.find { _1.number == number } || flunk("no line #{number}")
  end

  test "a TWDA-style text resolves every line (DECK-13)" do
    text = <<~TEXT
      Deck Name: Nosferatu Bleed
      Event: Some Tournament
      Date: October 1st 2024
      Author: Someone
      -- a comment

      Crypt (12 cards, min=4, max=38, avg=5.75)
      10x Gustaphe Brunnelle   5  OBF ani  Nosferatu:2
      2x Corine Marcón (G3)\t5\tdom

      Library (90 cards)
      Master (19; 2 trifle)
      19x Blood Doll
      Action Modifier/Reaction (70)
      70x Abactor
      Action (1)
      1x 419 Operation
    TEXT

    result = import(text)

    assert result.success?
    assert result.applicable?
    assert_empty result.warnings
    assert_equal({ @gustaphe.id => 10, @corine.id => 2, @blood_doll.id => 19, @abactor.id => 70, @operation.id => 1 }, result.quantities)
    assert_equal [ [ 8, "crypt", 10 ], [ 9, "crypt", 2 ], [ 13, "library", 19 ], [ 15, "library", 70 ], [ 17, "library", 1 ] ],
                 result.lines.map { [ _1.number, _1.section, _1.quantity ] }
    assert_equal 12, Deck::Legality.new(result.preview_lines).crypt_total
    assert_equal 90, Deck::Legality.new(result.preview_lines).library_total
  end

  test "header variants, CRLF line breaks and a leading BOM are accepted (DECK-13)" do
    result = import("﻿Deck Name: X\r\nCrypt:\r\n1x Gustaphe Brunnelle\r\nlibrary (1 card)\r\n1X Blood Doll\r\n")

    assert result.applicable?
    assert_equal({ @gustaphe.id => 1, @blood_doll.id => 1 }, result.quantities)
  end

  test "hyphen-only separator lines are ignored in any section (DECK-13)" do
    text = "Deck Name: X\n-----\nCrypt (1 cards, min=4 max=4 avg=4)\n------------------------------------\n" \
           "1x Gustaphe Brunnelle  4  adv\n--  --\nLibrary (1 cards)\n--\n1x Blood Doll\n -- \n"
    result = import(text)

    assert_equal [], result.errors
    assert_equal [ [ 5, "crypt" ], [ 9, "library" ] ], result.lines.map { [ _1.number, _1.section ] }
    assert result.applicable?
  end

  test "a lone hyphen or other junk is still an unparseable line (DECK-14)" do
    [ "-", "- -", "-- x", "=====", "-----1" ].each do |junk|
      result = import(deck_text(crypt: "1x Alan Sovereign\n#{junk}"))

      assert_equal [ :line_unparseable ], line(result, 3).errors, junk
      assert_not result.applicable?, junk
    end
  end

  # --- inline comments (USA-43/44) --------------------------------------------

  def named_card(card)
    Card.where(id: card.id).update_all("name_search = unaccent(name)")
    card
  end

  test "a comment after whitespace and -- is dropped from a library line, kept in the line text (USA-43)" do
    alamut = named_card(library(100_004, "Alamut", "Master"))
    govern = named_card(library(100_005, "Govern the Unaligned", "Action"))
    rows = [ "1x Alamut          -- never played all day", "1x Govern the Unaligned  -- great",
             "1x Govern the Unaligned -- single space" ]

    result = import(deck_text(library: rows.join("\n")))

    assert result.applicable?
    assert_equal({ alamut.id => 1, govern.id => 2 }, result.quantities)
    assert_equal rows, result.lines.map(&:text)
  end

  test "a comment is dropped from a crypt line after one or two spaces or after the columns (USA-43)" do
    [ "2x Gustaphe Brunnelle -- single space", "2x Gustaphe Brunnelle  -- double space",
      "2x Gustaphe Brunnelle   5  OBF ani -- after the columns" ].each do |row|
      result = import(deck_text(crypt: row))

      assert result.applicable?, row
      assert_equal({ @gustaphe.id => 2 }, result.quantities, row)
    end
  end

  test "names with parentheses and the crypt group qualifier still resolve with and without a comment (USA-44)" do
    diary = named_card(library(100_006, "Khazar's Diary (Endless Night)", "Equipment"))
    theo_adv = named_card(crypt(200_007, "Theo Bell", group: "2", advanced: true))

    [ "", " -- note" ].each do |comment|
      result = import(deck_text(crypt: "1x Theo Bell (G2 ADV)#{comment}", library: "1x Khazar's Diary (Endless Night)#{comment}"))

      assert result.applicable?, comment.inspect
      assert_equal({ theo_adv.id => 1, diary.id => 1 }, result.quantities, comment.inspect)
    end
  end

  test "other comment styles stay errors and a name starting with -- is never emptied (USA-43, USA-44)" do
    named_card(library(100_005, "Govern the Unaligned", "Action"))

    result = import(deck_text(library: "1x Govern the Unaligned // great\n1x -- x"))

    assert_equal [ [ :card_not_found ], [ :card_not_found ] ], [ line(result, 4).errors, line(result, 5).errors ]
    assert_equal "-- x", line(result, 5).reference.name
  end

  test "an unknown card is a line error with section, line number and text (DECK-14)" do
    result = import(deck_text(crypt: "1x Gustaphe Brunnelle", library: "3x No Such Card"))

    assert result.success?
    assert_not result.applicable?
    unknown = line(result, 4)
    assert_equal [ "library", "3x No Such Card", [ :card_not_found ] ], [ unknown.section, unknown.text, unknown.errors ]
    assert_equal [ "carta não encontrada nesta seção" ], unknown.error_messages
    assert line(result, 2).resolved?
  end

  test "a library name in the crypt section is not found (DECK-14)" do
    result = import(deck_text(crypt: "1x Blood Doll"))

    assert_equal [ :card_not_found ], line(result, 2).errors
  end

  test "an ambiguous name lists its candidates and blocks the import (DECK-14)" do
    result = import(deck_text(crypt: "2x Alan Sovereign"))

    ambiguous = line(result, 2)
    assert_equal [ :card_ambiguous ], ambiguous.errors
    assert_equal [ @alan, @alan_adv ], ambiguous.candidates
    assert_equal [ "Alan Sovereign (G3)", "Alan Sovereign (G3 ADV)" ], ambiguous.candidates.map { Catalog::CardReference.label(_1) }
    assert_nil ambiguous.card
    assert_not result.applicable?
    assert_empty result.quantities
  end

  test "a resolution naming one candidate resolves the line (DECK-14)" do
    result = import(deck_text(crypt: "2x Alan Sovereign"), resolutions: { "2" => @alan_adv.id.to_s })

    assert result.applicable?
    assert_equal({ @alan_adv.id => 2 }, result.quantities)
    assert_equal [ @alan, @alan_adv ], line(result, 2).candidates
  end

  test "a resolution naming a card that is not a candidate is ignored (DECK-14)" do
    [ @theo_g2.id, @blood_doll.id, "abc", "" ].each do |card_id|
      result = import(deck_text(crypt: "2x Alan Sovereign"), resolutions: { "2" => card_id.to_s })

      assert_equal [ :card_ambiguous ], line(result, 2).errors, card_id.inspect
      assert_not result.applicable?
    end
    other_line = import(deck_text(crypt: "2x Alan Sovereign"), resolutions: { "3" => @alan.id.to_s })
    assert_equal [ :card_ambiguous ], line(other_line, 2).errors
  end

  test "structural errors reject the whole text (DECK-15)" do
    assert_equal [ :text_blank ], import("").errors
    assert_equal [ :text_blank ], import(" \n\t\n").errors
    assert_equal [ :text_blank ], import(nil).errors
    assert_equal [ :text_too_large ], import(deck_text + ("a" * (64.kilobytes + 1 - deck_text.bytesize))).errors
    assert_equal [ :too_many_lines ], import(deck_text + ("\n" * 2_000)).errors
    assert_equal [ :section_missing ], import("Deck Name: X\n1 Blood Doll\n").errors
    assert_equal [ :section_missing ], import("Crypt\n1x Gustaphe Brunnelle\n").errors
    assert_equal [ :section_missing ], import("Library\n1x Blood Doll\n").errors
    assert_equal [ :card_outside_section ], import("1x Blood Doll\n#{deck_text}").errors

    result = import("")
    assert_not result.success?
    assert_not result.applicable?
    assert_empty result.lines
  end

  test "the size limits sit exactly at 64 KiB and 2,000 lines (DECK-15)" do
    at_size = deck_text + ("a" * (64.kilobytes - deck_text.bytesize))
    assert_equal 64.kilobytes, at_size.bytesize
    assert_not_includes import(at_size).errors, :text_too_large

    at_lines = deck_text + ("\n" * (2_000 - deck_text.count("\n")))
    assert_equal 2_000, at_lines.count("\n")
    assert_not_includes import(at_lines).errors, :too_many_lines
    assert_equal [ :too_many_lines ], import("#{at_lines}x").errors
  end

  test "invalid UTF-8 and NUL bytes are rejected before any lookup (DECK-15)" do
    assert_equal [ :text_invalid ], import(deck_text(library: "1x Blood \xFF Doll")).errors
    assert_equal [ :text_invalid ], import(deck_text(library: "1x Blood\0Doll")).errors
  end

  test "an empty deck text (both headers, no lines) is applicable (DECK-15)" do
    result = import("Crypt (0 cards)\n\nLibrary (0 cards)\n")

    assert result.applicable?
    assert_empty result.quantities
    assert_empty result.warnings
  end

  test "quantities outside 1..999 are line errors (DECK-15)" do
    result = import(deck_text(library: "0x Blood Doll\n1000x Abactor\n999x 419 Operation"))

    assert_equal [ :quantity_invalid ], line(result, 4).errors
    assert_equal [ :quantity_invalid ], line(result, 5).errors
    assert line(result, 6).resolved?
    assert_not result.applicable?
    assert_equal [ "quantidade inválida; use de 1 a 999" ], line(result, 4).error_messages
  end

  test "the x after the quantity is mandatory (DECK-15)" do
    result = import(deck_text(library: "419 Operation\n1x 419 Operation\n2 x Blood Doll\nsome prose"))

    assert_equal [ :line_unparseable ], line(result, 4).errors
    assert_equal @operation, line(result, 5).card
    assert_equal @blood_doll, line(result, 6).card
    assert_equal [ :line_unparseable ], line(result, 7).errors
    assert_not result.applicable?
  end

  test "repeated lines of a card consolidate into one quantity (DECK-17)" do
    result = import(deck_text(crypt: "1x Gustaphe Brunnelle\n2x gustaphe brunnelle (G2)", library: "4x Blood Doll\n5x Blood Doll"))

    assert result.applicable?
    assert_equal({ @gustaphe.id => 3, @blood_doll.id => 9 }, result.quantities)
    assert_equal 2, result.preview_lines.size
  end

  test "a card whose lines add past 999 rejects each of those lines (DECK-17)" do
    result = import(deck_text(library: "500x Blood Doll\n500x Blood Doll\n1x Abactor"))

    assert_equal [ :quantity_total_exceeded ], line(result, 4).errors
    assert_equal [ :quantity_total_exceeded ], line(result, 5).errors
    assert line(result, 6).resolved?
    assert_not result.applicable?
  end

  test "a declared section total that differs from the lines is only a warning (DECK-13)" do
    result = import("Crypt (12 cards)\n2x Gustaphe Brunnelle\nLibrary (2 cards)\n2x Blood Doll\n")

    assert result.applicable?
    assert_equal [ Deck::TextImport::Warning.new(key: :declared_total_mismatch, section: "crypt", declared: 12, counted: 2) ], result.warnings
    assert_equal "A seção Cripta declara 12 cartas, mas as linhas somam 2.", result.warnings.first.message
  end

  test "every error and warning key has a pt-BR message" do
    %i[text_blank text_too_large too_many_lines text_invalid section_missing card_outside_section
       quantity_invalid line_unparseable card_not_found card_ambiguous quantity_total_exceeded].each do |key|
      assert I18n.exists?("deck_imports.errors.#{key}", :"pt-BR"), key
      assert_no_match(/%\{/, Deck::TextImport.message(key), key)
    end
    assert_equal "O texto passa do limite de 64 KiB.", Deck::TextImport.message(:text_too_large)
    assert_equal "O texto passa do limite de 2000 linhas.", Deck::TextImport.message(:too_many_lines)
  end

  test "an exported deck with homonyms parses back to the same quantities (DECK-17)" do
    deck = Deck.create!(user: users(:one), name: "Round trip")
    { @alan => 2, @alan_adv => 3, @theo_g2 => 1, @theo_g6 => 4, @corine => 2, @blood_doll => 10, @operation => 1 }
      .each { |card, quantity| deck.deck_cards.create!(card:, quantity:) }

    result = import(Deck::TextExport.new(deck).to_s)

    assert result.applicable?
    assert_empty result.warnings
    assert_equal deck.deck_cards.to_h { [ _1.card_id, _1.quantity ] }, result.quantities
  end

  test "a line with a leading article resolves to the catalog's 'Name, The' card and the text becomes applicable (DECK-13, DECK-17)" do
    coven = library(100_004, "Coven, The", "Master")
    Card.update_all("name_search = unaccent(name)")

    result = import(deck_text(library: "1x The Coven\n1x Coven, The\n"))

    assert result.applicable?, result.lines.map(&:error_messages).inspect
    assert_equal [ coven, coven ], result.lines.map(&:card)
    assert_equal({ coven.id => 2 }, result.quantities)
  end
end
