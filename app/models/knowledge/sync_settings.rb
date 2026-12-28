module Knowledge
  # The routine's parameters, from the environment (ING-28). Read like Settings,
  # and apart from it: these say nothing about the index itself.
  class SyncSettings < Settings
    DEFAULT_DIR = "resources/knowledge".freeze

    Values = Data.define(:sources_dir, :max_file_bytes, :budget_minutes) do
      def sources_path = Rails.root.join(sources_dir)
    end

    def self.current = from_env(ENV)

    def self.from_env(env, logger: Rails.logger)
      Values.new(sources_dir: env["KNOWLEDGE_SOURCES_DIR"].presence || DEFAULT_DIR,
                 max_file_bytes: integer(env, "KNOWLEDGE_SYNC_MAX_FILE_BYTES", 5_242_880, logger),
                 budget_minutes: integer(env, "KNOWLEDGE_SYNC_BUDGET_MINUTES", 50, logger))
    end
  end
end
