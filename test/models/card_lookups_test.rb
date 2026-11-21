require "test_helper"

class CardLookupsTest < ActiveSupport::TestCase
  setup do
    @card = Card.create!(id: 200_001, kind: :crypt, name: "Aabbt Kindred", card_type: "Vampire")
  end

  test "clan, type and artist names are unique" do
    [ Clan, CardType, Artist ].each do |model|
      model.create!(name: "Followers of Set")

      duplicate = model.new(name: "Followers of Set")
      assert_not duplicate.valid?, model.name
      assert duplicate.errors.added?(:name, :taken, value: "Followers of Set"), model.name
      assert_raises(ActiveRecord::RecordNotUnique, model.name) { duplicate.save(validate: false) }
    end
  end

  test "rejects a duplicate card and clan pair" do
    clan = Clan.create!(name: "Ministry")
    @card.clans << clan
    assert_raises(ActiveRecord::RecordNotUnique) { CardClan.create!(card: @card, clan: clan) }
  end

  test "rejects a duplicate card and type pair" do
    type = CardType.create!(name: "Vampire")
    @card.card_types << type
    assert_raises(ActiveRecord::RecordNotUnique) { CardCardType.create!(card: @card, card_type: type) }
  end

  test "rejects a duplicate card and artist pair" do
    artist = Artist.create!(name: "Richard Thomas")
    CardArtist.create!(card: @card, artist: artist, position: 0)
    assert_raises(ActiveRecord::RecordNotUnique) { CardArtist.create!(card: @card, artist: artist, position: 1) }
  end

  test "card artists are ordered by position" do
    zed = Artist.create!(name: "Zed")
    abe = Artist.create!(name: "Abe")
    mia = Artist.create!(name: "Mia")
    CardArtist.create!(card: @card, artist: abe, position: 2)
    CardArtist.create!(card: @card, artist: zed, position: 0)
    CardArtist.create!(card: @card, artist: mia, position: 1)

    assert_equal %w[Zed Mia Abe], @card.reload.artists.map(&:name)
  end

  test "deleting a card removes its joins and keeps clans, types and artists" do
    clan = Clan.create!(name: "Ministry")
    type = CardType.create!(name: "Vampire")
    artist = Artist.create!(name: "Richard Thomas")
    @card.clans << clan
    @card.card_types << type
    CardArtist.create!(card: @card, artist: artist, position: 0)

    @card.delete

    assert_equal 0, CardClan.count
    assert_equal 0, CardCardType.count
    assert_equal 0, CardArtist.count
    assert Clan.exists?(clan.id)
    assert CardType.exists?(type.id)
    assert Artist.exists?(artist.id)
  end
end
