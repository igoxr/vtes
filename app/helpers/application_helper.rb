module ApplicationHelper
  # Main navigation link; aria-current="page" marks the exact current page (DSY-20)
  # and aria-current="true" the section of a subpage (/decks/1 -> Decks). Root has no section.
  # Cripta/Biblioteca link of the main nav: the exact list marks "page", a card of that kind marks "true".
  def catalog_nav_link(label, kind)
    on_cards = controller_name == "cards"
    current = if on_cards && @search&.kind == kind then "page"
    elsif on_cards && @card&.kind.to_s == kind then "true"
    end
    link_to label, cards_path(kind:), class: "nav-link", aria: { current: }
  end

  def main_nav_link(label, path)
    current = if current_page?(path) then "page"
    elsif path != root_path && request.path.start_with?("#{path}/") then "true"
    end
    link_to label, path, class: "nav-link", aria: { current: }
  end

  # Bootstrap Icons "list" (MIT, https://icons.getbootstrap.com/icons/list/), inlined and decorative.
  def icon_list
    tag.svg(class: "icon-list", xmlns: "http://www.w3.org/2000/svg", width: 20, height: 20, fill: "currentColor", viewBox: "0 0 16 16", aria: { hidden: true }, focusable: "false") do
      tag.path("fill-rule": "evenodd", d: "M2.5 12a.5.5 0 0 1 .5-.5h10a.5.5 0 0 1 0 1H3a.5.5 0 0 1-.5-.5m0-4a.5.5 0 0 1 .5-.5h10a.5.5 0 0 1 0 1H3a.5.5 0 0 1-.5-.5m0-4a.5.5 0 0 1 .5-.5h10a.5.5 0 0 1 0 1H3a.5.5 0 0 1-.5-.5")
    end
  end
end
