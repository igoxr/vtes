module Knowledge
  # Reads a markdown guide into the sections its headings name (ING-06). Each line
  # keeps the page of the last <!-- p. N --> marker before it.
  class MarkdownParser
    Section = Data.define(:path, :title, :text, :pages)

    PAGE = /<!--\s*p\.\s*(\d+)\s*-->/
    COMMENT = /<!--(?!\s*p\.\s*\d+\s*-->).*?-->/m
    TAG = %r{</?(?:details|summary|br|p|div|span|sub|sup|b|i|em|strong|a|table|tr|td|th|ul|ol|li|img|kbd|u)\b[^>]*>}i
    HEADING = /\A(\#{1,6})\s+(.*?)(?:\s+#+)?\s*\z/
    PREAMBLE = "Introdução".freeze

    LINK_ONLY = /\A\s*(?:[-*+]|\d+\.)?\s*\[[^\]]+\]\(#[^)]*\)\s*\z/

    def self.call(text) = new.call(text)

    def call(text)
      @sections = []
      @stack = [] # [ level, title ]
      @lines = []
      page = nil

      text.delete_prefix("\uFEFF").gsub(COMMENT, "").each_line(chomp: true) do |line|
        page = line.scan(PAGE).last.first.to_i if line.match?(PAGE)
        line = line.gsub(PAGE, "").gsub(TAG, "").rstrip
        next if line.blank? || line == "---"

        if (heading = HEADING.match(line))
          open(heading[1].size, heading[2])
        else
          @lines << [ line, page ]
        end
      end
      close

      DocumentParser::Result.new(version: nil, sections: @sections)
    end

    private
      def open(level, title)
        close
        @stack.pop while @stack.any? && @stack.last.first >= level
        @stack << [ level, title ]
      end

      def close
        if @lines.any? { !_1.first.match?(LINK_ONLY) }
          path = @stack.map(&:last).presence || [ PREAMBLE ]
          @sections << Section.new(path:, title: path.last, text: @lines.map(&:first).join("\n"), pages: @lines.map(&:last))
        end
        @lines = []
      end
  end
end
