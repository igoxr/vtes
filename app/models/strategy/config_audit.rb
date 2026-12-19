class Strategy
  # One appended record per configuration create, update or deactivation by an
  # admin (STRAT-26), with one change row per field whose value differs between
  # the flat snapshots taken before and after the save.
  class ConfigAudit < ApplicationRecord
    OPERATIONS = %w[create update deactivate].freeze

    belongs_to :subject, polymorphic: true
    has_many :field_changes, class_name: "Strategy::ConfigAuditChange", foreign_key: :config_audit_id,
                             inverse_of: :config_audit, dependent: :delete_all

    scope :recent, -> { order(created_at: :desc, id: :desc) }

    # Runs the block (the save) and appends the audit in the same transaction.
    # Returns the block's result; a failed save writes nothing.
    def self.record!(record, actor:)
      transaction do
        before = record.new_record? ? {} : snapshot(record.class.find(record.id))
        operation = record.new_record? ? "create" : nil
        next false unless yield

        after = snapshot(record.class.find(record.id))
        operation ||= before["active"] == "true" && after["active"] == "false" ? "deactivate" : "update"
        changes = (before.keys | after.keys).filter_map { |field| [ field, before[field], after[field] ] if before[field] != after[field] }
        if changes.any?
          audit = create!(actor_id: actor.id, subject: record, operation:)
          changes.each { |field, before_value, after_value| audit.field_changes.create!(field:, before_value:, after_value:) }
        end
        true
      end
    end

    def self.snapshot(record)
      record.audit_snapshot.transform_values { _1.is_a?(BigDecimal) ? _1.to_s("F") : _1&.to_s }
    end
    private_class_method :snapshot
  end
end
