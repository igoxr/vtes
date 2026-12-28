class Deck
  # Parses and classifies a deck text without writing anything (DECK-13..15,
  # DECK-17). A structural problem rejects the whole text; otherwise every card
  # line comes back with its physical line number, section, resolved card or
  # errors. Lines of the same card are consolidated into one quantity.
  #
  # Grammar: blank lines are ignored; `Crypt...` / `Library...` start a section
  # (a number in parentheses after the word is the declared total); lines before
  # the first section are metadata; inside a section a card line is
  # `<quantity>x <name>` (the `x` is mandatory), crypt names stop at a tab or two
  # spaces (TWDA columns), and library sub-headers like `Master (19; 2 trifle)`
  # are skipped, as are separator lines made only of hyphens (`-----`, two or
  # more, spaces allowed between runs). On a card line, whitespace followed by
  # `--` starts a comment, which is dropped (USA-43). Anything else in a section
  # is a line error.
  class TextImport
    MAX_BYTES = 64.kilobytes
    MAX_LINES = 2_000
    SECTIONS = %w[crypt library].freeze
    HEADER = /\A(crypt|library)\b/i
    DECLARED_TOTAL = /\A(?:crypt|library)\s*:?\s*\(\s*(\d+)/i
    CARD_LINE = /\A(\d+)\s*x\s+(.+)\z/i
    CARD_LIKE = /\A\d+\s*x\s/i
    SUB_HEADER = /\A\D.*\(\d[^)]*\)\z/
    SEPARATOR = /\A-{2,}(?:\s+-{2,})*\z/
    CRYPT_COLUMNS = /\t| {2,}/
    INLINE_COMMENT = /\s+--.*\z/
    LINE_BREAK = /\r\n|\r|\n/
    BOM = "﻿".freeze

    Result = Data.define(:errors, :warnings, :lines) do
      def success? = errors.empty?

      # Every line resolved to a card without error: the text may be applied.
      def applicable? = success? && lines.all?(&:resolved?)

      def error_messages = errors.map { TextImport.message(_1) }

      # { card_id => quantity } over the resolved lines, consolidated.
      def quantities = preview_lines.to_h { [ _1.card.id, _1.quantity ] }

      # What Deck::Legality judges: the resolved cards and the names that are in
      # no card of the catalog (FMT-04).
      def legality_lines
        preview_lines + lines.select { _1.errors.include?(:card_not_found) }
                             .map { MissingLine.new(name: _1.reference.try(:name) || _1.reference.to_s, quantity: _1.quantity.to_i) }
      end

      # One object per resolved card, with `card` and `quantity`, for Deck::Legality.
      def preview_lines
        lines.select(&:resolved?).group_by { _1.card.id }.values
             .map { |group| PreviewLine.new(card: group.first.card, quantity: group.sum(&:quantity)) }
      end
    end

    Line = Data.define(:number, :section, :text, :quantity, :reference, :card, :candidates, :errors) do
      def resolved? = card.present? && errors.empty?
      def ambiguous? = candidates.any?
      def error_messages = errors.map { TextImport.message(_1) }
    end

    PreviewLine = Data.define(:card, :quantity)
    MissingLine = Data.define(:name, :quantity) do
      def card = nil
    end

    Warning = Data.define(:key, :section, :declared, :counted) do
      def message
        I18n.t("deck_imports.warnings.#{key}", section: I18n.t("deck_imports.sections.#{section}"), declared:, counted:)
      end
    end

    # `resolutions` maps a line number to the chosen card id of an ambiguous
    # line; a choice that is not one of that line's candidates is ignored.
    def self.call(text, resolutions: {})
      text = text.to_s.dup.force_encoding(Encoding::UTF_8)
      return failure(:text_too_large) if text.bytesize > MAX_BYTES
      return failure(:text_invalid) unless text.valid_encoding? && !text.include?("\0")

      text = text.delete_prefix(BOM)
      return failure(:text_blank) if text.strip.empty?

      rows = text.split(LINE_BREAK, -1)
      rows.pop if rows.last == ""
      return failure(:too_many_lines) if rows.size > MAX_LINES

      new(rows, resolutions).result
    end

    def self.failure(key)
      Result.new(errors: [ key ], warnings: [], lines: [])
    end
    private_class_method :failure

    def self.message(key)
      I18n.t("deck_imports.errors.#{key}", max_kib: MAX_BYTES / 1.kilobyte, max_lines: MAX_LINES, max: DeckCard::QUANTITY_RANGE.max)
    end

    def initialize(rows, resolutions)
      @rows = rows
      @resolutions = resolutions.to_h.to_h do |line, card_id|
        [ Integer(line.to_s, 10, exception: false), Integer(card_id.to_s, 10, exception: false) ]
      end
    end

    def result
      errors, drafts, declared = parse
      return Result.new(errors:, warnings: [], lines: []) if errors.any?

      resolve(drafts)
      reject_exceeded_totals(drafts)
      Result.new(errors: [], warnings: mismatches(drafts, declared), lines: drafts.map { Line.new(**_1) })
    end

    private

    def parse
      errors = []
      drafts = []
      declared = {}
      section = nil

      @rows.each.with_index(1) do |row, number|
        text = row.strip
        next if text.empty? || SEPARATOR.match?(text)

        if (header = HEADER.match(text))
          section = header[1].downcase
          declared[section] = DECLARED_TOTAL.match(text)&.[](1)&.to_i
        elsif section.nil?
          errors << :card_outside_section if CARD_LIKE.match?(text)
        elsif !SUB_HEADER.match?(text)
          drafts << draft(number, section, text)
        end
      end

      errors << :section_missing unless SECTIONS.all? { declared.key?(_1) }
      [ errors.uniq, drafts, declared ]
    end

    def draft(number, section, text)
      draft = { number:, section:, text:, quantity: nil, reference: nil, card: nil, candidates: [], errors: [] }
      match = CARD_LINE.match(text)
      return draft.merge(errors: [ :line_unparseable ]) unless match

      quantity = match[1].to_i
      body = match[2].sub(INLINE_COMMENT, "")
      name = section == "crypt" ? body.split(CRYPT_COLUMNS, 2).first : body
      draft[:errors] << :quantity_invalid unless DeckCard::QUANTITY_RANGE.cover?(quantity)
      draft.merge(quantity:, reference: Catalog::CardReference.parse(section, name))
    end

    def resolve(drafts)
      resolved = Catalog::CardReference.resolve(drafts.filter_map { _1[:reference] })

      drafts.each do |draft|
        next unless draft[:reference]

        case (outcome = resolved.fetch(draft[:reference]))
        when :not_found then draft[:errors] << :card_not_found
        when Array
          draft[:candidates] = outcome
          draft[:card] = outcome.find { _1.id == @resolutions[draft[:number]] }
          draft[:errors] << :card_ambiguous unless draft[:card]
        else draft[:card] = outcome
        end
      end
    end

    # The deck keeps one line per card (DECK-17); past the line maximum, every
    # line of that card is rejected.
    def reject_exceeded_totals(drafts)
      drafts.select { _1[:card] && _1[:errors].empty? }.group_by { _1[:card].id }.each_value do |group|
        next if group.sum { _1[:quantity] } <= DeckCard::QUANTITY_RANGE.max

        group.each { _1[:errors] << :quantity_total_exceeded }
      end
    end

    # A declared section total is informative: the parsed lines win.
    def mismatches(drafts, declared)
      declared.filter_map do |section, total|
        next if total.nil?

        counted = drafts.select { _1[:section] == section && DeckCard::QUANTITY_RANGE.cover?(_1[:quantity].to_i) }.sum { _1[:quantity] }
        Warning.new(key: :declared_total_mismatch, section:, declared: total, counted:) unless counted == total
      end
    end
  end
end
