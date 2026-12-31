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

  test "LY3-11 the panel lists crypt and library in one column with the line controls, and nothing else" do
    get assistant_conversation_path(conversation, panel: "deck")

    assert_select ".assistant-deck h2 a[href=?]", deck_path(@deck), "Meu Lasombra"
    assert_select ".assistant-deck section.deck-detail-section", 2
    assert_select ".assistant-deck li#deck-line-#{@card.id} .deck-line-controls" do
      assert_select "button[title]", 3
      assert_select "input[type=number][value='3']"
    end
    assert_select ".assistant-deck li#deck-line-#{@card.id} .deck-card-preview-toggle"
    assert_select ".assistant-deck .deck-detail-summary, .assistant-deck [name=type], .assistant-deck [name=view], .assistant-deck .deck-detail-distribution", 0
    assert_select "#card-preview", 1
    assert_select ".assistant-frame #card-preview", 0
  end

  test "LY3-22 the panel changes and removes cards and returns to the same conversation" do
    id = conversation.id
    back = assistant_conversation_path(id, panel: "deck", tab: "deck", highlight: @card.id)

    patch deck_card_path(@deck, @line), params: { deck_card: { quantity: 4 }, chat: id }
    assert_redirected_to back
    assert_equal 4, @line.reload.quantity

    patch deck_card_path(@deck, @line), params: { deck_card: { quantity: 0 }, chat: id }
    assert_redirected_to back
    assert flash[:alert].present?
    assert_equal 4, @line.reload.quantity

    delete deck_card_path(@deck, @line), params: { chat: id }
    assert_redirected_to assistant_conversation_path(id, panel: "deck", tab: "deck")
    assert_empty @deck.deck_cards.reload

    other = DeckCard.add(deck: @deck, card: @card, quantity: 1)
    delete deck_card_path(@deck, other), params: { chat: "new" }
    assert_redirected_to assistant_path(deck_id: @deck.id, panel: "deck", tab: "deck")
  end

  test "LY3-22 another user's conversation is not a return address" do
    theirs = answered(users(:two), "Alheia").conversation

    patch deck_card_path(@deck, @line), params: { deck_card: { quantity: 2 }, chat: theirs.id }

    assert_redirected_to assistant_path(deck_id: @deck.id, panel: "deck", tab: "deck", highlight: @card.id)
  end

  test "LY3-23 only the user's own action writes the deck, and editing by hand spends no quota" do
    id = conversation.id
    assert_no_difference -> { Assistant::Question.count } do
      assert_no_changes -> { @user.reload.attributes } do
        patch deck_card_path(@deck, @line), params: { deck_card: { quantity: 5 }, chat: id }
      end
    end

    assert_no_changes -> { @deck.deck_cards.reload.map(&:quantity) } do
      answered(@user, "Troque tudo", deck: @deck, reply: reply(changes: [ { op: "set", card: @card.name, quantity: 1 } ]))
    end
  end

  test "LY3-12 suggested cards have Prévia, and Destacar only when the card is in the deck" do
    out = make_card(100_002, "Bum's Rush")
    id = answered(@user, "Sugira", deck: @deck, reply: suggestion(@card.name, out.name)).conversation.id

    get assistant_conversation_path(id)

    assert_select ".assistant-suggestion", 2
    assert_select ".assistant-suggestion .deck-card-preview-toggle", 2
    assert_select ".assistant-suggestion a.assistant-highlight", 1
    target = assistant_conversation_path(id, panel: "deck", tab: "deck", highlight: @card.id, anchor: "deck-line-#{@card.id}")
    assert_select "a.assistant-highlight[href=?]", target
    assert_select "template#card-preview-template-answer-#{out.id}", 1
    assert_equal 3, @line.reload.quantity

    get assistant_conversation_path(id, panel: "deck", highlight: @card.id)
    assert_select "li#deck-line-#{@card.id}.deck-line--highlighted", 1
  end

  test "LY3-13 each part of the answer is its own block with the written label" do
    parts = [ part("Um", kind: "opiniao"), part("Dois", kind: "inferencia") ]
    get assistant_conversation_path(answered(@user, reply: reply(parts:)).conversation)

    assert_select ".assistant-block.assistant-block--opiniao .badge", "Opinião"
    assert_select ".assistant-block.assistant-block--inferencia .badge", "Inferência"
  end

  test "LY3-14 the sources are folded under their count, unofficial ones told in the closed title" do
    html = ApplicationController.render(partial: "assistant_conversations/sources",
      locals: { question: Assistant::Question.new(id: 1), numbers: { "S1" => 1 },
                citations: { "S1" => { "source" => "Guia", "version" => 1, "level" => "L4", "title" => "T", "passage" => "P" } } })
    page = Nokogiri::HTML5.fragment(html)

    assert_nil page.at("details.assistant-sources")["open"]
    assert_equal "1 fonte citada · inclui fonte não oficial", page.at("details.assistant-sources > summary").text.strip
    assert page.at("details.assistant-sources ol li#source_S1_assistant_question_1, details.assistant-sources ol li")
  end

  test "LY3-15 a refusal shows the reason and nothing from the model" do
    script(intent("rules_question"), reply(parts: [ part("Inventado", rule: true) ], cards: [ @card.name ]))
    question = ask(@user, "Regra?", deck: @deck).question
    Assistant::AnswerJob.perform_now(question.id)

    get assistant_conversation_path(question.conversation_id)

    assert_select ".assistant-thread li", text: /Inventado/, count: 0
    assert_select ".assistant-block, .assistant-suggestion, .assistant-reply, .assistant-sources", 0
  end

  test "LY3-16 the proposal keeps its Aplicar button and confirmation" do
    id = answered(@user, "Mude", deck: @deck, reply: reply(parts: [ part("Ok") ], changes: [ { op: "set", card: @card.name, quantity: 4 } ])).conversation.id

    get assistant_conversation_path(id)

    assert_select ".assistant-thread form[data-turbo-confirm] button", /Aplicar/
  end

  test "LY3-17 shortcuts and quick replies fill the field, wait while pending and need a deck" do
    id = answered(@user, "Sugira", deck: @deck, reply: suggestion(@card.name)).conversation.id
    get assistant_conversation_path(id)
    assert_select "button[type=button].assistant-shortcut[data-action='assistant#fill']:not([disabled])", 4
    assert_select "button.assistant-reply[data-assistant-text-param=?]", "Quais alternativas a #{@card.name} para o deck Meu Lasombra?"
    assert_select "button.assistant-reply", 2

    ask(@user, "Outra", conversation: Assistant::Conversation.find(id))
    get assistant_conversation_path(id)
    assert_select "button.assistant-shortcut[disabled]", 4
    assert_select "button.assistant-reply", 0

    get assistant_path
    assert_select ".assistant-shortcut, .assistant-reply", 0
  end

  test "LY3-18 the composer sends with Enter, keeps the draft and brings the answer into view" do
    get assistant_conversation_path(conversation)

    assert_select ".assistant-page[data-controller~=assistant] .assistant-scroll[data-assistant-target=thread]"
    assert_select "textarea#question_content[data-turbo-permanent][data-action='keydown->assistant#keydown']"
    assert_select "form.assistant-form[data-action='turbo:submit-end->assistant#sent']"
    assert_select ".assistant-toolbar a[href=?]", assistant_path(deck_id: @deck.id)
    script = Rails.root.join("app/javascript/controllers/assistant_controller.js").read
    assert_includes script, "event.shiftKey || event.isComposing"
    assert_includes script, "requestSubmit()"
    assert_includes script, "scrollIntoView"
  end

  test "LY3-18 side by side the chat and the panels scroll on their own" do
    assert_includes css, "html[data-js] body[data-page-frame=assistant]>main{display:flex;flex-direction:column}"
  end

  test "LY3-21 the glass is in its own classes, on this screen only, with opaque fallbacks" do
    get assistant_conversation_path(conversation, panel: "deck")
    assert_select ".assistant-page.assistant-glass-wash"
    assert_select ".assistant-layout > .assistant-glass", 3
    get deck_path(@deck)
    assert_select "[class*=assistant-glass]", 0

    assert_includes css, "main:has(>.assistant-glass-wash){"
    assert_match(/\.assistant-layout>\.card\.assistant-glass\{[^}]*color-mix/, css)
    assert_match(/prefers-reduced-transparency:reduce\)[^{]*\{\s*\.assistant-layout>\.card\.assistant-glass\{[^}]*background:var\(--bg-surface\)/, css)
  end

  test "LY3-11 the panel stays one column and the line wraps in the narrow panel" do
    assert_includes css, ".assistant-deck .deck-detail-section .deck-detail-list{display:block}"
    assert_includes css, ".assistant-deck .deck-detail-list .deck-line--owner>.deck-line-name{flex:1 1 100%"
  end

  test "LY3-18 the field is at the foot of the chat and the thread keeps its own position" do
    get assistant_conversation_path(conversation)

    assert_select ".assistant-chat > .assistant-form:last-child"
    assert_select ".assistant-toolbar form[data-turbo-confirm] button", /Apagar/
    assert_select "#assistant-thread-scroll[data-controller=scroll]"
    assert_includes css, "html[data-js] .assistant-scroll,html[data-js] .assistant-deck-scroll{position:relative;flex:1 1 0;min-block-size:0;padding-inline-end:var(--space-4);overflow-y:auto;scrollbar-gutter:stable}"
    assert_includes Rails.root.join("app/javascript/controllers/scroll_controller.js").read, "${this.element.id}"
  end

  test "LY3-24 the chat card has its own header: avatar, context, actions and a menu" do
    id = conversation.id
    get assistant_conversation_path(id)

    assert_select "h1.visually-hidden", 1
    assert_select ".assistant-chat > header.assistant-card-header:first-child" do
      assert_select ".assistant-avatar svg.icon-sparkles"
      assert_select "h2", "Assistente"
      assert_select ".assistant-context a[href=?]", deck_path(@deck), "Meu Lasombra"
      assert_select ".assistant-toolbar > a[href=?] + a.assistant-history-toggle", assistant_path(deck_id: @deck.id)
      assert_select ".assistant-toolbar [data-controller=dropdown] > button[aria-expanded=false][aria-label]"
      assert_select "[data-controller=dropdown] .dropdown-menu[hidden] form[data-turbo-confirm] button", /Apagar/
    end
  end

  test "LY3-24 the question is a bubble, the answer is signed and the deck panel has the same header" do
    get assistant_conversation_path(conversation, panel: "deck")

    assert_select ".assistant-thread .assistant-question", /Como melhorar\?/
    assert_select ".assistant-question .visually-hidden", "Você:"
    assert_select ".assistant-thread .assistant-author", "Assistente"
    assert_select ".assistant-deck > header.assistant-card-header:first-child .assistant-avatar"
    assert_includes css, ".assistant-deck>.assistant-card-header{position:sticky"
  end

  test "LY3-24 blocks have the label on its own line and a colour per kind; sources and card are boxes" do
    id = answered(@user, "Sugira", deck: @deck, reply: suggestion(@card.name)).conversation.id
    get assistant_conversation_path(id)

    assert_select ".assistant-block > .assistant-block-label + p"
    assert_select ".assistant-block-label.text-bg-secondary", 0
    assert_select ".assistant-suggestion .assistant-suggestion-type", "Action"
    %w[fato inferencia opiniao].each { assert_includes css, ".assistant-block--#{_1}{--block:" }
    assert_select "[class*=btn-outline]", 0
  end

  test "LY3-17 the themes are two-column cards with title and description, above the messages" do
    get assistant_conversation_path(conversation)

    assert_select "#assistant-thread-scroll > .assistant-starters:first-child + ol.assistant-thread"
    assert_select ".assistant-starters button.assistant-shortcut > strong + span", 4
    assert_includes css, ".assistant-starters{display:grid;grid-template-columns:repeat(auto-fit, minmax(min(14rem, 100%), 1fr))"
  end

  test "LY3-18 the composer is one box with an icon to send and the keyboard hint" do
    get assistant_conversation_path(conversation)

    assert_select ".assistant-composer > textarea + button[type=submit][aria-label=Perguntar] svg.icon-arrow-up"
    assert_select ".assistant-form > .assistant-hint", "Enter envia · Shift+Enter quebra linha"
    assert_includes css, "html:not([data-js]) .assistant-hint"
  end

  test "LY3-25 in the chat card only the thread scrolls" do
    assert_includes css, "html[data-js] .assistant-layout>.assistant-history{overflow-y:auto}"
    assert_no_match(/\.assistant-layout>(\.card|\.assistant-chat)[^{}]*\{[^}]*overflow/, css)
    assert_includes css, "html[data-js] .assistant-scroll,html[data-js] .assistant-deck-scroll{position:relative;flex:1 1 0;min-block-size:0;padding-inline-end:var(--space-4);overflow-y:auto;scrollbar-gutter:stable}"
  end

  test "LY3-26 the deck panel keeps its header and scrolls crypt and library in their own box" do
    get assistant_conversation_path(conversation, panel: "deck")

    assert_select ".assistant-deck > header.assistant-card-header + div.assistant-deck-scroll:last-child > section.deck-detail-section", 2
    assert_includes css, "html[data-js] .assistant-layout--deck>.assistant-deck{display:flex;flex-direction:column}"
    assert_includes css, "html[data-js] .assistant-scroll,html[data-js] .assistant-deck-scroll{position:relative;flex:1 1 0;min-block-size:0;padding-inline-end:var(--space-4);overflow-y:auto;scrollbar-gutter:stable}"
    assert_no_match(/\.assistant-layout(--deck)?>(\.card|\.assistant-deck)[^{}]*\{[^}]*overflow/, css)
  end

  test "LY3-27 the chat messages take the panel's width and only the thread drops the global measure" do
    get assistant_conversation_path(conversation)

    assert_select ".assistant-scroll li > p.assistant-question"
    assert_includes css, ".assistant-scroll :where(li,dd,p:not(.assistant-question)){max-width:none}"
    assert_includes css, "p,li,dd{max-width:72ch}"
    assert_match(/\.assistant-question\{[^}]*max-inline-size:86%/, css)
  end

  test "LY3-28 the chat and deck boxes keep their content off the scrollbar" do
    assert_match(/\.assistant-scroll,html\[data-js\] \.assistant-deck-scroll\{[^}]*padding-inline-end:var\(--space-4\);overflow-y:auto;scrollbar-gutter:stable\}/, css)
  end

  test "LY3-29 a suggested card shows thumbnail, title, subtitle and the buttons in a row" do
    crypt = make_card(100_003, "Calebros", kind: :crypt, crypt_group: "6", capacity: 7)
    crypt.clans << Clan.find_or_create_by!(name: "Nosferatu")
    id = answered(@user, "Sugira", deck: @deck, reply: suggestion(crypt.name, @card.name)).conversation.id
    previous = Rails.configuration.x.card_images_dir

    Dir.mktmpdir do |dir|
      File.binwrite(File.join(dir, Catalog::CardImage.file_name(crypt)), "x")
      Rails.configuration.x.card_images_dir = dir
      get assistant_conversation_path(id)
    end

    assert_select ".assistant-suggestion:first-child > img.assistant-suggestion-thumb[src=?][alt='']", Catalog::CardImage.path(crypt)
    assert_select ".assistant-suggestion:last-child > span.assistant-suggestion-thumb[aria-hidden=true]"
    assert_select ".assistant-suggestion-body > strong.assistant-suggestion-name + span.assistant-suggestion-type", "Nosferatu G6"
    assert_select ".assistant-suggestion-actions > .deck-card-preview-toggle svg.icon-eye", 2
    assert_select ".assistant-suggestion-actions > a.btn.btn-primary.assistant-highlight svg.icon-search", 1
    assert_select ".assistant-suggestion form, .assistant-suggestion [class*=btn-outline]", 0
    assert_includes css, ".assistant-suggestion-actions{display:flex;flex-wrap:wrap"
  ensure
    Rails.configuration.x.card_images_dir = previous
  end

  # LY3-30/31 began scoped to the panel; the owner then asked for the whole app.
  test "LY3-30 discipline marks have no border or background anywhere and keep the superior colour" do
    assert_match(/\.deck-chip\{display:inline-flex;padding:2px;color:var\(--text-secondary\)\}/, css)
    assert_match(/\.deck-chip--superior\{color:var\(--accent-primary\)\}/, css)
  end

  test "LY3-31 no rule gives the KRCG icons a trailing margin, and a flex gap parts them from their names" do
    assert_no_match(/svg\.icon-krcg[^{}]*\{[^}]*margin|(?<!:not\(\.)icon-krcg[^{}()]*\{[^}]*margin/, css)
    assert_includes css, ".icon-label{display:inline-flex;align-items:center;gap:var(--space-1)}"
    assert_includes css, ".card-attribute .icon:not(.icon-krcg),.card-detail-heading .icon:not(.icon-krcg){margin-inline-end:var(--space-1)}"

    helper = ApplicationController.helpers
    html = Nokogiri::HTML.fragment(helper.card_type_with_icons("Action"))
    assert_equal 1, html.css("span.icon-label > svg.icon-krcg").size
    assert_equal "Action", html.text
  end

  private
    def suggestion(*names) = reply(parts: [ part("Sugiro") ], cards: names)

    def conversation = @conversation ||= answered(@user, "Como melhorar?", deck: @deck).conversation

    def css = @css ||= Rails.root.join("app/assets/builds/application.css").read.gsub(/\/\*.*?\*\//m, "").gsub(/:\s+/, ":")
end
