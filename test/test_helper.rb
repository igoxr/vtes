ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rails/test_help"
require_relative "test_helpers/session_test_helper"
require_relative "test_helpers/production_error_pages_helper"
require_relative "test_helpers/catalog_import_helper"
require_relative "test_helpers/banlist_helper"
require_relative "test_helpers/format_helper"
require_relative "test_helpers/legacy_kit_markup"
require_relative "test_helpers/import_run_storage_helper"
require_relative "test_helpers/avatar_helper"
require_relative "test_helpers/strategy_config_helper"
require_relative "test_helpers/form_submission_helper"
require_relative "test_helpers/fake_downloader"
require_relative "test_helpers/changelog_rules"
require_relative "test_helpers/fake_commands_helper"
require_relative "test_helpers/knowledge_folder_helper"
require_relative "test_helpers/assistant_helper"

# No test reaches the network through the synchronization (SRC-12): every URL fails
# until a test says what it answers.
Rails.configuration.x.sources.downloader = FakeDownloader.new
Rails.configuration.x.sources.image_http = FakeImageHttp.new

module ActiveSupport
  class TestCase
    # Run tests in parallel with specified workers
    parallelize(workers: :number_of_processors)

    # Setup all fixtures in test/fixtures/*.yml for all tests in alphabetical order.
    fixtures :all

    setup { Rails.cache.clear }

    # Add more helper methods to be used by all tests here...
  end
end
