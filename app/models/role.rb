class Role < ApplicationRecord
  NAMES = %w[admin moderator].freeze

  has_many :user_roles, dependent: :restrict_with_exception

  validates :name, inclusion: { in: NAMES }
end
