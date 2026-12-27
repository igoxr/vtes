module Sources
  # Same contract as the catalog result, with the texts of the source imports.
  class ImportResult < Catalog::ImportResult
    private

    def i18n_scope = "sources.krcg_cards"
  end
end
