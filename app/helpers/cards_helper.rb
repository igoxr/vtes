module CardsHelper
  # Pairs a list of values or [label, value] options into [label, "value"].
  def filter_options(options)
    options.map { |option| option.is_a?(Array) ? [ option.first.to_s, option.last.to_s ] : [ option.to_s, option.to_s ] }
  end

  # A group of checkboxes named `key[]`, with the submitted values checked.
  def filter_checkboxes(key, options, selected)
    safe_join(filter_options(options).map do |label, value|
      tag.label(check_box_tag("#{key}[]", value, selected.include?(value), id: nil) + " #{label}")
    end, " ")
  end

  # A multiple select named `key[]`; `default` is selected when nothing was submitted.
  def filter_select(key, options, selected, default: nil)
    selected = Array(default) if selected.empty?
    select_tag "#{key}[]", options_for_select(filter_options(options), selected), multiple: true, id: nil
  end

  # Official text kept literal: escaped, with each source line break shown.
  def multiline(text)
    safe_join(text.to_s.lines(chomp: true), tag.br)
  end

  # [label key, value] for every attribute of the card's kind; a blank value
  # stays blank so the view shows "Não informado" instead of inventing one.
  def card_attribute_rows(card)
    attributes = card.card_attributes.group_by(&:category).transform_values { |rows| rows.map(&:value) }
    shared = [ [ :type, card.card_type ], [ :aka, card.aka ] ]
    kind_rows = card.crypt? ? crypt_rows(card, attributes) : library_rows(card, attributes)
    shared + kind_rows + [ [ :banned, card.banned ] ]
  end

  private

  def crypt_rows(card, attributes)
    [ [ :capacity, card.capacity ], [ :group, card.crypt_group ], [ :clans, card.clans.map(&:name).join(", ") ],
      [ :disciplines, crypt_disciplines(card) ], [ :sect, attributes.fetch("sect", []).map { t("catalog.sects.#{_1}") }.join(", ") ],
      [ :title, attributes.fetch("title", []).join(", ") ], [ :traits, attributes.fetch("trait", []).join(", ") ],
      [ :path, card.path ] ]
  end

  def library_rows(card, attributes)
    [ [ :pool_cost, card.pool_cost ], [ :blood_cost, card.blood_cost ], [ :conviction_cost, card.conviction_cost ],
      [ :disciplines, library_disciplines(card) ], [ :clans, card.clans.map(&:name).join(", ") ],
      [ :sect, attributes.fetch("sect", []).map { t("catalog.sects.#{_1}") }.join(", ") ],
      [ :title, attributes.fetch("title", []).join(", ") ], [ :traits, attributes.fetch("trait", []).join(", ") ],
      [ :path, card.path ], [ :requirement, card.requirement ], [ :library_capacity, card.library_capacity ] ]
  end

  def crypt_disciplines(card)
    card.card_disciplines.sort_by(&:id).map do |link|
      link.level == "superior" ? "#{link.discipline.name} (#{t("cards.show.superior")})" : link.discipline.name
    end.join(", ")
  end

  # "Potence & Presence" is one group; "Spiritus/Animalism" is two.
  def library_disciplines(card)
    card.card_discipline_requirements.sort_by { [ _1.group, _1.id ] }.group_by(&:group).values
        .map { |group| group.map { _1.discipline.name }.join(" & ") }.join(" / ")
  end
end
