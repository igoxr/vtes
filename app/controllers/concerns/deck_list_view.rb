# The display mode of a deck, TWDA deck or precon page, read from the address only (LAY-131, LAY-132):
# nothing is remembered, and an absent or unknown value (the old "tactical" included) is the default.
module DeckListView
  extend ActiveSupport::Concern

  VIEWS = %w[grouped flat banner].freeze

  private
    def list_view = params[:view].presence_in(VIEWS) || VIEWS.first
end
