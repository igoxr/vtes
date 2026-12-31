module Assistant
  # An attached text cut into excerpts, and the ones that fit what the model
  # reads. Nothing is stored: the same content always cuts the same way.
  module Excerpts
    MAX_CHARS = 600

    Excerpt = Data.define(:index, :first_line, :last_line, :text) do
      def id = "A#{index}"
    end

    # Whole lines together up to the limit; a longer line is sliced (ATT-11).
    def self.split(content)
      pieces = content.lines(chomp: true).each_with_index.flat_map do |line, number|
        line.empty? ? [ [ number + 1, line ] ] : line.scan(/.{1,#{MAX_CHARS}}/m).map { [ number + 1, _1 ] }
      end
      groups = pieces.each_with_object([]) do |piece, list|
        group = list.last
        next list << [ piece ] unless group && group.sum { _1.last.length + 1 } + piece.last.length <= MAX_CHARS

        group << piece
      end
      groups.map.with_index(1) do |group, index|
        Excerpt.new(index:, first_line: group.first.first, last_line: group.last.first, text: group.map(&:last).join("\n"))
      end
    end

    # What one takes in the data block: "[A12] " + text + the blank line.
    def self.cost(excerpt) = excerpt.id.length + excerpt.text.length + 5

    # The first and the last always, then others while they fit, in line order
    # (ATT-13). Nil when not even the two ends fit.
    def self.pick(excerpts, queries, room:)
      ends = [ excerpts.first, excerpts.last ].uniq
      used = ends.sum { cost(_1) }
      return if used > room

      others = (excerpts - ends).select do |excerpt|
        next false if used + cost(excerpt) > room

        used += cost(excerpt)
      end
      (ends + others).sort_by(&:index)
    end
  end
end
