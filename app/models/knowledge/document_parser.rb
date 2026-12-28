module Knowledge
  # Reads the text of an official document saved from vekn.net into sections
  # (KNW-01). The numbering gives the hierarchy, because the heading levels of the
  # Rulebook do not; an unnumbered heading belongs to the last numbered one.
  class DocumentParser
    Section = Data.define(:path, :title, :text)
    Result = Data.define(:version, :sections)

    CONTAINERS = '[itemprop="blogPost"], div.category-desc, div.item-page, [itemprop="articleBody"]'.freeze
    HEADINGS = %w[h1 h2 h3 h4].freeze
    BLOCKS = %w[p li tr div br ul ol table h5 h6 blockquote].freeze
    SKIPPED = %w[script style noscript].freeze
    NUMBER = /\A(\d+(?:\.\d+)*)\.?\s/
    VERSIONS = [
      /Version \d+(?:\.\d+)*, [A-Z][a-z]+ \d{4}/,
      /Version updated \d{1,2}(?:st|nd|rd|th)? [A-Z][a-z]+ \d{4}/,
      /Effective [A-Z][a-z]+ \d{1,2}, \d{4}/
    ].freeze

    def self.call(html) = new.call(html)

    def call(html)
      document = Nokogiri::HTML5(html, max_attributes: 2000, max_tree_depth: 2000)
      containers = document.css(CONTAINERS).to_a
      containers.reject! { |node| node.ancestors.any? { containers.include?(_1) } }

      @sections = []
      @stack = [] # [ level, title ]
      @numbered_level = 0
      containers.each { walk(_1) }
      close

      version = VERSIONS.lazy.filter_map { document.text.squish[_1] }.first
      Result.new(version:, sections: @sections)
    end

    private
      def walk(node)
        if node.text?
          @buffer << node.text if @buffer
        elsif HEADINGS.include?(node.name)
          open(node.text.squish)
        elsif node.element? && !SKIPPED.include?(node.name)
          node.children.each { walk(_1) }
          @buffer << "\n" if @buffer && BLOCKS.include?(node.name)
        end
      end

      def open(title)
        return if title.empty?

        close
        number = title[NUMBER, 1]
        level = number ? number.split(".").size : @numbered_level + 1
        @numbered_level = level if number
        @stack.pop while @stack.any? && @stack.last.first >= level
        @stack << [ level, title ]
        @buffer = +""
      end

      def close
        return unless @buffer

        text = @buffer.lines.map(&:squish).reject(&:empty?).join("\n")
        @sections << Section.new(path: @stack.map(&:last), title: @stack.last.last, text:) if text.present?
        @buffer = nil
      end
  end
end
