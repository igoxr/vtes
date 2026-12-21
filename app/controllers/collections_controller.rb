class CollectionsController < ApplicationController
  PER_PAGE = 50

  def show
    scope = Current.user.collection_items.listing
    page = [ Integer(params[:page].to_s, 10, exception: false).to_i, 1 ].max
    total = scope.count
    @page = Catalog::ResultPage.new(records: scope.offset((page - 1) * PER_PAGE).limit(PER_PAGE).to_a,
                                    page:, per_page: PER_PAGE, total_count: total)
    @summary = Collection::Summary.new(Current.user)
  end
end
