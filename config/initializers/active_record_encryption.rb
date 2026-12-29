# The keys that protect stored provider credentials (AST-34). Environment first;
# otherwise what Rails reads from its credentials file.
%w[primary_key deterministic_key key_derivation_salt].each do |name|
  value = ENV["ACTIVE_RECORD_ENCRYPTION_#{name.upcase}"].presence
  Rails.application.config.active_record.encryption[name.to_sym] = value if value
end
