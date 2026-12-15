require "test_helper"

# The ERB component kit keeps the shadcn anatomy: data-slot names and variants (DSV-02, DSV-03).
class UiHelperTest < ActionView::TestCase
  def html(markup) = Nokogiri::HTML5.fragment(markup)
  def element(markup) = html(markup).elements.sole

  # --- button ---------------------------------------------------------------

  test "a button is a <button type=button> with the button slot and the default variant and size" do
    button = element(ui_button("Salvar"))

    assert_equal [ "button", "button", "Salvar", "button", "default", "default" ],
                 [ button.name, button["type"], button.text, button["data-slot"], button["data-variant"], button["data-size"] ]
    assert_includes button["class"].split, "ui-button"
  end

  test "a button takes each shadcn variant and size" do
    UiHelper::BUTTON_VARIANTS.product(UiHelper::BUTTON_SIZES).each do |variant, size|
      button = element(ui_button("Ir", variant:, size:))

      assert_equal [ variant.to_s, size.to_s ], [ button["data-variant"], button["data-size"] ]
    end
  end

  test "a button with href is a link, and a submit button keeps its type" do
    link = element(ui_button("Catálogo", href: "/cards", variant: :outline))
    submit = element(ui_button("Buscar", type: "submit"))

    assert_equal [ "a", "/cards", "button", "outline" ], [ link.name, link["href"], link["data-slot"], link["data-variant"] ]
    assert_equal [ "button", "submit" ], [ submit.name, submit["type"] ]
  end

  test "only the default variant is the page's primary button, also on a native submit (DSY-16)" do
    submit = element(submit_tag("Buscar", name: nil, **ui_button_attributes(class: "extra")))
    secondary = element(submit_tag("Limpar", name: nil, **ui_button_attributes(variant: :outline, size: :sm)))

    assert_equal [ "input", "submit", "button", "default" ], [ submit.name, submit["type"], submit["data-slot"], submit["data-variant"] ]
    assert_equal %w[ui-button button--primary extra], submit["class"].split
    assert_equal %w[ui-button], secondary["class"].split
    assert_equal [ "outline", "sm" ], [ secondary["data-variant"], secondary["data-size"] ]
    assert_includes element(ui_button("Salvar"))["class"].split, "button--primary"
    UiHelper::BUTTON_VARIANTS.excluding(:default).each do |variant|
      assert_not_includes element(ui_button("x", variant:))["class"].split, "button--primary"
    end
  end

  test "an unknown variant or size is an error, not a silent default" do
    assert_raises(ArgumentError) { ui_button("x", variant: :primary) }
    assert_raises(ArgumentError) { ui_button("x", size: :xl) }
    assert_raises(ArgumentError) { ui_badge("x", tone: :vampire) }
  end

  # --- card -----------------------------------------------------------------

  test "a card nests the header, title, description, content and footer slots" do
    card = element(ui_card do
      ui_card_header { ui_card_title("Cripta") + ui_card_description("Vampiros") } +
        ui_card_content { "Corpo" } + ui_card_footer { "Rodapé" }
    end)

    assert_equal "card", card["data-slot"]
    assert_equal %w[card-header card-content card-footer], card.element_children.map { _1["data-slot"] }
    header = card.at_css("[data-slot=card-header]")
    assert_equal [ [ "h3", "card-title", "Cripta" ], [ "p", "card-description", "Vampiros" ] ],
                 header.element_children.map { [ _1.name, _1["data-slot"], _1.text ] }
    assert_equal %w[Corpo Rodapé], [ card.at_css("[data-slot=card-content]").text, card.at_css("[data-slot=card-footer]").text ]
  end

  test "a card takes the library or crypt tone, and a title its heading level" do
    assert_nil element(ui_card { "x" })["data-tone"]
    assert_equal "library", element(ui_card(tone: :library) { "x" })["data-tone"]
    assert_equal "crypt", element(ui_card(tone: :crypt) { "x" })["data-tone"]
    assert_equal "h2", element(ui_card_title("Biblioteca", as: :h2)).name
  end

  # --- badge ----------------------------------------------------------------

  test "a badge is a span with the badge slot, each variant and an optional tone" do
    UiHelper::BADGE_VARIANTS.each do |variant|
      badge = element(ui_badge("Banida", variant:))

      assert_equal [ "span", "badge", variant.to_s, "Banida" ], [ badge.name, badge["data-slot"], badge["data-variant"], badge.text ]
    end
    assert_equal "crypt", element(ui_badge("Vampiro", tone: :crypt))["data-tone"]
  end

  # --- input ----------------------------------------------------------------

  test "an input field labels its input and ties description and error by aria-describedby" do
    field = element(ui_input("q", "Tupdog", label: "Nome", type: :search, description: "Parte do nome", error: "Obrigatório"))
    input = field.at_css("input")

    assert_equal "field", field["data-slot"]
    assert_equal [ "label", "q", "Nome" ], field.at_css("label").then { [ _1["data-slot"], _1["for"], _1.text ] }
    assert_equal [ "input", "search", "q", "q", "Tupdog" ], [ input["data-slot"], input["type"], input["name"], input["id"], input["value"] ]
    assert_equal "q-description q-error", input["aria-describedby"]
    assert_equal "true", input["aria-invalid"]
    assert_equal "Parte do nome", field.at_css("#q-description[data-slot=field-description]").text
    assert_equal "Obrigatório", field.at_css("#q-error[data-slot=field-error]").text
  end

  test "an input without description or error has no aria-describedby nor aria-invalid" do
    input = element(ui_input("deck[name]", label: "Nome")).at_css("input")

    assert_equal [ "text", "deck_name", nil, nil ], [ input["type"], input["id"], input["aria-describedby"], input["aria-invalid"] ]
  end

  # --- toggle group ---------------------------------------------------------

  test "a multiple toggle group keeps one native checkbox per item, checked as selected" do
    group = element(ui_toggle_group("clans", [ [ "Brujah", "brujah" ], [ "Toreador", "toreador" ] ], [ "toreador" ], label: "Clã"))

    assert_equal [ "toggle-group", "multiple", "group", "Clã" ], [ group["data-slot"], group["data-type"], group["role"], group["aria-label"] ]
    items = group.css("label[data-slot=toggle-group-item]")
    assert_equal [ [ "Brujah", "off", "checkbox", "clans[]", "brujah", false ], [ "Toreador", "on", "checkbox", "clans[]", "toreador", true ] ],
                 items.map { |item| input = item.at_css("input"); [ item.text.strip, item["data-state"], input["type"], input["name"], input["value"], input.key?("checked") ] }
  end

  test "a single toggle group uses native radios with the bare name" do
    group = element(ui_toggle_group("sort", [ [ "Nome", "name" ], [ "Custo", "cost" ] ], "cost", type: :single))

    assert_equal "single", group["data-type"]
    assert_equal [ [ "radio", "sort", false ], [ "radio", "sort", true ] ],
                 group.css("input").map { [ _1["type"], _1["name"], _1.key?("checked") ] }
  end

  # --- tabs and separator ---------------------------------------------------

  test "tabs are a labelled nav of links and only the current one has aria-current=page" do
    tabs = element(ui_tabs([ [ "Todas", "/a", false ], [ "Pendentes", "/b", true ] ], label: "Filtrar"))

    assert_equal [ "nav", "tabs", "Filtrar" ], [ tabs.name, tabs["data-slot"], tabs["aria-label"] ]
    assert_equal [ [ "tabs-trigger", "/a", nil, "inactive" ], [ "tabs-trigger", "/b", "page", "active" ] ],
                 tabs.css("[data-slot=tabs-list] > a").map { [ _1["data-slot"], _1["href"], _1["aria-current"], _1["data-state"] ] }
  end

  test "a separator is an hr with the separator slot and its orientation" do
    horizontal = element(ui_separator)
    vertical = element(ui_separator(orientation: :vertical))

    assert_equal [ "hr", "separator", "horizontal", nil ], [ horizontal.name, horizontal["data-slot"], horizontal["data-orientation"], horizontal["aria-orientation"] ]
    assert_equal [ "vertical", "vertical" ], [ vertical["data-orientation"], vertical["aria-orientation"] ]
  end

  # --- DSV-03: no build step nor new dependency -----------------------------

  test "every component has its ERB partial and its ui-* rules in the components layer" do
    css = Rails.root.join("app/assets/stylesheets/_components.scss").read

    %w[button card badge input toggle_group tabs separator].each do |name|
      assert Rails.root.join("app/views/components/_#{name}.html.erb").file?, "missing partial #{name}"
      assert_match(/\.ui-#{name.tr("_", "-")}\b/, css, "missing .ui-#{name.tr("_", "-")} in _components.scss")
    end
    assert_no_match(/tailwind|@apply/i, css)
  end
end
