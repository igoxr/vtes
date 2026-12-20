# The words and numbers of a deck detail's section summaries (LAY-22), from Deck::ListSummary.
# A value the records do not give leaves no card (LAY-05).
module DeckSummaryHelper
  def deck_number(value, precision:, strip: false)
    number_with_precision(value, precision:, separator: ",", delimiter: ".", strip_insignificant_zeros: strip)
  end

  def deck_percent(value) = "#{deck_number(value, precision: 1, strip: true)}%"

  def crypt_description(crypt)
    groups = crypt.groups.map { t("deck_detail.crypt.group", group: _1) }.join(" / ")

    [ t("deck_detail.crypt.unique_vampires", count: crypt.unique),
      (t("deck_detail.crypt.groups", groups:) if groups.present?),
      crypt.clans.join(", ").presence ].compact.join(" · ")
  end

  def crypt_summary_cards(crypt)
    card = Components::DeckDetailComponent::SummaryCard
    groups = crypt.groups.values_at(0, -1).compact.uniq.map { t("deck_detail.crypt.group", group: _1) }.join("–")
    disciplines = safe_join(crypt.base_disciplines.map { |discipline|
      tag.span(safe_join([ discipline_icon(discipline.abbrev), tag.abbr(discipline.abbrev.upcase, title: discipline.name) ].compact, " "), class: "text-nowrap")
    }, " · ")

    [
      card.new(title: t("deck_detail.crypt.total"), value: t("deck_detail.cards", count: crypt.total),
               detail: (t("deck_detail.crypt.unique", count: crypt.unique, share: deck_percent(crypt.unique_share)) if crypt.unique_share)),
      (card.new(title: t("deck_detail.crypt.capacity"), value: deck_number(crypt.capacity_average, precision: 2),
                detail: t("deck_detail.crypt.capacity_range", min: crypt.capacity_min, max: crypt.capacity_max)) if crypt.capacity_average),
      (card.new(title: t("deck_detail.crypt.disciplines"), value: disciplines, detail: groups.presence) if crypt.base_disciplines.any?)
    ].compact
  end
end
