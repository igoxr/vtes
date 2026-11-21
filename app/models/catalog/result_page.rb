module Catalog
  # One loaded page of search results (CAT-13).
  ResultPage = Data.define(:records, :page, :per_page, :total_count) do
    def total_pages = (total_count + per_page - 1) / per_page
  end
end
