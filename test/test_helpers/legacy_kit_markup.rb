# SPEC_DEVIATION (design: the BSD-28 guard exempts only itself): the tour tests assert that no
# page serves the old kit's markup, and their selectors have to name it. The names live only
# here, and legacy_references_test.rb exempts this one file (and checks it is the only one).
module LegacyKitMarkup
  # The old ui-* classes, the shadcn data-slot/data-state, the kit's primary class and .page-actions.
  SELECTOR = "[class*='ui-'], [data-slot], [data-state], .button--primary, .page-actions".freeze
  SEPARATOR_SELECTOR = "hr[data-slot], [data-slot=separator], .ui-separator".freeze
  # The same, in the response body: a ui- class, data-slot/data-state, or a components partial.
  BODY_PATTERNS = [ /class="[^"]*\bui-[a-z]/, /data-slot|data-state/, %r{render "components/} ].freeze
  # The frameworks of the old kit, for design_docs_test.rb: the active design docs may not name them.
  FRAMEWORK_NAMES = /shadcn|tailwind/i
end
