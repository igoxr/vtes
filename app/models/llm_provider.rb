# A service that answers chat calls. Only the default one is local; the others
# are used with each user's own key (AST-42..45).
class LlmProvider < ApplicationRecord
  ADAPTERS = %w[ollama openai openai_compatible anthropic].freeze
  REMOTE_ADAPTERS = (ADAPTERS - %w[ollama]).freeze
  DEFAULT = { slug: "ollama", name: "Ollama (local)", adapter_key: "ollama", default: true }.freeze

  has_many :llm_models, dependent: :restrict_with_error

  normalizes :api_base_url, with: ->(url) { url.strip.presence }

  before_validation { self.slug = name.to_s.parameterize if slug.blank? }
  before_destroy :keep_default, prepend: true

  validates :name, :slug, presence: true
  validates :slug, uniqueness: true
  validates :adapter_key, inclusion: { in: ADAPTERS }
  validates :api_base_url, presence: true, if: -> { adapter_key == "openai_compatible" }
  validate :adapter_fits, :keys_travel_encrypted, :address_fixed_while_keys_exist

  def self.fetch_default
    insert_all([ DEFAULT ], unique_by: :slug)
    find_by!(slug: DEFAULT[:slug])
  end

  def credentials? = UserLlmCredential.joins(:llm_model).exists?(llm_models: { llm_provider_id: id })

  private
    def adapter_fits
      errors.add(:adapter_key, :invalid) if default? != (adapter_key == "ollama")
    end

    # Keys never travel in clear text.
    def keys_travel_encrypted
      return if default? || api_base_url.blank?

      uri = URI.parse(api_base_url) rescue nil
      errors.add(:api_base_url, :https) unless uri.is_a?(URI::HTTPS) && uri.host.present?
    end

    # A stored key must not start going somewhere else.
    def address_fixed_while_keys_exist
      return unless persisted? && (api_base_url_changed? || adapter_key_changed?) && credentials?

      errors.add(:base, :keys_exist)
    end

    def keep_default
      return unless default?

      errors.add(:base, :default_provider)
      throw :abort
    end
end
