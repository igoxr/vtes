class AddDiagnosticToAssistantQuestions < ActiveRecord::Migration[8.1]
  def change
    add_column :assistant_questions, :diagnostic, :jsonb
  end
end
