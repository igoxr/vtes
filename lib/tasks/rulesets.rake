namespace :rulesets do
  desc "Load the versioned ruleset files in db/rulesets (safe to run on every deploy)"
  task load: :environment do
    Format::RulesetLoader.call.each { puts "#{_1.slug}: ruleset v#{_1.current_ruleset.version}" }
  end
end
