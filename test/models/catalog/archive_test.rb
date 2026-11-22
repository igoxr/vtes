require "test_helper"

class Catalog::ArchiveTest < ActiveSupport::TestCase
  test "valid ZIP returns the four required entries with their bytes" do
    contents = Catalog::Archive.read(build_catalog_zip)

    assert contents.success?
    assert_equal %w[vtescrypt.csv vteslib.csv vteslibmeta.csv vtessets.csv], contents.entries.keys.sort
    assert_equal catalog_fixture_entries["vtescrypt.csv"], contents.entries["vtescrypt.csv"]
    assert_empty contents.warnings
  end

  test "missing entry is an error naming it" do
    contents = Catalog::Archive.read(build_catalog_zip("vtessets.csv" => nil))

    assert_not contents.success?
    assert_equal [ Catalog::ImportError.new(key: :missing_entry, file: "vtessets.csv") ], contents.errors
    assert_empty contents.entries
  end

  test "a file that is not a ZIP is an error" do
    file = Tempfile.new([ "not_a_zip", ".zip" ])
    file.write("Id,Name\n1,x\n")
    file.flush

    contents = Catalog::Archive.read(file.path)

    assert_equal [ :not_a_zip ], contents.errors.map(&:key)
    assert_empty contents.entries
  end

  test "a missing path is an error" do
    contents = Catalog::Archive.read(Rails.root.join("tmp/does-not-exist.zip"))

    assert_equal [ :file_not_found ], contents.errors.map(&:key)
  end

  # Records each read on a ZIP entry stream while a recorder is set.
  module ReadSpy
    def read(*args)
      super.tap { |bytes| Thread.current[:archive_reads]&.push([ args.first, bytes.to_s.bytesize ]) }
    end
  end
  Zip::InputStream.prepend(ReadSpy)

  test "an entry above the cap is an error and is not read past the cap" do
    cap = Catalog::Archive::MAX_ENTRY_BYTES
    path = build_catalog_zip("vteslib.csv" => "\0" * (3 * cap))
    reads = Thread.current[:archive_reads] = []

    contents = Catalog::Archive.read(path)

    assert_equal [ Catalog::ImportError.new(key: :entry_too_large, file: "vteslib.csv") ], contents.errors
    assert_empty contents.entries
    assert_not_empty reads
    reads.each do |length, delivered|
      assert_not_nil length, "an entry stream was read without a length limit"
      assert_operator length, :<=, cap + 1
      assert_operator delivered, :<=, cap + 1
    end
  ensure
    Thread.current[:archive_reads] = nil
  end

  test "entries above the total cap are an error" do
    nine_mb = "\0" * (9 * 1024 * 1024)
    path = build_catalog_zip("vtescrypt.csv" => nine_mb, "vteslib.csv" => nine_mb, "vteslibmeta.csv" => nine_mb)

    contents = Catalog::Archive.read(path)

    assert_equal [ :archive_too_large ], contents.errors.map(&:key)
    assert_empty contents.entries
  end

  test "an extra entry is a warning and the import data stays valid" do
    contents = Catalog::Archive.read(build_catalog_zip("../evil.csv" => "x", "vtesartist.csv" => "y"))

    assert contents.success?
    assert_equal 4, contents.entries.size
    assert_equal [ "../evil.csv", "vtesartist.csv" ], contents.warnings.map(&:file).sort
    assert_equal [ :extra_entry ], contents.warnings.map(&:key).uniq
  end

  test "reading writes nothing to disk" do
    path = build_catalog_zip("../evil.csv" => "x")
    # Where an extraction would land: the working directory and its parent
    # (for the "../evil.csv" entry). Temp dirs are shared with parallel workers.
    watched = [ Dir.pwd, File.dirname(Dir.pwd) ]
    before = watched.to_h { |dir| [ dir, Dir.children(dir).sort ] }

    Catalog::Archive.read(path)

    assert_equal before, watched.to_h { |dir| [ dir, Dir.children(dir).sort ] }
  end
end
