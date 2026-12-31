class AssistantQuestionsController < ApplicationController
  include AssistantPage

  # Another user's conversation or deck is simply not found (AST-07).
  def create
    conversation = conversations.find(params[:conversation_id]) if params[:conversation_id].present?
    deck = Current.user.decks.find(params[:deck_id]) if conversation.nil? && params[:deck_id].present?
    content = params.expect(question: %i[content])[:content]
    attachment = params.dig(:question, :attachment).presence
    # Counted in what Rack saved: a repeated field name leaves only the last one in the params.
    return refuse(:attachment_count, conversation, deck, content) if request.env["rack.tempfiles"].to_a.size > 1

    result = Assistant::Ask.new(user: Current.user, content:, conversation:, deck:, attachment:).call

    if result.ok?
      redirect_to assistant_conversation_path(result.question.conversation_id, **panel_params)
    else
      refuse(result.error, conversation, deck, content)
    end
  end

  private
    def panel_params = { panel: (params[:panel] if AssistantPage::PANELS.include?(params[:panel])) }.compact

    # The typed text stays in the field (AST-05).
    def refuse(error, conversation, deck, content)
      @content = content
      @error = t("assistant.refusals.#{error}", maximum: assistant_settings.message_max_chars,
                                               limit: assistant_settings.daily_limit)
      # The browser does not keep a chosen file across the answer (ATT-07).
      @error = "#{@error} #{t("assistant.refusals.reattach")}" if params.dig(:question, :attachment).present?
      if conversation
        load_conversation(conversation)
        load_workspace(conversation, nil)
        render "assistant_conversations/show", status: :unprocessable_content
      else
        @deck = deck
        load_workspace(nil, deck)
        render "assistant_conversations/index", status: :unprocessable_content
      end
    end
end
