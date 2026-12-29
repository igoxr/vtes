# The owner confirms a proposal. Anyone else finds nothing (AST-68).
class AssistantApplicationsController < ApplicationController
  def create
    question = Assistant::Question.where(user: Current.user).find(params[:assistant_question_id])
    @conversation = question.conversation
    Current.user.decks.find(@conversation.deck_id)

    outcome = Assistant::ApplyProposal.new(question).call
    flash_key = outcome == :applied ? :notice : :alert
    redirect_to assistant_conversation_path(@conversation), flash_key => t("assistant.applications.#{outcome}")
  end

  private
    def signal_timeout_path = assistant_conversation_path(@conversation)
end
