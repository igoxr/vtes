module Knowledge
  # An official document, from a local file to the index (KNW-01, KNW-08).
  class Ingestion
    DOCUMENTS = {
      "rulebook" => "Rulebook", "tournament_rules" => "Tournament Rules", "judges_guide" => "Judges' Guide"
    }.freeze

    SEPARATOR = /\A\|[\s:|-]*-[\s:|-]*\z/

    Refused = Class.new(StandardError) do
      attr_reader :problem

      def initialize(problem)
        @problem = problem
        super(problem.to_s)
      end
    end

    def self.scope(document_key) = Chunk.where(kind: "document", document_key:)

    # Records the run, keeps the file's text and enqueues the job. A refused file
    # leaves a failed run and nothing else (KNW-11, KNW-16).
    def self.submit(document_key, path)
      raise ArgumentError, "documento desconhecido: #{document_key}" unless DOCUMENTS.key?(document_key)

      ImportRun.fail_stale!
      run = ImportRun.create!(source: Source.fetch("vekn_#{document_key}"), trigger: "cli", status: "queued",
                              file_hash: ImportRun.digest(path.to_s), submitted_at: Time.current)
      begin
        content = read(path)
        new(document_key).check(content)
        Submission.claim!(import_run: run, document_key:, content:)
      rescue Refused => error
        run.fail!(error.problem)
        return run
      rescue Submission::Busy
        run.fail!(:knowledge_in_progress)
        return run
      end
      Knowledge.enqueue(IngestJob, run)
      run.reload
    end

    def self.read(path)
      raise Refused, :knowledge_file_unreadable unless File.file?(path.to_s) && File.readable?(path.to_s)

      content = File.binread(path).force_encoding(Encoding::UTF_8)
      raise Refused, :knowledge_file_unreadable unless content.valid_encoding? && !content.include?("\0")

      content
    end

    # +entry+ is the file's manifest entry; the rake of an official document has none.
    def initialize(document_key, entry: nil, settings: Knowledge::Settings.current)
      @document_key = document_key
      @entry = entry
      @settings = settings
    end

    # The row of +sources+ the chunks point to.
    def source
      return Source.community(@entry) if @entry && !@entry.official?

      Source.fetch("vekn_#{@document_key}")
    end

    # The parsed document, or Refused when publishing it would lose the index (KNW-11).
    def check(content)
      parsed = parser.call(content)
      raise Refused, :knowledge_no_sections if parsed.sections.empty?

      # By reference without the part: two sections may carry the same titles.
      published = self.class.scope(@document_key).current.pluck(:reference)
                      .map { _1.sub(/\A([^:]+:[^:]+):\d+\z/, "\\1") }.uniq.size
      if parsed.sections.size < published * @settings.min_section_ratio
        raise Refused, :knowledge_truncated
      end

      parsed
    end

    def items(content, collected_at: Time.current)
      parsed = check(content)
      source = self.source
      taken = Set.new
      parsed.sections.flat_map do |section|
        base = slug = section.path.map(&:parameterize).join("/")
        number = 1
        # A heading may itself be "Foo 2", so try until the slug is free.
        slug = "#{base}-#{number += 1}" until taken.add?(slug)
        parts = split(section)
        parts.each_with_index.map do |(text, page), index|
          Item.new(kind: "document", reference: [ @document_key, slug, (index + 1 if parts.many?) ].compact.join(":"),
                   source_id: source.id, document_key: @document_key, title: section.title,
                   section: section.path.join(" > "), document_version: parsed.version, collected_at:, content: text,
                   language: @entry&.language || "en", metadata: metadata(source, page))
        end
      end
    end

    private
      def parser = @entry && File.extname(@entry.path) == ".md" ? MarkdownParser : DocumentParser

      def metadata(source, page)
        base = { "document" => DOCUMENTS[@document_key] || @entry.title, "url" => @entry&.url.presence || source.url }
        return base unless @entry

        base.merge({ "author" => @entry.author, "year" => @entry.year, "category" => @entry.category,
                     "authority" => @entry.authority, "note" => @entry.note, "page" => page }.compact)
      end

      # Whole paragraphs, up to the limit; a paragraph longer than it is cut.
      # Returns [ text, page of its first line ].
      def split(section)
        limit = @settings.chunk_max_chars
        pages = section.respond_to?(:pages) ? section.pages : []
        units(section.text.lines(chomp: true)).each_with_object([]) do |(text, number, header), parts|
          text.scan(/.{1,#{limit}}/m).each do |piece|
            last = parts.last&.first
            if last && (last == header || last.size + piece.size + 1 <= limit)
              last << "\n" << piece
            else
              parts << [ header ? "#{header}\n#{piece}" : piece.dup, pages[number] ]
            end
          end
        end
      end

      # [ text, line number, header of the table it is a row of ]: a table's header
      # and separator are one unit, which each later part repeats (ING-07).
      def units(lines)
        header = nil
        result = []
        number = 0
        while number < lines.size
          line = lines[number]
          if row?(line) && lines[number + 1]&.match?(SEPARATOR)
            header = "#{line}\n#{lines[number + 1]}"
            result << [ header, number, nil ]
            number += 2
          else
            header = nil unless row?(line)
            result << [ line, number, header ]
            number += 1
          end
        end
        result
      end

      def row?(line) = line.start_with?("|")
  end
end
