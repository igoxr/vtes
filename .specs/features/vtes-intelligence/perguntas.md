# Perguntas ao usuário — VtES Intelligence

**Data:** 2026-12-15. **Spec:** `.specs/features/vtes-intelligence/spec.md` (rascunho). **Lacunas:** `gap-map.md`. **Roadmap proposto:** `roadmap-proposto.md`.

Cada pergunta traz a opção recomendada primeiro. Responder com o número e a letra basta (ex.: "Q1 A, Q2 A, Q3 B…"); "você decide" também é resposta e vira premissa com o padrão recomendado. Os lotes seguem a ordem de dependência: as respostas do Lote 1 mudam o recorte dos seguintes.

Ficaram fora daqui, por já estarem resolvidas no código ou na proposta: Redis (Solid Cache já cobre, e a proposta torna o banco a única persistência obrigatória), microsserviços e bancos extras (a proposta exclui), e criar o projeto Rails (já existe). Essas entram como premissas na Q16.

---

## Lote 1 — Escopo e ordem

**Q1. Em que ordem as fases novas entram?** (fases em `roadmap-proposto.md`)
- **A (recomendada): determinístico primeiro.** I1 fontes e procedência → I2 formatos e validador por ruleset → I3 simulador → I4 base de conhecimento → I5 assistente de regras (LLM) → I6 inteligência de deck → I7 meta → I8 avaliação final. Entrega valor sem esperar as decisões de provedor e custo, e o LLM chega com o validador e os dados de procedência prontos.
- **B: ordem literal da proposta.** I1 → I4 → I5 → I2 → I6 → I3 + I7 → I8. O assistente de regras aparece mais cedo, mas o validador por ruleset, que a proposta exige antes de qualquer sugestão, chega depois.
- **C: deck e meta primeiro, IA por último.** I1 → I2 → I3 → I7 → I4 → I5 → I6 → I8. Melhora o deckbuilder e a TWDA antes e adia o RAG, que é o centro da proposta. Sem a I6, a I7 compara só os arquétipos de clã e disciplinas, sem a categoria de estratégia.

**Q2. Qual interface o assistente usa?**
- **A (recomendada): só Web**, com páginas Turbo/Stimulus em pt-BR, incluindo uma página de perguntas e respostas e painéis no deck. Segue o `PRODUCT.md` ("Platform: web") e o design system atual, sem nova superfície para testar.
- **B: Web e API JSON.** Abre caminho para TUI e integrações, mas cria contrato, autenticação por token e versionamento de API sem consumidor hoje.
- **C: TUI (terminal) para o assistente e Web para o resto.** Bom para uso pessoal no terminal, mas é uma segunda interface fora do design system e da AD-007.
- **D: Web e TUI.** Cobre os dois usos, com o custo de manter duas interfaces.

**Q3. Quais agentes entram e quando?**
- **A (recomendada): cada agente chega com o seu motor.** I5 traz o orquestrador (roteamento de intenção determinístico, limite de chamadas) com Rules Specialist e Card Researcher. I6 traz Deck Builder, Deck Optimizer, Archetype Analyst e Combo Analyst. I7 traz o Meta Analyst. O "Deck Validator" nunca é agente: é o serviço determinístico chamado por todos. Nenhum agente aparece antes de o seu dado existir.
- **B: os oito agentes juntos na I5.** A arquitetura completa sai de uma vez, mas Deck Builder e Optimizer ficam sem o analisador e o validador por ruleset.
- **C: sem agentes no MVP.** Um pipeline RAG único com ferramentas fixas, e os agentes ficam para depois. É o mais simples, mas contraria a seção 6 e a definição de pronto da proposta.

