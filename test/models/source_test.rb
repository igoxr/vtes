require "test_helper"

class SourceTest < ActiveSupport::TestCase
  NOTICE = "Portions of the materials are the copyrights and trademarks of Paradox Interactive AB, and are used with " \
           "permission. All rights reserved.".freeze
  KRCG_LICENSE = "Dark Pack (conteúdo); termos da compilação não verificados".freeze

  EXPECTED = {
    "vekn_cards" => [ "VEKN, lista oficial de cartas", "https://www.vekn.net/images/stories/downloads/vtescsv_utf8.zip",
                      "card_data", "L1", "Dark Pack (Paradox Interactive)", NOTICE ],
    "krcg_vtes" => [ "KRCG, rulings e traduções", "https://static.krcg.org/data/vtes.json", "rulings", "L2",
                     KRCG_LICENSE, "#{NOTICE} Compilação: KRCG (static.krcg.org)" ],
    "krcg_twda" => [ "KRCG, Tournament Winning Deck Archive", "https://static.krcg.org/data/twda.json",
                     "tournament_decks", "L3", KRCG_LICENSE, "#{NOTICE} Compilação: KRCG (static.krcg.org)" ]
  }.freeze

  test "SRC-01 registers each source with name, URL, type, level, license and attribution" do
    EXPECTED.each do |slug, values|
      source = Source.fetch(slug)

      assert_equal values, source.reload.attributes.values_at(*%w[name url source_type reliability_level license attribution]), slug
      assert_equal source, Source.fetch(slug), slug
    end
    assert_equal EXPECTED.keys.sort, Source.pluck(:slug).sort
  end

  test "SRC-01 the database accepts only reliability levels L1 to L5" do
    source = Source.fetch("vekn_cards")

    assert_nothing_raised { source.update_columns(reliability_level: "L5") }
    assert_raises(ActiveRecord::StatementInvalid) { source.update_columns(reliability_level: "L6") }
  end
end
