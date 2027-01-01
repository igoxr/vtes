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

  test "ATT-03 refuses any other extension" do
    [ "a.pdf", "a.docx", "a.txt.exe", "semextensao", ".txt" ].each do |name|
      assert_equal :attachment_type, read("x", name:).error, name
    end
  end

  test "ATT-04 takes 307200 bytes and refuses one more without reading it" do
    assert_nil read("x" * 307_200).error

    param = upload("x" * 307_201)
    def param.read(*) = raise("lido")

    assert_equal :attachment_too_big, Assistant::Upload.read(param).error
  end

  test "ATT-05 refuses what is not readable text" do
    { "vazio" => "", "só espaços" => " \n\t ", "Latin-1" => "a\xE7\xE3o", "NUL" => "a\u0000b", "escape" => "a\u001Bb",
      "DEL" => "a\u007Fb" }.each do |label, content|
      assert_equal :attachment_unreadable, read(content).error, label
    end
    assert_nil read("a\tb\fc\n").error
  end

  test "ATT-05 a name with NUL or bad bytes is cleaned instead of failing" do
    [ "a\u0000.txt", "a\xFF.txt" ].each do |name|
      param = upload("x")
      param.define_singleton_method(:original_filename) { name }

      assert_nil Assistant::Upload.read(param).error
    end
  end

  test "ATT-06 refuses a value that is not an uploaded file" do
    [ "texto", [ upload("x") ], { "a" => "b" } ].each do |value|
      assert_equal :attachment_invalid, Assistant::Upload.read(value).error
    end
  end
end
