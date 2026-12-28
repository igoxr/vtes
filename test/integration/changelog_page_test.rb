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

  test "UI-01 the item row drops the 72ch reading width" do
    get changelog_path

    assert_select "li.d-flex.gap-2.align-items-baseline.mw-100"
    assert_select "li.d-flex.gap-2.align-items-baseline:not(.mw-100)", count: 0
  end

  def version_block(number, suffix = "") = "## #{number}#{suffix}\n\n### Adicionado\n\n- Item.\n\n"

  test "CHG-03 a version marked Sem publicação is left out" do
    changelog(version_block("1.2.0") + "## 1.1.0 - Sem publicação\n\n- Sem grupo.\n\n" + version_block("1.0.0", " - 2026-01-15 10:30"))
    get changelog_path

    assert_equal %w[1.2.0 1.0.0], shown_versions
    assert_no_match(/Sem grupo/, response.body)
  end

  test "CHG-04 a dated version shows its Brasília date in a time element; only the undated current one says so" do
    current = ApplicationVersion::VERSION
    changelog(version_block("99.0.0") + version_block(current) + version_block("0.0.2", " - 2026-01-15 22:30"))
    get changelog_path

    assert_select "[data-version='0.0.2'] time[datetime=?]", "2026-01-15T22:30:00-03:00", "Publicada em 15/01/2026 às 22:30"
    assert_select "[data-version='#{current}'] p", "Data de publicação ainda não registrada"
    assert_select "[data-version='99.0.0'] p", count: 0
  end

  def assert_unavailable(logged)
    log = StringIO.new
    logger = ActiveSupport::Logger.new(log)
    Rails.logger.broadcast_to(logger)
    get changelog_path

    assert_response :success
    assert_select "main [role=alert]", "O histórico de versões não está disponível agora."
    assert_select "main [data-version]", count: 0
    assert_match logged, log.string.force_encoding(Encoding::UTF_8).scrub
  ensure
    Rails.logger.stop_broadcasting_to(logger)
  end

  test "CHG-07 a missing CHANGELOG answers 200 with a warning and logs why" do
    Rails.configuration.x.changelog_path = Pathname(@dir).join("absent.md")

    assert_unavailable(/changelog\.invalid: Errno::ENOENT/)
  end

  test "CHG-07 a CHANGELOG out of format answers 200 with a warning and logs why" do
    changelog("## um\n")

    assert_unavailable(/changelog\.invalid: Changelog::InvalidFormat: linha 1/)
  end

  test "CHG-08 each way out of format is refused with the line number" do
    {
      "## 1.0\n" => /linha 1: título de versão inválido/,
      "## 1.0.0 - ontem\n" => /linha 1: título de versão inválido/,
      "## 1.0.0 - 2026-02-31 10:00\n" => /linha 1: data impossível/,
      "## 1.0.0 - 2026-13-01 10:00\n" => /linha 1: data impossível/,
      "## 1.0.0\n### Removido\n" => /linha 2: grupo desconhecido/,
      "## 1.0.0\n- Solto.\n" => /linha 2: item fora de grupo/,
      "## 1.0.0\nTexto.\n" => /linha 2: texto fora de item/,
      "## 1.0.0\n### Adicionado\n\n  Recuado.\n" => /linha 4: texto fora de item/,
      "## 1.0.0\n### Adicionado\n- \xFF\n" => /linha 3: caractere que não é UTF-8/,
      "# Changelog\n" => /nenhuma versão/
    }.each do |text, message|
      error = assert_raises(Changelog::InvalidFormat, text.inspect) { Changelog.new(text.dup.force_encoding(Encoding::UTF_8)) }
      assert_match message, error.message
    end
  end
end
