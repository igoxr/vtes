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
      assert_select "input.button--primary[type=submit][value=Buscar]:not([name])"
    end

    { "crypt" => "Cripta", "library" => "Biblioteca" }.each do |kind, title|
      assert_select "main#conteudo .ui-card[data-tone=?] h2 a[href=?]", kind, cards_path(kind:), text: title
      assert_select "main#conteudo .ui-card[data-tone=?] svg[aria-hidden=true]", kind
    end
  end

  test "the landing shows the logo, a card search sent to GET /cards with q, and one shortcut per side (DSV-06, DSV-07)" do
    get root_path
    assert_landing

    sign_in_as users(:one)
    get root_path
    assert_landing
  end

  test "the landing search lands on the catalog with the term and the chosen side (DSV-06)" do
    get cards_path(q: "Céleste", kind: "library")

    assert_response :success
    assert_select "input[name=q][value=?]", "Céleste"
    assert_select "input[type=hidden][name=kind][value=library]"
  end
end
