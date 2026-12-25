require "test_helper"

class StyleProfilesControllerTest < ActionDispatch::IntegrationTest
  setup do
    @one = users(:one)
    @two = users(:two)
    @next_id = 500_000
  end

  def vampire(name, clan:, capacity:)
    card = Card.create!(id: @next_id += 1, kind: :crypt, name:, card_type: "Vampire", capacity:, crypt_group: "4")
    card.card_clans.create!(clan: Clan.find_or_create_by!(name: clan))
    card
  end

  def library_card(name, type:, discipline: nil)
    card = Card.create!(id: @next_id += 1, kind: :library, name:, card_type: type)
    card.card_card_types.create!(card_type: CardType.find_or_create_by!(name: type))
    card.card_discipline_requirements.create!(discipline: Discipline.find_or_create_by!(abbrev: "dom", name: discipline), group: 0) if discipline
    card
  end

  def deck(user, name, *lines)
    deck = Deck.create!(user:, name:)
    lines.each { |card, quantity| deck.deck_cards.create!(card:, quantity:) }
    deck
  end

  test "the owner sees totals, the 2-decimal average and the buckets with copies and percentage (LAY-82, STY-01, STY-02, STY-03)" do
    tremere = vampire("Alan Tremere", clan: "Tremere", capacity: 3)
    ventrue = vampire("Beto Ventrue", clan: "Ventrue", capacity: 10)
    action = library_card("Abactor", type: "Action", discipline: "Dominate")
    master = library_card("Blood Doll", type: "Master")
    deck(@one, "Primeiro", [ tremere, 2 ], [ action, 1 ])
    deck(@one, "Segundo", [ tremere, 1 ], [ ventrue, 1 ], [ master, 2 ])
    sign_in_as @one

    get style_profile_path

    assert_response :success
    assert_select "turbo-frame#style_profile", 0
    assert_select "h2", "Meu estilo"
    assert_equal [ "Total de cartas: 7", "Cripta: 4", "Biblioteca: 3", "Cap. média: 4,75" ], css_select(".style-profile-pills > li").map { _1.text.squish }
    assert_equal [ "Cripta: 4", "Capacidade média 4,75", "Biblioteca: 3", "Top tipo Master · 66,7%" ], css_select(".stat-box .stat-badge").map { _1.text.squish }
    assert_equal [ "Cartas por clã", "Cartas por tipo", "Cartas por disciplina" ], css_select("h4").map { _1.text.squish }
    assert_select ".deck-detail-distribution svg.deck-detail-bar", 3
    assert_select "li", "#{CardsHelper::CLAN_ICONS["Tremere"]} Tremere 3 cópias 75%"
    assert_select "li", "#{CardsHelper::CLAN_ICONS["Ventrue"]} Ventrue 1 cópia 25%"
    assert_select "li", "Action 1 cópia 33,3%"
    assert_select "li", "Master 2 cópias 66,7%"
    assert_select "li", "Dominate 1 cópia 33,3%"
    assert_select "li", "Sem disciplina 2 cópias 66,7%"
    assert_select "small", /conta em cada um/
    assert_select ".deck-distribution a, .deck-distribution button, .deck-distribution input, .deck-distribution label", 0
  end

  test "an owner without cards sees the pt-BR empty state, with no bar (LAY-82, STY-04)" do
    deck(@one, "Vazio")
    sign_in_as @one

    get style_profile_path

    assert_response :success
    assert_select "p", /Você ainda não tem cartas em decks/
    assert_select "ul", 0
    assert_select "svg.deck-detail-bar", 0
  end

  test "another user sees only their own profile, with no name or number of someone else's decks (LAY-82, STY-06)" do
    deck(@one, "Segredo de A", [ vampire("Vampiro Secreto", clan: "Gangrel", capacity: 9), 7 ])
    deck(@two, "Deck de B", [ vampire("Vampiro de B", clan: "Brujah", capacity: 4), 2 ])
    sign_in_as @two

    get style_profile_path

    assert_response :success
    assert_select "li", "#{CardsHelper::CLAN_ICONS["Brujah"]} Brujah 2 cópias 100%"
    assert_no_match(/Gangrel|Secreto|Segredo/, response.body)
    assert_no_match "7 cópias", response.body
  end

  test "forged user_id and id parameters never reveal another user's profile (LAY-82, STY-06, G-01)" do
    deck(@one, "Segredo de A", [ vampire("Vampiro Secreto", clan: "Gangrel", capacity: 9), 7 ])
    deck(@two, "Deck de B", [ vampire("Vampiro de B", clan: "Brujah", capacity: 4), 2 ])
    sign_in_as @two

    get style_profile_path(user_id: @one.id, id: @one.id, owner_id: @one.id)

    assert_response :success
    assert_select "li", "#{CardsHelper::CLAN_ICONS["Brujah"]} Brujah 2 cópias 100%"
    assert_no_match(/Gangrel|Secreto|Segredo/, response.body)
    assert_no_match "7 cópias", response.body
  end

  test "clan, type and discipline names are escaped, never rendered as markup (LAY-82, G-02)" do
    evil = vampire("Alan Tremere", clan: "<script>c</script>", capacity: 3)
    action = library_card("Abactor", type: "<b>t</b>", discipline: "<i>d</i>")
    deck(@one, "Escape", [ evil, 1 ], [ action, 1 ])
    sign_in_as @one

    get style_profile_path

    assert_response :success
    %w[&lt;script&gt;c&lt;/script&gt; &lt;b&gt;t&lt;/b&gt; &lt;i&gt;d&lt;/i&gt;].each { assert_includes response.body, _1 }
    assert_select "li script, li b, li i", 0
  end

  test "a visitor goes to the login (LAY-82, STY-06)" do
    get style_profile_path

    assert_redirected_to new_session_path
  end

  test "the profile request writes nothing (STY-13)" do
    deck(@one, "Leitura", [ vampire("Alan Tremere", clan: "Tremere", capacity: 3), 2 ])
    sign_in_as @one

    assert_no_changes -> { [ DeckCard.order(:id).pluck(:id, :quantity, :updated_at), Deck.order(:id).pluck(:id, :updated_at) ] } do
      get style_profile_path
    end
    assert_response :success
  end

  test "LAY-82 and LAY-38 the style profile bars draw the svgs of types and disciplines" do
    deck(@one, "Icons", [ library_card("Abactor", type: "Action", discipline: "Dominate"), 1 ], [ library_card("Blood Doll", type: "Master"), 2 ])
    sign_in_as @one

    get style_profile_path

    { /\AAction 1/ => "icon/action", /\AMaster 2/ => "icon/master", /\ADominate 1/ => "disc/inf/dom" }.each do |text, file|
      assert_select "li", text: text do
        assert_select "svg[data-krcg=?][aria-hidden=true]", file, 1
      end
    end
    assert_select "li", text: /\ASem disciplina 2/ do
      assert_select "svg", 0
    end
  end

  test "LAY-90 the trail reads Perfil > Meu estilo, with Meu estilo as the current page" do
    sign_in_as @one

    get style_profile_path

    assert_select "nav.breadcrumb-trail li.breadcrumb-item" do |items|
      assert_equal [ "Perfil", "Meu estilo" ], items.to_a.last(2).map { _1.text.squish }
    end
    assert_select "nav.breadcrumb-trail li[aria-current=page]", text: "Meu estilo"
    assert_select "nav", text: /Perfil de estilo/, count: 0
  end

  def two_decks
    deck(@one, "Primeiro", [ vampire("Alan Tremere", clan: "Tremere", capacity: 3), 2 ], [ library_card("Abactor", type: "Action", discipline: "Dominate"), 1 ])
    deck(@one, "Segundo", [ library_card("Blood Doll", type: "Master"), 2 ])
  end

  test "LAY-91 the page is on the lean frame with the title, the scope, the four pills, then the crypt box and the library box in that order" do
    two_decks
    sign_in_as @one

    get style_profile_path

    assert_select "body[data-page-frame=lean]"
    assert_equal [ "Meu estilo", "Calculado com as cartas de todos os seus decks." ], [ css_select(".style-profile-header h2").text.squish, css_select(".style-profile-header p").text.squish ]
    assert_select ".style-profile-pills > li", 4
    assert_equal [ "Cripta", "Biblioteca" ], css_select(".style-profile-boxes > section.stat-box h3").map { _1.text.squish }
    assert_select ".style-profile-panel > .card-body > .style-profile-header + .style-profile-boxes + .style-profile-note"
    assert_select ".style-profile-header > .style-profile-heading > ul.style-profile-pills"
    assert_select ".style-profile-header > .player-signature"
    assert_select "section.stat-box:first-child .deck-detail-distribution h4", text: "Cartas por clã"
    assert_equal [ "Cartas por tipo", "Cartas por disciplina" ], css_select(".style-profile-subpanels h4").map { _1.text.squish }
    assert_no_match(/\[\d+\]/, css_select("main").text)
  end

  test "LAY-109 the scope text takes the context's secondary ink, not the Bootstrap utility" do
    two_decks
    sign_in_as @one

    get style_profile_path

    assert_select ".style-profile-header p.deck-detail-description", text: "Calculado com as cartas de todos os seus decks."
    assert_select ".text-secondary", count: 0
  end

  test "LAY-92 each box has its tile and its badges, and a badge without data is left out" do
    two_decks
    sign_in_as @one

    get style_profile_path

    assert_select "section.stat-box .stat-box-header .deck-tile svg", 2
    assert_select "section.stat-box:first-child .stat-badge--accent .deck-line-capacity", text: "3,00"
    assert_select "section.stat-box:last-child .stat-badge--accent", text: /Top tipo\s*Master · 66,7%/

    @one.decks.destroy_all
    deck(@one, "Só biblioteca", [ library_card("Blood Doll 2", type: "Master"), 1 ])

    get style_profile_path

    assert_equal [ "Cripta: 0", "Biblioteca: 1", "Top tipo Master · 100%" ], css_select(".stat-box .stat-badge").map { _1.text.squish }
    assert_select ".style-profile-pills > li", 3
  end

  test "LAY-98 every value of the profile stays in the new page, with no capacity band and no control" do
    two_decks
    sign_in_as @one

    get style_profile_path

    assert_select "li", "#{CardsHelper::CLAN_ICONS["Tremere"]} Tremere 2 cópias 100%"
    assert_equal [ "2 ocorrências · 100%", "3 ocorrências · 100%", "3 ocorrências · 100%" ], css_select(".deck-distribution-note").map { _1.text.squish }
    assert_select "small", /conta em cada um/
    assert_no_match(/Mid-Cap|Low-Cap|High-Cap/i, response.body)
    assert_select "main a[href], main button, main input", 0
  end

  test "LAY-98 the empty profile keeps its text with no box, pill or note" do
    deck(@one, "Vazio")
    sign_in_as @one

    get style_profile_path

    assert_select "p", /Você ainda não tem cartas em decks/
    assert_select ".stat-box, .style-profile-pills, .deck-distribution-note", 0
  end

  test "LAY-98 the names of the clan and the type stay escaped in the pill and the badge" do
    deck(@one, "Escape", [ vampire("Alan Tremere", clan: "<script>c</script>", capacity: 3), 1 ], [ library_card("Abactor", type: "<b>t</b>"), 1 ])
    sign_in_as @one

    get style_profile_path

    assert_select ".stat-badge b, .stat-badge script", 0
    assert_includes response.body, "Top tipo"
    assert_includes response.body, "&lt;b&gt;t&lt;/b&gt; · 100%"
  end

  test "LAY-93 the signature strip shows the clans, the two types and the disciplines, in the order of the distributions" do
    deck(@one, "A", [ vampire("Alan", clan: "Nosferatu", capacity: 3), 2 ], [ vampire("Beto", clan: "Ravnos", capacity: 4), 2 ],
         [ library_card("Abactor", type: "Combat", discipline: "Potence"), 3 ], [ library_card("Blood Doll", type: "Reaction"), 2 ], [ library_card("Carlitos", type: "Master"), 1 ])
    sign_in_as @one

    get style_profile_path

    assert_select ".player-signature[role=group][aria-label=?]", "Assinatura do jogador"
    assert_equal [ "Clã principal: Nosferatu & Ravnos", "Foco tático: Combat & Reaction", "Disciplinas-chave: Potence" ], css_select(".player-signature-items li:not(.player-signature-sep)").map { _1.text.squish }
  end

  test "LAY-93 the strip leaves out the part without data and the names are escaped" do
    deck(@one, "A", [ vampire("Alan", clan: "<i>c</i>", capacity: 3), 1 ])
    sign_in_as @one

    get style_profile_path

    assert_equal [ "Clã principal: <i>c</i>" ], css_select(".player-signature-items li:not(.player-signature-sep)").map { _1.text.squish }
    assert_select ".player-signature i", 0
    assert_no_match(/Foco tático|Disciplinas-chave/, response.body)
  end

  test "LAY-119 the page is one panel with the title and the pills in the header, the boxes, and the note under them" do
    two_decks
    sign_in_as @one

    get style_profile_path

    assert_select ".style-profile-panel", 1
    assert_select ".style-profile-panel.card", 1
    assert_select ".style-profile-panel h2.page-title", "Meu estilo"
    assert_select ".style-profile-panel .style-profile-heading > div > .deck-detail-description", "Calculado com as cartas de todos os seus decks."
    assert_equal [ "Total de cartas: 5", "Cripta: 2", "Biblioteca: 3", "Cap. média: 3,00" ], css_select(".style-profile-panel .style-profile-pills > li").map { _1.text.squish }
    assert_select ".style-profile-panel .style-profile-boxes > section.stat-box", 2
    assert_select ".style-profile-panel > .card-body > .style-profile-note > small", /conta em cada um; a soma pode passar de 100%/
    assert_select "section.stat-box .style-profile-panel", 0
  end

  test "LAY-119 the empty profile has no panel, only the title and its text" do
    deck(@one, "Vazio")
    sign_in_as @one

    get style_profile_path

    assert_select ".style-profile-panel, .style-profile-note, .style-profile-pills", 0
    assert_select "h2", "Meu estilo"
    assert_select "p", /Você ainda não tem cartas em decks/
  end

  test "LAY-120 the bullet is decorative, hidden from assistive technology and only between two parts" do
    deck(@one, "A", [ vampire("Alan", clan: "Nosferatu", capacity: 3), 2 ], [ vampire("Beto", clan: "Ravnos", capacity: 4), 2 ],
         [ library_card("Abactor", type: "Combat", discipline: "Potence"), 3 ], [ library_card("Blood Doll", type: "Reaction"), 2 ])
    sign_in_as @one

    get style_profile_path

    assert_select ".player-signature-items > li.player-signature-sep[aria-hidden=true]", text: "•", count: 2
    assert_equal [ "li" ], css_select(".player-signature-items > *").map(&:name).uniq
    assert_equal [ false, true, false, true, false ], css_select(".player-signature-items > li").map { _1["class"].to_s.include?("player-signature-sep") }
    assert_select ".player-signature-title", "Assinatura do jogador"
    assert_equal [ "Clã principal: Nosferatu & Ravnos", "Foco tático: Combat & Reaction", "Disciplinas-chave: Potence" ],
                 css_select(".player-signature-items li:not(.player-signature-sep)").map { _1.text.squish }
  end

  test "LAY-120 a signature with one part has no bullet" do
    deck(@one, "A", [ vampire("Alan", clan: "Nosferatu", capacity: 3), 1 ])
    sign_in_as @one

    get style_profile_path

    assert_select ".player-signature-items > li", 1
    assert_select ".player-signature-sep", 0
  end

  test "LAY-93 an empty profile has no signature strip" do
    deck(@one, "Vazio")
    sign_in_as @one

    get style_profile_path

    assert_select ".player-signature", 0
  end
end
