require "test_helper"

class Assistant::ApplyProposalTest < ActiveSupport::TestCase
  self.use_transactional_tests = false

  setup do
    @user = users(:one)
    @card = make_card(100_001, "Govern the Unaligned")
    @deck = @user.decks.create!(name: "Ventrue")
    DeckCard.add(deck: @deck, card: @card, quantity: 1)
  end

  teardown do
    Assistant::Conversation.destroy_all
    Deck.where(id: @deck.id).destroy_all
    Card.where(id: @card.id).delete_all
    ApplicationRecord.connection.delete("DELETE FROM assistant_daily_usages")
  end

  test "AST-66 two confirmations at the same time apply once" do
    question = answered(@user, "mais um", intent_name: "deck_building", deck: @deck,
                        reply: reply(parts: [ part("ok") ], changes: [ { op: "add", card: @card.name, quantity: 2 } ]))

    outcomes = 2.times.map do
      Thread.new do
        ApplicationRecord.connection_pool.with_connection do
          Assistant::ApplyProposal.new(Assistant::Question.find(question.id)).call
        end
      end
    end.map(&:value)

    assert_equal %i[already applied], outcomes.sort
    assert_equal 3, DeckCard.where(deck_id: @deck.id).sum(:quantity)
  end
end
