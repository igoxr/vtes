require "test_helper"

class Catalog::CardImageTest < ActiveSupport::TestCase
  def name_of(name, **attributes) = Catalog::CardImage.file_name(Card.new(name:, kind: :library, **attributes))

  test "LAY-44 the file name follows the KRCG rule for articles, letters, accents, group and advanced" do
    assert_equal "theadmonitions.jpg", name_of("Admonitions, The")
    assert_equal "anthology.jpg", name_of("Thology, An")
    assert_equal "lukasoaessdoe.jpg", name_of("Łukas Ø Æ ß đ œ")
    assert_equal "agaitastiophane.jpg", name_of("Agaitas, Tióphane")
    assert_equal "abdelsobekg2.jpg", name_of("Abdelsobek", kind: :crypt, crypt_group: "2")
    assert_equal "anarchconvert.jpg", name_of("Anarch Convert", kind: :crypt, crypt_group: "ANY")
    assert_equal "alansovereigng3adv.jpg", name_of("Alan Sovereign", kind: :crypt, crypt_group: "3", advanced: true)
    assert_equal "/card-images/theadmonitions.jpg", Catalog::CardImage.path(Card.new(name: "Admonitions, The", kind: :library))
  end

  test "LAY-44 an image is available only when its file is in the images directory" do
    previous = Rails.configuration.x.card_images_dir
    Dir.mktmpdir do |dir|
      File.binwrite(File.join(dir, "abbot.jpg"), "x")
      Rails.configuration.x.card_images_dir = dir

      assert Catalog::CardImage.available?(Card.new(name: "Abbot", kind: :library))
      assert_not Catalog::CardImage.available?(Card.new(name: "Abactor", kind: :library))
    end
  ensure
    Rails.configuration.x.card_images_dir = previous
  end

  test "SRC-21 an image copied by another process is seen once the directory changes" do
    previous = Rails.configuration.x.card_images_dir
    abbot = Card.new(name: "Abbot", kind: :library)
    Dir.mktmpdir do |dir|
      Rails.configuration.x.card_images_dir = dir
      File.utime(Time.at(1), Time.at(1), dir)
      assert_not Catalog::CardImage.available?(abbot)

      File.binwrite(File.join(dir, "abbot.jpg"), "x")
      File.utime(Time.at(2), Time.at(2), dir)

      assert Catalog::CardImage.available?(abbot)
    end
  ensure
    Rails.configuration.x.card_images_dir = previous
  end
end
