# formats-rulesets verification

verified_sha: e6449b8357de6895ede2609b6061874d634bb38e
fix_pass_sha: cf3603105b9268dca456f640825603eacb37b3af
**Verdict**: FAIL
**Proofs**: `proofs.md` at cdf6b6f
**Verifier**: independent sub-agent (author != verifier)

## Findings

| Finding | Probe | Fix | Closed |
| --- | --- | --- | --- |
| F1 Uma versão nova da banlist não reclassifica os decks TWDA: `Catalog::Importer#reclassify_decks` só percorre `Deck` (FMT-27, FMT-24; Independent Test da banlist única pede TWDA mudando junto). O design.md cita só `Deck` | Deck TWDA de evento 2020-06-01 (linhas do deck bleed + 1 carta do CSV sem `Banned`): antes do ban `reclassify!` = `bleed`; após a importação que marca essa carta com `Banned` 2008, `auto_strategy` continua `bleed`; `reclassify!` explícito = nil (só a reimportação da TWDA ou a ação manual corrigem) | Reclassificar também os `Twda::Deck` quando a banlist muda (mesma transação, mesmo tratamento de timeout de sinal) | cf3603105b9268dca456f640825603eacb37b3af |
| F2 Deck que já tinha carta retirada antes do deploy continua `classified` (FMT-26, FMT-27): as migrations carregam ruleset e banlist v1 sem reclassificar, e o importer só revê cartas cuja retirada mudou naquela importação | Deck `classified`/`bleed` com cartas já retiradas; `Format::RulesetLoader.call` + importação sem mudança de banlist: segue `classified`/`bleed`, com legalidade ao vivo = false. Latente hoje: 0 decks `classified` com carta retirada em `vtes_development` | Reclassificar os decks uma vez no deploy (migration ou task), depois de ruleset e banlist existirem | cf3603105b9268dca456f640825603eacb37b3af |

## Notes

- Renomear (ou mudar a visibilidade de) um deck sem formato apaga o aviso de desatualizada sem "Revalidar": o form pré-seleciona o formato padrão e `format_id` vai de nil para o id (probe: aviso some, `validated_banlist_id` passa à banlist nova). O deck também fica preso ao formato padrão atual. A validação gravada é verdadeira.
- Sem banlist, editar linha de deck levanta `Banlist::NotLoaded` sem tratamento (probe: destroy de `DeckCard`); a edição é desfeita e a tela daria 500. Só ocorre antes da primeira importação ou em banco sem carta banida na migration.
- Filtro de traits com `banned` mais um valor contendo `?` levanta `PreparedStatementInvalid` (probe direto em `CardConditions.attribute`): o SQL de `to_sql` é interpolado em uma condição com bind `?`. Usar `relation.where(id: matches).or(...)`.
- `Deck::Validation#call` (retorno da FMT-03 com `warnings`, versões e horário) não é usado por nenhuma tela.
- Deck nunca registrado (existente antes do deploy) não mostra aviso nem "Revalidar" quando a banlist muda.
- Versão nova de banlist só por correção de ano registra "banidas: nenhuma; liberadas: nenhuma".
- `crypt_groups_invalid` com `crypt_group_span` 1 diria "um único grupo ou 1 grupos consecutivos".
