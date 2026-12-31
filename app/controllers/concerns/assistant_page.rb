# What the chat pages share: only the signed-in user's own conversations.
module AssistantPage
  extend ActiveSupport::Concern
  include DeckPage

  PANELS = %w[deck history].freeze

  included { helper_method :workspace_path }

  private
    def conversations = Assistant::Conversation.where(user: Current.user)
    def assistant_settings = @assistant_settings ||= Assistant::Settings.current

    def load_conversation(conversation)
      @conversation = conversation
      Assistant::Retention.new(settings: assistant_settings).expire(conversation.questions)
      @questions = conversation.questions.includes(:attachment).to_a
      load_excerpts(conversation)
    end

    # Per answered question, the excerpts it read; none once the file is gone.
    def load_excerpts(conversation)
      sent = @questions.filter_map { |question| (read = question.answer&.dig("attachment")) && [ question.id, read ] }
      contents = Assistant::Attachment.where(conversation_id: conversation.id, id: sent.map { _2["id"] }).pluck(:id, :content).to_h
      @excerpts = sent.to_h { |id, read| [ id, contents[read["id"]] && Assistant::Excerpts.shown(contents[read["id"]], read["excerpts"]) ] }
    end

    # What surrounds the chat (LY3-08..20): the history, of the deck's conversations or of all of
    # them, and the deck panel. Which one is open lives in the address: at most one (`panel`),
    # and on a narrow screen `tab` says which side shows.
    def load_workspace(conversation, deck)
      linked = conversation ? conversation.deck : deck
      @panel_deck = linked if linked && linked.user_id == Current.user.id
      @panel = params[:panel] if PANELS.include?(params[:panel])
      @panel = nil if @panel == "deck" && !@panel_deck
      @remote_key = UserLlmCredential.exists?(user_id: Current.user.id, active: true)
      @tab = @panel == "deck" && params[:tab] == "deck" ? "deck" : "chat"

      scope = @panel_deck ? conversations.where(deck_id: @panel_deck.id) : conversations
      @history = scope.order(updated_at: :desc, id: :desc).to_a
      load_panel_lines if @panel_deck
      load_suggested_cards
    end

    # The cards the answers on screen suggest, for their previews (LY3-12).
    def load_suggested_cards
      ids = Array(@questions).flat_map { _1.answer.to_h["cards"].to_a.map { |card| card["card_id"] } }.uniq
      @suggested_cards = Card.where(id: ids).includes(:clans, :card_types, card_disciplines: :discipline, card_discipline_requirements: :discipline).to_a
    end

    def load_panel_lines
      lines = @panel_deck.lines.sort_by { [ _1.card.name.downcase, _1.card.crypt_group.to_s, _1.card.advanced? ? 1 : 0 ] }
      @deck_cards = lines.index_by(&:card_id)
      summary = Deck::ListSummary.new(lines.map { list_entry(_1) })
      @panel_entries = %w[crypt library].to_h { [ _1, summary.section(_1) ] }
    end

    def workspace_path(conversation, **extra)
      return assistant_conversation_path(conversation, **extra) if conversation

      assistant_path(deck_id: @panel_deck&.id, **extra)
    end
end
