require "test_helper"

module Sources
  class DownloaderTest < ActiveSupport::TestCase
    Response = Struct.new(:code, :chunks, :delay) do
      def read_body
        chunks.each do |chunk|
          sleep(delay) if delay
          chunk.is_a?(Exception) ? raise(chunk) : yield(chunk)
        end
      end
    end

    # Stands for Net::HTTP: records how it was started and answers one response.
    class Http
      attr_reader :options, :path

      def initialize(response) = @response = response

      def start(_host, _port, **options)
        @options = options
        yield self
      end

      def request_get(path)
        @path = path
        yield @response
      end
    end

    URL = "https://example.test/data/vtes.json".freeze

    def fetch(response, url: URL, **options)
      @http = Http.new(response)
      Downloader.new(http: @http, **options).fetch(url)
    end

    test "SRC-10 writes the whole body to a file, over HTTPS within the configured timeouts" do
      file = fetch(Response.new("200", [ "ab", "cd" ]))

      assert_equal "abcd", File.binread(file.path)
      assert file.path.end_with?(".json")
      assert_equal "/data/vtes.json", @http.path
      assert_equal({ use_ssl: true, open_timeout: 30, read_timeout: 30, max_retries: 0, ignore_eof: false }, @http.options)
      assert_equal 120, Rails.configuration.x.sources.download_timeout
    ensure
      file&.close!
    end

    test "SRC-11 any status other than 200, redirects included, is a failure" do
      [ "302", "404", "503" ].each do |code|
        error = assert_raises(DownloadError) { fetch(Response.new(code, [ "x" ])) }
        assert_equal "HTTP #{code}", error.message
      end
    end

    test "SRC-11 a URL that is not HTTPS is refused" do
      assert_raises(DownloadError) { fetch(Response.new("200", [ "x" ]), url: "http://example.test/a.json") }
    end

    test "SRC-11 a body over the size limit, cut short or too slow is a failure" do
      assert_raises(DownloadError) { fetch(Response.new("200", [ "abc", "def" ]), max_bytes: 5) }
      assert_raises(DownloadError) { fetch(Response.new("200", [ "a", EOFError.new ])) }
      assert_raises(DownloadError) { fetch(Response.new("200", [ "a", "b" ], 0.2), timeout: 0.05) }
      assert_raises(DownloadError) { fetch(Response.new("200", [ SocketError.new("no host") ])) }
    end
  end
end
