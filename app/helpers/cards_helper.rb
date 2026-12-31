module CardsHelper
  # The mark of a retired card or printing (SRC-18, SRC-25); nil for an active one.
  def retired_badge(record)
    render(Components::BadgeComponent.new(t("cards.retired"), variant: :outline, class: "card-retired")) if record&.retired_at
  end

  # Glyphs of the KRCG clan font (vtes-clans.otf), keyed by clan name. No glyph: text only.
  # Disciplines and card types are KRCG SVGs (Components::KrcgIconComponent, LAY-38).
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

  # The KRCG svg of a discipline, or nil when there is none and the text stands alone.
  def discipline_icon(abbrev, level: :inferior, label: nil)
    component = Components::KrcgIconComponent.discipline(abbrev.to_s.downcase, level:, label:)
    render(component) if component
  end

  def card_type_icon(name, label: nil)
    component = Components::KrcgIconComponent.card_type(name, label:)
    render(component) if component
  end

  # "Action/Combat": each type with its svg, in one piece of text (LAY-38).
  # The KRCG svgs carry no margin (LY3-31): the gap of this box parts them from each other and
  # from their name, without adding text. No icon, no box.
  def icon_label(icon, text) = icon.present? ? tag.span(safe_join([ icon, text ].compact), class: "icon-label") : text

  def card_type_with_icons(card_type)
    safe_join(card_type.to_s.split("/").map { icon_label(card_type_icon(_1.strip), _1) }, "/")
  end

  # For the views that have the discipline's name, not its abbreviation; inferior symbol.
  def discipline_name_icon(name)
    @discipline_abbrevs ||= Discipline.pluck(:name, :abbrev).to_h
    abbrev = @discipline_abbrevs[name]
    discipline_icon(abbrev) if abbrev
  end

  # The icon of a profile bucket: the svg of a "type" or "discipline", the font glyph of a "clan" that has
  # one; other dimensions, and a clan without a glyph, have none.
  def dimension_icon(dimension, bucket)
    case dimension.to_s
    when "type" then card_type_icon(bucket)
    when "discipline" then discipline_name_icon(bucket)
    when "clan" then (glyph = CLAN_ICONS[bucket]) && tag.span(glyph, class: "icon icon--clan", aria: { hidden: true })
    end
  end

  # A group of checkboxes named `key[]`, with the submitted values checked.
  # `icon_kind` :type draws each value's card type svg; :clan the glyph `icons` maps it to. Decorative.
  # `default` is checked when nothing was submitted (the "any" option of a list).
  def filter_checkboxes(key, options, selected, icons: {}, icon_kind: nil, default: nil)
    selected = Array(default) if selected.empty?
    selected = selected.map(&:to_s)
    safe_join(filter_options(options).each_with_index.map do |(label, value), index|
      glyph = icons[value]
      icon = icon_kind == :type ? card_type_icon(value) : (tag.span(glyph, class: "icon icon--#{icon_kind}", aria: { hidden: true }) if glyph)
      icon ||= "".html_safe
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

  # A ruling as published, except that its card markup ({101222|Mirror Image}) reads as the name.
  def ruling_text(ruling)
    multiline(ruling.text.gsub(/\{\d+\|([^{}]*)\}/, "\\1"))
  end

  def ruling_reference(reference)
    return reference.label unless reference.url.match?(%r{\Ahttps?://}i)

    link_to(reference.label, reference.url, rel: "noopener noreferrer")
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
    ban_year = Banlist.current&.active_years&.[](card.id)
    traits = (attributes.fetch("trait", []) - [ "banned" ] + [ ("banned" if ban_year) ]).compact.sort
    shared + kind_rows + [ [ :aka, card.aka ], [ :traits, traits.join(", ") ], [ :banned, ban_year&.to_s ] ]
  end

  # The decorative icons of an attribute card: the clan glyphs of any card and the type svgs of
  # a library card. Attributes without an icon get none (nil).
  def card_attribute_icons(card, key)
    icons = case key
    when :clans
      card.clans.filter_map { CLAN_ICONS[_1.name] }.map { tag.span(_1, class: "icon icon--clan", aria: { hidden: true }) }
    when :type then card.library? ? card.card_type.split("/").filter_map { card_type_icon(_1.strip) } : []
    else []
    end
    return if icons.blank?

    # The clan glyphs are spaced by a margin; the KRCG svgs have none, so their box parts them.
    key == :type ? icon_label(safe_join(icons), nil) : safe_join(icons)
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
