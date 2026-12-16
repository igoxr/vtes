namespace :users do
  { grant_role: :grant_role!, revoke_role: :revoke_role! }.each do |task_name, method|
    desc "#{task_name.to_s.humanize} (admin|moderator): bin/rails users:#{task_name} EMAIL=... ROLE=admin|moderator"
    task task_name => :environment do
      email = ENV["EMAIL"].to_s.strip.downcase
      role = ENV["ROLE"].to_s
      user = User.find_by(email_address: email) if email.present?

      if email.blank? || role.blank?
        warn I18n.t("users.roles.usage_#{task_name.to_s.split('_').first}")
        exit 1
      elsif Role::NAMES.exclude?(role)
        warn I18n.t("users.roles.invalid_role", role:)
        exit 1
      elsif user.nil?
        warn I18n.t("users.roles.user_not_found", email:)
        exit 1
      end

      puts I18n.t("users.roles.#{user.public_send(method, role)}", email:, role:)
    end
  end
end
