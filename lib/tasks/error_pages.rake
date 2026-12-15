namespace :error_pages do
  desc "Build the Sass and copy bootstrap-errors.css to public/ (versioned; the error pages need it without Propshaft)"
  task css: "dartsass:build" do
    FileUtils.cp Rails.root.join("app/assets/builds/bootstrap-errors.css"), Rails.root.join("public/bootstrap-errors.css")
  end
end
