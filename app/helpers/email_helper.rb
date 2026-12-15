# Inlines the compiled mailer.css into style="" (AD-031). Mail clients drop <head>/<style>, so
# every styled element carries its own declarations. A missing file or an unknown class raises:
# an e-mail never leaves without its styles.
module EmailHelper
  RULE = /\.email-([a-z-]+)\{([^}]*)\}/

  class MissingStyle < StandardError; end

  def self.css_path = Rails.root.join("app/assets/builds/mailer.css")

  def self.styles(path = css_path)
    (@styles ||= {})[path] ||= begin
      raise MissingStyle, "#{path} not found; run bin/rails dartsass:build" unless File.exist?(path)

      File.read(path).scan(RULE).to_h { |name, declarations| [ name, declarations ] }
    end
  end

  def email_style(name)
    EmailHelper.styles.fetch(name.to_s) { raise MissingStyle, "unknown e-mail style .email-#{name}" }
  end
end
