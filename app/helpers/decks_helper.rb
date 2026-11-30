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
end
