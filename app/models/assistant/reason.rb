module Assistant
  # Why a question got no answer: one of a closed list, each with a text of ours.
  # Nothing here ever carries what the model or a provider said (RSN-01..09).
  module Reason
    CATEGORIES = %w[no_source no_citations cut_or_timeout provider_unavailable credential_invalid provider_quota
                    deck_too_large queue_failed internal].freeze

    BY_KIND = {
      "invalid_output" => "no_citations",
      "timeout" => "cut_or_timeout", "queue_timeout" => "cut_or_timeout",
      "network" => "provider_unavailable", "provider" => "provider_unavailable",
      "provider_unavailable" => "provider_unavailable", "unavailable" => "provider_unavailable",
      "auth" => "credential_invalid", "credential_unreadable" => "credential_invalid",
      "quota" => "provider_quota",
      "deck_too_large" => "deck_too_large",
      "enqueue" => "queue_failed"
    }.freeze

    CUT = "output_limit".freeze

    def self.for_failure(kind, code = nil) = code == CUT ? "cut_or_timeout" : BY_KIND.fetch(kind.to_s, "internal")

    def self.for_refusal(evidence:, parts:) = evidence.zero? || parts.zero? ? "no_source" : "no_citations"

    # What the page says about a question; "unknown" is a refusal from before
    # the category was recorded.
    def self.of(question)
      stored = question.diagnostic&.dig("category")
      return stored if CATEGORIES.include?(stored)

      question.failed? ? for_failure(question.error_kind, question.diagnostic&.dig("code")) : "unknown"
    end
  end
end
