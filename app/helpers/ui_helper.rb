# shadcn/ui components in ERB (DSV-02, DSV-03): each helper renders its partial in
# app/views/components/ with the shadcn anatomy and data-slot names; the look comes
# from the ui-* classes of components.css. No React, Tailwind, Node or gem.
module UiHelper
  BUTTON_VARIANTS = %i[default secondary outline ghost destructive].freeze
  BUTTON_SIZES = %i[sm default lg].freeze
  BADGE_VARIANTS = %i[default secondary outline].freeze
  TONES = [ nil, :library, :crypt ].freeze
  TOGGLE_TYPES = %i[multiple single].freeze

  # A <button> (type="button" unless given), or a link styled as one when href is given.
  # Bootstrap Icons "list" (MIT, https://icons.getbootstrap.com/icons/list/), inlined and decorative.
  def icon_list
    tag.svg(class: "icon-list", xmlns: "http://www.w3.org/2000/svg", width: 20, height: 20, fill: "currentColor", viewBox: "0 0 16 16", aria: { hidden: true }, focusable: "false") do
      tag.path("fill-rule": "evenodd", d: "M2.5 12a.5.5 0 0 1 .5-.5h10a.5.5 0 0 1 0 1H3a.5.5 0 0 1-.5-.5m0-4a.5.5 0 0 1 .5-.5h10a.5.5 0 0 1 0 1H3a.5.5 0 0 1-.5-.5m0-4a.5.5 0 0 1 .5-.5h10a.5.5 0 0 1 0 1H3a.5.5 0 0 1-.5-.5")
    end
  end

  def ui_button(label = nil, href: nil, variant: :default, size: :default, **attributes, &block)
    render "components/button", content: block ? capture(&block) : label, href:, attributes: ui_button_attributes(variant:, size:, **attributes)
  end

  # The button look for controls the tests freeze as native markup (submit_tag, f.submit, button_to).
  # The default variant is the page's one primary action, so it also carries .button--primary (DSY-16).
  def ui_button_attributes(variant: :default, size: :default, **attributes)
    variant = ui_option(variant, BUTTON_VARIANTS)
    attributes = attributes.merge(class: [ ("button--primary" if variant == :default), attributes[:class] ].compact.presence)
    ui_attributes("button", attributes.compact, variant:, size: ui_option(size, BUTTON_SIZES))
  end

  # Card with an optional library or crypt tone; fill it with the ui_card_* slots.
  def ui_card(tone: nil, **attributes, &block)
    render "components/card", content: capture(&block), attributes: ui_attributes("card", attributes, tone: ui_option(tone, TONES))
  end

  def ui_card_header(**attributes, &block) = ui_slot(:div, "card-header", attributes, &block)
  def ui_card_title(text = nil, as: :h3, **attributes, &block) = ui_slot(as, "card-title", attributes, text, &block)
  def ui_card_description(text = nil, **attributes, &block) = ui_slot(:p, "card-description", attributes, text, &block)
  def ui_card_content(**attributes, &block) = ui_slot(:div, "card-content", attributes, &block)
  def ui_card_footer(**attributes, &block) = ui_slot(:div, "card-footer", attributes, &block)

  def ui_badge(text, variant: :default, tone: nil, **attributes)
    render "components/badge", text:, attributes: ui_attributes("badge", attributes, variant: ui_option(variant, BADGE_VARIANTS), tone: ui_option(tone, TONES))
  end

  # Labelled field; the description and the error are tied to the input by aria-describedby.
  def ui_input(name, value = nil, label:, type: :text, id: nil, description: nil, error: nil, **attributes)
    id ||= sanitize_to_id(name)
    ids = { description: ("#{id}-description" if description), error: ("#{id}-error" if error) }
    attributes = ui_attributes("input", attributes)
      .merge(type:, name:, id:, value:, aria: { describedby: ids.values.compact.join(" ").presence, invalid: ("true" if error) })
    render "components/input", id:, label:, description:, error:, ids:, attributes:
  end

  # Filter chips: one native checkbox (multiple) or radio (single) inside each item label.
  # data-state is the state rendered by the server; the CSS follows :checked.
  def ui_toggle_group(name, options, selected, type: :multiple, label: nil)
    type = ui_option(type, TOGGLE_TYPES)
    selected = Array(selected).map(&:to_s)
    render "components/toggle_group", name:, options:, selected:, type:, label:
  end

  # Link tabs: navigation between views of a page; the current one carries aria-current="page".
  # items: [[text, href, current], ...]
  def ui_tabs(items, label:)
    render "components/tabs", items:, label:
  end

  def ui_separator(orientation: :horizontal)
    render "components/separator", orientation: ui_option(orientation, %i[horizontal vertical])
  end

  private
    def ui_option(value, allowed)
      value = value&.to_sym
      allowed.include?(value) ? value : raise(ArgumentError, "unknown option #{value.inspect}; expected one of #{allowed.compact.inspect}")
    end

    # Adds the ui-<slot> class and data-slot (plus variant, size or tone) to the caller's attributes.
    def ui_attributes(slot, attributes, **data)
      attributes.merge(class: [ "ui-#{slot}", attributes[:class] ].compact, data: { slot: }.merge(data.compact).merge(attributes.fetch(:data, {})))
    end

    def ui_slot(tag_name, slot, attributes, text = nil, &block)
      tag.public_send(tag_name, text || capture(&block), **ui_attributes(slot, attributes))
    end
end
