require "test_helper"

class DependencyPatchesTest < ActiveSupport::TestCase
  test "DEP-01 nokogiri e puma ficam ao menos nas versões corrigidas" do
    locked = Bundler::LockfileParser.new(Rails.root.join("Gemfile.lock").read).specs.to_h { [ _1.name, _1.version ] }

    assert_operator locked.fetch("nokogiri"), :>=, Gem::Version.new("1.19.8")
    assert_operator locked.fetch("puma"), :>=, Gem::Version.new("8.1.3")
  end
end
