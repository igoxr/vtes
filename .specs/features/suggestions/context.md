# Suggestions Context

**Gathered:** 2026-11-25  
**Spec:** `.specs/features/suggestions/spec.md`  
**Status:** Ready for design; recommended options are assumptions pending user choice.

## Feature Boundary

Exibir no editor de um deck pessoal sugestões por coocorrência e sinergia observadas na TWDA, condicionadas às cartas já presentes, com filtros e evidência explicável. Não inclui perfil de estilo da F6 nem alterações automáticas na lista.

## Research Findings

- `Deck` pertence a `User`; `DeckCard` liga `deck_id`, `card_id` lógico e quantidade, com unicidade por deck/carta. `Deck#lines` já pre carrega relações do catálogo usadas pela tela e estatísticas.
- A edição atual é `DecksController#edit` e `app/views/decks/edit.html.erb`; o detalhe `app/views/decks/show.html.erb` inclui seções de cripta/biblioteca, legalidade e estatísticas. `DeckPage#load_deck_page` deriva os grupos aceitos por `Deck::Legality`.
- `Twda::Deck` representa `twda_decks`; `Twda::DeckCard` representa `twda_deck_cards`. Linhas resolvidas apontam a `Card`; `card_id` é anulável conforme AD-012 e existe índice `twda_deck_cards(card_id, twda_deck_id)`. Cada linha tem contagem, seção e posição. A TWDA é de leitura pública.
- `collection_items` aponta para `printings`; `Printing` liga impressão à carta. A comparação F3 já agrega coleção por carta do deck, padrão adequado para marcar posse de carta lógica sem confundir impressões.
- Não foi encontrado serviço existente de coocorrência ou sinergia. `Twda::DeckSearch` consulta TWDA para navegação, mas não implementa relações entre cartas.
- `Current.user.decks.find` é o padrão do projeto para restringir ações pessoais. Sugestões precisam usar esse escopo e não ler `deck_cards` alheios.
- Persistência é relacional PostgreSQL (AD-002/003); código e chaves em inglês e interface em pt-BR (AD-007). O corpus TWDA atual veio de F4 e é consultado em SQL; índices extras ou tabela derivada são decisões a justificar pela medição.

## Implementation Decisions

### D1 — Evidência e pontuação de coocorrência

- **[Recomendada] A.** Contar decks TWDA distintos que tenham ao menos uma carta-semente do deck e a candidata; exibir suporte e frequência sobre decks com qualquer semente; ordenar por suporte, frequência e nome.
- B. Usar lift como ordenação primária e também exibir suporte absoluto; requer escolher e explicar a população-base e tratar associações de baixa amostra.
- C. Ordenar por proporção de decks de suporte sem informar a população no painel; reduz elementos da UI, mas torna difícil comparar cobertura e força estatística.
- **Consequência da recomendada:** resultado simples de auditar; alternativas podem ficar abaixo de cartas populares, embora tenham maior associação relativa.

### D2 — Sinergia exibida

- **[Recomendada] A.** Para cada candidata, exibir a semente com maior coocorrência e sua contagem conjunta; desempate pelo nome da semente.
- B. Exibir todos os pares semente-candidata encontrados; preserva mais contexto, mas pode gerar listas longas para decks maiores.
- C. Agregar evidência por candidata sem identificar pares; UI menor, porém menos explicativa sobre qual carta do deck sustenta a sugestão.
- **Consequência da recomendada:** painel conciso; outros pares fortes não aparecem junto da candidata.

### D3 — Filtros de seção e legalidade da cripta

- **[Recomendada] A.** Exibir cripta e biblioteca por padrão; filtro de seção permite cada seção/ambas. Filtro de grupos começa desligado e, ligado, aplica a regra existente `Deck::Legality`, com `ANY` neutro.
- B. Separar resultados em seções fixas e sempre aplicar compatibilidade da cripta; evita opção de filtro, mas esconde escolhas em drafts temporários ilegais.
- C. Uma única lista mista e nenhum filtro de legalidade; UI mais simples, porém aumenta ruído e não atende ao filtro roadmap solicitado.
- **Consequência da recomendada:** proprietário controla visibilidade dos incompatíveis e a regra se mantém consistente com F3.

