# Sass builds into app/assets/builds, served by Propshaft. Bootstrap 5.3 still uses @import,
# so its deprecation warnings are silenced; the default options (compressed, no source map) stay.
# errors.scss is the exception: `bin/rails error_pages:css` copies it to public/bootstrap-errors.css.
Rails.application.config.dartsass.builds = {
  "application.scss" => "application.css",
  "mailer.scss" => "mailer.css",
  "errors.scss" => "bootstrap-errors.css"
}
Rails.application.config.dartsass.build_options << "--quiet-deps" << "--silence-deprecation=import"
