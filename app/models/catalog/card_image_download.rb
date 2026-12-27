require "net/http"

module Catalog
  # Copies the card images from static.krcg.org into the app (LAY-44), run by hand through
  # `bin/rails catalog:card_images` and by the daily synchronization (AD-062). It is the only
  # place that asks KRCG for images. A file is written whole or not at all, and nothing outside
  # the images directory is touched.
  class CardImageDownload
    SOURCE = "https://static.krcg.org/card/".freeze
    JPEG = "\xFF\xD8\xFF".b.freeze

    Result = Data.define(:downloaded, :existing, :failures) do
      def success? = failures.empty?
    end

    # One connection for the whole run. A body cut short raises instead of passing.
    class Http
      def get(url)
        uri = URI(url)
        response = connection(uri).get(uri.request_uri)
        [ response.code.to_i, response.body ]
      rescue StandardError
        @connection = nil
        raise
      end

      private
        def connection(uri)
          @connection ||= Net::HTTP.new(uri.host, uri.port).tap do |http|
            http.use_ssl = true
            http.open_timeout = 10
            http.read_timeout = 30
            http.ignore_eof = false
            http.start
          end
        end
    end

    def initialize(dir: Rails.configuration.x.card_images_dir, http: Http.new, force: false)
      @dir = Pathname(dir)
      @http = http
      @force = force
    end

    def call(cards = Card.all)
      @dir.mkpath
      downloaded = existing = 0
      failures = []

      cards.find_each do |card|
        name = CardImage.file_name(card)
        if !@force && @dir.join(name).exist?
          existing += 1
        elsif (error = fetch(name))
          failures << "#{card.name} (#{name}): #{error}"
        else
          downloaded += 1
        end
      end

      write_notice
      Result.new(downloaded:, existing:, failures:)
    end

    private
      # nil when the file was written, else why not.
      def fetch(name)
        status, body = @http.get("#{SOURCE}#{name}")
        return "HTTP #{status}" unless status == 200
        return I18n.t("catalog.card_images.not_jpeg") unless body.to_s.b.start_with?(JPEG)

        part = @dir.join("#{name}.part")
        begin
          part.binwrite(body)
          part.rename(@dir.join(name))
        ensure
          part.delete if part.exist?
        end
        nil
      rescue StandardError => error
        "#{error.class}: #{error.message}"
      end

      def write_notice
        @dir.join("NOTICE.md").write(<<~NOTICE)
          # Imagens das cartas

          Copiadas de `#{SOURCE}` (static.krcg.org) em #{Date.current.iso8601} pela tarefa
          `bin/rails catalog:card_images`: #{@dir.glob("*.jpg").size} arquivos.

          Material de Vampire: The Eternal Struggle usado sob o acordo Dark Pack da Paradox Interactive:
          https://www.paradoxinteractive.com/games/world-of-darkness/community/dark-pack-agreement

          Portions of the materials are the copyrights and trademarks of Paradox Interactive AB, and are
          used with permission. All rights reserved.
        NOTICE
      end
  end
end
