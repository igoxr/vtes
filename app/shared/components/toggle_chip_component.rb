module Components
  # One filter chip: a native checkbox (multiple) or radio (single) kept focusable and
  # submitting, followed by the label that looks like a button; the content is the label.
  class ToggleChipComponent < ApplicationComponent
    def initialize(name:, value:, id:, checked: false, multiple: true)
      @name = multiple ? "#{name}[]" : name
      @value = value
      @id = id
      @checked = checked
      @type = multiple ? "checkbox" : "radio"
    end
  end
end
