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

    STOPWORDS = %w[que com para por uma uns das dos nas nos mas foi sao como mais nao meu seu
                   the and was for that this with you are].freeze

    def self.words(text) = I18n.transliterate(text.to_s.downcase).scan(/[a-z0-9]{3,}/) - STOPWORDS

    # Best match first, by rare words said often. Ties, no match included, come
    # middle first, then quarters, so what fills the room is spread (ATT-12, ATT-14).
    def self.rank(excerpts, queries)
      bags = excerpts.map { words(_1.text).tally }
      weights = words(queries.join(" ")).uniq.to_h do |term|
        [ term, Math.log(1 + excerpts.size.fdiv(1 + bags.count { _1.key?(term) })) ]
      end
      bits = excerpts.size.bit_length
      excerpts.each_with_index.sort_by do |_, position|
        score = weights.sum { |term, weight| (count = bags[position].fetch(term, 0)) / (count + 1.2) * weight }
        [ -score, position.to_s(2).rjust(bits, "0").reverse.to_i(2) ]
      end.map(&:first)
    end

    # The excerpts an answer recorded, with their text read from the file. When
    # today's cut no longer matches, the recorded lines are what is shown (ATT-33).
    def self.shown(content, sent)
      cut = split(content).index_by(&:id)
      lines = content.lines(chomp: true)
      sent.map do |entry|
        excerpt = cut[entry["id"]]
        first, last = entry["lines"]
        same = excerpt && excerpt.first_line == first && excerpt.last_line == last
        entry.merge("text" => same ? excerpt.text : lines[(first - 1)..(last - 1)].to_a.join("\n"))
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

      others = (rank(excerpts, queries) - ends).select do |excerpt|
        next false if used + cost(excerpt) > room

        used += cost(excerpt)
      end
      (ends + others).sort_by(&:index)
    end
  end
end
