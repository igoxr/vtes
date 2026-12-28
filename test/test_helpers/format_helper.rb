module FormatHelper
  # A second format with a 40 card library minimum and no group limit.
  def create_limited_format(slug: "limited")
    format = Format.create!(slug:, name: "Limited de teste")
    format.rulesets.create!(version: 1, effective_on: Date.new(2026, 12, 27), crypt_min: 12, library_min: 40, library_max: 90,
                            crypt_group_span: nil, current: true)
    format
  end
end

ActiveSupport.on_load(:active_support_test_case) do
  include FormatHelper
end
