namespace :assistant do
  desc "Evaluate the conversations against the real provider: bin/rails assistant:evaluate [USERNAME_TO_EVALUATE=name, to use that user's key]"
  task evaluate: :environment do
    user = User.find_by!(username: ENV["USERNAME_TO_EVALUATE"]) if ENV["USERNAME_TO_EVALUATE"].present?
    report = Evaluation::Conversations.new(user:).call

    report.metrics.each { |name, value| puts format("%-20s %s", name, value.nil? ? "-" : value) }
    report.failures.each { |id, kind| puts "falhou: #{id} (#{kind})" }
    puts "pioraram: #{report.worse.join(", ")}" if report.worse.any?
  end
end
