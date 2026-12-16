class CreateImportRuns < ActiveRecord::Migration[8.1]
  def change
    create_table :import_runs do |t|
      t.references :user, null: false, foreign_key: true
      t.string :status, null: false, default: "queued"
      t.string :file_token, null: false
      t.string :job_id
      t.datetime :submitted_at, null: false
      t.datetime :started_at
      t.datetime :finished_at
      t.text :messages_text, null: false, default: ""
      t.timestamps
      t.index :file_token, unique: true
      t.index %i[submitted_at id], order: { submitted_at: :desc, id: :desc }
      t.index :status, where: "status IN ('queued', 'running')"
      t.check_constraint "status IN ('queued', 'running', 'succeeded', 'failed')", name: "import_runs_status"
      t.check_constraint "(status IN ('succeeded', 'failed')) = (finished_at IS NOT NULL)", name: "import_runs_finished"
      t.check_constraint "status NOT IN ('running', 'succeeded') OR started_at IS NOT NULL", name: "import_runs_started"
    end
  end
end
