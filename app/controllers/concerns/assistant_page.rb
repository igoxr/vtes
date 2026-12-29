# What the chat pages share: only the signed-in user's own conversations.
module AssistantPage
  extend ActiveSupport::Concern

  private
    def conversations = Assistant::Conversation.where(user: Current.user)
    def assistant_settings = @assistant_settings ||= Assistant::Settings.current

    def load_conversation(conversation)
      @conversation = conversation
      Assistant::Retention.new(settings: assistant_settings).expire(conversation.questions)
      @questions = conversation.questions.to_a
    end
end
