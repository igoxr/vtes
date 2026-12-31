require "test_helper"

class Layout063AssistantTest < ActionDispatch::IntegrationTest
  include ActiveJob::TestHelper

  setup do
    @user = users(:one)
    sign_in_as @user
    @deck = @user.decks.create!(name: "Meu Lasombra")
    @card = make_card(100_001, "Govern the Unaligned")
    @line = DeckCard.add(deck: @deck, card: @card, quantity: 3)
  end

  test "LY3-08 a conversation with a deck has the chat first and the deck panel beside it" do
    get assistant_conversation_path(conversation, panel: "deck")

    assert_select ".assistant-layout.assistant-layout--deck > section.assistant-chat + aside.assistant-deck"
    assert_includes css, "grid-template-columns:minmax(0, 7fr) minmax(20rem, 3fr)"
    assert_includes css, "@container assistant (width >= 56rem)"
  end

  test "LY3-09 without a deck the chat has no panel, toggle or tabs" do
    get assistant_conversation_path(answered(@user).conversation, panel: "deck")

    assert_select ".assistant-deck, .assistant-tabs, .assistant-deck-toggle", 0
    assert_select ".assistant-layout:not(.assistant-layout--deck) > section.assistant-chat"
  end

  test "LY3-10 the deck list starts open only from the deck button, and the toggle flips it" do
    get deck_path(@deck)
    assert_select "a[href=?]", assistant_path(deck_id: @deck.id, panel: "deck"), I18n.t("assistant.ask_about_deck")

    get assistant_path(deck_id: @deck.id)
    assert_select ".assistant-layout--deck", 0
    assert_select "a.assistant-deck-toggle[aria-expanded=false][href=?]", assistant_path(deck_id: @deck.id, panel: "deck")

    id = conversation.id
    get assistant_conversation_path(id, panel: "deck")
    assert_select "a.assistant-deck-toggle[aria-expanded=true][href=?]", assistant_conversation_path(id)

    post assistant_questions_path, params: { conversation_id: id, panel: "deck", question: { content: "E agora?" } }
    assert_redirected_to assistant_conversation_path(id, panel: "deck")
  end

  test "LY3-19 the history starts closed, excludes the deck list and follows the deck context" do
    mine = conversation
    other = answered(@user, "Sem deck").conversation
    answered(users(:two), "Pergunta alheia")

    get assistant_conversation_path(mine)
    assert_select ".assistant-layout--history", 0
    assert_select "a.assistant-history-toggle[aria-expanded=false][href=?]", assistant_conversation_path(mine, panel: "history")

    get assistant_conversation_path(mine, panel: "history")
    assert_select ".assistant-layout--history:not(.assistant-layout--deck) > aside.assistant-history"
    assert_select "a.assistant-history-toggle[aria-expanded=true]"
    assert_select ".assistant-history a[aria-current=page]", mine.title
    assert_equal [ mine.title ], css_select(".assistant-history ul a").map { _1.text.strip }

    get assistant_path(panel: "history")
    assert_equal [ other.title, mine.title ], css_select(".assistant-history ul a").map { _1.text.strip }
  end

  test "LY3-20 narrow screens have the Assistente and Deck tabs, chat first and open by default" do
    id = conversation.id
    get assistant_conversation_path(id, panel: "deck")

    assert_select ".assistant-layout--tab-chat"
    assert_select "nav.assistant-tabs a:first-child[aria-current=page]", "Assistente"
    assert_select "nav.assistant-tabs a[href=?]", assistant_conversation_path(id, panel: "deck", tab: "deck"), "Deck"

    get assistant_conversation_path(id, panel: "deck", tab: "deck")
    assert_select ".assistant-layout--tab-deck"
    assert_select "nav.assistant-tabs a[aria-current=page]", "Deck"
  end

  private
    def conversation = @conversation ||= answered(@user, "Como melhorar?", deck: @deck).conversation

    def css = @css ||= Rails.root.join("app/assets/builds/application.css").read.gsub(/\/\*.*?\*\//m, "").gsub(/:\s+/, ":")
end
