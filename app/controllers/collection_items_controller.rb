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

  private
    def item_params
      params.expect(collection_item: %i[printing_id quantity condition language])
    end
end
