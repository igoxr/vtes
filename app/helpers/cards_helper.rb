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

  # Library card types in the Ankha font, from KRCG's ANKHA_SYMBOLS (krcg/rulings.py).
  # Types it does not map (Master, Event) have no glyph.
  CARD_TYPE_ICONS = {
    "Action" => "0", "Action Modifier" => "1", "Political Action" => "2", "Ally" => "3", "Combat" => "4",
    "Equipment" => "5", "Reflex" => "6", "Reaction" => "7", "Retainer" => "8", "Power" => "§", "Conviction" => "¤"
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

  # Official text kept literal: escaped, with each source line break shown.
  def multiline(text)
    safe_join(text.to_s.lines(chomp: true), tag.br)
  end

  # [label key, value] for every attribute of the card's kind, in the order of the card page
  # (captures/card-detail-reference.png); a blank value stays blank so the view shows
  # "Não informado" instead of inventing one. Disciplines have their own section.
  def card_attribute_rows(card)
    attributes = card.card_attributes.group_by(&:category).transform_values { |rows| rows.map(&:value) }
    shared = [ [ :type, card.card_type ], [ :clans, card.clans.map(&:name).join(", ") ],
               [ :sect, attributes.fetch("sect", []).map { t("catalog.sects.#{_1}") }.join(", ") ],
               [ :title, attributes.fetch("title", []).map(&:upcase_first).join(", ") ] ]
    kind_rows = card.crypt? ? crypt_rows(card) : library_rows(card)
    shared + kind_rows + [ [ :aka, card.aka ], [ :traits, attributes.fetch("trait", []).join(", ") ], [ :banned, card.banned ] ]
  end

  # The decorative glyphs of an attribute card: the clans of any card and the types of a library
  # card, from the project's icon fonts. Attributes without a glyph in them get none (nil).
  def card_attribute_icons(card, key)
    glyphs = case key
    when :clans then card.clans.map { [ CLAN_ICONS[_1.name], :clan ] }
    when :type then card.library? ? card.card_type.split("/").map { [ CARD_TYPE_ICONS[_1.strip], :discipline ] } : []
    else []
    end.select(&:first)
    safe_join(glyphs.map { |glyph, kind| tag.span(glyph, class: "icon icon--#{kind}", aria: { hidden: true }) }) if glyphs.any?
  end

  # A crypt card's text as printed: the leading "<sect> <title>:" clause of the first line (up to
  # 40 characters, no ".", "[" or "+") and each "+N bleed" in bold, as
  # captures/card-detail-reference.png shows; any other text stays as is.
  def card_text(card)
    return multiline(card.text) unless card.crypt?

    lines = card.text.to_s.lines(chomp: true).each_with_index.map do |line, index|
      lead = index.zero? ? line[/\A[^.:\[+]{1,40}:/] : nil
      rest = lead ? line.delete_prefix(lead) : line
      bleeds = rest.split(/(\+\d+ bleed)/).map { _1.match?(/\A\+\d+ bleed\z/) ? tag.strong(_1) : _1 }
      safe_join([ (tag.strong(lead) if lead), *bleeds ].compact)
    end
    safe_join(lines, tag.br)
  end

  # The card's disciplines as read-only chips: a crypt card's in source order with their level;
  # a library card's requirement groups, "&" inside a group and "/" between groups.
  def card_discipline_chips(card)
    chip = ->(discipline, level) { render Components::DisciplineChipComponent.new(name: discipline.name, abbrev: discipline.abbrev, level:) }
    if card.crypt?
      safe_join(card.card_disciplines.sort_by(&:id).map { chip.(_1.discipline, _1.level == "superior" ? :superior : :basic) }, " ")
    else
      groups = card.card_discipline_requirements.sort_by { [ _1.group, _1.id ] }.group_by(&:group).values
      safe_join(groups.map { |group| safe_join(group.map { chip.(_1.discipline, :basic) }, " & ") }, " / ")
    end
  end

  # The release year beside an artist only when it is unambiguous: the card has a single
  # artist and every dated printing came out in the same year. Otherwise nil (LRF-02, LRF-03).
  def card_artist_year(card)
    return unless card.card_artists.size == 1

    years = card.printings.filter_map { _1.card_set.release_date&.year }.uniq
    years.first if years.one?
  end

  private

  def crypt_rows(card)
    [ [ :capacity, card.capacity ], [ :group, card.crypt_group ], [ :path, card.path ] ]
  end

  def library_rows(card)
    [ [ :pool_cost, card.pool_cost ], [ :blood_cost, card.blood_cost ], [ :conviction_cost, card.conviction_cost ],
      [ :requirement, card.requirement ], [ :library_capacity, card.library_capacity ], [ :path, card.path ] ]
  end
end
