require "test_helper"

class HomeControllerTest < ActionDispatch::IntegrationTest
  test "root is public" do
    get root_path

    assert_response :success
  end

  # The landing (DSV-06, DSV-07), the same for a visitor and a signed-in user.
  def assert_landing
    assert_select "main#conteudo h1", 1
    assert_select "main#conteudo h1", text: "VTES"
    assert_select "main#conteudo p", text: "Bem-vindo ao VTES."
    assert_select "main#conteudo img[src='/branding/logo.svg'][alt='']"

    assert_select "main#conteudo form[action=?][method=get]", cards_path do
      assert_select "label[for=q]", text: "Buscar cartas"
      assert_select "input#q[type=search][name=q]"
      assert_select "input[type=radio][name=kind][value=crypt][checked]"
      assert_select "input[type=radio][name=kind][value=library]:not([checked])"
      assert_select "button.btn.btn-primary[type=submit]:not([name])", text: "Buscar"
    end

    { "crypt" => "Cripta", "library" => "Biblioteca" }.each do |kind, title|
      assert_select "main#conteudo .card.border-#{kind} h2.card-title a[href=?]", cards_path(kind:), text: title
      assert_select "main#conteudo .card.border-#{kind} svg[aria-hidden=true]"
    end
  end

  test "the landing shows the logo, a card search sent to GET /cards with q, and one shortcut per side (DSV-06, DSV-07, BSD-18)" do
    get root_path
    assert_landing

    sign_in_as users(:one)
    get root_path
    assert_landing
  end

  test "one frame joins the two shortcuts, library first, with the brand diagonal as its border (DSV-07, BSD-18)" do
    get root_path

    assert_select "main#conteudo section.landing-shortcuts a.landing-shortcut__link", 2
    tones = css_select("main#conteudo section.landing-shortcuts > .card").map { _1["class"][/\bborder-(library|crypt)\b/, 1] }
    assert_equal %w[library crypt], tones

    css = Rails.root.join("app/assets/stylesheets/_components.scss").read.gsub(%r{/\*.*?\*/}m, "")
    frame = css[/\.landing-shortcuts \{([^}]*)\}/, 1]
    assert_match(/var\(--gradient-brand\) border-box/, frame)
    assert_match(/border: 1px solid transparent/, frame)
  end

  test "the landing search lands on the catalog with the term and the chosen side (DSV-06, BSD-18)" do
    get cards_path(q: "Céleste", kind: "library")

    assert_response :success
    assert_select "input[name=q][value=?]", "Céleste"
    assert_select "input[type=hidden][name=kind][value=library]"
  end
end
