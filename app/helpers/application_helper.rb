module ApplicationHelper
  # Main navigation link; aria-current marks the exact current page (DSY-20).
  def main_nav_link(label, path)
    link_to label, path, aria: { current: ("page" if current_page?(path)) }
  end
end
