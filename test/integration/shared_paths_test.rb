require "test_helper"

class SharedPathsTest < ActionDispatch::IntegrationTest
  test "components load from app/shared/components through Zeitwerk, Partials is not a constant (BSD-02)" do
    assert_equal Rails.root.join("app/shared/components/button_component.rb").to_s, Components::ButtonComponent.instance_method(:initialize).source_location.first
    assert_not Object.const_defined?(:Partials)
    assert_not Components.const_defined?(:Partials)
  end

  test "partials resolve from app/shared/partials and app/views/shared is gone (BSD-01)" do
    assert_not Rails.root.join("app/views/shared").exist?
    %w[legal table].each do |name|
      assert Rails.root.join("app/shared/partials/_#{name}.html.erb").file?
      assert ApplicationController.view_paths.any? { _1.to_s == Rails.root.join("app/shared").to_s }
    end
    assert_equal 0, Dir[Rails.root.join("app/{views,helpers,controllers}/**/*.erb")].grep_v(%r{/shared/}).count { File.read(_1).include?('render "shared/') }
  end

  test "pages render the footer and tables from the shared partials (BSD-01)" do
    get root_path

    assert_response :success
    assert_select "body > footer .rd-legal > details"
    get twda_decks_path
    assert_response :success
  end
end
