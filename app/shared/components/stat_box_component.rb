module Components
  # A box of numbers (LAY-92, LAY-94): the tile with the icon, the title and the badges in the header, and the
  # content below it. The total of a section goes in a badge, not in brackets after the title. `aside` is a
  # muted note at the end of the header. A badge's `value` is text, or the capacity seal when `seal` is set.
  class StatBoxComponent < ApplicationComponent
    Badge = Data.define(:label, :value, :accent, :seal) do
      def initialize(label:, value:, accent: false, seal: false) = super
    end

    attr_reader :id, :title, :icon, :badges, :aside

    def initialize(id:, title:, icon:, badges: [], aside: nil)
      @id = id
      @title = title
      @icon = icon
      @badges = badges
      @aside = aside
    end
  end
end
