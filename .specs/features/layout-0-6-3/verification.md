# layout-0-6-3 verification

verified_sha: 455e18ab79eaef96ebb2cdb22e762813fde3fc7f
**Verdict**: PASS
**Proofs**: `proofs.md` at b653a5b
**Verifier**: independent sub-agent (author != verifier)

## Findings

None - sondas N2 (gravação, deck alheio, retorno), N3/N4, `panel`/`tab`/`highlight` inesperados e ícones KRCG nas telas sondadas não mostraram comportamento Major errado.

## Gate

- `check_proofs.py` reexecutado em 455e18a (árvore limpa): 32 pass, 0 fail, incluindo a linha Build (`bin/ci`, N3). O `proofs.md` reescrito foi descartado para este commit conter só o relatório; o versionado é o de b653a5b (depois dele só há mudanças em `.specs/`).
- `bin/check-version --base main`: VERSION 0.6.3 ok, EXIT=0. `validate_spec.py --strict`: 0 erros, 0 avisos.

## Sondas

Arquivos temporários em `/tmp/v86-probe/`, banco de teste, sob o lock.

| Sonda | Observado |
| --- | --- |
| `panel`/`tab`/`highlight` com array, hash, script e número enorme | 200, nada marcado, sem injeção, `DeckCard` inalterado |
| Atalhos e respostas rápidas | `type=button`, fora do formulário |
| PATCH/DELETE em deck alheio, linha alheia via deck próprio, GET e POST com deck ou conversa alheios | 404, nada gravado; histórico sem conversa alheia |
| `chat` alheio, URL externa, `new`, inexistente, hash | volta a `/assistant?deck_id=` próprio; `chat[]` próprio volta à própria conversa; nunca endereço externo |
| Recusa e falha (N4) | sem o texto do modelo no HTML, sem blocos, respostas rápidas ou templates de prévia |
| Envio recusado (422) | mantém `panel=deck` e `panel=history` |
| Fontes (N3): L1+L2, L1+L4, L1+nível desconhecido (partial) | sem aviso / aviso no título fechado / aviso no título fechado |
| Ícones: catálogo, carta, deck (3 modos), painel, sugestões (3 modos), TWDA (lista e deck), perfil | nenhum svg colado a texto ou a outro svg no HTML |
| Chips de filtro com ícone de tipo | `.filter-group .btn-check+.btn` é `inline-flex` com `gap`: seguem separados |

## Notes

1. **LY3-22, lugar do erro:** a spec pede "mostrar o erro no painel"; com quantidade 0 pelo painel, o alerta "Quantidade deve estar em 1..999" sai em `main > .alert-danger`, nenhum dentro de `aside.assistant-deck`. A mudança é recusada, nada é gravado e a mensagem aparece na mesma tela. Risco inferido do código, não confirmado (sem navegador): em janela estreita quem rola é `main`, e o `scrollIntoView` da linha destacada pode tirar o alerta de vista. O dono decide se aceita ou ajusta.
2. **Provas que só leem texto do CSS compilado** (não provam comportamento): LY3-02, 03, 04, 25, 28, 30, e 31 (salvo o markup de um único tipo). Principalmente CSS: LY3-01, 07, 26, 27 (o DOM prova só a estrutura); em LY3-08 e 21, proporção e vidro também são só CSS.
3. **Provas por texto do JS:** LY3-05 (restauração da rolagem) e partes de LY3-18 (Enter, resposta à vista) não são executadas.
4. **Não exercitado:** tela de precon (sem `Precon` nas sondas; a view não mudou e usa o componente do deck, sondado) e a linha de afinidade das sugestões (só revisão estática do diff). Rolagem única, alturas baixas, abas no celular, contraste, menu dos três pontos (AD-014).
5. `params[:chat]` aceita array (limitado às conversas do próprio usuário) e uma conversa própria de outro deck como retorno; só por requisição forjada.
