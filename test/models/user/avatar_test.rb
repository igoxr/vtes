require "test_helper"
require "rake"

class User::AvatarTest < ActiveSupport::TestCase
  include ActiveJob::TestHelper
  include AvatarHelper

  setup { @user = users(:two) }

  test "a user has a single avatar attachment and attaching again replaces it (TAI-24)" do
    assert_equal "ActiveStorage::Attached::One", @user.avatar.class.name
    assert_not @user.avatar.attached?

    attach_avatar(@user)
    first = @user.reload.avatar.blob
    attach_avatar(@user)

    assert @user.reload.avatar.attached?
    assert_equal 1, ActiveStorage::Attachment.where(record: @user, name: "avatar").count
    assert_not_equal first.id, @user.avatar.blob.id
    assert_includes ActiveStorage::Blob.connection.tables, "active_storage_variant_records"
  end

  test "an upload form, endpoint or rake task for the avatar does not exist (TAI-24)" do
    assert_raises(ActionController::RoutingError) { Rails.application.routes.recognize_path("/account/avatar/sidebar", method: :post) }
    assert_raises(ActionController::RoutingError) { Rails.application.routes.recognize_path("/account/avatar", method: :post) }
    Rails.application.load_tasks unless Rake::Task.task_defined?("users:grant_role")
    assert_empty Rake::Task.tasks.map(&:name).grep(/avatar/i)
  end

  test "an image attaches and its variants are the 40x40 and 64x64 squares, cropped from a non-square source (TAI-25)" do
    assert attach_avatar(@user)

    assert @user.reload.avatar.attached?
    assert_equal [ 40, 40 ], dimensions(@user.avatar.variant(:sidebar).processed.download)
    assert_equal [ 64, 64 ], dimensions(@user.avatar.variant(:menu).processed.download)
  end

  test "content Active Storage identifies as something other than an image is not attached (TAI-25)" do
    @user.avatar.attach(io: file_fixture("not_an_image.png").open, filename: "notes.txt", content_type: "text/plain")

    assert_equal [ I18n.t("avatar.not_an_image") ], @user.errors[:avatar]
    assert_equal "não é uma imagem que possa ser processada", @user.errors[:avatar].first
    assert_not @user.reload.avatar.attached?
    assert_equal 0, ActiveStorage::Attachment.where(record: @user).count
  end

  test "destroying the account purges the avatar blob and its stored file (TAI-26)" do
    attach_avatar(@user)
    @user.avatar.variant(:sidebar).processed
    blob = @user.reload.avatar.blob
    file = blob.service.path_for(blob.key)
    assert File.exist?(file)

    perform_enqueued_jobs { @user.destroy! }

    assert_not File.exist?(file)
    assert_nil ActiveStorage::Blob.find_by(id: blob.id)
    assert_equal 0, ActiveStorage::Attachment.where(record_type: "User", record_id: @user.id).count
    assert_equal 0, ActiveStorage::VariantRecord.where(blob_id: blob.id).count
  end
end
