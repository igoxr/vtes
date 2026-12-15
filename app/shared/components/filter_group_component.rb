module Components
  # A labelled group of chips for the catalog: a fieldset card whose legend names the filter.
  class FilterGroupComponent < ApplicationComponent
    def initialize(label:, scroll: false)
      @label = label
      @scroll = scroll
    end
  end
end
