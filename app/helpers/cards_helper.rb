module CardsHelper
  # Glyphs of the KRCG icon fonts (ankha2.otf, vtes-clans.otf), keyed by the catalog's
  # discipline abbreviation (UPPERCASE = superior) and clan name. No glyph: text only.
  DISCIPLINE_ICONS = {
    "abo" => "w",
    "ABO" => "W",
    "ani" => "i",
    "ANI" => "I",
    "aus" => "a",
    "AUS" => "A",
    "cel" => "c",
    "CEL" => "C",
    "chi" => "k",
    "CHI" => "K",
    "dai" => "y",
    "DAI" => "Y",
    "def" => "@",
    "DEF" => "@",
    "dem" => "e",
    "DEM" => "E",
    "dom" => "d",
    "DOM" => "D",
    "for" => "f",
    "FOR" => "F",
    "inn" => "\#",
    "INN" => "\#",
    "jud" => "%",
    "JUD" => "%",
    "mal" => "â",
    "MAL" => "ã",
    "mar" => "&",
    "MAR" => "&",
    "mel" => "m",
    "MEL" => "M",
    "myt" => "x",
    "MYT" => "X",
    "nec" => "n",
    "NEC" => "N",
    "obe" => "b",
    "OBE" => "B",
    "obf" => "o",
    "OBF" => "O",
    "obt" => "$",
    "OBT" => "£",
    "pot" => "p",
    "POT" => "P",
    "pre" => "r",
    "PRE" => "R",
    "pro" => "j",
    "PRO" => "J",
    "qui" => "q",
    "QUI" => "Q",
    "red" => "*",
    "RED" => "*",
    "san" => "g",
    "SAN" => "G",
    "ser" => "s",
    "SER" => "S",
    "spi" => "z",
    "SPI" => "Z",
    "str" => "à",
    "STR" => "á",
    "tem" => "?",
    "TEM" => "!",
    "tha" => "t",
    "THA" => "T",
    "thn" => "h",
    "THN" => "H",
    "val" => "l",
    "VAL" => "L",
    "ven" => "(",
    "VEN" => "(",
    "vic" => "v",
    "VIC" => "V",
    "vis" => "u",
    "VIS" => "U",
    "viz" => ")",
    "VIZ" => ")"
  }.freeze

  CLAN_ICONS = {
    "Abomination" => "A",
    "Ahrimane" => "B",
    "Akunanse" => "C",
    "Assamite" => "n",
    "Avenger" => "1",
    "Baali" => "E",
    "Banu Haqim" => "n",
    "Blood Brother" => "F",
    "Brujah" => "o",
    "Brujah antitribu" => "H",
    "Caitiff" => "I",
    "Daughter of Cacophony" => "J",
    "Defender" => "2",
    "Follower of Set" => "r",
    "Gangrel" => "p",
    "Gangrel antitribu" => "M",
    "Gargoyle" => "N",
    "Giovanni" => "O",
    "Guruhi" => "P",
    "Harbinger of Skulls" => "Q",
    "Innocent" => "3",
    "Ishtarri" => "R",
    "Judge" => "4",
    "Kiasyd" => "S",
    "Lasombra" => "w",
    "Malkavian" => "q",
    "Malkavian antitribu" => "V",
    "Martyr" => "5",
    "Ministry" => "r",
    "Nagaraja" => "W",
    "Nosferatu" => "s",
    "Nosferatu antitribu" => "Y",
    "Osebo" => "Z",
    "Pander" => "a",
    "Ravnos" => "b",
    "Redeemer" => "6",
    "Salubri" => "c",
    "Salubri antitribu" => "d",
    "Samedi" => "e",
    "Toreador" => "t",
    "Toreador antitribu" => "g",
    "Tremere" => "u",
    "Tremere antitribu" => "i",
    "True Brujah" => "j",
    "Tzimisce" => "k",
    "Ventrue" => "v",
    "Ventrue antitribu" => "m",
    "Visionary" => "7"
  }.freeze

  # Pairs a list of values or [label, value] options into [label, "value"].
  def filter_options(options)
    options.map { |option| option.is_a?(Array) ? [ option.first.to_s, option.last.to_s ] : [ option.to_s, option.to_s ] }
  end

  # A group of checkboxes named `key[]`, with the submitted values checked.
  # `icons` maps a value to a glyph of the icon font `icon_kind` (:discipline or :clan); decorative.
  # `default` is checked when nothing was submitted (the "any" option of a list).
  def filter_checkboxes(key, options, selected, icons: {}, icon_kind: nil, default: nil)
    selected = Array(default) if selected.empty?
    selected = selected.map(&:to_s)
    safe_join(filter_options(options).each_with_index.map do |(label, value), index|
      glyph = icons[value]
      icon = glyph ? tag.span(glyph, class: "icon icon--#{icon_kind}", aria: { hidden: true }) : "".html_safe
      render(Components::ToggleChipComponent.new(name: key, value:, id: "#{key}-#{index}", checked: selected.include?(value))) { icon + " #{label}" }
    end, " ")
  end

  # One radio chip per option; the first one is checked when `selected` matches none.
  def filter_radios(name, options, selected)
    options = filter_options(options)
    checked = options.map(&:last).include?(selected.to_s) ? selected.to_s : options.first.last
    safe_join(options.each_with_index.map do |(label, value), index|
      render(Components::ToggleChipComponent.new(name:, value:, id: "#{name}-#{index}", checked: value == checked, multiple: false)) { label }
    end, " ")
  end

  # A labelled group of filter chips: a fieldset card whose legend names the filter, holding
  # a toggle group (shadcn) over the native inputs.
  def filter_group(label, content, scroll: false)
    chips = tag.div(content, class: [ "chips", "ui-toggle-group", ("chips--scroll" if scroll) ], data: { slot: "toggle-group" })
    tag.fieldset(tag.legend(label) + chips, class: "filter-group ui-card", data: { slot: "card" })
  end

  # A toggle group item; data-state is the state rendered by the server, the CSS follows :checked.
  def filter_chip(content, on)
    tag.label(content, class: "ui-toggle-group-item", data: { slot: "toggle-group-item", state: on ? "on" : "off" })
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