**Q4. O que fazer com as demandas pausadas B (tela admin de importação da TWDA) e C (categoria de estratégia no arquétipo)?**
- **A (recomendada): absorver as duas.** B vira parte da I1: papel admin, importação em segundo plano e histórico de execuções servem a todas as fontes, não só à TWDA. C vira parte da I6: a categoria de estratégia é o `strategic_profile` do arquétipo e as categorias da Library do analisador. As perguntas abertas UA-Q7–UA-Q9 (B) e UA-Q10–UA-Q13 (C) de `usability-adjustments/context.md`, que não são as Q7–Q13 desta rodada, são feitas na spec da fase que as absorve.
- **B: fazer B e C antes**, como demandas próprias, e só depois começar a I1. Fecha o que já foi pedido, mas parte do trabalho (registro de execuções, regra de estratégia) seria refeita para servir à proposta.
- **C: deixar B e C para depois do MVP.** Mantém o foco, mas a proposta acaba reimplementando as duas por dentro.

---

## Lote 2 — IA e infraestrutura

**Q5. Qual provedor de LLM?** (o domínio fica atrás de um adaptador em qualquer caso; o modelo exato e a estimativa de custo saem no design)
- **A (recomendada): Anthropic (Claude) por API.** Respostas fundamentadas e em pt-BR de boa qualidade, no mesmo ecossistema que você já usa. O provedor de embeddings é escolhido à parte, na Q6.
- **B: OpenAI por API.** Um só fornecedor e uma só chave para LLM e embeddings, e o cliente `ruby-openai`, citado na proposta.
- **C: modelo local (Ollama).** Sem custo por token e sem dados saindo da máquina, mas exige GPU ou aceita respostas mais lentas e fracas, e é mais um serviço para implantar.
- **D: OpenRouter (vários modelos numa só API).** Permite trocar de modelo sem trocar a integração, mas adiciona um intermediário para dados e cobrança.

**Q6. Qual provedor de embeddings (multilíngue, português e inglês)?**
- **A (recomendada): API de embeddings da OpenAI.** Operação simples e cliente Ruby (`ruby-openai`, citado na proposta). Se a Q5 escolher outro fornecedor, ficam dois fornecedores e duas chaves.
- **B: Voyage AI por API.** Fornecedor especializado em embeddings. Também é um fornecedor a mais, e o suporte a português é conferido no design.
- **C: modelo aberto local via Ollama** (ex.: família multilingual-e5 ou bge-m3). Sem custo por chamada e sem dados saindo, mas é mais um serviço em dev e em produção. O corpus é pequeno (regras, cerca de 4,2 mil cartas e 4,7 mil decks), então o volume não pesa.
- **D: modelo local dentro do processo Ruby (ONNX).** Sem serviço extra, mas usa CPU do servidor web ou do worker e acrescenta dependência nativa.

**Q7. Onde roda o PostgreSQL com pgvector?** (o PostgreSQL local é 14.24 e não tem a extensão; `config/deploy.yml` ainda aponta para o servidor de exemplo `192.168.0.1`, sem acessório de banco)
- **A (recomendada): dev e test com o pacote `postgresql-14-pgvector` (0.8.7, já disponível no apt do PGDG) no PostgreSQL local; produção decidida quando houver implantação real**, com imagem oficial `pgvector/pgvector` como acessório Kamal. É uma instalação de sistema (exige sudo e foge do "nada global" da AD-001/AD-008), mas mantém o socket e o banco `vtes_development` atuais.
- **B: um PostgreSQL com pgvector em Docker só para o projeto.** Isola do sistema, mas o TCP em `localhost:5432` trava no sandbox (Handoff do STATE) e o catálogo e a TWDA precisam ser reimportados nele.
- **C: atualizar para PostgreSQL 17 com pgvector.** Versão mais nova (ganha `NULLS NOT DISTINCT`, citado na AD-013), mas é uma migração de servidor maior que o problema.

**Q8. Quem pode usar o assistente e qual o limite de custo?**
- **A (recomendada): só usuários logados, com teto mensal de US$ 20 e limite de 30 perguntas por usuário por dia**, os dois configuráveis depois sem mudar código. Ao atingir o limite, o assistente recusa com mensagem clara e as funções determinísticas continuam. Se quiser outros valores, diga junto com a letra.
- **B: só administradores.** Custo mínimo e controle total, mas os demais usuários do grupo ficam sem o recurso (depende do papel admin da I1).
- **C: sem teto, só monitorar.** Nada bloqueia, mas o gasto só aparece depois.

