class CollectionExportsController < ApplicationController
  def show
    send_data Collection::CsvExport.new(Current.user).to_csv,
              type: "text/csv; charset=utf-8", filename: "collection-#{Date.current.iso8601}.csv"
  end
end
