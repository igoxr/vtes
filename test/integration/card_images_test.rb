require "test_helper"

# The card images versioned in the repository (LAY-45).
class CardImagesTest < ActionDispatch::IntegrationTest
  DIR = Rails.root.join("public/card-images")

  test "LAY-45 the folder holds only JPEG files named by the KRCG rule, and the notice of origin" do
    images = DIR.children.map { _1.basename.to_s } - [ "NOTICE.md" ]

    assert_operator images.size, :>, 4000
    assert_empty images.grep_v(/\A[a-z0-9]+\.jpg\z/)
    assert_empty images.reject { DIR.join(_1).binread(3) == "\xFF\xD8\xFF".b }
    notice = DIR.join("NOTICE.md").read
    assert_match(/static\.krcg\.org/, notice)
    assert_match(/\b\d{4}-\d{2}-\d{2}\b/, notice)
    assert_match(/Dark Pack/, notice)
  end

  test "LAY-45 the legal footer says the card images come from KRCG and are served by the app" do
    get root_path

    assert_select ".rd-legal__panel p", text: /Imagens das cartas: copiadas da KRCG .* servidas localmente/
  end
end
