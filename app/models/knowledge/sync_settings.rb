require "fugit"

module Knowledge
  # The routine's parameters, from the environment (ING-28). Read like Settings,
  # and apart from it: these say nothing about the index itself.
  class SyncSettings < Settings
    DEFAULT_DIR = "resources/knowledge".freeze
    DEFAULT_SCHEDULE = "every hour at minute 30".freeze

    Values = Data.define(:sources_dir, :max_file_bytes, :budget_minutes, :schedule) do
      def sources_path = Rails.root.join(sources_dir)
    end

    def self.current = from_env(ENV)

    def self.from_env(env, logger: Rails.logger)
      Values.new(sources_dir: env["KNOWLEDGE_SOURCES_DIR"].presence || DEFAULT_DIR,
                 max_file_bytes: integer(env, "KNOWLEDGE_SYNC_MAX_FILE_BYTES", 5_242_880, logger),
                 budget_minutes: integer(env, "KNOWLEDGE_SYNC_BUDGET_MINUTES", 50, logger),
                 schedule: schedule(env, logger))
    end

    # A schedule Solid Queue cannot read would keep it from starting.
    def self.schedule(env, logger)
      text = env["KNOWLEDGE_SYNC_SCHEDULE"]
      return DEFAULT_SCHEDULE if text.blank?
      return text if cron?(text)

      logger.warn("KNOWLEDGE_SYNC_SCHEDULE: #{text.inspect} não é um agendamento; usando #{DEFAULT_SCHEDULE}")
      DEFAULT_SCHEDULE
    end
    # Read as Solid Queue reads it: several crons in one text are refused too.
    def self.cron?(text)
      Fugit.parse(text, multi: :fail).instance_of?(Fugit::Cron)
    rescue ArgumentError
      false
    end
    private_class_method :schedule, :cron?
  end
end
