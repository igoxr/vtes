class AssistantQuestionsController < ApplicationController
  include AssistantPage

  # Another user's conversation or deck is simply not found (AST-07).
  def create
    conversation = conversations.find(params[:conversation_id]) if params[:conversation_id].present?
    deck = Current.user.decks.find(params[:deck_id]) if conversation.nil? && params[:deck_id].present?
    content = params.expect(question: %i[content])[:content]
    result = Assistant::Ask.new(user: Current.user, content:, conversation:, deck:).call

    if result.ok?
      redirect_to assistant_conversation_path(result.question.conversation_id)
    else
      refuse(result.error, conversation, deck, content)
    end
  end

  private
    # The typed text stays in the field (AST-05).
    def refuse(error, conversation, deck, content)
      @content = content
      @error = t("assistant.refusals.#{error}", maximum: assistant_settings.message_max_chars,
                                               limit: assistant_settings.daily_limit)
      if conversation
        load_conversation(conversation)
        render "assistant_conversations/show", status: :unprocessable_content
      else
        @deck = deck
        @conversations = conversations.order(updated_at: :desc, id: :desc)
        render "assistant_conversations/index", status: :unprocessable_content
      end
    end
end
