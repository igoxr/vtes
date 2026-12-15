require "test_helper"

class Components::PreviewsTest < ViewComponent::TestCase
  test "every component has a preview and every example renders (BSD-02)" do
    previews = ViewComponent::Preview.all
    components = Dir[Rails.root.join("app/shared/components/*_component.rb")].map { File.basename(_1, ".rb") } - [ "application_component" ]

    components.each do |name|
      assert previews.any? { _1.name == "Components::#{name.camelize}Preview" }, "#{name} has no preview"
    end

    previews.each do |preview|
      assert_not_empty preview.examples, "#{preview.name} has no example"
      preview.examples.each do |example|
        render_preview(example, from: preview)

        assert_not_empty rendered_content.strip, "#{preview.name}##{example} rendered nothing"
      end
    end
  end
end
