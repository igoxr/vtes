module AccountHelper
  # Up to 2 capitals from the username (the model has no name field): the first letter of the
  # first two parts split by _, - or ., or the first 2 letters of a single part (TAI-17).
  def user_initials(user)
    parts = user.username.split(/[_.-]/).reject(&:empty?)
    (parts.many? ? parts.first(2).map { _1[0] }.join : parts.first.to_s[0, 2]).upcase
  end

  AVATAR_PIXELS = { sidebar: 40, menu: 64 }.freeze

  # The processed square variant of the avatar, or nil (no attachment, not a processable image,
  # or the processor failed) so the caller falls back to the initials (TAI-25).
  def avatar_variant(user, size)
    return unless user.avatar.attached? && user.avatar.variable?

    user.avatar.variant(size.to_sym).processed
  rescue ActiveStorage::Error, ImageProcessing::Error, MiniMagick::Error
    nil
  end

  # Changes with the attached file (its checksum), so the avatar URL differs between users
  # and after a new attachment (V2-01).
  def avatar_version(user)
    user.avatar.blob.checksum if user.avatar.attached?
  end

  # The photo from the private route (empty alt: name and role already identify the person) or
  # the initials in a circle.
  def avatar_tag(user, size)
    return tag.span(user_initials(user), class: "avatar-initials rounded-circle", aria: { hidden: true }) unless avatar_variant(user, size)

    pixels = AVATAR_PIXELS.fetch(size.to_sym)
    image_tag account_avatar_path(size, v: avatar_version(user)), alt: "", width: pixels, height: pixels, class: "avatar-photo rounded-circle"
  end

  # Administrador wins over Moderador; with neither role, Usuário (TAI-17).
  def user_role_label(user)
    role = %i[admin moderator].find { user.role?(_1) } || :user
    t("layouts.application.roles.#{role}")
  end

  # "Membro desde dezembro de 2026", from the sign-up date (TAI-23).
  def member_since(user)
    t("layouts.application.member_since", date: l(user.created_at.to_date, format: :month_year))
  end

  # "Desde Dez/26", the sidebar card's shorter form of member_since, on one line (TAI-30): the
  # abbreviated month with a capital, and the year in 2 digits.
  # SPEC_DEVIATION: the card abbreviates the date ("Dez/26"), not design.md's "Desde <mês de ano>".
  # Reason: user, 2026-12-19: "Desde Dez/26"; the dropdown keeps member_since.
  def member_since_short(user)
    t("layouts.application.member_since_short", date: l(user.created_at.to_date, format: :month_year_short).upcase_first)
  end
end
