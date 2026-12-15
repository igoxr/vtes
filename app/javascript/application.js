// Configure your import map in config/importmap.rb. Read more: https://github.com/rails/importmap-rails
import "@hotwired/turbo-rails"
import "controllers"
// UMD builds: Popper sets globalThis.Popper, which bootstrap.min.js reads, so it comes first.
import "@popperjs/core"
import "bootstrap"
