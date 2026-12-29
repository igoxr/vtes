class User < ApplicationRecord
  has_secure_password
  has_many :sessions, dependent: :destroy
  has_many :collection_items, dependent: :delete_all
  has_many :decks, dependent: :destroy
  has_one :collection_import, dependent: :destroy
  has_one :llm_credential, class_name: "UserLlmCredential", dependent: :destroy
  has_many :user_roles, dependent: :delete_all
  has_many :roles, through: :user_roles
  has_many :import_runs, dependent: :restrict_with_exception
  has_one_attached :avatar do |attachable|
    attachable.variant :sidebar, resize_to_fill: [ 40, 40 ]
    attachable.variant :menu, resize_to_fill: [ 64, 64 ]
  end

  validate :avatar_is_image

  normalizes :email_address, with: ->(e) { e.strip.downcase }
  normalizes :username, with: ->(u) { u.strip.downcase }

  validates :email_address, presence: true,
    format: { with: URI::MailTo::EMAIL_REGEXP, allow_blank: true },
    uniqueness: { case_sensitive: false }
  validates :username, presence: true,
    length: { in: 5..30, allow_blank: true },
    format: { with: /\A[a-z0-9_-]+\z/, allow_blank: true },
    uniqueness: { case_sensitive: false }
  validates :password, length: { minimum: 8 }, allow_nil: true

  generates_token_for :email_confirmation, expires_in: 24.hours do
    confirmed_at
  end

  def role?(name) = roles.exists?(name: name.to_s)

  def grant_role!(name)
    role = Role.create_or_find_by!(name: checked_role_name(name))
    user_roles.create_or_find_by!(role:).previously_new_record? ? :granted : :already_granted
  end

  def revoke_role!(name)
    user_roles.where(role: Role.where(name: checked_role_name(name))).delete_all.positive? ? :revoked : :not_granted
  end

  private
    # Only content Active Storage identifies as a processable image stays attached (TAI-25).
    def avatar_is_image
      errors.add(:avatar, I18n.t("avatar.not_an_image")) if avatar.attached? && !avatar.variable?
    end

    def checked_role_name(name)
      name = name.to_s
      raise ArgumentError, "unknown role: #{name}" unless Role::NAMES.include?(name)

      name
    end
end
