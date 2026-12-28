module Knowledge
  # What the source folder declares (ING-01..04). A file is indexed only through an
  # entry, so authorship and authority are never guessed.
  class Manifest
    FILE = "manifest.yml".freeze
    FOLDERS = %w[official guides card_lists].freeze
    CATEGORIES = %w[official_rules strategy_guide card_list].freeze
    AUTHORITIES = %w[official community].freeze
    REQUIRED = %w[id path title author language category authority].freeze
    ID = /\A[\w-]+\z/

    Entry = Data.define(:id, :path, :title, :source, :url, :author, :year, :language, :category, :authority, :note,
                        :retired, :file) do
      def official? = authority == "official"

      # What the entry says, without where the folder happens to be.
      def declared = to_h.except(:file)
    end

    # +refused+ is a list of [id, message]; +unlisted+ of paths inside the folder.
    attr_reader :entries, :refused, :unlisted

    def self.load(dir) = new(Pathname(dir).expand_path)

    def initialize(dir)
      @dir = dir
      @refused = []
      @rows = read
      @entries = accept(Array(@rows))
      @unlisted = find_unlisted
    end

    def present? = !@rows.nil?

    private
      def read
        data = YAML.safe_load_file(@dir.join(FILE), permitted_classes: [ Date ])
        data["sources"] if data.is_a?(Hash) && data["sources"].is_a?(Array)
      rescue Errno::ENOENT, Errno::EISDIR, Errno::EACCES, Psych::Exception
        nil
      end

      def accept(rows)
        taken = Set.new
        rows.filter_map do |row|
          row = {} unless row.is_a?(Hash)
          id = row["id"].to_s
          problem = problem_of(row, repeated: !taken.add?(id))
          next build(row) unless problem

          @refused << [ id, I18n.t("knowledge.manifest.#{problem.first}", **problem.last) ]
          nil
        end
      end

      def problem_of(row, repeated:)
        missing = REQUIRED.reject { row[_1].is_a?(String) && row[_1].strip.present? }
        return [ :missing, { fields: missing.join(", ") } ] if missing.any?

        id = row["id"]
        return [ :repeated, {} ] if repeated
        return [ :id, {} ] unless id.match?(ID) && id != Indexing::KEY
        return [ :category, {} ] unless CATEGORIES.include?(row["category"])
        return [ :outside, {} ] unless inside?(row["path"])

        authority_problem(row)
      end

      def authority_problem(row)
        return [ :authority, {} ] unless AUTHORITIES.include?(row["authority"])

        reserved = Ingestion::DOCUMENTS.key?(row["id"])
        official = row["authority"] == "official"
        return if official == reserved && (!official || File.extname(row["path"]) == ".html")

        [ :official, {} ]
      end

      # Both the written path and where it leads must stay in the folder.
      def inside?(path)
        file = @dir.join(path).cleanpath
        return false unless file.to_s.start_with?("#{@dir}/")

        !file.exist? || file.realpath.to_s.start_with?("#{@dir.realpath}/")
      end

      def build(row)
        Entry.new(**Entry.members.to_h { [ _1, row[_1.to_s] ] }, file: @dir.join(row["path"]).cleanpath,
                  retired: row["retired"] == true)
      end

      def find_unlisted
        listed = Array(@rows).filter_map { @dir.join(_1["path"].to_s).cleanpath.to_s if _1.is_a?(Hash) }.to_set
        Dir.glob("{#{FOLDERS.join(",")}}/**/*.{md,html}", base: @dir.to_s)
           .reject { listed.include?(@dir.join(_1).to_s) }.sort
      end
  end
end
