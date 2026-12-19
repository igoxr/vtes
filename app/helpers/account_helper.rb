module AccountHelper
  # Up to 2 capitals from the username (the model has no name field): the first letter of the
  # first two parts split by _, - or ., or the first 2 letters of a single part (TAI-17).
  def user_initials(user)
    parts = user.username.split(/[_.-]/).reject(&:empty?)
    (parts.many? ? parts.first(2).map { _1[0] }.join : parts.first.to_s[0, 2]).upcase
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
end
