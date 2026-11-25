module Twda
  class Country < ApplicationRecord
    has_many :events, class_name: "Twda::Event", foreign_key: :country_id, inverse_of: :country, dependent: :restrict_with_exception

    validates :code, :name, presence: true
  end
end
