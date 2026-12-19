module FormSubmissionHelper
  # Submits the rendered form whose action is `action` as a browser would: every
  # enabled field with its current value (checked boxes only, the selected
  # option), then `changes` typed over them (field name => value).
  def submit_form(action, changes = {})
    form = css_select("form[action='#{action}']").first
    assert form, "form #{action} on the page"
    values = {}
    form.css("input[name], select[name], textarea[name]").each do |field|
      next if field["disabled"]

      if field.name == "select"
        option = field.at_css("option[selected]") || field.at_css("option")
        values[field["name"]] = option ? option["value"].to_s : ""
      elsif field["type"] == "checkbox"
        values[field["name"]] = field["value"] if field["checked"]
      elsif field["type"] != "submit"
        values[field["name"]] = field.name == "textarea" ? field.text : field["value"].to_s
      end
    end
    changes.each { |name, value| values[name] = value.to_s }
    post form["action"], params: values
  end
end

ActiveSupport.on_load(:action_dispatch_integration_test) do
  include FormSubmissionHelper
end
