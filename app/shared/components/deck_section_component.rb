module Components
  # One list of a deck page, drawn by the deck detail of a precon or a TWDA deck and by the page of a
  # user's deck (LAY-58, D6 = B): title, description, summary cards, the type distribution with its
  # pills, the lines (in boxes when grouped) and the button that opens each card's preview. The
  # previews themselves belong to CardPreviewComponent; `previews` gives it the entries of this section.
  class DeckSectionComponent < ApplicationComponent
    # One list: its heading id and text, its lines and, above them, a description and summary
    # cards. `count` is the section's total before any filter: a section with cards stays when
    # the filter leaves it no line.
    # `groups` shows the lines in titled boxes; `distribution` shows the bar and the type pills.
    Section = Data.define(:id, :title, :lines, :kind, :count, :description, :summary, :groups, :distribution) do
      def initialize(id:, title:, lines:, kind: nil, count: nil, description: nil, summary: [], groups: nil, distribution: nil) = super
    end
    # One type's panel of the grouped library: its copies and its percentage of the library.
    Group = Data.define(:title, :copies, :share, :lines)
    # rows are [type, copies, percent]; `selected` is the type that narrows the list.
    Distribution = Data.define(:rows, :total, :selected)
    SummaryCard = Data.define(:title, :value, :detail)
    # One line: count and label; href when the card resolves; note for an unresolved line;
    # types (strings) and the source comment, when the source has them; `card` to show a
    # vampire's capacity, group, clans and disciplines (LAY-25); `preview` is the card the
    # line can open over the page (LAY-39). `code` is the expansion code of a precon line;
    # `quiet_types` keeps a single type for screen readers only, its icon chip standing for it;
    # `clan` shows the vampire's clans in the line. `actions` (HTML) takes the place of the count and
    # is drawn at the end of the line (LAY-103): the owner's controls of a deck line.
    # `retired` marks the card of a user's deck line (SRC-25); TWDA and precon lists leave it off.
    # `id` and `highlighted` let another part of a page point at the line (LY3-12).
    Line = Data.define(:count, :name, :href, :note, :types, :comment, :card, :preview, :code, :quiet_types, :clan, :actions, :retired, :id, :highlighted) do
      def initialize(count:, name:, href: nil, note: nil, types: [], comment: nil, card: nil, preview: nil, code: nil, quiet_types: false, clan: true, actions: nil, retired: false, id: nil, highlighted: false) = super
    end

    # Icon tile of each section heading.
    SECTION_ICONS = { "crypt" => :person, "library" => :copy }.freeze

    attr_reader :section

    # `preview_panel` is the id of the CardPreviewComponent panel the "Prévia" buttons control.
    def initialize(section:, preview_panel: "card-preview")
      @section = section
      @preview_panel = preview_panel
    end

    # One entry per line that can open a preview, in the order the lines are drawn.
    def previews
      previewable_lines.map do |line|
        CardPreviewComponent::Entry.new(id: preview_id(line), card: line.preview, types: line.types,
                                        footer_label: I18n.t("deck_detail.preview.copies"), footer_value: line.count)
      end
    end

    private
      def boxes(section) = section.groups || [ Group.new(title: nil, copies: nil, share: nil, lines: section.lines) ]

      def previewable_lines = boxes(section).flat_map(&:lines).select(&:preview)

      # The template of a line's preview, by position among the lines that have one.
      def preview_id(line)
        @preview_ids ||= {}.compare_by_identity.tap do |ids|
          previewable_lines.each_with_index { |item, index| ids[item] = "card-preview-template-#{section.id}-#{index}" }
        end
        @preview_ids.fetch(line)
      end

      def type_class(type) = "deck-type--#{type.to_s.parameterize.presence || "none"}"

      # "Cripta [12]" with the bracket highlighted; the text stays the same.
      def heading(title)
        name, bracket = title.split(/(?=\[)/, 2)
        safe_join([ name, (tag.span(bracket, class: "deck-bracket") if bracket) ].compact)
      end

      # The bar of the type distribution: one row per type, coloured as its pill.
      def distribution_rows(distribution)
        distribution.rows.map { |type, copies, share| DistributionComponent::Row.new(label: type, copies:, share:, tone: type_class(type)) }
      end
  end
end
