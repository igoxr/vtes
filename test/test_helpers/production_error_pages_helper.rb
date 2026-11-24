# Renders the static public/404.html the way production does, instead of the
# detailed exception page of the test environment (which echoes the looked-up id).
module ProductionErrorPagesHelper
  def with_production_error_pages
    config = Rails.application.env_config
    previous = config.slice("action_dispatch.show_exceptions", "action_dispatch.show_detailed_exceptions")
    config.merge!("action_dispatch.show_exceptions" => :all, "action_dispatch.show_detailed_exceptions" => false)
    yield
  ensure
    config.merge!(previous)
  end
end
