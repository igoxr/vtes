require "test_helper"

class CollectionItemQuantitiesControllerTest < ActionDispatch::IntegrationTest
  setup do
    @one = users(:one)
    @two = users(:two)
    @v5 = CardSet.create!(abbrev: "V5", vekn_id: 1, release_date: Date.new(2020, 11, 30))
    @abactor = Card.create!(id: 100_001, kind: :library, name: "Abactor", card_type: "Action")
    @printing = Printing.create!(card: @abactor, card_set: @v5)
  end

  def item_of(user, quantity: 2) = CollectionItem.create!(user:, printing: @printing, quantity:)

  def step(item, step, page: nil) = patch(collection_item_quantity_path(item), params: { step:, page: }.compact)

  test "LAY-37 plus and minus persist one step and return to the same page" do
    item = item_of(@one, quantity: 2)
    sign_in_as @one

    step(item, 1, page: 2)
    assert_redirected_to collection_path(page: 2)
    assert_equal "Quantidade atualizada.", flash[:notice]
    assert_equal 3, item.reload.quantity

    step(item, -1, page: 1)
    assert_redirected_to collection_path
    assert_equal 2, item.reload.quantity
  end

  test "LAY-37 minus at 1 and plus at 9999 write nothing and report the error without a success notice" do
    item = item_of(@one, quantity: 1)
    sign_in_as @one

    step(item, -1)
    assert_redirected_to collection_path
    assert_equal "Abactor: a quantidade mínima é 1.", flash[:alert]
    assert_nil flash[:notice]
    assert_equal 1, item.reload.quantity
    follow_redirect!
    assert_select ".alert.alert-danger", "Abactor: a quantidade mínima é 1."
    assert_select ".alert-success", 0

    item.update!(quantity: 9999)
    step(item, 1)
    assert_equal "Abactor: a quantidade máxima é 9999.", flash[:alert]
    assert_nil flash[:notice]
    assert_equal 9999, item.reload.quantity
  end

  test "LAY-37 the card offers both steppers, keeps edit and confirmed removal and disables minus at 1" do
    one = item_of(@one, quantity: 1)
    sign_in_as @one

    get collection_path

    assert_select "form[action=?] button[disabled][aria-label=?]", collection_item_quantity_path(one), "Diminuir quantidade"
    assert_select "form[action=?] button[aria-label=?]:not([disabled])", collection_item_quantity_path(one), "Aumentar quantidade"
    assert_select "a[href=?]", edit_collection_item_path(one), "Editar"
    assert_select "form[action=?][data-turbo-confirm=?]", collection_item_path(one), "Remover este item da coleção?"
  end

  test "LAY-37 a step other than -1 or 1 is a 422 and writes nothing" do
    item = item_of(@one)
    sign_in_as @one

    [ "2", "0", "-2", "1.5", "abc", "" ].each do |value|
      step(item, value)

      assert_response :unprocessable_content, value.inspect
      assert_equal 2, item.reload.quantity
    end
  end

  test "LAY-41 another user's item is a 404 that neither changes nor reveals it" do
    theirs = item_of(@two, quantity: 9)
    sign_in_as @one
    env_config = Rails.application.env_config
    previous = env_config["action_dispatch.show_detailed_exceptions"]
    env_config["action_dispatch.show_detailed_exceptions"] = false

    step(theirs, 1)

    assert_response :not_found
    assert_no_match "Abactor", response.body
    assert_equal 9, theirs.reload.quantity
  ensure
    env_config["action_dispatch.show_detailed_exceptions"] = previous if env_config
  end

  test "LAY-41 without a session nothing changes" do
    item = item_of(@one)

    step(item, 1)

    assert_redirected_to new_session_path
    assert_equal 2, item.reload.quantity
  end
end
