require "test_helper"

class ChangelogTest < ActiveSupport::TestCase
  def section(number, suffix = "", item: "Item.") = "## #{number}#{suffix}\n\n### Adicionado\n\n- #{item}\n\n"

  def problems(text, current: "1.1.0") = ChangelogRules.problems(text, current:, now: Time.utc(2026, 6, 1))

  test "CHG-09 the repository CHANGELOG follows every rule for the version in VERSION" do
    assert_empty ChangelogRules.problems(Rails.root.join("CHANGELOG.md").read, current: ApplicationVersion::VERSION)
  end

  test "CHG-09 the current version comes first without date and the older ones decrease, dated or unpublished" do
    past = " - 2026-01-15 10:30"
    assert_empty problems(section("1.1.0") + section("1.0.1", " - Sem publicação") + section("1.0.0", past))

    {
      section("1.0.0", past) + section("0.9.0", past) => /deveria ser 1.1.0/,
      section("1.1.0", past) => /não leva data/,
      section("1.1.0", " - Sem publicação") => /não leva data/,
      section("1.1.0") + section("1.0.0") => /1.0.0: falta a data/,
      section("1.1.0") + section("1.0.0", " - 2026-07-01 10:00") => /no futuro/,
      section("1.1.0") + section("1.2.0", past) => /fora da ordem/,
      section("1.1.0") + section("1.1.0", past) => /repetida/
    }.each { |text, message| assert_match message, problems(text).join(" | "), text }
  end

  test "CHG-10 items with code, bold, links, addresses, issue or PR numbers and vulnerability ids are refused" do
    [ "Usa `x`.", "Muito **forte**.", "Muito __forte__.", "Veja [aqui](x).", "Veja <a href=x>.", "Veja https://exemplo.",
      "Escreva mailto:a@b.", "Visite www.exemplo.", "Visite exemplo.com agora.", "Resolve #12.", "Do PR 7.", "A issue 3.",
      "Issue: 12.", "PR: 7.", "Fecha a issue número 3.", "PR nº 7.", "Veja bit.ly/abc.", "Veja vtes.gg/x.",
      "Veja exemplo.ai.", "Veja exemplo.xyz/pagina.", "Corrige CVE-2026-1.", "Corrige GHSA-abcd." ].each do |item|
      assert_match(/o item não pode ter/, problems(section("1.1.0", item:)).join, item)
    end
    [ "Decks com 12 cartas, em X.Y.Z.", "Importação e/ou exportação: 12 cartas.", "Disponível em número maior." ].each do |item|
      assert_empty problems(section("1.1.0", item:)), item
    end
  end

  test "CHG-10 a published version needs an item; an unpublished one does not" do
    assert_match(/1.1.0: nenhum item/, problems("## 1.1.0\n").join)
    assert_empty problems(section("1.1.0") + "## 1.0.0 - Sem publicação\n")
  end
end
