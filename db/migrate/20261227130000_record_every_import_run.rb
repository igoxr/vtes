# Import runs of every source and origin: command line and scheduled runs have no
# user nor uploaded file (SRC-06).
class RecordEveryImportRun < ActiveRecord::Migration[8.1]
  def change
    change_column_null :import_runs, :user_id, true
    change_column_null :import_runs, :file_token, true
    add_reference :import_runs, :source, foreign_key: true
    add_column :import_runs, :trigger, :string, null: false, default: "upload"
    add_column :import_runs, :file_hash, :string
    add_check_constraint :import_runs, "trigger IN ('upload', 'cli', 'scheduled')", name: "import_runs_trigger"

    remove_check_constraint :import_runs, "status IN ('queued', 'running', 'succeeded', 'failed')", name: "import_runs_status"
    add_check_constraint :import_runs, "status IN ('queued', 'running', 'succeeded', 'failed', 'skipped')", name: "import_runs_status"
    remove_check_constraint :import_runs, "(status IN ('succeeded', 'failed')) = (finished_at IS NOT NULL)", name: "import_runs_finished"
    add_check_constraint :import_runs, "(status IN ('succeeded', 'failed', 'skipped')) = (finished_at IS NOT NULL)", name: "import_runs_finished"
  end
end
