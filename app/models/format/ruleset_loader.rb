class Format
  # Loads the versioned ruleset files into the database. A new version becomes
  # current; the previous ones are kept. Returns the formats whose current
  # ruleset changed.
  class RulesetLoader
    DIRECTORY = "db/rulesets".freeze
    LIMITS = %w[effective_on source_url crypt_min library_min library_max crypt_group_span].freeze

    def self.call(directory = Rails.root.join(DIRECTORY))
      new(directory).call
    end

    def initialize(directory)
      @files = Dir[File.join(directory, "*.yml")].sort
    end

    def call
      Format.transaction { @files.filter_map { load_file(YAML.safe_load_file(_1, permitted_classes: [ Date ])) } }
    end

    private
      def load_file(data)
        format = Format.find_or_initialize_by(slug: data.fetch("slug"))
        format.update!(name: data.fetch("name"), default_format: data.fetch("default", false))
        previous = format.current_ruleset&.id

        data.fetch("versions").each do |entry|
          format.rulesets.create_with(entry.slice(*LIMITS)).find_or_create_by!(version: entry.fetch("version"))
        end
        newest = format.rulesets.order(:version).last
        return if newest.id == previous

        format.rulesets.where(current: true).update_all(current: false)
        newest.update!(current: true)
        format.reload
      end
  end
end
