module Sources
  # A source file that could not be fetched whole (SRC-11); the message is shown to the operator.
  class DownloadError < StandardError; end
end
