class AssistantConversationsController < ApplicationController
  include AssistantPage

  def index
    @deck = Current.user.decks.find(params[:deck_id]) if params[:deck_id].present?
    @conversations = conversations.order(updated_at: :desc, id: :desc)
  end

  def show
    load_conversation(conversations.find(params[:id]))
  end

  def destroy
    conversations.find(params[:id]).destroy!
    redirect_to assistant_path, notice: t(".destroyed")
  end
end
