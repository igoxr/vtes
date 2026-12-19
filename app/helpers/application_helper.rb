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

  # class: "dropdown-item" for the account dropdown's links, which keep aria-current (DSY-20).
  def main_nav_link(label, path, class: "nav-link")
    current = if current_page?(path) then "page"
    elsif path != root_path && request.path.start_with?("#{path}/") then "true"
    end
    link_to label, path, class: binding.local_variable_get(:class), aria: { current: }
  end

  # The sidebar's Administração group (TAI-16): only for admin and moderator.
  def import_admin_access?
    authenticated? && %i[admin moderator].any? { |role| Current.user.role?(role) }
  end

  # The sidebar's Estratégias link (STRAT-23): only for admin.
  def strategy_admin_access?
    authenticated? && Current.user.role?(:admin)
  end

  # The page's trail (LRF-22): [label, href] from the section to the page itself (its href is
  # ignored); none for the home. The layout shows it at the top of main, before :page_actions.
  def breadcrumb(*items)
    content_for :breadcrumb, render(Components::BreadcrumbComponent.new(items:))
  end

  # The inside of an action button that is not a ButtonComponent (button_to, form.button,
  # button_tag): the aria-hidden icon, then the text, which stays the accessible name (TAI-29).
  def action_label(icon, text)
    safe_join([ render(Components::IconComponent.new(icon)), tag.span(text) ])
  end

  # Bootstrap Icons "house" (MIT, https://icons.getbootstrap.com/icons/house/), inlined and
  # decorative: the home of the breadcrumb (user decision of 2026-12-16, exception in DESIGN.md).
  def icon_house
    tag.svg(class: "icon-house", xmlns: "http://www.w3.org/2000/svg", width: 16, height: 16, fill: "currentColor", viewBox: "0 0 16 16", aria: { hidden: true }, focusable: "false") do
      tag.path(d: "M8.707 1.5a1 1 0 0 0-1.414 0L.646 8.146a.5.5 0 0 0 .708.708L2 8.207V13.5A1.5 1.5 0 0 0 3.5 15h9a1.5 1.5 0 0 0 1.5-1.5V8.207l.646.647a.5.5 0 0 0 .708-.708L13 5.793V2.5a.5.5 0 0 0-.5-.5h-1a.5.5 0 0 0-.5.5v1.293zM13 7.207V13.5a.5.5 0 0 1-.5.5h-9a.5.5 0 0 1-.5-.5V7.207l5-5z")
    end
  end

  # Bootstrap Icons "list" (MIT, https://icons.getbootstrap.com/icons/list/), inlined and decorative.
  def icon_list
    tag.svg(class: "icon-list", xmlns: "http://www.w3.org/2000/svg", width: 20, height: 20, fill: "currentColor", viewBox: "0 0 16 16", aria: { hidden: true }, focusable: "false") do
      tag.path("fill-rule": "evenodd", d: "M2.5 12a.5.5 0 0 1 .5-.5h10a.5.5 0 0 1 0 1H3a.5.5 0 0 1-.5-.5m0-4a.5.5 0 0 1 .5-.5h10a.5.5 0 0 1 0 1H3a.5.5 0 0 1-.5-.5m0-4a.5.5 0 0 1 .5-.5h10a.5.5 0 0 1 0 1H3a.5.5 0 0 1-.5-.5")
    end
  end
end
