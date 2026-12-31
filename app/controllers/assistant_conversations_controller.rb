class AssistantConversationsController < ApplicationController
  include AssistantPage

  def index
    @deck = Current.user.decks.find(params[:deck_id]) if params[:deck_id].present?
    load_workspace(nil, @deck)
  end

  def show
    load_conversation(conversations.find(params[:id]))
    load_workspace(@conversation, nil)
  end

  def destroy
    conversations.find(params[:id]).destroy!
    redirect_to assistant_path, notice: t(".destroyed")
  end
end
