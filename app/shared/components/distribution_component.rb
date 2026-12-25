module Components
  # A distribution bar (LAY-83): a title, a segmented bar proportional to the copies of each row and, below it,
  # one line per row with its name, copies and percentage of the section, so no value depends on colour. A row
  # is not a control. The block replaces the legend: the type pills of a deck section's library fill it.
  class DistributionComponent < ApplicationComponent
    # `icon` is HTML (a KRCG svg or a clan glyph) or nil; `tone` the class that gives the row its colour;
    # `share` the percentage of the section, which the rows may sum past 100 (a card has several clans).
    Row = Data.define(:label, :copies, :share, :icon, :tone) do
      def initialize(label:, copies:, share: nil, icon: nil, tone: nil) = super
    end

    attr_reader :title, :rows, :bar_label, :empty, :heading, :note

    # `empty` is the text of a distribution without rows, which draws no bar; `note` a short text beside the title
    # (LAY-96), outside the heading, and nothing changes in the markup without it.
    def initialize(title:, rows:, bar_label:, empty: nil, heading: :h3, note: nil)
      @title = title
      @rows = rows
      @bar_label = bar_label
      @empty = empty
      @note = note
      @heading = option!(heading, %i[h2 h3 h4 h5])
    end

    def render? = rows.any? || empty.present?

    private
      # [x, width] of each segment on a 100-wide bar, by the copies of each row.
      def segments
        sum = rows.sum(&:copies).to_f
        rows.reduce([ [], 0 ]) do |(segments, x), row|
          width = (row.copies * 100 / sum).round(2)
          [ segments << [ x.round(2), width ], x + width ]
        end.first
      end
  end
end
