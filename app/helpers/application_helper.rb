module ApplicationHelper
  # Main navigation link; aria-current="page" marks the exact current page (DSY-20)
  # and aria-current="true" the section of a subpage (/decks/1 -> Decks). Root has no section.
  def main_nav_link(label, path)
    current = if current_page?(path) then "page"
    elsif path != root_path && request.path.start_with?("#{path}/") then "true"
    end
    link_to label, path, aria: { current: }
  end
end
