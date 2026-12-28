module Knowledge
  # What the status page lists: each file of the folder and each kind of the
  # database, with where it stands (ING-29). It reads and creates nothing.
  class Status
    Row = Data.define(:name, :state, :chunks, :message, :warning) do
      def initialize(name:, state:, chunks: 0, message: nil, warning: false) = super
    end

    attr_reader :dir

    def initialize(sync_settings: SyncSettings.current)
      @sync_settings = sync_settings
      @dir = sync_settings.sources_path
      @manifest = Manifest.load(dir)
    end

    def manifest? = @manifest.present?

    def rows = entry_rows + refused_rows + unlisted_rows + orphan_rows + kind_rows

    private
      def chunks = Chunk.document.current

      def last_run(slug) = ImportRun.where(source: Source.where(slug:)).order(:id).last

      def entry_rows
        @manifest.entries.map do |entry|
          last = last_run(entry.official? ? "vekn_#{entry.id}" : "kb_#{entry.id}")
          Row.new(name: entry.title, state: entry_state(entry, last), chunks: chunks.where(document_key: entry.id).count,
                  message: last&.messages_text, warning: entry.url.blank?)
        end
      end

      # In the order of precedence: what the manifest says, what the folder holds,
      # what the last run did, what is still to do.
      def entry_state(entry, last)
        return :retired if entry.retired
        return :missing unless entry.file.file?
        return :failed if last&.failed?

        current = last&.succeeded? && last.file_hash == Routine.fingerprint(entry, @sync_settings)
        current && !Chunk.pending.where(document_key: entry.id).exists? ? :indexed : :pending
      end

      def refused_rows = @manifest.refused.map { |id, message| Row.new(name: id, state: :failed, message:) }

      def unlisted_rows = @manifest.unlisted.map { Row.new(name: _1, state: :unlisted) }

      # Published documents no entry names any more: they stay searchable.
      def orphan_rows
        named = @manifest.entries.map(&:id) + @manifest.refused.map(&:first)
        chunks.where.not(document_key: named).group(:document_key).count.sort.map do |key, count|
          Row.new(name: key, state: :missing, chunks: count)
        end
      end

      def kind_rows
        last = last_run("knowledge_index")
        origins = { "card" => Card.active.where.not(text: [ nil, "" ]), "ruling" => CardRuling.where(current: true),
                    "twda_deck" => Twda::Deck.all }
        origins.map do |kind, origin|
          count = Chunk.current.where(kind:).count
          Row.new(name: I18n.t("admin.knowledge.index.kinds.#{kind}"), state: kind_state(kind, count, origin, last),
                  chunks: count, message: last&.messages_text)
        end
      end

      def kind_state(kind, count, origin, last)
        return :failed if last&.failed?
        return :pending if Chunk.pending.where(kind:).exists? || (count.zero? && origin.exists?)

        :indexed
      end
  end
end
