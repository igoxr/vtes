# The words and numbers of a deck detail's section summaries (LAY-22), from Deck::ListSummary.
# A value the records do not give leaves no card (LAY-05).
module DeckSummaryHelper
  def deck_number(value, precision:, strip: false)
    number_with_precision(value, precision:, separator: ",", delimiter: ".", strip_insignificant_zeros: strip)
  end

  def deck_percent(value) = "#{deck_number(value, precision: 1, strip: true)}%"

  # The rows of a distribution bar (LAY-83) from { bucket => copies }, in the order given: the percentage is of the
  # section's `total`, so the rows of a card with several buckets may sum past 100. A type keeps its own colour;
  # the other dimensions take one of the nine by position, and "no discipline" the neutral one.
  def distribution_rows(dimension, buckets, total)
    buckets.each_with_index.map do |(bucket, copies), index|
      none = bucket == :none
      label = if none then t("deck_detail.distribution.no_discipline")
      elsif dimension.to_s == "group" then t("deck_detail.distribution.group", group: bucket)
      else bucket.to_s
      end
      tone = if dimension.to_s == "type" then "deck-type--#{bucket.to_s.parameterize}"
      elsif none then "deck-tone--none"
      else "deck-tone--#{index % 9 + 1}"
      end
      Components::DistributionComponent::Row.new(label:, copies:, share: (copies * 100.0 / total).round(1),
                                                 icon: (dimension_icon(dimension, bucket) unless none), tone:)
    end
  end

  # The first bucket that is not "no discipline" (LAY-95): a dominant type or the leading discipline.
  def leading_bucket(buckets)
    buckets.find { |bucket, _| bucket != :none }
  end

  # "Combat 37 · 41,1%": the leading bucket with its copies and share of the section, or nil without one (LAY-95).
  def leading_text(buckets, total)
    name, copies = leading_bucket(buckets)
    t("decks.statistics.leader", name:, copies:, share: deck_percent(copies * 100.0 / total)) if name
  end

  # "<occurrences> ocorrências · P%" of a distribution (LAY-96): the sum of the copies of its rows over the total of
  # the section, so a sum past 100% shows. Nil for a distribution without rows.
  def distribution_note(buckets, total)
    return if buckets.empty? || total.to_i.zero?

    occurrences = buckets.values.sum
    t("deck_detail.distribution.note", count: occurrences, share: deck_percent(occurrences * 100.0 / total))
  end

  # "Grupo 6" or "Grupos 6–7" from the concrete groups of a crypt (LAY-95); "ANY" is no group, so nil when there is none.
  def group_range(groups)
    numbers = groups.keys.map(&:to_s).grep(/\A\d+\z/).map(&:to_i)
    return if numbers.empty?

    min, max = numbers.minmax
    min == max ? t("deck_detail.distribution.group", group: min) : t("decks.statistics.groups_range", min:, max:)
  end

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

  def library_description(library)
    [ t("deck_detail.library.copies", count: library.total),
      t("deck_detail.library.distinct", count: library.distinct),
      t("deck_detail.library.categories", count: library.categories) ].join(" · ")
  end

  def library_summary_cards(library)
    card = Components::DeckDetailComponent::SummaryCard
    focus_type, focus_copies, focus_share = library.main_focus

    [
      card.new(title: t("deck_detail.library.composition"), value: t("deck_detail.cards", count: library.total),
               detail: t("deck_detail.library.unique", count: library.distinct)),
      (card.new(title: t("deck_detail.library.main_focus"), value: focus_type,
                detail: "#{focus_copies} · #{deck_percent(focus_share)}") if focus_type),
      (card.new(title: t("deck_detail.library.support"), value: library.support.map(&:first).join(" & "),
                detail: library.support.map { _2 }.join(" + ")) if library.support.any?)
    ].compact
  end

  # The order of the library's types (pills, bar and panels) on the deck, TWDA and precon pages, the one
  # of the approved precon capture; a type outside it follows, in the distribution's order (LAY-129).
  TYPE_ORDER = [ "Master", "Action", "Political Action", "Action Modifier", "Combat", "Reaction", "Equipment", "Retainer", "Ally" ].freeze

  # The crypt and library of a detail page, summaries over every line and the lines the filter
  # left, drawn by the block. `grouped` puts the library in one box per type.
  def deck_sections(summary, lines, id:, type:, grouped:, &line)
    %w[crypt library].map do |kind|
      count = summary.section(kind).sum(&:quantity)
      shown = lines.fetch(kind)
      extras = if count.zero?
        {}
      elsif kind == "crypt"
        { description: crypt_description(summary.crypt), summary: crypt_summary_cards(summary.crypt) }
      else
        library_extras(summary, shown, type:, grouped:, &line)
      end

      Components::DeckDetailComponent::Section.new(id: "#{id}-#{kind}", kind:, count:, title: t("deck_detail.sections.#{kind}", count:),
                                                   lines: shown.map(&line), **extras)
    end
  end

  # The display modes of a deck list as [value, label] pairs, for the radios of its page (LAY-131).
  def deck_view_choices = DeckListView::VIEWS.map { [ _1, t("deck_detail.views.#{_1}") ] }

  def crypt_line_disciplines(card)
    safe_join(card.card_disciplines.sort_by { _1.discipline.abbrev }.map { |entry|
      discipline = entry.discipline
      label = t("deck_detail.line.discipline", name: discipline.name, level: t("deck_detail.line.levels.#{entry.level}"))

      icon = discipline_icon(discipline.abbrev, level: entry.level.to_sym, label:) ||
        tag.abbr(entry.level == "superior" ? discipline.abbrev.upcase : discipline.abbrev, title: label)
      tag.span(icon, class: [ "deck-chip", ("deck-chip--superior" if entry.level == "superior") ])
    }, " ")
  end

  private
    def library_extras(summary, shown, type:, grouped:, &line)
      library = summary.library

      { description: library_description(library), summary: library_summary_cards(library),
        distribution: Components::DeckDetailComponent::Distribution.new(rows: in_order(library.distribution, TYPE_ORDER, &:first), total: library.total, selected: type),
        groups: (in_order(deck_groups(summary, shown, type:, &line), TYPE_ORDER, &:title) if grouped) }
    end

    def deck_groups(summary, lines, type:, &line)
      summary.groups(lines, type:).map do |group|
        Components::DeckDetailComponent::Group.new(title: group.type, copies: group.copies, share: group.share, lines: group.lines.map(&line))
      end
    end

    def in_order(items, order)
      items.each_with_index.sort_by { |item, index| [ order.index(yield(item)) || order.size, index ] }.map(&:first)
    end
end
