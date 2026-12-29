class LlmModel < ApplicationRecord
  belongs_to :llm_provider
  has_many :user_llm_credentials, dependent: :restrict_with_error

  normalizes :slug, with: ->(slug) { slug.strip }

  validates :name, :slug, presence: true
  validates :slug, uniqueness: { scope: :llm_provider_id }
  validates :context_window, numericality: { only_integer: true, greater_than: 0 }
  validates :input_price_per_mtok, :output_price_per_mtok, numericality: { greater_than_or_equal_to: 0 }

  # What a user may register a key for.
  scope :offered, lambda {
    where(active: true).joins(:llm_provider)
      .where(llm_providers: { active: true, adapter_key: LlmProvider::REMOTE_ADAPTERS })
      .includes(:llm_provider).order("llm_providers.name", :name)
  }

  def offered? = active? && llm_provider.active? && LlmProvider::REMOTE_ADAPTERS.include?(llm_provider.adapter_key)
end
