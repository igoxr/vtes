module Ai
  module Chat
    # Scripted answers for tests: no network (AST-58).
    class Fake
      class << self
        def reset!
          @script = []
          @calls = []
          @validations = []
          @refusal = nil
        end

        # Each call takes the next item: a Hash or String answer, an Exception to raise, or a lambda.
        def script(*items) = (@script ||= []).concat(items)

        def calls = @calls ||= []
        def validations = @validations ||= []
        attr_accessor :refusal
        def next_item = (@script ||= []).shift
      end

      def initialize(choice)
        @choice = choice
      end

      def validate!
        self.class.validations << @choice
        raise self.class.refusal if self.class.refusal

        true
      end

      def complete(system:, user:, schema:, max_tokens:, timeout:)
        self.class.calls << { system:, user:, schema:, max_tokens:, timeout:, choice: @choice }
        item = self.class.next_item || default(schema)
        item = item.call if item.respond_to?(:call)
        raise item if item.is_a?(Exception)

        Response.new(text: item.is_a?(String) ? item : item.to_json, input_tokens: 10, output_tokens: 5)
      end

      private
        def default(schema)
          return { intent: "general_strategy", query: "deck" } if schema[:properties].key?(:intent)

          { parts: [], conflicts: [], quotes: [], cards: [], changes: [] }
        end
    end
  end
end
