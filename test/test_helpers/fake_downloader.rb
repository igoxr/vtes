# Stands for Sources::Downloader: answers each URL with a copy of the given bytes,
# or raises the given exception.
class FakeDownloader
  attr_reader :requested

  def initialize(responses = {})
    @responses = responses
    @requested = []
  end

  def fetch(url)
    @requested << url
    response = @responses.fetch(url) { raise Sources::DownloadError, "no fake response" }
    raise response if response.is_a?(Exception)

    Tempfile.new([ "fake", File.extname(url) ], binmode: true).tap do |file|
      file.write(response)
      file.flush
    end
  end
end

# Stands for Catalog::CardImageDownload::Http: 404 for every image not listed.
class FakeImageHttp
  JPEG = "\xFF\xD8\xFFfake".b.freeze

  attr_reader :requested

  def initialize(found = [])
    @found = found
    @requested = []
  end

  def get(url)
    name = url.split("/").last
    @requested << name
    @found.include?(name) ? [ 200, JPEG ] : [ 404, "" ]
  end
end
