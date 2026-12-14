module ApplicationHelper
  # Main navigation link; aria-current="page" marks the exact current page (DSY-20)
  # and aria-current="true" the section of a subpage (/decks/1 -> Decks). Root has no section.
  # Cripta/Biblioteca link of the main nav: the exact list marks "page", a card of that kind marks "true".
  def catalog_nav_link(label, kind)
    on_cards = controller_name == "cards"
    current = if on_cards && @search&.kind == kind then "page"
    elsif on_cards && @card&.kind.to_s == kind then "true"
    end
    link_to label, cards_path(kind:), aria: { current: }
  end

  def main_nav_link(label, path)
    current = if current_page?(path) then "page"
    elsif path != root_path && request.path.start_with?("#{path}/") then "true"
    end
    link_to label, path, aria: { current: }
  end
end
