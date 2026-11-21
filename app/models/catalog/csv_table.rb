module Catalog
  # Validates the encoding, CSV syntax and header of one VEKN entry and
  # returns its rows with the physical line where each row starts.
  class CsvTable
    HEADERS = {
      "vtescrypt.csv" => [ "Id", "Name", "Aka", "Type", "Clan", "Path", "Adv", "Group", "Capacity", "Disciplines",
                           "Card Text", "Set", "Title", "Banned", "Artist" ],
      "vteslib.csv" => [ "Id", "Name", "Aka", "Type", "Clan", "Path", "Discipline", "Pool Cost", "Blood Cost",
                         "Conviction Cost", "Burn Option", "Card Text", "Flavor Text", "Set", "Banned", "Artist",
                         "Capacity" ],
      "vteslibmeta.csv" => [ "Id", "Name", "Requirement" ],
      "vtessets.csv" => [ "Id", "Abbrev", "Release Date", "Full Name", "Company" ]
    }.freeze

    BOM = "﻿".freeze

    Row = Data.define(:line, :values) do
      def [](column) = values[column]
    end

    attr_reader :name, :rows, :errors, :warnings

    def self.parse(name, bytes, required_headers: HEADERS.fetch(name))
      new(name).parse(bytes, required_headers)
    end

    def initialize(name)
      @name = name
      @rows = []
      @errors = []
      @warnings = []
    end

    def success? = errors.empty?

    def parse(bytes, required_headers)
      text = bytes.dup.force_encoding(Encoding::UTF_8)
      return add_error(:invalid_encoding) unless text.valid_encoding?

      # The real vtessets.csv has spaces around quoted fields
      # (`"x", "Paradox Interactive AB"`, `"White Wolf Entertainment AB" `);
      # strip: " " accepts them and keeps spaces inside quotes.
      csv = CSV.new(text.delete_prefix(BOM), strip: " ")
      @consumed_lines = 0
      header = read_row(csv) || []
      return self unless check_header(header, required_headers)

      while (fields = read_row(csv))
        line = @row_start
        next if fields == [] # blank line
        next add_error(:malformed_row, line:) if fields.size != header.size

        @rows << Row.new(line:, values: header.zip(fields).to_h)
      end
      self
    rescue CSV::MalformedCSVError
      @rows = []
      add_error(:malformed_csv, line: @row_start)
    end

    private

    def read_row(csv)
      @row_start = @consumed_lines + 1
      fields = csv.shift
      @consumed_lines += csv.line.to_s.count("\n") if fields
      fields
    end

    def check_header(header, required)
      header.tally.each { |column, count| add_error(:duplicate_column, value: column) if count > 1 }
      (required - header).each { |column| add_error(:missing_column, value: column) }
      (header - required).uniq.each { |column| @warnings << ImportError.new(key: :extra_column, file: name, value: column) }
      errors.empty?
    end

    def add_error(key, line: nil, value: nil)
      @errors << ImportError.new(key:, file: name, line:, value:)
      self
    end
  end
end
