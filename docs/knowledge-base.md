# Base de consulta

Índice pesquisável de documentos oficiais, guias e listas da comunidade, textos de carta, rulings e decks TWDA (só fontes públicas).

## Desenvolvimento e testes

O banco é o PostgreSQL com pgvector em container, em `127.0.0.1:5433`; o PostgreSQL do host não serve mais.

```sh
export POSTGRES_PASSWORD=...        # a senha do container
bin/db-up                           # cria ou religa o vtes-db
VTES_SOURCE_PASSWORD=... bin/db-copy          # uma vez: copia o vtes_development do host, sem alterá-lo
export PGHOST=127.0.0.1 PGPORT=5433 PGUSER=postgres PGPASSWORD=$POSTGRES_PASSWORD
bin/rails db:migrate
bin/ollama-up && bin/ollama-pull    # Ollama em 127.0.0.1:11434 e o modelo (2,5 GB)
```

O `bin/ci` não precisa do Ollama: os testes usam um adaptador falso.

## Indexar

```sh
bin/rails knowledge:ingest DOC=rulebook FILE=/caminho/rulebook.html     # ou tournament_rules, judges_guide
bin/rails knowledge:sync                                                # ingere a pasta de fontes e indexa o que falta
bin/rails knowledge:index                                               # cartas, rulings e decks TWDA
bin/rails knowledge:evaluate                                            # Recall@K, Precision@K, MRR, NDCG@K
```

- Os três documentos são as páginas `vekn.net/{rulebook,tournament-rules,judges-guide}` salvas em HTML, versionadas em `resources/knowledge/official/`. A aplicação não as baixa; para atualizar uma, substitua o arquivo.
- O texto das fontes vai ao repositório e à imagem, nunca a uma página pública do app.
- Os rulings exigem antes `bin/rails sources:import_krcg_cards FILE=/caminho/vtes.json`.
- Em produção a rotina roda no agendamento e após a sincronização diária das fontes; em desenvolvimento nada é agendado, use `knowledge:sync`.
- Em CPU (Core Ultra 7 165U), o Rulebook levou 11 min; o corpus inteiro é estimado em cerca de 11 h. Interrompida, a indexação reaproveita o que já calculou.
- Trocar `KNOWLEDGE_EMBEDDING_MODEL` ou a dimensão exige rodar `knowledge:index`; até lá a busca só vê o que já foi recalculado.
- O golden set `db/knowledge/golden_set.yml` é um rascunho para revisão do dono.

## Pasta de fontes

`resources/knowledge/` (`official/`, `guides/`, `card_lists/`) e o `manifest.yml`. Só é indexado o arquivo declarado no manifesto; `.md` ou `.html` sem entrada aparece como não listado.

| Campo | Obrigatório | Valor |
| --- | --- | --- |
| `id` | sim | letras, números, `_` e `-`, único. `rulebook`, `tournament_rules` e `judges_guide` são reservados aos oficiais |
| `path` | sim | caminho relativo, dentro da pasta |
| `title` | sim | título exibido na citação |
| `author` | sim | autoria |
| `language` | sim | `pt-BR`, `en` |
| `category` | sim | `official_rules`, `strategy_guide` ou `card_list` |
| `authority` | sim | `official` (só os três reservados, em `.html`) ou `community` |
| `source`, `url` | não | origem; `url` fica `""` sem o link original |
| `urls` | não | lista das páginas de origem quando são várias; só registro (a citação usa `url`, a principal) |
| `year`, `note` | não | ano e observação |
| `retired` | não | `true`: a fonte continua indexada e fica fora da busca |

Arquivo ausente não retira o que já foi publicado. Arquivo inválido ou grande demais é recusado e a versão publicada permanece.

## Rotina e acompanhamento

A rotina ingere o que mudou (arquivo, entrada ou modelo) e depois indexa cartas, rulings e decks. Só uma execução por vez; esgotado o tempo, ela pausa e a seguinte continua. O estado de cada fonte está em `/admin/knowledge` (administrador ou moderador); só o administrador pede uma execução ali.

## Reconstruir um servidor do zero

1. Clone o repositório e defina `POSTGRES_PASSWORD` e `RAILS_MASTER_KEY`.
2. `bin/stack up --empty`: sobe banco, Ollama e aplicação; o `db:prepare` cria as tabelas e as sementes. Baixar as imagens de container em máquina nova exige autorização do dono.
3. `bin/ollama-pull`: baixa o modelo (2,5 GB). É um passo de provisionamento explícito, também sujeito a autorização; a rotina nunca baixa modelo.
4. Em até uma hora a rotina agendada pede a importação das fontes (cartas, rulings, TWDA) e passa a indexar; a indexação completa leva cerca de 11 h em CPU.
5. Cadastre-se pela aplicação. Produção ainda não envia e-mail, então confirme a conta e conceda o papel:

   ```sh
   docker exec vtes-web bin/rails runner 'User.find_by!(email_address: "...").update!(confirmed_at: Time.current)'
   docker exec vtes-web bin/rails users:grant_role EMAIL=... ROLE=admin
   ```

Usuários, decks e coleções não se reconstroem pelo código: precisam de backup do banco.

## Stack completa

```sh
export POSTGRES_PASSWORD=... RAILS_MASTER_KEY=...
bin/db-up && VTES_SOURCE_PASSWORD=... bin/db-copy vtes_production
bin/ollama-up && bin/ollama-pull
bin/stack up          # aplicação em http://127.0.0.1:8080; --empty para começar sem dados
bin/stack down        # remove os containers, mantém os volumes
```

Só `127.0.0.1` é publicado. O deploy (`config/deploy.yml`) declara os acessórios `db` e `ollama`; nada foi publicado.

## Parâmetros

| Variável | Padrão |
| --- | --- |
| `KNOWLEDGE_OLLAMA_URL` | `http://127.0.0.1:11434` |
| `KNOWLEDGE_EMBEDDING_MODEL` | `qwen3-embedding:4b` |
| `KNOWLEDGE_EMBEDDING_DIMENSIONS` | 1024 |
| `KNOWLEDGE_EMBEDDING_QUERY_TIMEOUT_SECONDS` | 30 |
| `KNOWLEDGE_EMBEDDING_INDEX_TIMEOUT_SECONDS` | 600 |
| `KNOWLEDGE_EMBEDDING_BATCH_SIZE` | 8 |
| `KNOWLEDGE_CHUNK_MAX_CHARS` | 4000 |
| `KNOWLEDGE_MIN_SECTION_RATIO` | 0.8 |
| `KNOWLEDGE_SEARCH_K` | 8 |
| `KNOWLEDGE_CANDIDATES` | 40 |
| `KNOWLEDGE_RRF_K` | 60 |
| `KNOWLEDGE_QUERY_MAX_CHARS` | 500 |
| `KNOWLEDGE_SOURCES_DIR` | `resources/knowledge` (o `bin/stack` não a repassa: vale a pasta da imagem) |
| `KNOWLEDGE_SYNC_SCHEDULE` | `every hour at minute 30` |
| `KNOWLEDGE_SYNC_BUDGET_MINUTES` | 50 |
| `KNOWLEDGE_SYNC_MAX_FILE_BYTES` | 5242880 |
