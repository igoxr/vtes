module DecksHelper
  # Icon-only badge of a TWDA copy with unrecognized cards (USA-16..18). It links
  # to the source deck while that deck exists (USA-56). The text is both tooltip
  # and accessible name; a plain span needs role="img" for aria-label to count.
  def twda_origin_badge(origin)
    return unless origin&.badge?

    text = t("decks.twda_origin_badge.text",
             copies: t("decks.twda_origin_badge.copies", count: origin.unrecognized_copies),
             cards: t("decks.twda_origin_badge.cards", count: origin.unrecognized_cards))
    attributes = { title: text, "aria-label": text, tabindex: "0", class: "twda-origin-badge" }

    # The stored external_id is the public URL key, so the TWDA deck is not loaded.
    return link_to("⚠", twda_deck_path(origin.twda_external_id), attributes) if origin.twda_deck_id

    tag.span("⚠", role: "img", **attributes)
  end

  # "Clã X, Y · Grupos 6–7 · Cripta 12 · Biblioteca 90" (LAY-59), from the lines' statistics and
  # legality; a part with no data is left out and so is the whole line when none remains. The clans
  # are bold (LAY-107) and escaped.
  def deck_header_summary(statistics, legality)
    groups = legality.crypt_groups
    parts = [ (t("decks.header.clans_html", clans: safe_join(statistics.crypt.clans.keys.map { tag.strong(_1) }, ", ")) if statistics.crypt.clans.any?),
              (if groups.any?
                 groups.first == groups.last ? t("decks.header.group", group: groups.first) : t("decks.header.groups", min: groups.first, max: groups.last)
               end),
              (t("decks.header.crypt", count: statistics.crypt.total) if statistics.crypt.total.positive?),
              (t("decks.header.library", count: statistics.library.total) if statistics.library.total.positive?) ].compact
    safe_join(parts, " · ").presence
  end
end
