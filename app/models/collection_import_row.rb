# One staged data row of a collection import, with its raw values and the
# space-separated error keys found by Collection::CsvImport ('' when importable).
class CollectionImportRow < ApplicationRecord
  belongs_to :collection_import
  belongs_to :printing, optional: true
end
