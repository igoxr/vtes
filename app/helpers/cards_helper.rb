module CardsHelper
  # Pairs a list of values or [label, value] options into [label, "value"].
  def filter_options(options)
    options.map { |option| option.is_a?(Array) ? [ option.first.to_s, option.last.to_s ] : [ option.to_s, option.to_s ] }
  end

  # A group of checkboxes named `key[]`, with the submitted values checked.
  def filter_checkboxes(key, options, selected)
    safe_join(filter_options(options).map do |label, value|
      tag.label(check_box_tag("#{key}[]", value, selected.include?(value), id: nil) + " #{label}")
    end, " ")
  end

  # A multiple select named `key[]`; `default` is selected when nothing was submitted.
  def filter_select(key, options, selected, default: nil)
    selected = Array(default) if selected.empty?
    select_tag "#{key}[]", options_for_select(filter_options(options), selected), multiple: true, id: nil
  end
end
