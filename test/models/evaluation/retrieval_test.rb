require "test_helper"

class Evaluation::RetrievalTest < ActiveSupport::TestCase
  include ActiveJob::TestHelper

  setup do
    card = Card.create!(id: 200_001, kind: :library, name: "Invented Deflection", card_type: "Reaction",
                        text: "Redirect a bleed to another player.")
    country = Twda::Country.create!(code: "ZZ", name: "Nowhere")
    event = Twda::Event.create!(identity_key: "e", name: "Invented Open", date: Date.new(2026, 1, 1), country:)
    Twda::Deck.create!(event:, external_id: "d1", name: "Night Bleeders", player: "Someone", raven: 1,
                       source: Source.fetch("krcg_twda"), collected_at: Time.current,
                       archetype_clan: "Ventrue", archetype_label: "Ventrue")
    assert_equal card.id, 200_001
    perform_enqueued_jobs do
      assert Knowledge::Ingestion.submit("rulebook", file_fixture("knowledge/rulebook.html")).reload.succeeded?
      assert Knowledge::Indexing.submit.reload.succeeded?
    end
    @entries = Evaluation::GoldenSet.load(file_fixture("knowledge/golden_set.yml"))
  end

  test "EVAL-02 reports Recall@K, Precision@K, MRR and NDCG@K per category" do
    report = Evaluation::Retrieval.call(@entries, k: 3)

    assert_equal %w[card rules twda], report.categories.keys.sort
    card = report.categories.fetch("card")
    assert_equal [ 1, 1.0, 1.0, 1.0 ], [ card.entries, card.recall, card.mrr, card.ndcg ]
    assert_in_delta 1.0 / 3, card.precision, 1e-9
    assert_equal 0, report.degraded
  end

  test "EVAL-02 a missed target is reported as a number and fails nothing" do
    missed = @entries.first.with(expected_sources: [ "rulebook:absent", "card:999999" ])

    metrics = Evaluation::Retrieval.call([ missed ], k: 3).categories.fetch("rules")

    assert_equal [ 0.0, 0.0, 0.0, 0.0 ], [ metrics.recall, metrics.precision, metrics.mrr, metrics.ndcg ]
  end

  test "EVAL-02 a source matches what is under it and not a longer number" do
    entry = @entries.second.with(expected_sources: [ "card:20000" ])

    assert_equal 0.0, Evaluation::Retrieval.call([ entry ], k: 3).categories.fetch("card").recall
  end

  test "EVAL-04 the deterministic evaluations run in bin/ci over a fixture index without network" do
    ci = Rails.root.join("config/ci.rb").read
    assert_includes ci, %(step "Tests: Rails", "bin/rails test")
    %w[deck/validation_reference_test.rb deck/simulator_test.rb card_test.rb evaluation/retrieval_test.rb].each do
      assert Rails.root.join("test/models", _1).file?, _1
    end
    assert_instance_of Ai::Embeddings::Fake, Ai::Embeddings.current

    report = Evaluation::Retrieval.call(@entries)

    assert_equal [ 1.0 ] * 3, report.categories.values_at("card", "rules", "twda").map(&:recall)
  end
end
