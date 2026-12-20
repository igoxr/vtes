require "test_helper"
require "rake"

class Catalog::CardImageDownloadTest < ActiveSupport::TestCase
  JPEG = "\xFF\xD8\xFF\xE0image".b

  # Answers from a table by file name; no request leaves the process.
  class FakeHttp
    attr_reader :urls

    def initialize(answers = {})
      @answers = answers
      @urls = []
    end

    def get(url)
      @urls << url
      answer = @answers.fetch(File.basename(url), [ 200, JPEG ])
      answer.is_a?(Exception) ? raise(answer) : answer
    end
  end

  setup do
    %w[Alfa Beta Gama Delta].each.with_index(1) { |name, i| Card.create!(id: 910_000 + i, kind: :library, name:, card_type: "Master") }
    @root = Pathname(Dir.mktmpdir)
    @dir = @root.join("card-images")
  end

  teardown { @root.rmtree }

  def download(http, **options) = Catalog::CardImageDownload.new(dir: @dir, http:, **options).call
  def files = @dir.children.map { _1.basename.to_s }.sort

  test "LAY-44 it fetches only the missing images from KRCG, and replaces them when asked" do
    @dir.mkpath
    @dir.join("alfa.jpg").binwrite("old")
    http = FakeHttp.new

    result = download(http)

    assert_equal [ 3, 1, [] ], [ result.downloaded, result.existing, result.failures ]
    assert_equal %w[beta delta gama].map { "https://static.krcg.org/card/#{_1}.jpg" }, http.urls.sort
    assert_equal "old", @dir.join("alfa.jpg").binread
    assert_equal JPEG, @dir.join("beta.jpg").binread
    assert_equal %w[NOTICE.md alfa.jpg beta.jpg delta.jpg gama.jpg], files
    assert_match(/static\.krcg\.org.*#{Date.current.iso8601}.*4 arquivos.*Dark Pack/m, @dir.join("NOTICE.md").read)

    assert_equal [ 4, 0 ], download(FakeHttp.new, force: true).then { [ _1.downloaded, _1.existing ] }
    assert_equal JPEG, @dir.join("alfa.jpg").binread
  end

  test "LAY-44 a card that fails leaves no file, does not stop the others and is listed" do
    http = FakeHttp.new("alfa.jpg" => [ 404, "nada" ], "beta.jpg" => [ 200, "<html>" ], "gama.jpg" => EOFError.new("cortado"))

    result = download(http)

    assert_not result.success?
    assert_equal 1, result.downloaded
    assert_equal [ "Alfa (alfa.jpg): HTTP 404", "Beta (beta.jpg): a resposta não é um JPEG", "Gama (gama.jpg): EOFError: cortado" ], result.failures
    assert_equal %w[NOTICE.md delta.jpg], files
    assert_equal [ "card-images" ], @root.children.map { _1.basename.to_s }
  end

  test "LAY-44 the task prints the counts and ends with status 1 when a card failed" do
    Rails.application.load_tasks unless Rake::Task.task_defined?("catalog:card_images")
    task = Rake::Task["catalog:card_images"]
    previous = Rails.configuration.x.card_images_dir
    Rails.configuration.x.card_images_dir = @dir
    http = FakeHttp.new("alfa.jpg" => [ 500, "" ])
    status = nil

    # The task builds its own adapter: this process gets the fake one instead.
    Catalog::CardImageDownload::Http.define_singleton_method(:new) { http }
    out, err = capture_io do
      task.reenable
      task.invoke
    rescue SystemExit => e
      status = e.status
    end

    assert_equal 1, status
    assert_equal "Imagens das cartas: 3 baixadas, 0 já existentes, 1 falhas.\n", out
    assert_equal "Falha: Alfa (alfa.jpg): HTTP 500\n", err
  ensure
    Catalog::CardImageDownload::Http.singleton_class.remove_method(:new)
    Rails.configuration.x.card_images_dir = previous
  end
end
