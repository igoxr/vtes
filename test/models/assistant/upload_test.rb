require "test_helper"

class Assistant::UploadTest < ActiveSupport::TestCase
  def read(content, **options) = Assistant::Upload.read(upload(content, **options))

  test "ATT-02 accepts .txt and .md in any case, whatever type the browser declares" do
    [ [ "a.txt", "application/pdf" ], [ "B.MD", "image/png" ], [ "c.Txt", "" ] ].each do |name, type|
      result = read("turno 1: bleed", name:, type:)

      assert_nil result.error, name
      assert_equal [ name, "turno 1: bleed", 14 ], [ result.filename, result.content, result.byte_size ]
    end
  end

  test "ATT-08 drops the BOM and turns every line break into \\n" do
    result = read("\uFEFFuma\r\nduas\rtrês\n")

    assert_equal "uma\nduas\ntrês\n", result.content
  end

  test "ATT-02 cleans the file name before it is used" do
    result = Assistant::Upload.read(upload("x", name: "a\u0001b.txt"))

    assert_equal "ab.txt", result.filename
  end
end
