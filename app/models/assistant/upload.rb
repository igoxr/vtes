module Assistant
  # Turns what arrived in the attachment field into text to keep.
  class Upload
    Result = Data.define(:filename, :content, :byte_size, :error)

    def self.read(param)
      # Rack percent-decodes multipart names, so they may carry NUL or bad bytes.
      name = File.basename(param.original_filename.to_s.dup.force_encoding(Encoding::UTF_8).scrub("?").gsub(/[[:cntrl:]]/, ""))
      text = param.read.to_s.force_encoding(Encoding::UTF_8).delete_prefix("\uFEFF").gsub(/\r\n?/, "\n")

      Result.new(filename: name.first(255), content: text, byte_size: param.size, error: nil)
    end
  end
end
