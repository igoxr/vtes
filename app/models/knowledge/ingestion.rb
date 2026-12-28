module Knowledge
  # An official document, from a local file to the index (KNW-01, KNW-08).
  class Ingestion
    DOCUMENTS = {
      "rulebook" => "Rulebook", "tournament_rules" => "Tournament Rules", "judges_guide" => "Judges' Guide"
    }.freeze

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
    private_class_method :read

    def initialize(document_key, settings: Knowledge::Settings.current)
      @document_key = document_key
      @settings = settings
    end

    # The parsed document, or Refused when publishing it would lose the index (KNW-11).
    def check(content)
      parsed = DocumentParser.call(content)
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
      source = Source.fetch("vekn_#{@document_key}")
      taken = Set.new
      parsed.sections.flat_map do |section|
        base = slug = section.path.map(&:parameterize).join("/")
        number = 1
        # A heading may itself be "Foo 2", so try until the slug is free.
        slug = "#{base}-#{number += 1}" until taken.add?(slug)
        parts = split(section.text)
        parts.each_with_index.map do |text, index|
          Item.new(kind: "document", reference: [ @document_key, slug, (index + 1 if parts.many?) ].compact.join(":"),
                   source_id: source.id, document_key: @document_key, title: section.title,
                   section: section.path.join(" > "), document_version: parsed.version, collected_at:, content: text,
                   metadata: { "document" => DOCUMENTS.fetch(@document_key), "url" => source.url })
        end
      end
    end

    private
      # Whole paragraphs, up to the limit; a paragraph longer than it is cut.
      def split(text)
        limit = @settings.chunk_max_chars
        text.lines(chomp: true).flat_map { _1.scan(/.{1,#{limit}}/m) }.each_with_object([]) do |line, parts|
          if parts.any? && parts.last.size + line.size + 1 <= limit
            parts.last << "\n" << line
          else
            parts << line.dup
          end
        end
      end
  end
end
