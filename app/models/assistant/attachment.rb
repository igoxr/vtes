module Assistant
  # The text a user attached to one question. The database removes it with the
  # question, the conversation or the user (ATT-26, ATT-27).
  class Attachment < ApplicationRecord
    belongs_to :conversation, class_name: "Assistant::Conversation"
    belongs_to :question, class_name: "Assistant::Question"
    belongs_to :user
  end
end
