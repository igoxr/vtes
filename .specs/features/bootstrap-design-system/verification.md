# Bootstrap Design System verification

verified_sha: 0ddb17b34856bf4e4bbbb4f47ca9eeaca3e33e8a
**Verdict**: PASS
**Proofs**: `proofs.md` at 0ddb17b
**Verifier**: independent sub-agent (author != verifier)

## Findings

None - probes: (1) public error pages served by ActionDispatch::Static + PublicExceptions alone, without the Rails app, Propshaft or app/assets (N9/N10, BSD-37..46): CSS 200 text/css, 400/404/422/500 with their status, lang pt-BR, dark theme, every class present in public/bootstrap-errors.css, every href/src resolvable in public/, no style/script/on*; 406-unsupported-browser has the same markup; (2) UserMailer.confirmation and PasswordsMailer.reset rendered at HEAD (N2/N4, BSD-30..36/47): multipart html+text, subjects kept, HTML links absolute and recognized by the routes (confirmations#show, passwords#edit), no var(), data-bs-theme, script, link, style block or class=, white surface, link #d60f35 underlined (5.3:1 on white); (3) headless Chrome on the real layout (N1/N8, BSD-19..22): narrow sheet opens with show, focus on the aria-current link, siblings inert, Tab trapped after 20 presses, Esc/close button/outside click close it and restore focus to the trigger, resize to wide closes it; wide trigger collapses, aria-expanded and localStorage follow, survives reload, expands back; aria-current on main nav and Seções; (4) gem diff (N5): only bootstrap, dartsass-rails, view_component plus popper_js, sass-embedded, google-protobuf.

## Notes

- Gate: pre-closure | base c1166e2 | required N3 | executed `bin/rails dartsass:build && bin/rails zeitwerk:check && bin/rubocop && bin/rails test` (RAILS_ENV=test, PARALLEL_WORKERS=2, under /tmp/vtes-test-db.lock): 1085 runs, 7479 assertions, 0 failures, 0 errors, 0 skips; rubocop 259 files, no offenses; zeitwerk ok; EXIT=0; sha and `git status --short` equal before and after. The full `bin/ci` was not re-run by the Verifier (its `bin/setup` touches the development database and its audits need the network, both outside this round); `proofs.md` shows C7 green at 0ddb17b.
- PasswordsMailer: the HTML and text parts carry different reset tokens because `password_reset_token` is generated once per template (timestamps differ). Both are valid and route to passwords#edit; the behavior predates this feature.
- EmailHelper raises `MissingStyle` when app/assets/builds/mailer.css is absent, so a mail job fails instead of sending unstyled (AD-031 by design). The Dockerfile's `assets:precompile` builds it and the final stage copies /rails, so production has it; any other runtime must run `dartsass:build` first.
- `.dockerignore` does not exclude `/vendor/bundle` (now used locally per BSD-48) while the Dockerfile does `COPY vendor/* ./vendor/`: a local `docker build` from this worktree would send the host-compiled bundle into the build stage.
- public/bootstrap-errors.css is not fingerprinted and production serves public/ with `cache-control: max-age=1 year`; a later style change may stay stale in browsers. It also begins with a UTF-8 BOM from Dart Sass (harmless) and must be kept in sync with errors.scss by `bin/rails error_pages:css` by hand.
- Documented deviations, not findings: importmap pins popper.js + bootstrap.min.js instead of bootstrap.bundle (5.3.8 ships no bundle build); error pages use a wine wash instead of the tokens.css gradient; eager_load_paths gets app/shared explicitly.
- shadcn/Tailwind remain only in superseded ADs of .specs/STATE.md, the historical design-system and design-system-v2 specs, and the guard test/helper (legacy_references_test.rb, legacy_kit_markup.rb); no ui-* class, UiHelper or old partial remains in app/, config/, lib/ or public/.
- Headless Chrome enforces a 500px minimum viewport, so the narrow probe ran at 500px (still below 48rem), not 360px.
- Not covered by the Verifier: contrast and focus halo measured in a browser over the gradient, real mail clients (C6), RAILS_ENV=production with assets:clobber (C8), Turbo visit transitions (the probe used full visits), authenticated screens in a browser (covered only by the integration suite).
