module Components
  # Link tabs: navigation between views of a page, not a tablist (no role=tab). The current
  # one carries active and aria-current="page". items: [[text, href, current], ...]
  class NavTabsComponent < ApplicationComponent
    STYLES = { tabs: "nav-tabs", pills: "nav-pills" }.freeze

    def initialize(items, label:, style: :tabs)
      @items = items
      @label = label
      @style = option!(style, STYLES.keys)
    end
  end
end
