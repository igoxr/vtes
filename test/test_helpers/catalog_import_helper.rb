module CatalogImportHelper
  FIXTURE_DIR = Rails.root.join("test/fixtures/files/vekn")
  FIXTURE_ENTRIES = %w[vtescrypt.csv vteslib.csv vteslibmeta.csv vtessets.csv].freeze

  # Bytes of the synthetic VEKN CSVs, keyed by entry name.
  def catalog_fixture_entries
    FIXTURE_ENTRIES.index_with { |name| File.binread(FIXTURE_DIR.join(name)) }
  end

  # Zips the fixture CSVs into a temp file and returns its path. `overrides`
  # maps an entry name to replacement bytes; `nil` drops the entry and a new
  # name adds an extra entry.
  def build_catalog_zip(overrides = {})
    entries = catalog_fixture_entries.merge(overrides).compact
    buffer = Zip::OutputStream.write_buffer(StringIO.new) do |zip|
      entries.each do |name, bytes|
        zip.put_next_entry(name)
        zip.write(bytes)
      end
    end

    file = Tempfile.new([ "vekn", ".zip" ], binmode: true)
    file.write(buffer.string)
    file.flush
    (@catalog_zip_files ||= []) << file
    file.path
  end

  # Imports the fixture ZIP (with optional entry overrides) and returns the result.
  def import_catalog_fixture(overrides = {})
    Catalog::Importer.new(build_catalog_zip(overrides)).call
  end
end

ActiveSupport.on_load(:active_support_test_case) do
  include CatalogImportHelper
end
