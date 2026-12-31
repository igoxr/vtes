require "test_helper"

class Assistant::AttachmentTest < ActiveSupport::TestCase
  setup { @user = users(:one) }

  def attached(content = "turno 1: bleed", **options)
    ask(@user, "o que houve?", attachment: upload(content), **options).question
  end

  test "ATT-15 an attachment never becomes part of the shared knowledge base" do
    assert_no_difference -> { Knowledge::Chunk.count } do
      question = attached("zzqx relato secreto")
      script(intent, reply)
      Assistant::AnswerJob.perform_now(question.id)
    end

    assert_empty Retrieval::HybridSearch.new("zzqx relato secreto").call.hits
  end

  test "ATT-26 the database removes the attachment with its conversation, with no callback" do
    conversation = attached.conversation

    Assistant::Conversation.where(id: conversation.id).delete_all

    assert_equal 0, Assistant::Attachment.count
  end

  test "ATT-27 the retention purge removes the attachment with its question, keeping newer ones" do
    old = attached
    old.update!(status: "completed", created_at: 91.days.ago)
    recent = attached("turno 2", conversation: old.conversation)

    Assistant::Retention.new.purge

    assert_equal [ recent.id ], Assistant::Attachment.pluck(:question_id)
    assert Assistant::Conversation.exists?(old.conversation_id)
  end
end
