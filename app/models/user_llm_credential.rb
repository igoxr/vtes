# A user's own provider key, encrypted and never shown back (AST-34..36).
class UserLlmCredential < ApplicationRecord
  belongs_to :user
  belongs_to :llm_model

  encrypts :api_key

  validates :api_key, :key_last4, :validated_at, presence: true

  def self.encryption_available?
    config = ActiveRecord::Encryption.config
    config.primary_key.present? && config.key_derivation_salt.present?
  rescue ActiveRecord::Encryption::Errors::Configuration
    false
  end

  # nil when the encryption keys are gone or no longer open it (AST-41).
  def readable_key
    api_key if self.class.encryption_available?
  rescue ActiveRecord::Encryption::Errors::Base
    nil
  end

  def serializable_hash(options = nil)
    options = (options || {}).dup
    options[:except] = Array(options[:except]).map(&:to_s) + [ "api_key" ]
    super(options)
  end
end
