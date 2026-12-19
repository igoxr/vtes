# Attaches fixture files as avatars and removes the stored files after each test (the
# rows roll back with the test transaction, the files in tmp/storage would not).
module AvatarHelper
  def self.included(base)
    base.teardown { ActiveStorage::Blob.find_each(&:purge) }
  end

  def attach_avatar(user, fixture = "avatar.png")
    user.avatar.attach(io: file_fixture(fixture).open, filename: fixture, content_type: "image/png")
  end

  # Bypasses the model validation, as a blob attached by some other path would.
  def force_avatar(user, io:, filename: "x.png")
    blob = ActiveStorage::Blob.create_and_upload!(io:, filename:)
    ActiveStorage::Attachment.create!(record: user, name: "avatar", blob:)
  end

  # A PNG signature followed by garbage: identified as an image, impossible to process.
  def corrupt_png = StringIO.new("\x89PNG\r\n\x1A\n".b + "not really a png".b)

  def dimensions(binary)
    image = MiniMagick::Image.read(binary)
    [ image.width, image.height ]
  end
end