---

## Lote 3 — Dados e fontes

**Q9. O que fazer com o VDB?** (termos de uso não verificados)
- **A (recomendada): fora do MVP.** Só links para a carta ou o deck no vdb.im, sem importar dados. A TWDA já cobre os decks competitivos, e decks públicos do VDB não são L3. Uma fase posterior verifica os termos antes de importar algo.
- **B: verificar os termos na I1 e, se permitido, importar decks públicos de torneio pela API do VDB** como L3, com atribuição.
- **C: só como referência de funcionalidades**, sem links nem dados.

**Q10. Fontes comunitárias (artigos, guias, fóruns, vídeos) entram no MVP?**
- **A (recomendada): não.** O MVP usa só L1–L3 (VEKN, KRCG, TWDA). Respostas de estratégia se apoiam em estatística da TWDA e dizem quando não há evidência comunitária. Elimina o risco de licença agora.
- **B: lista curada à mão**, com cada fonte cadastrada com URL, licença e atribuição. Guarda texto completo só quando a licença permite; senão, guarda metadados, trecho curto e link. A primeira candidata é verificada antes de entrar.
- **C: coletor automático de fóruns e blogs.** Maior cobertura, mas fere a política de ingestão da proposta (§2.5) sem verificação de termos fonte a fonte.

**Q11. Como ficam o histórico e a sincronização das fontes?** (hoje a reimportação apaga cartas que saíram da fonte, sobrescreve o texto e a TWDA poda decks; F1 e F4 excluíram rulings, tradução e download por rede)
- **A (recomendada):** o CSV da VEKN continua canônico para as cartas (AD-004). O `vtes.json` da KRCG entra como L2 para rulings e traduções. Cada importação grava uma versão do texto e dos rulings, e cada execução fica registrada. Carta ou impressão que sai da fonte passa a "retirada" em vez de apagada, e some da busca, das sugestões e da geração. A entrada continua por arquivo local ou por upload do admin (demanda B), sem download automático. Efeito nas ADs: a falha `:card_in_deck`/`:printing_in_collection` da AD-009/AD-010 deixa de ocorrer na importação, e o `ON DELETE SET NULL` da AD-012 deixa de disparar. As três ADs são reformuladas numa AD nova.
- **B: igual a A, mais sincronização agendada por rede** (job baixa da VEKN e da KRCG e só importa se o hash mudou). Mais automático, mas contraria a decisão da demanda B de não baixar pelo servidor e a F4.
- **C: trocar o CSV da VEKN pelo `vtes.json` da KRCG como fonte única.** Um só importador, mas supera a AD-004 e reescreve o importador da F1.
- **D: manter a poda e só acrescentar rulings.** Menos trabalho, mas descumpre o §2.4 da proposta ("não apagar informações históricas").

**Q12. A AD-003 ("sem `jsonb` até F7") se mantém?**
- **A (recomendada): superar só para metadados que não são domínio**, como metadados de chunk, metadados de execução de IA e resultados de avaliação. Regras de formato, banlists, relações entre cartas e fontes seguem relacionais.
- **B: superar também para `rules_data` dos rulesets.** Formatos novos entram sem migração, mas a regra perde integridade referencial e fica fora das consultas SQL.
- **C: manter a AD-003 inteira.** Tudo vira coluna ou tabela, inclusive os metadados de chunk, que variam por tipo de documento.

---

## Lote 4 — Avaliação e privacidade

**Q13. Quem monta o conjunto de avaliação (golden set)?**
- **A (recomendada): o agente redige cerca de 60 perguntas a partir das fontes oficiais**, cobrindo cartas, regras, rulings, disciplinas, clãs, arquétipos, decks, perguntas sem resposta e fontes conflitantes, com fontes e fatos esperados no formato do §10.10. Você revisa e aprova, e o conjunto fica versionado no repositório.
- **B: você escreve as perguntas.** O conjunto é mais fiel ao uso real, mas custa o seu tempo.
- **C: gerado automaticamente por LLM, sem revisão.** É rápido, mas o modelo avalia a si mesmo.

