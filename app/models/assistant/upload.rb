module Assistant
  # Turns what arrived in the attachment field into text to keep.
  class Upload
    Result = Data.define(:filename, :content, :byte_size, :error)

    MAX_BYTES = 307_200
    EXTENSIONS = %w[.txt .md].freeze
    # Control characters other than tab, line breaks and form feed: not text.
    BINARY = /[[:cntrl:]&&[^\t\n\r\f]]/

    def self.refuse(error) = Result.new(filename: nil, content: nil, byte_size: nil, error:)

    # The declared content type is never read: the browser says what it likes.
    def self.read(param)
      return refuse(:attachment_invalid) unless param.respond_to?(:original_filename) # only an upload has a name

      # Rack percent-decodes multipart names, so they may carry NUL or bad bytes.
      name = File.basename(param.original_filename.to_s.dup.force_encoding(Encoding::UTF_8).scrub("?").gsub(/[[:cntrl:]]/, ""))
      return refuse(:attachment_type) unless EXTENSIONS.include?(File.extname(name).downcase)
      return refuse(:attachment_too_big) if param.size > MAX_BYTES

      text = param.read.to_s.force_encoding(Encoding::UTF_8)
      return refuse(:attachment_unreadable) unless text.valid_encoding?

      text = text.delete_prefix("\uFEFF").gsub(/\r\n?/, "\n")
      return refuse(:attachment_unreadable) if text.match?(BINARY) || text.strip.empty?

      Result.new(filename: name.first(255), content: text, byte_size: param.size, error: nil)
    end
  end
end
