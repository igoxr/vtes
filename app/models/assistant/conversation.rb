module Assistant
  class Conversation < ApplicationRecord
    TITLE_LENGTH = 80

    belongs_to :user
    belongs_to :deck, class_name: "::Deck", optional: true
    has_many :questions, -> { order(:id) }, class_name: "Assistant::Question", dependent: :delete_all

    validates :title, presence: true

    # The deck it was about no longer exists (AST-10).
    def deck_gone? = with_deck && deck_id.nil?
  end
end
