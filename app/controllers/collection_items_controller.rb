class CollectionItemsController < ApplicationController
  def create
    printing = Printing.find(item_params[:printing_id])
    @collection_item = CollectionItem.add(user: Current.user, printing:, quantity: item_params[:quantity],
                                          condition: item_params[:condition], language: item_params[:language])

    if @collection_item.errors.empty?
      redirect_to card_path(printing.card), notice: t(".added")
    else
      @card = Card.detailed.find(printing.card_id)
      render "cards/show", status: :unprocessable_content
    end
  end

  def edit
    @collection_item = owned_item
  end

  def update
    @collection_item = owned_item

    if @collection_item.update(params.expect(collection_item: %i[quantity condition language]))
      redirect_to collection_path, notice: t(".updated")
    else
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    owned_item.destroy!
    redirect_to collection_path, notice: t(".destroyed")
  end

  private
    # Another user's id is simply not found: nothing about it is revealed (COL-05).
    def owned_item
      Current.user.collection_items.includes(printing: [ :card, :card_set ]).find(params[:id])
    end

    def item_params
      params.expect(collection_item: %i[printing_id quantity condition language])
    end
end
