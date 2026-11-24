class User < ApplicationRecord
  has_secure_password
  has_many :sessions, dependent: :destroy
  has_many :collection_items, dependent: :delete_all
  has_many :decks, dependent: :destroy
  has_one :collection_import, dependent: :destroy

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
end
