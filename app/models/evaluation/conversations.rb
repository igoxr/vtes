module Evaluation
  # The golden set of conversations against the configured provider (AST-59,
  # AST-60). Nothing about it is stored in the database.
  class Conversations
    DEFAULT_PATH = Rails.root.join("db/knowledge/conversation_golden_set.yml")
    REPORT_PATH = Rails.root.join("storage/assistant_evaluation.json")
    # Higher is better for these; lower for the others.
    QUALITY = %w[intent_accuracy refusal_accuracy faithfulness citation_coverage].freeze

    Entry = Data.define(:id, :category, :question, :intent, :citation_required, :passages, :reply, :expect)
    Report = Data.define(:metrics, :failures, :worse)

    def self.load(path = DEFAULT_PATH)
      YAML.safe_load_file(path).map { Entry.new(passages: [], **_1.symbolize_keys) }
    end

    def initialize(entries = self.class.load, user: nil, report_path: REPORT_PATH)
      @entries = entries
      @user = user
      @report_path = Pathname(report_path)
    end

    def call
      results = @entries.map { [ _1, answer(_1) ] }
      answered = results.reject { _2.is_a?(Ai::Chat::Error) }
      metrics = measure(answered)
      worse = dropped(metrics)
      @report_path.write(JSON.pretty_generate(metrics)) if answered.any?

      Report.new(metrics:, failures: (results - answered).to_h { [ _1.id, _2.kind ] }, worse:)
    end

    private
      def answer(entry)
        user = @user || User.new
        settings = Assistant::Settings.current
        choice = Assistant::Provider.for(user, settings:)
        question = Assistant::Question.new(user:, conversation: Assistant::Conversation.new(user:), content: entry.question,
                                           started_at: Time.current, provider: choice.name, model: choice.model,
                                           credential_id: choice.credential_id)
        Assistant::Answerer.new(question, settings:).call
      rescue Ai::Chat::Error => error
        error
      end

      def measure(answered)
        parts = answered.flat_map { |_, record| record[:answer]["parts"] }
        citing = answered.select { |entry, _| entry.citation_required }
        {
          "intent_accuracy" => share(answered) { |entry, record| record[:intent] == entry.intent },
          "refusal_accuracy" => share(answered) { |entry, record| record[:answer]["refusal"] == entry.expect["refusal"] },
          # Of the statements shown, how many rest on a passage that was given.
          "faithfulness" => share(parts) { _1["sources"].any? },
          "citation_coverage" => share(citing) { |_, record| record[:answer]["citations"].any? },
          "p95_retrieval_ms" => p95(answered.map { _2[:retrieval_ms] }),
          "p95_generation_ms" => p95(answered.map { _2[:generation_ms] }),
          "input_tokens" => answered.sum { _2[:input_tokens] },
          "output_tokens" => answered.sum { _2[:output_tokens] },
          "estimated_cost" => answered.sum { _2[:estimated_cost].to_f }.round(6)
        }
      end

      def share(list, &block) = list.empty? ? nil : (list.count(&block).to_f / list.size).round(3)

      def p95(values) = values.sort[(values.size * 0.95).ceil - 1]

      def dropped(metrics)
        return [] unless @report_path.exist?

        previous = JSON.parse(@report_path.read)
        metrics.filter_map do |name, value|
          before = previous[name]
          next unless value && before

          name if QUALITY.include?(name) ? value < before : value > before
        end
      end
  end
end
