# I4 knowledge-base: perguntas ao dono

Levantado em 2026-12-28. "Rec." é a recomendação.

## Fatos que mudam decisões antigas

- O PostgreSQL do host (14.24) não tem `vector`. O pacote `postgresql-14-pgvector` existe no apt, mas é instalação global.
- Há `docker`, sem o plugin `docker compose` (o SP-7 pede `compose.yml`).
- Ollama 0.21.2 instalado no host, parado, sem nenhum modelo de embeddings.
- Volume: 4212 cartas, 4736 decks TWDA e algumas centenas de seções. Cerca de 10 mil trechos.
- `vtes_development` tem 0 rulings e 0 traduções: a fonte L2 precisa de uma importação da KRCG (download gratuito).
- Máquina: 14 núcleos, 30 GB de RAM.

## Q1. Onde ficam os vetores?

- **A (rec.) pgvector em Docker** (confirma AD-034). Depois do merge, `main` e todo worktree passam a exigir o container ligado; o comando do gate muda; o `vtes_test` atual deixa de servir.
- **B pgvector no PG 14 do host** (`apt install`, com sudo). Gate quase não muda; contraria o "nada global" (AD-001/008) e a AD-034.
- **C tabela comum** (`real[]`, similaridade calculada em Ruby). Sem extensão, gem ou Docker; muda o KNW-09 e a AD-034; latência com 10 mil trechos precisa ser medida; troca posterior exige reindexar.

Junto com A: autoriza baixar a imagem `pgvector/pgvector` (Docker Hub, gratuito) para o SP-7? Sem `compose`, **rec.:** script `bin/db-up` com `docker run` e volume nomeado, porta fora da 5432 (o TCP em 5432 trava no sandbox). Alternativa: instalar o plugin compose (instalação global).

## Q2. O que vai para o banco novo?

- **A (rec.)** copiar o `vtes_development` inteiro (dump e restore locais; o original fica intocado).
- **B** só reimportar catálogo e TWDA (texto da AD-034): usuários, decks, coleções e configuração de estratégias não vão junto.

## Q3. Embeddings: provedor, modelo, custo e chave

- **A (rec.) Ollama local com `bge-m3`** (1024 dimensões, multilíngue, cerca de 1,2 GB). Custo zero, sem chave, nenhum texto sai da máquina. Indexação inicial em CPU pode levar dezenas de minutos (a medir no SP-4).
- **B Ollama com `multilingual-e5`** ou outro menor: mais rápido, tende a recuperar pior.
- **C provedor externo** (OpenAI, Voyage etc.): melhor qualidade possível, mas tem custo, exige chave e envia documentos e perguntas a terceiro. Reabre AD-038.

Autoriza baixar o modelo (gratuito) para o SP-4? Sem isso, modelo, dimensão e índice ficam sem prova.

## Q4. Qual Ollama?

- **A (rec.)** o do host, endereço por variável de ambiente. Precisa estar rodando para ingerir e buscar; parado, a busca responde degradada (KNW-07).
- **B** Ollama em Docker (AD-038 admite): isolado, ocupa mais disco.

## Q5. Gem nova?

- **A (rec.) `neighbor`**: registra o tipo `vector` no Rails e dá a busca por distância. Uma dependência a mais, coberta pelo `bundler-audit`.
- **B** sem gem, tipo registrado à mão e SQL próprio: cerca de 30 linhas de código nosso, frágil em upgrade do Rails.
- **C** sem gem, `structure.sql` no lugar do `schema.rb`: diff maior e afeta todas as branches.

Com Q1 = C, a pergunta não se aplica. PDF não precisa de gem.

## Q6. Decks TWDA na recuperação (#45)

- **A (rec.)** um trecho por deck (nome, arquétipo, categorias, descrição, nomes das cartas), devolvido só quando a consulta pede. A I4 não cria a flag nem a tela. Dobra o volume a indexar; a descrição pode citar nomes de jogadores, já públicos na TWDA.
- **B** só busca estruturada (clã, carta, arquétipo), sem embedding: índice menor; a I6 não acha deck por tema livre e reindexa depois.
- **C** deixar para a I6: I4 menor, muda o índice mais tarde.

## Q7. Direitos sobre os documentos oficiais

As páginas declaram "All rights reserved" (material da Paradox usado com permissão pela VEKN).

- **A (rec.)** guardar o texto só no banco local; no repositório, fixtures com texto inventado na mesma estrutura HTML; nenhuma página pública exibe o texto. A I5 cita trecho curto com link.
- **B** versionar trechos reais como fixtures: teste mais fiel, redistribui o texto num repositório público.

## Q8. Como disparar a ingestão?

- **A (rec.)** tarefa rake que baixa o HTML da VEKN e enfileira o job.
- **B** rake lendo arquivo que o operador baixa: nada de rede no código.
- **C** somar ao job agendado da AD-035: atualização automática, mudança de layout da VEKN falha sozinha em produção (a guarda KNW-11 protege).

## Q9. Avaliação no `bin/ci`

- **A (rec.)** embeddings falsos sobre fixtures no `bin/ci` (prova fusão, filtros e métricas, **não** a qualidade semântica); comando local separado mede o golden set com o modelo real, sem bloquear.
- **B** vetores reais pré-calculados e versionados: o CI mede semântica para as fixtures; arquivos grandes, regenerados a cada troca de modelo.

## Q10. Idiomas

- **A (rec.)** documentos e cartas em inglês; pergunta em pt ou en. A busca textual usa `english`, então a pergunta em pt depende da parte vetorial.
- **B** ingerir também os PDFs em português: precisa de gem de PDF, fica em `/images/` (bloqueado pelo `robots.txt`) e pode estar desatualizado.

## Q11. Variáveis de ambiente

**Rec.:** as dez do critério KNW-12, com os padrões lá escritos. Quer mudar nome ou padrão?

## Q12. O que nunca pode acontecer?

**Rec.:** N1 a N6 da spec. Falta algo?

## Versão

**Rec.:** 0.4.0. Sem tela nova, a entrada do `CHANGELOG.md` diz só que o sistema passou a preparar a base de consulta de regras e cartas para o futuro assistente.

## Golden set

A Q13 da guarda-chuva já decidiu: o agente redige cerca de 60 perguntas e o dono revisa. A revisão é necessária antes do fechamento da fase.
