module Catalog
  # A card's image in the app (LAY-39, LAY-44, AD-055): public/card-images/<name>.jpg, named by
  # the rule KRCG uses for its own files, so the download and the preview agree.
  class CardImage
    # Letters NFKD does not decompose.
    LETTERS = { "ł" => "l", "ø" => "o", "æ" => "ae", "ß" => "ss", "đ" => "d", "œ" => "oe" }.freeze
    # One listing per directory, read again when the directory changes: the files are
    # copied by the synchronization job, another process.
    LISTINGS = Concurrent::Map.new

    class << self
      def file_name(card)
        name = card.name.sub(/\A(.*), (the|an|a)\z/i, '\2 \1').downcase
        name = name.gsub(Regexp.union(LETTERS.keys), LETTERS).unicode_normalize(:nfkd).gsub(/[^a-z0-9]/, "")
        name += "g#{card.crypt_group.downcase}" if card.crypt? && card.crypt_group.present? && card.crypt_group != "ANY"
        name += "adv" if card.advanced
        "#{name}.jpg"
      end

      def path(card) = "/card-images/#{file_name(card)}"

      def available?(card) = listing.include?(file_name(card))

      private
        def listing
          dir = Pathname(Rails.configuration.x.card_images_dir)
          return Set.new unless dir.directory?

          # Read before the children, so a later change is never cached under it.
          mtime = dir.mtime
          cached_at, names = LISTINGS[dir.to_s]
          return names if cached_at == mtime

          names = dir.children.map { _1.basename.to_s }.to_set
          LISTINGS[dir.to_s] = [ mtime, names ]
          names
        end
    end
  end
end
