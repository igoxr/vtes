# CHANGELOG.md read into versions, items grouped by kind (CHG-02, CHG-05). A file out of format
# raises InvalidFormat with the line number (CHG-08).
class Changelog
  class InvalidFormat < StandardError; end

  UNPUBLISHED = "Sem publicação"
  # Publication dates are written in Brasília time; the app keeps its own time zone.
  ZONE = "Brasilia"
  DATE_FORMAT = "%Y-%m-%d %H:%M"

  # The order of this hash is the order of the items on the screen.
  KINDS = { "Adicionado" => "Novidade", "Modificado" => "Melhoria", "Corrigido" => "Correção", "Segurança" => "Segurança" }.freeze
  HEADING = /\A## (?<number>\d+\.\d+\.\d+)(?: - (?:(?<date>\d{4}-\d{2}-\d{2} \d{2}:\d{2})|(?<unpublished>#{UNPUBLISHED})))?\z/

  Item = Data.define(:group, :text) do
    def label = KINDS.fetch(group)
  end

  Version = Data.define(:number, :published_at, :unpublished, :items) do
    def unpublished? = unpublished
    def sorted_items = items.sort_by.with_index { |item, index| [ KINDS.keys.index(item.group), index ] }
  end

  # Highest version first, whatever the file order (CHG-02).
  def self.read(path)
    new(File.read(path, encoding: Encoding::UTF_8)).versions.sort_by { Gem::Version.new(_1.number) }.reverse
  end

  attr_reader :versions

  def initialize(text)
    @versions = []
    text.each_line(chomp: true).with_index(1) { |line, number| parse(line, number) }
    raise InvalidFormat, "nenhuma versão no arquivo" if @versions.empty?
  end

  private
    def parse(line, number)
      invalid(number, "caractere que não é UTF-8") unless line.valid_encoding?

      case line
      when /\A## / then start_version(line, number)
      when /\A\s*\z/ then @open_item = false
      else parse_content(line, number) if @versions.any?
      end
    end

    def start_version(line, number)
      match = HEADING.match(line) or invalid(number, "título de versão inválido: #{line}")
      @group = nil
      @open_item = false
      @versions << Version.new(number: match[:number], published_at: parse_date(match[:date], number),
                               unpublished: !match[:unpublished].nil?, items: [])
    end

    # strptime would take 31/02 into March: the text must round-trip.
    def parse_date(text, number)
      return unless text

      time = Time.find_zone!(ZONE).strptime(text, DATE_FORMAT)
      time.strftime(DATE_FORMAT) == text ? time : invalid(number, "data impossível: #{text}")
    rescue ArgumentError
      invalid(number, "data impossível: #{text}")
    end

    def parse_content(line, number)
      case line
      when /\A### (.+)\z/
        KINDS.key?($1) or invalid(number, "grupo desconhecido: #{$1}")
        @group = $1
        @open_item = false
      when /\A- (.+)\z/ then add_item($1, number)
      when /\A {2,}(\S.*)\z/ then continue_item($1, number)
      else invalid(number, "texto fora de item: #{line}")
      end
    end

    def add_item(text, number)
      invalid(number, "item fora de grupo: #{text}") unless @group || @versions.last.unpublished?

      @versions.last.items << Item.new(group: @group, text:)
      @open_item = true
    end

    def continue_item(text, number)
      invalid(number, "texto fora de item: #{text}") unless @open_item

      items = @versions.last.items
      items[-1] = items.last.with(text: "#{items.last.text} #{text}")
    end

    def invalid(number, reason) = raise(InvalidFormat, "linha #{number}: #{reason}")
end
