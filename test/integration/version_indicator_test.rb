require "test_helper"

class VersionIndicatorTest < ActionDispatch::IntegrationTest
  setup { @version = ApplicationVersion::VERSION }

  test "VER-01 the running version is the content of VERSION, held in a constant read at boot" do
    assert_equal Rails.root.join("VERSION").read.strip, @version
    assert_predicate @version, :frozen?
  end

  test "VER-02 a missing or malformed VERSION stops the read that runs at boot" do
    Dir.mktmpdir do |dir|
      path = File.join(dir, "VERSION")
      assert_raises(Errno::ENOENT) { ApplicationVersion.read(path) }
      [ "", "1.2", "01.2.3", "1.02.3", "v1.2.3", "1.2.3-rc1", "1.2.3\n1.2.4" ].each do |text|
        File.write(path, text)
        assert_raises(ArgumentError, text.inspect) { ApplicationVersion.read(path) }
      end
      File.write(path, "0.10.0\n")
      assert_equal "0.10.0", ApplicationVersion.read(path)
    end
  end

  test "VER-03 every page shows the version once in the footer, linked to the history, with and without session" do
    [ false, true ].each do |signed_in|
      sign_in_as(users(:one)) if signed_in
      get root_path

      assert_response :success
      assert_select "a[href=?]", changelog_path, count: 1
      assert_select "body > footer .rd-legal > a.rd-legal__version:last-child[href=?]", changelog_path, text: "v#{@version}" do |link|
        assert_equal "v#{@version}, histórico de versões", link.first["aria-label"]
      end
      assert_select "a.rd-legal__version > svg[aria-hidden=true][focusable=false]", count: 1
    end
  end

  test "VER-04 the footer keeps the seal, the notice and the credits beside an in-flow indicator" do
    get root_path

    assert_select "body > footer .rd-legal > a img[alt=?]", "Dark Pack"
    assert_select "body > footer .rd-legal > p.rd-legal__notice", I18n.t("partials.legal.fan_notice")
    assert_select "body > footer .rd-legal > details > summary", I18n.t("partials.legal.credits")
    scss = Rails.root.join("app/assets/stylesheets/_components.scss").read
    rule = scss[/\.rd-legal a\.rd-legal__version \{[^}]*\}/]
    assert_includes rule, "margin-inline-start: auto"
    assert_no_match(/position:/, rule)
  end
end
