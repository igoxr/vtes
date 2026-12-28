# CHANGELOG.md read into versions, items grouped by kind (CHG-02, CHG-05).
class Changelog
  # The order of this hash is the order of the items on the screen.
  KINDS = { "Adicionado" => "Novidade", "Modificado" => "Melhoria", "Corrigido" => "Correção", "Segurança" => "Segurança" }.freeze
  HEADING = /\A## (?<number>\d+\.\d+\.\d+)\z/

  Item = Data.define(:group, :text) do
    def label = KINDS.fetch(group)
  end

  Version = Data.define(:number, :items) do
    def sorted_items = items.sort_by.with_index { |item, index| [ KINDS.keys.index(item.group), index ] }
  end

  def self.read(path) = new(File.read(path, encoding: Encoding::UTF_8)).versions

  attr_reader :versions

  def initialize(text)
    @versions = []
    text.each_line(chomp: true) { parse(_1) }
    @versions.sort_by! { Gem::Version.new(_1.number) }.reverse!
  end

  private
    def parse(line)
      if (match = HEADING.match(line))
        @group = nil
        @versions << Version.new(number: match[:number], items: [])
      elsif @versions.any?
        parse_content(line)
      end
    end

    def parse_content(line)
      items = @versions.last.items
      case line
      when /\A### (.+)\z/ then @group = $1
      when /\A- (.+)\z/ then items << Item.new(group: @group, text: $1)
      when /\A {2,}(\S.*)\z/ then items[-1] = items.last.with(text: "#{items.last.text} #{$1}")
      end
    end
end
