module Components
  # Previous and next links of a paged list; a nil URL omits its link.
  class PaginationComponent < ApplicationComponent
    def initialize(label:, previous_label:, next_label:, previous_url: nil, next_url: nil)
      @label = label
      @links = [ [ previous_label, previous_url ], [ next_label, next_url ] ].select(&:last)
    end
  end
end
