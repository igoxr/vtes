class Format
  # Loads the versioned ruleset files into the database. A new version becomes
  # current; the previous ones are kept. Returns the formats whose current
  # ruleset changed.
  class RulesetLoader
    DIRECTORY = "db/rulesets".freeze
    LIMITS = %w[effective_on source_url crypt_min library_min library_max crypt_group_span].freeze

    # A published version was edited in its file; nothing is written (FMT-15).
    class VersionChanged < StandardError; end

    # `reclassify: false` for the migration that creates the tables, when there
    # is nothing to judge decks by yet.
    def self.call(directory = Rails.root.join(DIRECTORY), reclassify: true)
      new(directory, reclassify:).call
    end

    def initialize(directory, reclassify:)
      @reclassify = reclassify
      @files = Dir[File.join(directory, "*.yml")].sort
    end

    def call
      Format.transaction do
        changed = @files.filter_map { load_file(YAML.safe_load_file(_1, permitted_classes: [ Date ])) }
        reclassify(changed) if @reclassify && changed.any? && Banlist.current
        changed
      end
    end

    private
      # The default format also judges the decks that chose none (FMT-11).
      def reclassify(formats)
        ids = formats.map(&:id)
        ids << nil if formats.any?(&:default_format)
        timed_out = Deck::Reclassification.call(Deck.where(format_id: ids))
        Rails.logger.warn("rulesets: signals timed out, decks keep their strategy: #{timed_out.join(", ")}") if timed_out.any?
      end

      def load_file(data)
        format = Format.find_or_initialize_by(slug: data.fetch("slug"))
        format.update!(name: data.fetch("name"), default_format: data.fetch("default", false))
        previous = format.current_ruleset&.id

        data.fetch("versions").each { load_version(format, _1) }
        newest = format.rulesets.order(:version).last
        return if newest.id == previous

        format.rulesets.where(current: true).update_all(current: false)
        newest.update!(current: true)
        format.reload
      end

      def load_version(format, entry)
        stored = format.rulesets.find_by(version: entry.fetch("version"))
        return format.rulesets.create!(entry.slice(*LIMITS).merge(version: entry.fetch("version"))) unless stored

        declared = format.rulesets.new(entry.slice(*LIMITS))
        return if LIMITS.all? { stored.public_send(_1) == declared.public_send(_1) }

        raise VersionChanged, "#{format.slug} v#{stored.version}: publish a new version instead of editing it"
      end
  end
end
