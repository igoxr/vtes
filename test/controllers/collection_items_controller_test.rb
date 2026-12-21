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

  # Maintenance of existing items (COL-04, COL-05).
  def item_of(user, quantity: 2, condition: "", language: "", printing: @printing)
    CollectionItem.create!(user:, printing:, quantity:, condition:, language:)
  end

  # The detailed exception page of the test environment echoes the test source;
  # the public 404 page is what a user gets.
  def without_detailed_exceptions
    env_config = Rails.application.env_config
    previous = env_config["action_dispatch.show_detailed_exceptions"]
    env_config["action_dispatch.show_detailed_exceptions"] = false
    yield
  ensure
    env_config["action_dispatch.show_detailed_exceptions"] = previous
  end

  def snapshot(item) = item.reload.attributes.slice("quantity", "condition", "language", "printing_id", "user_id")

  test "edit shows the form of an own item" do
    item = item_of(@one, quantity: 4, condition: "damaged", language: "es")
    sign_in_as @one

    get edit_collection_item_path(item)

    assert_response :success
    assert_select "h1", "Editar item da coleção"
    assert_select "input[name='collection_item[quantity]'][value='4']"
    assert_select "select[name='collection_item[condition]'] option[selected][value='damaged']"
    assert_select "select[name='collection_item[language]'] option[selected][value='es']"
  end

  test "LAY-34 editing from a card shows the set, the card, the fields, both buttons and the current errors" do
    item = item_of(@one, quantity: 4)
    sign_in_as @one

    get edit_collection_item_path(item)

    assert_select "p", /Abactor\s+\(Expansão: V5\)/
    assert_equal [ "Quantidade", "Condição", "Idioma" ], css_select("label.form-label").map { _1.text.strip }
    assert_select "button[type=submit]", "Salvar"
    assert_select "a[href=?]", collection_path, "Cancelar"

    patch collection_item_path(item), params: { collection_item: { quantity: "0", condition: "", language: "" } }

    assert_response :unprocessable_content
    assert_select "ul.error li", /Quantidade/
  end

  test "owner updates quantity, condition and language and the other user's item is untouched (COL-04)" do
    mine = item_of(@one)
    theirs = item_of(@two, quantity: 9, condition: "damaged", language: "fr")
    before = snapshot(theirs)
    sign_in_as @one

    patch collection_item_path(mine), params: { collection_item: { quantity: "7", condition: "near_mint", language: "pt" } }

    assert_redirected_to collection_path
    assert_equal "Item atualizado.", flash[:notice]
    assert_equal [ 7, "near_mint", "pt" ], mine.reload.then { [ _1.quantity, _1.condition, _1.language ] }
    assert_equal before, snapshot(theirs)
  end

  test "owner clears condition and language" do
    mine = item_of(@one, condition: "damaged", language: "fr")
    sign_in_as @one

    patch collection_item_path(mine), params: { collection_item: { quantity: "2", condition: "", language: "" } }

    assert_equal [ "", "" ], [ mine.reload.condition, mine.language ]
  end

  test "owner removes an item and the other user's item stays (COL-04)" do
    mine = item_of(@one)
    theirs = item_of(@two)
    sign_in_as @one

    assert_difference -> { CollectionItem.count }, -1 do
      delete collection_item_path(mine)
    end

    assert_redirected_to collection_path
    assert_equal "Item removido da coleção.", flash[:notice]
    assert_not CollectionItem.exists?(mine.id)
    assert CollectionItem.exists?(theirs.id)
  end

  test "an invalid quantity on update is 422 and the stored values do not change (COL-02)" do
    mine = item_of(@one, quantity: 5, condition: "damaged")
    before = snapshot(mine)
    sign_in_as @one

    [ "0", "1.5", "10000", "-1", "abc", "" ].each do |quantity|
      patch collection_item_path(mine), params: { collection_item: { quantity:, condition: "near_mint", language: "pt" } }

      assert_response :unprocessable_content, "quantity #{quantity.inspect}"
      assert_select "ul li", /Quantidade/
      assert_equal before, snapshot(mine)
    end
  end

  test "an edit that collides with another item of the same user is 422 with a pt-BR message and merges nothing" do
    first = item_of(@one, quantity: 2, condition: "near_mint", language: "pt")
    second = item_of(@one, quantity: 3, condition: "damaged", language: "pt")
    before = [ snapshot(first), snapshot(second) ]
    sign_in_as @one

    patch collection_item_path(second), params: { collection_item: { quantity: "3", condition: "near_mint", language: "pt" } }

    assert_response :unprocessable_content
    assert_select "ul li", "Impressão já está na coleção com essa condição e idioma"
    assert_equal before, [ snapshot(first), snapshot(second) ]
    assert_equal 2, @one.collection_items.count
  end

  test "another user's item is a 404 for edit, update and destroy and stays unchanged (COL-05)" do
    theirs = item_of(@two, quantity: 9, condition: "damaged", language: "fr")
    before = snapshot(theirs)
    sign_in_as @one

    without_detailed_exceptions do
      get edit_collection_item_path(theirs)
      assert_response :not_found
      assert_no_match "Abactor", response.body

      patch collection_item_path(theirs), params: { collection_item: { quantity: "1", condition: "", language: "" } }
      assert_response :not_found
      assert_no_match "Abactor", response.body

      assert_no_difference -> { CollectionItem.count } do
        delete collection_item_path(theirs)
      end
      assert_response :not_found
    end
    assert_equal before, snapshot(theirs)
  end

  test "without a session edit, update and destroy redirect to sign-in and change nothing (COL-05)" do
    item = item_of(@one)
    before = snapshot(item)

    get edit_collection_item_path(item)
    assert_redirected_to new_session_path

    patch collection_item_path(item), params: { collection_item: { quantity: "9", condition: "", language: "" } }
    assert_redirected_to new_session_path

    assert_no_difference -> { CollectionItem.count } do
      delete collection_item_path(item)
    end
    assert_redirected_to new_session_path
    assert_equal before, snapshot(item)
  end

  test "the collection page offers edit and a confirmed remove button per item" do
    item = item_of(@one)
    sign_in_as @one

    get collection_path

    assert_select "a[href=?]", edit_collection_item_path(item), "Editar"
    assert_select "form[action=?][data-turbo-confirm=?]", collection_item_path(item), "Remover este item da coleção?" do
      assert_select "button[type=submit]", /Remover/
    end
  end

  # Simulates a concurrent request: the rival row lands after this one's
  # validations passed, so only the unique index can still reject the write.
  def with_rival_item(**attrs)
    rival = proc { CollectionItem.insert_all!([ attrs.merge(quantity: 1) ]) }
    CollectionItem.after_validation(rival)
    yield
  ensure
    CollectionItem.skip_callback(:validation, :after, rival)
  end

  test "an add that loses a race on the unique key is 422 with a pt-BR message, not 500" do
    sign_in_as @one

    with_rival_item(user_id: @one.id, printing_id: @printing.id, condition: "", language: "") do
      add(quantity: 2)
    end

    assert_response :unprocessable_content
    assert_select "ul li", "Impressão já está na coleção com essa condição e idioma"
    assert_equal 0, @one.collection_items.count
  end

  test "an edit that loses a race on the unique key is 422 with a pt-BR message, not 500" do
    item = item_of(@one, quantity: 3, condition: "damaged", language: "pt")
    sign_in_as @one

    with_rival_item(user_id: @one.id, printing_id: @printing.id, condition: "near_mint", language: "pt") do
      patch collection_item_path(item), params: { collection_item: { quantity: "3", condition: "near_mint", language: "pt" } }
    end

    assert_response :unprocessable_content
    assert_select "ul li", "Impressão já está na coleção com essa condição e idioma"
    assert_equal [ [ "damaged", 3 ] ], @one.collection_items.pluck(:condition, :quantity)
  end
end
