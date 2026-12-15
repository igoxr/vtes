# Pin npm packages by running ./bin/importmap

pin "application"
pin "@hotwired/turbo-rails", to: "turbo.min.js"
pin "@hotwired/stimulus", to: "stimulus.min.js"
pin "@hotwired/stimulus-loading", to: "stimulus-loading.js"
pin_all_from "app/javascript/controllers", under: "controllers"
# Bootstrap JS from the bootstrap gem and Popper from popper_js.
# SPEC_DEVIATION: two pins instead of bootstrap.bundle (BSD-16).
# Reason: bootstrap 5.3.8 ships only the UMD bootstrap.min.js, without the bundle build.
pin "@popperjs/core", to: "popper.js"
pin "bootstrap", to: "bootstrap.min.js"
