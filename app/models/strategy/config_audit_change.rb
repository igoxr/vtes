class Strategy
  # One field of a configuration audit, with its value before and after.
  class ConfigAuditChange < ApplicationRecord
    belongs_to :config_audit, class_name: "Strategy::ConfigAudit", inverse_of: :field_changes
  end
end