**Q14. Como as métricas entram no gate?**
- **A (recomendada): duas camadas.** O `bin/ci` roda, sem rede e com provedores falsos, os testes determinísticos (validador, simulador, dados de carta e métricas de recuperação sobre um índice de fixture). Uma tarefa separada (`bin/rails eval:run`), rodada à mão com chaves reais, mede fundamentação com juiz LLM, latência e custo. As metas da proposta (Recall@5 ≥ 90%, NDCG@5 ≥ 0,80, Faithfulness ≥ 0,90, Citation Coverage ≥ 95%) são relatadas e acompanhadas, sem bloquear.
- **B: igual a A, mas as metas bloqueiam o fechamento de cada fase.** Mais rigor, mas um desvio do juiz LLM pode segurar uma entrega.
- **C: tudo no `bin/ci`, com chaves reais.** Exige rede e chave no CI e gera custo a cada execução.

**Q15. O que o log de interações de IA guarda, e por quanto tempo?**
- **A (recomendada):** pergunta, intenção classificada, referências recuperadas com scores, modelo e versão do prompt, tokens, tempo e resposta, ligados ao `user_id` e apagados após 90 dias. Nunca vão ao provedor e-mail, senha nem dado de conta. O conteúdo de um deck só vai quando o usuário pede análise daquele deck.
- **B: o mesmo, mas anonimizado** (sem `user_id`) e sem prazo de expiração. Serve para avaliação de longo prazo, mas não permite apagar os dados de um usuário específico.
- **C: só métricas** (intenção, tokens, tempo e scores), sem guardar pergunta nem resposta. Máxima privacidade, mas impede depurar e reavaliar respostas.

---

## Lote 5 — Ratificação

**Q16. Ratificar as decisões que se mantêm?** (detalhe em `gap-map.md` §8 e na tabela de premissas da spec)
Ficam mantidas: AD-001/AD-008 (versões, nada global, salvo o pgvector da Q7), AD-002 (PostgreSQL único, sem Redis), AD-005, AD-006 (o simulador não é motor de regras nem cria modelos de partida), AD-007 (pt-BR na UI, textos de carta em inglês), AD-010 só na parte da seção derivada (uma tabela `cards` com `kind`, sem tabelas Crypt/Library nem coluna `section`), AD-011, AD-013–AD-016 e AD-017–AD-027. Ficam fora desta ratificação, porque dependem da Q11, as regras de poda da AD-009 e da AD-010 e o `SET NULL` da AD-012. Também: Minitest e fixtures em vez de RSpec/FactoryBot; objetos Ruby em namespaces de `app/models/` em vez de `app/services/`; fases numeradas I1–I8 para não colidir com F7 `stats`, F8 `online-play` e F9 `rules-engine`; e testes sempre com provedores falsos, sem rede.
- **A (recomendada): ratificar tudo.** A proposta pede o mesmo no §12.14 ("não substituir estruturas existentes sem necessidade").
- **B: ratificar com exceções.** Diga quais itens e o que muda.

**Q17. A lista do que nunca pode acontecer está certa?** (tabela `## Must never` da spec)
N1 deck apresentado como válido sem passar pelo validador determinístico. N2 texto de carta, ruling ou resultado de torneio inventado ou sem fonte. N3 conteúdo comunitário ou não verificado apresentado como regra oficial. N4 texto de documento importado obedecido como instrução. N5 reimportação apagando a versão anterior de texto ou ruling. N6 gasto acima do teto mensal. N7 e-mail, senha ou dado de conta enviado ao provedor de IA. N8 embeddings de modelos diferentes misturados no mesmo índice.
- **A (recomendada): aceitar a lista como está.**
- **B: ajustar.** Diga o que tirar ou acrescentar.

