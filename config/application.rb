require_relative "boot"

require "rails/all"

# Require the gems listed in Gemfile, including any gems
# you've limited to :test, :development, or :production.
Bundler.require(*Rails.groups)

module Vtes
  class Application < Rails::Application
    # Initialize configuration defaults for originally generated Rails version.
    config.load_defaults 8.1

    # Please, add to the `ignore` list any other `lib` subdirectories that do
    # not contain `.rb` files, or that should not be reloaded or eager loaded.
    # Common ones are `templates`, `generators`, or `middleware`, for example.
    config.autoload_lib(ignore: %w[assets tasks])

    # Configuration for the application, engines, and railties goes here.
    #
    # These settings can be overridden in specific environments using the files
    # in config/environments, which are processed later.
    #
    # app/shared holds the reusable ViewComponents (Components::) and ERB partials
    # (render "partials/..."): its templates resolve from the view path, and the
    # partials directory holds no Ruby, so Zeitwerk must not treat it as a namespace.
    config.paths["app/views"] << "app/shared"
    # SPEC_DEVIATION: design.md says no eager_load_paths entry is needed because the app/* glob
    # makes app/shared a root. Reason: a path also listed under app/views is dropped from that
    # glob by Rails (it belongs to a non-autoload category), so the root is added explicitly.
    config.eager_load_paths << Rails.root.join("app/shared")
    Rails.autoloaders.main.ignore(Rails.root.join("app/shared/partials"))

    # Where uploaded import sources wait for the job (a Kamal volume in production).
    config.x.import_runs_dir = Rails.root.join("storage/import_runs")
    # An import lacking a larger share of the active cards is rejected (SRC-17).
    config.x.sources.max_card_drop = 0.01
    config.x.sources.twda_max_deck_drop = 0.01
    # Deadline in seconds for one whole download of the synchronization (SRC-10).
    config.x.sources.download_timeout = 120
    # The card images served by the app, filled by catalog:card_images and by
    # Sources::SyncJob (LAY-44, AD-055, AD-062).
    config.x.card_images_dir = Rails.root.join("public/card-images")

    # The avatar is delivered only to its owner by AccountAvatarsController: no public or
    # signed blob URL exists (TAI-26). ImageMagick (not libvips) makes the variants (P4 = B).
    config.active_storage.draw_routes = false
    config.active_storage.variant_processor = :mini_magick

    # The version history shown by /changelog, read on every visit (CHG-02).
    config.x.ai.embeddings = :ollama
    config.x.ai.chat = :ollama
    config.x.changelog_path = Rails.root.join("CHANGELOG.md")

    config.i18n.default_locale = :"pt-BR"

    # config.time_zone = "Central Time (US & Canada)"
    # config.eager_load_paths << Rails.root.join("extras")
  end
end
