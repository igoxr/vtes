require "test_helper"

class CollectionItemsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @one = users(:one)
    @two = users(:two)
    @v5 = CardSet.create!(abbrev: "V5", vekn_id: 1, release_date: Date.new(2020, 11, 30))
    @abactor = Card.create!(id: 100_001, kind: :library, name: "Abactor", card_type: "Action")
    @printing = Printing.create!(card: @abactor, card_set: @v5)
  end

  def add(quantity: 1, condition: "", language: "", printing_id: @printing.id)
    post collection_items_path, params: { collection_item: { printing_id:, quantity:, condition:, language: } }
  end

  test "creates an item of the signed-in user linked to the printing (COL-01)" do
    sign_in_as @one

    assert_difference -> { @one.collection_items.count }, 1 do
      add(quantity: 3, condition: "near_mint", language: "pt")
    end

    assert_redirected_to card_path(@abactor)
    assert_equal "Impressão adicionada à coleção.", flash[:notice]
    item = @one.collection_items.last
    assert_equal [ @printing, 3, "near_mint", "pt" ], [ item.printing, item.quantity, item.condition, item.language ]
    assert_equal 0, @two.collection_items.count
  end

  test "the same key again adds the quantity; another condition creates a second item (COL-01)" do
    sign_in_as @one
    add(quantity: 3, condition: "near_mint", language: "pt")

    assert_no_difference -> { @one.collection_items.count } do
      add(quantity: 2, condition: "near_mint", language: "pt")
    end
    assert_equal 5, @one.collection_items.find_by!(condition: "near_mint", language: "pt").quantity

    assert_difference -> { @one.collection_items.count }, 1 do
      add(quantity: 1, condition: "damaged", language: "pt")
    end
  end

  test "rejects an invalid quantity with 422 and leaves the collection unchanged (COL-02)" do
    sign_in_as @one

    [ "0", "1.5", "10000", "-1", "abc", "" ].each do |quantity|
      assert_no_difference -> { CollectionItem.count } do
        add(quantity: quantity)
      end
      assert_response :unprocessable_content, "quantity #{quantity.inspect}"
      assert_select "ul li", /Quantidade/
      assert_select "h1", @abactor.name
    end
  end

  test "rejects a sum past 9999 with 422 and keeps the stored quantity (D2:A)" do
    CollectionItem.create!(user: @one, printing: @printing, quantity: 9_998)
    sign_in_as @one

    add(quantity: 2)

    assert_response :unprocessable_content
    assert_equal 9_998, @one.collection_items.sole.quantity
  end

  test "rejects an unknown condition or language" do
    sign_in_as @one

    add(condition: "mint")
    assert_response :unprocessable_content
    add(language: "ja")
    assert_response :unprocessable_content
    assert_equal 0, CollectionItem.count
  end

  test "an unknown printing is a 404 and creates nothing" do
    sign_in_as @one

    assert_no_difference -> { CollectionItem.count } do
      add(printing_id: 999_999)
    end
    assert_response :not_found
  end

  test "without a session redirects to sign-in and creates nothing (COL-05)" do
    assert_no_difference -> { CollectionItem.count } do
      add(quantity: 3)
    end
    assert_redirected_to new_session_path
  end

  test "the form keeps the submitted values on a rejected add" do
    sign_in_as @one

    add(quantity: "0", condition: "damaged", language: "fr")

    assert_select "input[name='collection_item[quantity]'][value='0']"
    assert_select "select[name='collection_item[condition]'] option[selected][value='damaged']"
    assert_select "select[name='collection_item[language]'] option[selected][value='fr']"
  end
end