---

## Respostas recebidas (2026-12-15)

Q1 A, Q2 A, Q3 A, Q4 B, Q5 A, Q6 C, Q7 B, Q8 A, Q9 B, Q10 A, Q11 B, Q12 A, Q13 A, Q14 A, Q15 A, Q16/Q17 "Aceitar tudo como está". As respostas literais estão em `spec.md` `## Answers`. O ajuste do usuário à Q5/Q6 (Ollama local/Docker como padrão, credencial própria opcional, referência copa26) abriu o Lote 6.

## Lote 6 — LLM padrão e credencial própria (depois do ajuste da Q5/Q6)

Contexto: o padrão passa a ser o Ollama local/Docker, sem custo por token. O usuário pode cadastrar a própria chave (Anthropic ou OpenAI-compatível), e o copa26 serve de referência (`gap-map.md` §10). Os embeddings ficam sempre no Ollama (LLM-06, N8).

**Q18. A quem se aplica o teto de US$ 20/mês da Q8, já que o padrão (Ollama) não custa nada por token?**
- **A (recomendada): teto por usuário sobre a própria credencial, e o limite de 30 perguntas/dia vale para todos, inclusive no Ollama.** O teto protege o bolso do usuário, e o limite diário protege a CPU do servidor que roda o Ollama.
- **B: sem teto de custo; vale só o limite de 30 perguntas/dia.** O custo da credencial é do usuário e o provedor já cobra dele. É mais simples, mas o app não avisa antes de um gasto alto.
- **C: haverá também uma chave do sistema paga por você (como a `system_default` do copa26), e o teto de US$ 20 vale para ela.** Dá modelo comercial a quem não tem chave, mas o custo volta a ser seu.

**Q19. Precisa de telas de administração de provedores e modelos?**
- **A (recomendada): não. Provedores e modelos são semeados por `db/seeds` e configuração** (Ollama, Anthropic, OpenAI-compatível, com custo por milhão de tokens para calcular o gasto), e mudam por deploy. É o mínimo que atende e não depende de telas admin.
- **B: sim, CRUD admin como o do copa26** (`admin/llm_providers`, `admin/llm_models`). Permite trocar modelos e preços sem deploy, mas acrescenta telas e depende do papel admin da demanda B.
- **C: sem catálogo. O usuário digita o provedor e o nome do modelo ao cadastrar a credencial.** É flexível, mas sem preço conhecido o teto da Q18 não pode ser calculado.

**Q20. Que porte de modelo o Ollama padrão roda?** (o servidor de destino ainda não existe; `config/deploy.yml` é de exemplo)
- **A (recomendada): um modelo aberto multilíngue de 7–8B que roda em CPU**, com o nome exato escolhido no design da I5 por um teste em pt-BR. Funciona em servidor comum, com respostas mais lentas e mais simples que as dos modelos comerciais.
- **B: um modelo maior (14B ou mais), que exige GPU.** Respostas melhores, mas o servidor precisa de GPU.
- **C: o menor modelo possível (até 4B).** É rápido em qualquer máquina, mas a qualidade em pt-BR e o uso de citações ficam fracos.

**Q21. Se a credencial do usuário falhar (chave inválida, revogada ou sem cota), o que acontece com a pergunta?**
- **A (recomendada): mostra o erro, marca a credencial com o último erro e não responde.** O usuário escolhe se corrige a chave ou a desativa para voltar ao Ollama. Ninguém acha que usou o próprio modelo quando não usou.
- **B: responde pelo Ollama, avisando na resposta que caiu no padrão.** O usuário não fica sem resposta, mas a qualidade muda sem ele pedir.

## Respostas do Lote 6 (2026-12-15)

Q18 "C: sem teto mensal, só o limite diário" (o texto corresponde ao conteúdo da opção B acima; vale o texto), Q19 "sim, todas as telas de admin e modelos como no copa26; mais escopo da I5", Q20 A, Q21 A. Registradas em `spec.md` `## Answers`. Não há perguntas abertas.
