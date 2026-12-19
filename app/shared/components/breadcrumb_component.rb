module Components
  # The trail from the home to the page (LRF-22): a nav labelled "Trilha" holding a Bootstrap
  # .breadcrumb. "Início" (house icon, its name as visually hidden text) comes first and links
  # to the home; each ancestor [label, href] links when it has a page (href nil: text); the last
  # item is the current page, text with aria-current="page". No items (only the home, `/`): the
  # home is current, the house followed by a visible " / Início" whose slash is aria-hidden (TAI-27).
  class BreadcrumbComponent < ApplicationComponent
    def initialize(items: [])
      @ancestors = items[0...-1]
      @current = items.last&.first
    end

    private
      def home
        safe_join([ helpers.icon_house, tag.span(t("components.breadcrumb.home"), class: "visually-hidden") ])
      end
  end
end
