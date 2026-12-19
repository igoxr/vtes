class Strategy
  # What the classifier needs to know about each catalog card, in four queries
  # (cards, clans, disciplines of either level, titles).
  module CardFacts
    Fact = Data.define(:id, :kind, :card_type, :text, :banned, :clans, :disciplines, :titles)

    # { card_id => Fact } for the given IDs, or for the whole catalog.
    def self.load(card_ids = :all)
      cards = card_ids == :all ? Card.all : Card.where(id: card_ids)
      ids = cards.select(:id)
      clans = group(CardClan.joins(:clan).where(card_id: ids).pluck(:card_id, "clans.name"))
      disciplines = group(CardDiscipline.joins(:discipline).where(card_id: ids).pluck(:card_id, "disciplines.abbrev"))
      titles = group(CardAttribute.where(card_id: ids, category: "title").pluck(:card_id, :value))

      cards.pluck(:id, :kind, :card_type, :text, :banned).to_h do |id, kind, card_type, text, banned|
        [ id, Fact.new(id:, kind:, card_type:, text:, banned:, clans: clans.fetch(id, []),
                       disciplines: disciplines.fetch(id, []), titles: titles.fetch(id, [])) ]
      end
    end

    def self.group(pairs) = pairs.group_by(&:first).transform_values { _1.map(&:last) }
    private_class_method :group
  end
end
