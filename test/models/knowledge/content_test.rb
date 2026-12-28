require "test_helper"
require "open3"

# The versioned source folder itself, read with no network (ING-22, ING-36).
class Knowledge::ContentTest < ActiveSupport::TestCase
  FOLDER = Rails.root.join("resources/knowledge")
  THREE_MARKDOWN = %w[strategy_guide_pt top_cards top_crypt_cards].freeze

  def manifest = @manifest ||= Knowledge::Manifest.load(FOLDER)

  def items(entry)
    Knowledge::Ingestion.new(entry.id, entry:).items(File.read(entry.file, encoding: Encoding::UTF_8))
  end

  test "ING-36 the folder holds the three official documents and the five guides, all declared and readable" do
    assert_empty manifest.refused
    assert_empty manifest.unlisted
    assert_equal %w[basic_concepts judges_guide noob_deckbuilding rulebook strategy_guide_pt top_cards top_crypt_cards
                    tournament_rules], manifest.entries.map(&:id).sort
    assert_equal %w[judges_guide rulebook tournament_rules], manifest.entries.select(&:official?).map(&:id).sort
    assert_equal [ "Codex of the Damned" ], manifest.entries.select { THREE_MARKDOWN.include?(_1.id) }.map(&:author).uniq
    assert_empty FOLDER.glob("**/*.pdf")

    manifest.entries.each { |entry| assert_not_empty items(entry), entry.id }
  end

  test "ING-36 the two converted guides keep their headings and pages" do
    basic, noob = %w[basic_concepts noob_deckbuilding].map { |id| items(manifest.entries.find { _1.id == id }) }

    assert basic.any? { _1.section.end_with?("Chapter 2: Deck Types > The Wall Deck") && _1.metadata["page"] == 9 }
    assert noob.any? { _1.section.end_with?("Defense Packages") }
  end

  test "ING-22 the folder is versioned, goes into the image and is served by nothing" do
    files = FOLDER.glob("**/*").select(&:file?).map { _1.relative_path_from(Rails.root).to_s }
    ignored, status = Open3.capture2("git", "check-ignore", *files, chdir: Rails.root.to_s)

    assert_equal [ "", 1 ], [ ignored, status.exitstatus ]
    assert_empty Rails.root.join(".dockerignore").readlines(chomp: true).grep(%r{resources|\A(\*\*/)?\*(\.(md|html|yml))?\z})
    assert_empty Rails.application.config.assets.paths.map(&:to_s).grep(%r{/resources(/|\z)})
    assert_empty Dir.glob("public/**/*.{md,html}", base: Rails.root.to_s).grep(/rulebook|tournament|judges|vtes|strategy/i)
    assert_empty Rails.application.routes.routes.map { _1.path.spec.to_s }.grep(/resources\/|knowledge\/.*\.(md|html)/)
  end

  test "ING-33 at least ten strategy questions expect sections that exist in the folder" do
    references = manifest.entries.flat_map { items(_1).map(&:reference) }
    strategy = Evaluation::GoldenSet.load.select { _1.category == "strategy" }

    assert_operator strategy.size, :>=, 10
    strategy.flat_map(&:expected_sources).each do |source|
      assert references.any? { _1 == source || _1.start_with?("#{source}:", "#{source}/") }, source
    end
  end

  test "ING-35 the guide names the folder, every manifest field, every routine variable and the rebuild steps" do
    guide = Rails.root.join("docs/knowledge-base.md").read
    variables = %w[SOURCES_DIR SYNC_SCHEDULE SYNC_BUDGET_MINUTES SYNC_MAX_FILE_BYTES].map { "KNOWLEDGE_#{_1}" }
    fields = Knowledge::Manifest::Entry.members - [ :file ]

    [ "resources/knowledge", "manifest.yml", *variables, *fields.map { "`#{_1}`" },
      "bin/stack up --empty", "bin/ollama-pull", "users:grant_role" ].each { assert_includes guide, _1.to_s }
  end

  test "ING-35 the guide's command confirms the account, so that the owner can sign in without e-mail" do
    command = Rails.root.join("docs/knowledge-base.md").read[/rails runner '([^']*confirmed_at[^']*)'/, 1]
    assert command, "the guide has no command that confirms the account"
    user = User.create!(email_address: "owner@example.test", username: "owner", password: "invented-password-1",
                        password_confirmation: "invented-password-1")

    eval(command.sub("...", user.email_address))

    assert_not_nil user.reload.confirmed_at
  end
end
