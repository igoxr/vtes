# Sass builds into app/assets/builds, served by Propshaft. Bootstrap 5.3 still uses @import,
# so its deprecation warnings are silenced; the default options (compressed, no source map) stay.
Rails.application.config.dartsass.builds = {
  "application.scss" => "application.css",
  "mailer.scss" => "mailer.css"
}
Rails.application.config.dartsass.build_options << "--quiet-deps" << "--silence-deprecation=import"
