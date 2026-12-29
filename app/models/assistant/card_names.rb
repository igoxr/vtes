module Assistant
  # A name the model wrote, to exactly one active card or to none.
  module CardNames
    def self.find(name)
      return unless name.is_a?(String) && name.present?

      references = %w[crypt library].map { Catalog::CardReference.parse(_1, name) }
      found = Catalog::CardReference.resolve(references).values.flat_map { _1 == :not_found ? [] : Array(_1) }
      found = found.reject(&:retired_at)
      found.first if found.size == 1
    end
  end
end
