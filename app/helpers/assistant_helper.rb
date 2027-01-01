module AssistantHelper
  # The number each citation id shows as, in the order it appears in the answer.
  # Under a suggested card's name: "Nosferatu G6" for the crypt, the types and any clan for the library (LY3-29).
  def card_subtitle(card)
    clans = card.clans.map(&:name).join(", ").presence
    return [ card.card_type.split("/").join(" / "), clans ].compact.join(" · ") unless card.crypt?

    group = card.crypt_group.to_s
    [ clans, (group.match?(/\A\d+\z/) ? "G#{group}" : group.presence) ].compact.join(" ")
  end

  def citation_numbers(answer)
    answer["citations"].to_a.reject { [ nil, "anexo" ].include?(_1["level"]) }.each_with_index.to_h { [ _1["id"], _2 + 1 ] }
  end
end
