require "test_helper"

class Twda::EventTest < ActiveSupport::TestCase
  def key(url: "http://www.almadrava.net/damnans", name: "Spanish NC 2007", date: "2007-05-12", place: "Valencia, Spain", country_code: "ES")
    Twda::Event.identity_key_for(url:, name:, date: Date.iso8601(date), place:, country_code:)
  end

  def event_attrs(**overrides)
    { identity_key: SecureRandom.hex(4), name: "Evento", date: Date.new(2025, 11, 29) }.merge(overrides)
  end

  test "same url with different name or date yields different keys (D2)" do
    a = key(name: "Spanish NC 2007 LCQ")
    b = key(name: "Continental MQ", date: "2007-06-01", place: "Madrid, Spain")

    assert_not_equal a, b
    assert_not_equal key(name: "A"), key(name: "B")
    assert_not_equal key(date: "2007-05-12"), key(date: "2007-05-13")
  end

  test "empty and nil url yield the same key" do
    assert_equal key(url: nil), key(url: "")
    assert_not_equal key(url: nil), key(url: "http://x.test")
  end

  test "case, accents and blanks do not change the key" do
    assert_equal key(name: "Torneio Nacional", place: "São Paulo, Brazil"),
                 key(name: "  torneio   NACIONAL ", place: "sao paulo,  brazil")
  end

  test "nil place and country are accepted and distinct from filled values" do
    assert_equal key(place: nil, country_code: nil), key(place: nil, country_code: nil)
    assert_not_equal key(country_code: nil), key(country_code: "ES")
  end

  test "event with nullable columns all nil is saved (TWDA-05)" do
    event = Twda::Event.create!(event_attrs)

    assert_nil event.end_date
    assert_nil event.url
    assert_nil event.country
  end

  test "event with country is saved and associated" do
    country = Twda::Country.create!(code: "PH", name: "Philippines")
    event = Twda::Event.create!(event_attrs(country:))

    assert_equal [ event ], country.events.to_a
  end

  test "duplicate identity_key violates the unique index" do
    attrs = event_attrs(identity_key: "same").merge(created_at: Time.current, updated_at: Time.current)
    Twda::Event.insert_all!([ attrs ])

    assert_raises(ActiveRecord::RecordNotUnique) { Twda::Event.insert_all!([ attrs ]) }
  end

  test "negative players_count and rounds violate CHECK" do
    assert_raises(ActiveRecord::StatementInvalid) { Twda::Event.new(event_attrs(players_count: -1)).save!(validate: false) }
    assert_raises(ActiveRecord::StatementInvalid) { Twda::Event.new(event_attrs(rounds: -1)).save!(validate: false) }
    assert Twda::Event.create!(event_attrs(players_count: 0, rounds: 0)).persisted?
  end

  test "name and date are required by the database" do
    assert_raises(ActiveRecord::NotNullViolation) { Twda::Event.new(event_attrs(name: nil)).save!(validate: false) }
    assert_raises(ActiveRecord::NotNullViolation) { Twda::Event.new(event_attrs(date: nil)).save!(validate: false) }
  end

  test "deleting a referenced country fails" do
    country = Twda::Country.create!(code: "PH", name: "Philippines")
    Twda::Event.create!(event_attrs(country:))

    assert_raises(ActiveRecord::InvalidForeignKey) { Twda::Country.where(id: country.id).delete_all }
    assert_raises(ActiveRecord::DeleteRestrictionError) { country.destroy }
  end

  test "twda tables have no jsonb or array columns (TWDA-09)" do
    Twda::Event.connection.tables.grep(/\Atwda_/).each do |table|
      Twda::Event.connection.columns(table).each do |column|
        assert_not_includes %i[jsonb json], column.type, "#{table}.#{column.name}"
        assert_not column.array?, "#{table}.#{column.name}"
      end
    end
  end
end
