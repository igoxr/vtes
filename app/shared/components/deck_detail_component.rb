module Components
  # The detail of a deck list (TWDA deck or precon, LRF-14): header with title, badges and
  # search, a summary of [label, value] cards and the crypt and library sections in the TWDA
  # format ("Nx name", types as badges, the source comment). Slots: `admin` before the sections,
  # `footer` after them. Each page builds its own badges, rows and lines from what it already
  # loaded; nothing absent is shown (LRF-18). Values may be HTML.
  class DeckDetailComponent < ApplicationComponent
    # The section, its pieces and the line belong to the subcomponent that draws them; the names stay
    # here for the pages, helpers and previews that build them.
    Section = DeckSectionComponent::Section
    Group = DeckSectionComponent::Group
    Distribution = DeckSectionComponent::Distribution
    SummaryCard = DeckSectionComponent::SummaryCard
    Line = DeckSectionComponent::Line
    # One card of the page's summary: [label, value] rows and, optionally, an action below them.
    InfoCard = Data.define(:title, :rows, :action, :tone) do
      def initialize(title:, rows:, action: nil, tone: nil) = super(title:, rows: rows.select { _2.present? || _2 == false }, action:, tone:)
    end
    # The GET form of the header: where it goes, the text it was sent with and the page's modes
    # ([value, label]). Nothing is remembered between visits (Q18).
    Search = Data.define(:url, :q, :views, :view) do
      def initialize(url:, q:, views: [], view: nil) = super
    end

    renders_one :meta
    renders_one :admin
    renders_one :footer

    # `kicker` items are a text or a [text, style] pair; `subtitle_chip` frames the subtitle.
    def initialize(title:, kicker: nil, note: nil, subtitle: nil, badges: [], summary_cards: [], sections: [], search: nil, subtitle_chip: false)
      @title = title
      @kicker = Array(kicker).map { |item| Array(item) }.reject { _1.first.blank? }
      @subtitle_chip = subtitle_chip
      @note = note
      @subtitle = subtitle
      @badges = badges.select { _2.present? }
      @summary_cards = summary_cards.reject { _1.rows.empty? }
      @sections = sections.reject { _1.lines.empty? && _1.count.to_i.zero? }
      @search = search
    end
  end
end
