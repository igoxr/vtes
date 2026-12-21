# The − and + of a collection card (LAY-37): one step on an item of the signed-in user, back to
# the same page. Another user's id is simply not found: nothing about it is revealed (LAY-41).
class CollectionItemQuantitiesController < ApplicationController
  STEPS = { "-1" => -1, "1" => 1 }.freeze

  def update
    item = Current.user.collection_items.find(params[:item_id])
    step = STEPS[params[:step].to_s]
    return head :unprocessable_content unless step

    page = Integer(params[:page].to_s, 10, exception: false)
    back = collection_path(page: (page if page.to_i > 1))

    if item.step_quantity(step)
      redirect_to back, notice: t(".updated")
    else
      redirect_to back, alert: t(step.negative? ? ".minimum" : ".maximum", card: item.printing.card.name)
    end
  end
end
