class Strategy
  # A deck's lines and the catalog facts of its resolved cards. `lines` are
  # `[card_id_or_nil, kind, count]`; a line is resolved when its card ID has a fact.
  class Evidence
    def initialize(lines:, facts:)
      @lines = lines
      @facts = facts
    end

    # Every library copy, unresolved ones included (STRAT-02).
    def library_total = library_lines.sum(&:last)

    # [fact, count] of each resolved library line.
    def resolved_library = library_lines.filter_map { |card_id, _, count| [ @facts[card_id], count ] if @facts[card_id] }

    private

    def library_lines = @lines.select { _2 == "library" }
  end
end
