require "net/http"

module Sources
  # Fetches a source file over HTTPS into a Tempfile (SRC-10). Anything but a whole
  # 200 response within the limits is a DownloadError; redirects are not followed.
  class Downloader
    IO_TIMEOUT = 30
    MAX_BYTES = 100.megabytes

    def initialize(http: Net::HTTP, timeout: Rails.configuration.x.sources.download_timeout, max_bytes: MAX_BYTES)
      @http = http
      @timeout = timeout
      @max_bytes = max_bytes
    end

    def fetch(url)
      uri = URI(url)
      raise DownloadError, I18n.t("sources.download.not_https") unless uri.is_a?(URI::HTTPS)

      file = Tempfile.new([ "source", File.extname(uri.path) ], binmode: true)
      # The read timeout is per read, so a slow trickle needs a deadline for the whole request.
      Timeout.timeout(@timeout) { stream(uri, file) }
      file.flush
      file
    rescue DownloadError
      file&.close!
      raise
    rescue StandardError => error
      file&.close!
      raise DownloadError, "#{error.class}: #{error.message}"
    end

    private
      def stream(uri, file)
        @http.start(uri.host, uri.port, use_ssl: true, open_timeout: IO_TIMEOUT, read_timeout: IO_TIMEOUT,
                    max_retries: 0, ignore_eof: false) do |connection|
          connection.request_get(uri.request_uri) do |response|
            raise DownloadError, "HTTP #{response.code}" unless response.code == "200"

            size = 0
            response.read_body do |chunk|
              size += chunk.bytesize
              raise DownloadError, I18n.t("sources.download.too_large") if size > @max_bytes

              file.write(chunk)
            end
          end
        end
      end
  end
end
