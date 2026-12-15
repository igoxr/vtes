require "test_helper"

# Static error pages in Bootstrap with a versioned stylesheet that does not go through
# Propshaft (BSD-37..46, AD-033; Must never N9 and N10).
class PublicErrorPagesTest < ActionDispatch::IntegrationTest
  include ProductionErrorPagesHelper

  PAGES = Rails.root.glob("public/*.html").sort.freeze
  STATIC_CSS = Rails.root.join("public/bootstrap-errors.css")
  BUILT_CSS = Rails.root.join("app/assets/builds/bootstrap-errors.css")
  LITERALS = Rails.root.join("app/assets/stylesheets/_bootstrap_variables.scss")

  OLD_BROWSER = "Mozilla/5.0 (Windows NT 6.1; Trident/7.0; rv:11.0) like Gecko".freeze

  def doc(path) = Nokogiri::HTML(path.read)

  def literals = LITERALS.read.scan(/^\$([\w-]+):\s*(#\h{6});/).to_h

  def rgb(hex) = hex.delete_prefix("#").scan(/../).map { _1.to_i(16) }

  def luminance(hex)
    r, g, b = rgb(hex).map { |channel| (c = channel / 255.0) <= 0.04045 ? c / 12.92 : ((c + 0.055) / 1.055)**2.4 }
    0.2126 * r + 0.7152 * g + 0.0722 * b
  end

  def ratio(a, b)
    high, low = [ luminance(a), luminance(b) ].sort.reverse
    (high + 0.05) / (low + 0.05)
  end

  # `style` attribute, <style>, <script> and on*= handlers: what the pages must never carry.
  def inline_violations(html)
    page = Nokogiri::HTML(html)
    {
      style: page.css("[style]").any? || page.css("style").any? || html.match?(/<style|\sstyle\s*=/i),
      script: page.css("script").any? || html.match?(/<script/i) ||
        page.xpath("//@*").any? { _1.name.match?(/\Aon[a-z]+\z/i) }
    }
  end

  # Replaces a method for the block and removes the override afterwards.
  def with_singleton(object, name, replacement)
    object.define_singleton_method(name, &replacement)
    yield
  ensure
    object.singleton_class.send(:remove_method, name)
  end

  def with_forgery_protection
    previous = ActionController::Base.allow_forgery_protection
    ActionController::Base.allow_forgery_protection = true
    yield
  ensure
    ActionController::Base.allow_forgery_protection = previous
  end

  test "the pages exist: 400, 404, 406, 422 and 500 (BSD-45)" do
    assert_equal %w[400 404 406-unsupported-browser 422 500], PAGES.map { _1.basename(".html").to_s }
  end

  test "each page links the static stylesheet only, never an asset of the pipeline (BSD-37)" do
    PAGES.each do |path|
      page = doc(path)
      sheets = page.css("link[rel=stylesheet]")
      assert_equal [ "/bootstrap-errors.css" ], sheets.map { _1["href"] }, path.basename.to_s
      refs = page.css("[href], [src]").flat_map { [ _1["href"], _1["src"] ] }.compact
      assert refs.none? { _1.include?("/assets") }, "#{path.basename}: #{refs}"
      assert refs.all? { _1.start_with?("/") }, "#{path.basename}: only absolute paths of public/"
      refs.each { assert Rails.root.join("public", _1.delete_prefix("/")).exist?, "#{path.basename}: #{_1}" }
    end
  end

  test "bootstrap-errors.css is versioned in public/ and equal to the build (BSD-38)" do
    assert_equal "bootstrap-errors.css", Rails.application.config.dartsass.builds.fetch("errors.scss")
    assert_predicate STATIC_CSS, :file?
    assert_predicate BUILT_CSS, :file?, "run bin/rails dartsass:build"
    assert_equal BUILT_CSS.binread, STATIC_CSS.binread, "public/bootstrap-errors.css is stale: run bin/rails error_pages:css"
    assert_includes Rails.root.join("lib/tasks/error_pages.rake").read, "bootstrap-errors.css"
    refute STATIC_CSS.to_s.start_with?(Rails.root.join("app/assets").to_s)
  end

  test "no page carries a style attribute or a style block (BSD-39)" do
    PAGES.each { |path| assert_equal false, inline_violations(path.read)[:style], path.basename.to_s }

    assert inline_violations("<p style='color:red'>x</p>")[:style]
    assert inline_violations("<style>p{}</style>")[:style]
  end

  test "no page carries a script or an on* handler (BSD-40)" do
    PAGES.each { |path| assert_equal false, inline_violations(path.read)[:script], path.basename.to_s }

    assert inline_violations("<script>1</script>")[:script]
    assert inline_violations("<a onclick='x()'>x</a>")[:script]
  end

  test "each page sets the Bootstrap dark theme and the stylesheet defines it (BSD-41)" do
    PAGES.each { |path| assert_equal "dark", doc(path).at("html")["data-bs-theme"], path.basename.to_s }

    css = STATIC_CSS.read
    assert_match(/\[data-bs-theme=dark\]\{[^}]*--bs-body-bg: #0a0708/, css)
    assert_match(/--bs-body-color: #f3e8d4/, css)
  end

  test "text, secondary text and the button reach AA from the Sass literals (BSD-42)" do
    lit = literals
    ground = lit.fetch("body-bg-dark") # .card takes --bs-body-bg, painted over the wash
    { "body-color-dark" => 4.5, "body-secondary-color-dark" => 4.5, "link-color-dark" => 4.5 }.each do |name, minimum|
      assert_operator ratio(lit.fetch(name), ground), :>=, minimum, "#{name} on #{ground}"
    end
    assert_operator ratio(lit.fetch("color-contrast-light"), lit.fetch("primary")), :>=, 4.5, "button text on the fill"

    css = STATIC_CSS.read
    assert_includes css, "--bs-body-color: #{lit.fetch('body-color-dark')}"
    assert_includes css, "--bs-btn-bg: #{lit.fetch('primary')}"
    assert_includes css, "--bs-btn-color: #{lit.fetch('color-contrast-light')}"
  end

  test "each page declares lang pt-BR and has its text in Portuguese (BSD-43)" do
    PAGES.each do |path|
      page = doc(path)
      assert_equal "pt-BR", page.at("html")["lang"], path.basename.to_s
      text = page.at("body").text.squish
      assert_no_match(/\b(the|you|your|please|sorry|browser is)\b/i, text, path.basename.to_s)
      assert_no_match(/\b(the|you|your)\b/i, page.at("title").text, path.basename.to_s)
      assert page.at("h1").text.present?
    end
  end

  test "each status serves its own page with the useful content and a working link (BSD-44)" do
    with_production_error_pages do
      get "/nao-existe-mesmo"
      assert_response :not_found
      assert_select "h1", "A página que você procurava não existe."
      assert_select "p", /Talvez o endereço/

      get "/cards?q=%FF"
      assert_response :bad_request
      assert_select "h1", /erro do cliente/

      get "/", headers: { "User-Agent" => OLD_BROWSER }
      assert_response :not_acceptable
      assert_select "h1", "Seu navegador não é compatível."
      assert_select "p", "Atualize seu navegador para continuar."

      with_forgery_protection do
        post session_path, params: { email_address: "a@b.c", password: "x" }
        assert_response :unprocessable_entity
        assert_select "h1", "A alteração que você queria foi rejeitada."
      end

      with_singleton(User, :authenticate_by, ->(*) { raise "boom" }) do
        post session_path, params: { email_address: "a@b.c", password: "x" }
        assert_response :internal_server_error
        assert_select "h1", "Desculpe, algo deu errado."
      end
    end

    PAGES.each do |path|
      links = doc(path).css("a[href]").map { _1["href"] }
      links.each do |href|
        get href
        assert_response :success, "#{path.basename}: #{href}"
      end
    end
  end

  test "each page is Bootstrap markup with the static stylesheet, and the file is compiled (BSD-45)" do
    PAGES.each do |path|
      page = doc(path)
      assert page.at("main.container > .card > .card-body"), path.basename.to_s
      assert page.at("h1.card-title"), path.basename.to_s
      assert_operator page.css("a.btn.btn-primary").size, :<=, 1
    end
    assert_equal %w[400 404 422 500], PAGES.select { doc(_1).at("a.btn.btn-primary[href='/']") }.map { _1.basename(".html").to_s }

    css = STATIC_CSS.read
    %w[.container .card .btn .btn-primary .card-body].each { assert_includes css, _1 }
    assert_no_match(%r{url\(\s*["']?/assets}, css)
    defined = css.scan(/(--bs-[\w-]+):/).flatten.uniq
    # var() with a fallback is fine; --bs-body-text-align is left unset by stock Bootstrap (the declaration is then ignored).
    used = css.scan(/var\((--bs-[\w-]+)\)/).flatten.uniq - [ "--bs-body-text-align" ]
    assert_empty used - defined, "var(--bs-*) without a definition"
    assert_operator STATIC_CSS.size, :<, 80_000
  end

  test "with the pipeline unable to resolve assets the error page and its stylesheet are still served (BSD-46)" do
    load_path = Rails.application.assets.load_path

    with_singleton(load_path, :find, ->(*) { nil }) do
      with_production_error_pages do
        get "/nao-existe-mesmo"
        assert_response :not_found
        assert_select "h1", "A página que você procurava não existe."
        assert_select "link[rel=stylesheet][href=?]", "/bootstrap-errors.css"
      end

      get "/bootstrap-errors.css"
      assert_response :success
      assert_equal "text/css", response.media_type
      assert_equal STATIC_CSS.binread, response.body.b
    end
  end
end
