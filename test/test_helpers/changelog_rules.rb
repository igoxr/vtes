# The rules the repository's CHANGELOG.md is held to (CHG-09, CHG-10). The page only needs the format.
module ChangelogRules
  # Code, bold, links, addresses, issue or PR numbers and vulnerability ids.
  FORBIDDEN = /
    ` | \*\* | __ |
    \]\s?[(\[:] | <a\b | \b[a-z][a-z+.-]*:\/\/ | \bmailto: | \bwww\. | \b[\w-]+\.(?:com|net|org|io|dev|app|br|gg|ai|ly|co|me|tv)\b | \b[\w-]+\.[a-z]{2,}\/ |
    \#\d+ | \b(?:PRs?|MRs?|GH|issues?|pull[ ]requests?)\b[\s:-]*(?:(?:n[º°.]|n[úu]mero)\s*)?\d+ |
    \bCVE- | \bGHSA-
  /xi

  module_function

  def problems(text, current:, now: Time.current)
    versions = Changelog.new(text).versions
    order(versions) + current_section(versions.first, current) + versions.drop(1).flat_map { dated(_1, now) } +
      versions.reject(&:unpublished?).flat_map { items(_1) }
  end

  def order(versions)
    versions.each_cons(2).filter_map do |newer, older|
      "#{older.number}: repetida ou fora da ordem decrescente" unless Gem::Version.new(newer.number) > Gem::Version.new(older.number)
    end
  end

  def current_section(version, current)
    return [ "#{version.number}: a primeira versão deveria ser #{current}, a do arquivo VERSION" ] if version.number != current
    return [ "#{version.number}: a versão atual não leva data nem marcador" ] if version.published_at || version.unpublished?

    []
  end

  def dated(version, now)
    return [ "#{version.number}: falta a data de publicação ou \"#{Changelog::UNPUBLISHED}\"" ] unless version.published_at || version.unpublished?
    return [ "#{version.number}: a data está no futuro" ] if version.published_at&.after?(now)

    []
  end

  def items(version)
    return [ "#{version.number}: nenhum item" ] if version.items.empty?

    version.items.filter_map { "#{version.number}: o item não pode ter #{_1.text[FORBIDDEN]}" if _1.text.match?(FORBIDDEN) }
  end
end
