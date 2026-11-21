module Catalog
  # Reads the required entries of the official VEKN ZIP into memory, by exact
  # name, without extracting anything to disk (design R1).
  class Archive
    REQUIRED_ENTRIES = %w[vtescrypt.csv vteslib.csv vteslibmeta.csv vtessets.csv].freeze
    MAX_ENTRY_BYTES = 10 * 1024 * 1024
    MAX_TOTAL_BYTES = 25 * 1024 * 1024

    Contents = Data.define(:entries, :errors, :warnings) do
      def success? = errors.empty?
    end

    def self.read(path)
      new(path).read
    end

    def initialize(path)
      @path = path.to_s
    end

    def read
      unless File.file?(@path)
        return Contents.new(entries: {}, errors: [ ImportError.new(key: :file_not_found, file: @path) ], warnings: [])
      end

      entries = {}
      errors = []
      warnings = []

      Zip::File.open(@path) do |zip|
        (zip.entries.map(&:name) - REQUIRED_ENTRIES).each do |name|
          warnings << ImportError.new(key: :extra_entry, file: name)
        end

        total = 0
        REQUIRED_ENTRIES.each do |name|
          entry = zip.find_entry(name)
          unless entry
            errors << ImportError.new(key: :missing_entry, file: name)
            next
          end

          # The declared size is not trusted: read at most one byte past the cap.
          bytes = entry.get_input_stream { |io| io.read(MAX_ENTRY_BYTES + 1) }.to_s
          if bytes.bytesize > MAX_ENTRY_BYTES
            errors << ImportError.new(key: :entry_too_large, file: name)
            next
          end

          total += bytes.bytesize
          if total > MAX_TOTAL_BYTES
            errors << ImportError.new(key: :archive_too_large)
            break
          end

          entries[name] = bytes
        end
      end

      Contents.new(entries: errors.empty? ? entries : {}, errors:, warnings:)
    rescue Zip::Error
      Contents.new(entries: {}, errors: [ ImportError.new(key: :not_a_zip, file: @path) ], warnings: [])
    end
  end
end
