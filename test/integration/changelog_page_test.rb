require "test_helper"

class ChangelogPageTest < ActionDispatch::IntegrationTest
  setup do
    @original_path = Rails.configuration.x.changelog_path
    @dir = Dir.mktmpdir
  end

  teardown do
    Rails.configuration.x.changelog_path = @original_path
    FileUtils.remove_entry(@dir)
  end

  def changelog(text)
    Rails.configuration.x.changelog_path = Pathname(@dir).join("CHANGELOG.md").tap { _1.write(text) }
  end

  def shown_versions = css_select("main [data-version]").map { _1["data-version"] }

  test "CHG-01 a visitor and a signed-in user read the history, each in their own layout" do
    get changelog_path

    assert_response :success
    assert_select "h1", count: 1, text: "Histórico de versões"
    assert_select "body > nav a[href=?]", new_session_path
    assert_select "main a[href=?]", new_session_path, count: 0

    sign_in_as(users(:one))
    get changelog_path

    assert_response :success
    assert_select "body > nav a[href=?]", new_session_path, count: 0
    assert_select "body > nav [data-controller=dropdown]"
  end

  test "CHG-02 versions are listed from the highest number, not the file order, and the file is read on every visit" do
    changelog("## 0.9.0\n\n### Adicionado\n\n- Nove.\n\n## 0.10.0\n\n### Adicionado\n\n- Dez.\n")
    get changelog_path

    assert_equal %w[0.10.0 0.9.0], shown_versions
    assert_select "[data-version='0.10.0'] h2", "Versão 0.10.0"

    changelog("## 1.0.0\n\n### Adicionado\n\n- Um.\n")
    get changelog_path

    assert_equal %w[1.0.0], shown_versions
  end

  test "CHG-05 items follow the group order, each with its group in full in a badge" do
    changelog(<<~TEXT)
      # Changelog

      Apresentação que não aparece.

      ## 1.0.0

      ### Segurança

      - Reforço.

      ### Corrigido

      - Conserto.

      ### Adicionado

      - Novo, em uma linha que
        continua.

      ### Modificado

      - Melhor.
    TEXT
    get changelog_path

    assert_equal [ [ "Novidade", "Novo, em uma linha que continua." ], [ "Melhoria", "Melhor." ], [ "Correção", "Conserto." ], [ "Segurança", "Reforço." ] ],
                 css_select("[data-version='1.0.0'] li").map { |li| [ li.at_css(".badge").text, li.at_css("span:last-child").text ] }
    assert_select "main", { text: /Apresentação/, count: 0 }
  end

  test "CHG-06 markup written in an item is shown as text" do
    changelog("## 1.0.0\n\n### Adicionado\n\n- <script>alert(1)</script> e <b>x</b>\n")
    get changelog_path

    assert_select "[data-version] li script", count: 0
    assert_select "[data-version] li b", count: 0
    assert_select "[data-version] li span:last-child", "<script>alert(1)</script> e <b>x</b>"
  end
end
