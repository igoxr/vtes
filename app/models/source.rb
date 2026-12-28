# Where imported items come from (SRC-01). Rows are created from REGISTRY on
# first use, so no database needs a seed.
class Source < ApplicationRecord
  PARADOX_NOTICE = "Portions of the materials are the copyrights and trademarks of Paradox Interactive AB, and are used " \
                   "with permission. All rights reserved.".freeze
  KRCG_LICENSE = "Dark Pack (conteúdo); termos da compilação não verificados".freeze
  KRCG_ATTRIBUTION = "#{PARADOX_NOTICE} Compilação: KRCG (static.krcg.org)".freeze

  REGISTRY = {
    "vekn_cards" => { name: "VEKN, lista oficial de cartas",
                      url: "https://www.vekn.net/images/stories/downloads/vtescsv_utf8.zip", source_type: "card_data",
                      reliability_level: "L1", license: "Dark Pack (Paradox Interactive)", attribution: PARADOX_NOTICE },
    "krcg_vtes" => { name: "KRCG, rulings e traduções", url: "https://static.krcg.org/data/vtes.json",
                     source_type: "rulings", reliability_level: "L2", license: KRCG_LICENSE, attribution: KRCG_ATTRIBUTION },
    "krcg_twda" => { name: "KRCG, Tournament Winning Deck Archive", url: "https://static.krcg.org/data/twda.json",
                     source_type: "tournament_decks", reliability_level: "L3", license: KRCG_LICENSE,
                     attribution: KRCG_ATTRIBUTION },
    "vekn_rulebook" => { name: "VEKN, Rulebook", url: "https://www.vekn.net/rulebook",
                         source_type: "rules_document", reliability_level: "L1", license: "Todos os direitos reservados",
                         attribution: PARADOX_NOTICE },
    "vekn_tournament_rules" => { name: "VEKN, Tournament Rules", url: "https://www.vekn.net/tournament-rules",
                                 source_type: "rules_document", reliability_level: "L1",
                                 license: "Todos os direitos reservados", attribution: PARADOX_NOTICE },
    "vekn_judges_guide" => { name: "VEKN, Judges' Guide", url: "https://www.vekn.net/judges-guide",
                             source_type: "rules_document", reliability_level: "L1",
                             license: "Todos os direitos reservados", attribution: PARADOX_NOTICE },
    # Not a source of content: it names the runs that index the database, so that
    # they are never read as an import of a source.
    "knowledge_index" => { name: "Índice de consulta", url: "https://www.vekn.net/", source_type: "index_run",
                           reliability_level: "L3", license: KRCG_LICENSE, attribution: KRCG_ATTRIBUTION }
  }.freeze

  # SPEC_DEVIATION: design.md says find_or_create_by!.
  # Reason: it costs one statement more on the first use than afterwards; this
  # pair always costs two, so an import's statement count does not vary.
  def self.fetch(slug)
    insert_all([ { slug:, **REGISTRY.fetch(slug) } ], unique_by: :slug)
    find_by!(slug:)
  end

  # A community file of the source folder: its row follows the manifest (AD-077).
  def self.community(entry)
    slug = "kb_#{entry.id}"
    upsert_all([ { slug:, name: entry.title, url: entry.url.to_s, source_type: "community_document",
                   reliability_level: "L4", license: "Documento público da comunidade", attribution: entry.author } ],
               unique_by: :slug)
    find_by!(slug:)
  end
end