### D4 — Indicador de coleção

- **[Recomendada] A.** Marcar candidatas que o proprietário possui, agregando impressões; manter não possuídas visíveis.
- B. Filtrar para mostrar somente cartas possuídas; útil para construir com estoque atual, mas remove recomendações que possam ser desejadas para aquisição.
- C. Não consultar coleção nesta fase; simplifica a query e posterga integração explícita com F2.
- **Consequência da recomendada:** indicador informativo sem afetar ranking ou cobertura das sugestões.

### D5 — Local de entrada e ação

- **[Recomendada] A.** Mostrar seção de sugestões na página de edição/detalhe do deck próprio; selecionar uma carta a partir dali é ação explícita separada e não muda o deck por conta própria.
- B. Abrir uma página dedicada acessível por link no editor; deixa a página de edição menor, mas acrescenta navegação.
- C. Adicionar automaticamente a carta ao selecionar uma sugestão; reduz passos e pode modificar o rascunho sem intenção inequívoca.
- **Consequência da recomendada:** mantém a inspeção perto da lista e o controle de escrita com o proprietário.

### D6 — Desempenho e armazenamento da análise

- **[Recomendada] A.** Fazer consulta agregada SQL sob demanda com relações/indexes atuais; medir a consulta e só propor índice adicional ou tabela derivada se a medição indicar necessidade.
- B. Criar tabela materializada de pares e atualizá-la em reimportação TWDA; leituras mais previsíveis, à custa de migração, atualização e reconciliação com catálogo.
- C. Calcular pares em Ruby após carregar linhas TWDA; implementação inicial direta, mas transfere mais dados e pode consumir memória/tempo com crescimento do corpus.
- **Consequência da recomendada:** sem estado duplicado e com menos operações de ciclo de vida; os tempos de consulta devem ser medidos durante Design/implementação.

## Agent's Discretion

Nenhuma opção foi confirmada pelo usuário nesta etapa. Os padrões marcados como recomendados estão registrados como premissas revisáveis, não como decisão permanente.

## Declined / Undiscussed Gray Areas → Assumptions

- O conjunto exato de base para frequência será o dos decks TWDA que contêm qualquer semente do deck em edição; está descrito em D1 para que a porcentagem tenha denominador explícito.
- Empates no par explicativo serão resolvidos pelo nome normalizado da semente, para resultado estável.
- Filtros desconhecidos ou inválidos usarão valores padrão em vez de alterar a consulta; são controles de navegação, não entrada de dados persistida.
- Linhas TWDA com `card_id` nulo serão ignoradas apenas nas relações que dependem da carta não resolvida, preservando os demais suportes válidos.

## Specific References

As referências de implementação observadas estão listadas em Research Findings; não há referência visual externa solicitada.

## Deferred Ideas

- Ponderação de sugestões por estilo pessoal: F6 (`player-style`).
- Ranking semântico ou por popularidade não condicionado pelo deck em edição: fora do escopo de F5.

## Aprovação (modo autônomo)

Usuário ausente. Spec considerada aprovada por antecipação (`validate_spec --strict` sem erros, sem gaps abertos). D1..D6 adotam a opção recomendada (primeira de cada decisão) após o prazo de ~5 min sem resposta; nenhuma é irreversível de forma difícil.

## Ratificação na revisão (2026-11-29)

Resposta do usuário em questionário no Orquestrador principal. Demanda das mudanças: `.specs/features/usability-adjustments/`.

- Ratificadas sem mudança: as demais decisões adotadas em modo autônomo.
- Mudança em D2: a semente principal continua visível e os demais pares podem ser abertos.
- Mudança em D3: o filtro de grupos legais da cripta passa a vir ligado.
- Mudança em D4: novo filtro opcional "só as que tenho", desligado por padrão; a marcação de posse permanece.
