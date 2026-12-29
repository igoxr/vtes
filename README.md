# VTES

Aplicação Rails para Vampire: The Eternal Struggle (deckbuilder, coleção e simulador).

## Requisitos

- Ruby 4.0.10 (`.tool-versions` para asdf e `.ruby-version`)
- Rails 8.1.4
- Docker: o PostgreSQL com pgvector roda em container (`POSTGRES_PASSWORD=<senha> bin/db-up`; use a mesma senha em `PGPASSWORD`)

## Variáveis de ambiente do PostgreSQL

`config/database.yml` não guarda usuário nem senha. A conexão vem do ambiente:

```sh
export PGHOST=127.0.0.1   # o container do projeto (bin/db-up); o PostgreSQL do host não tem a extensão vector
export PGPORT=5433
export PGUSER=postgres
export PGPASSWORD=<senha>
```

Nunca versione esses valores.

## Simulador de compras

Uso e limites em [docs/deck-simulator.md](docs/deck-simulator.md). Variáveis de ambiente opcionais, lidas a cada simulação:

| Variável | Padrão | Uso |
| --- | --- | --- |
| `DECK_SIM_SAMPLES_DEFAULT` | 10000 | amostras quando o campo fica vazio |
| `DECK_SIM_SAMPLES_MIN` | 1000 | mínimo aceito |
| `DECK_SIM_SAMPLES_MAX` | 100000 | máximo aceito; o custo de cada pedido cresce com ele |
| `DECK_SIM_TOLERANCE_POINTS` | 2 | diferença, em pontos percentuais, entre a estimativa e o valor exato a partir da qual a tela avisa |
| `DECK_SIM_MAX_SECTION_CARDS` | 200 | máximo de cartas na cripta ou na biblioteca |
| `DECK_SIM_MAX_DISTINCT_CARDS` | 200 | máximo de cartas diferentes no total; muito acima de 200, o endereço do formulário pode passar do limite do servidor |
| `DECK_SIM_CRYPT_MIN_CARDS` | 4 | mínimo de cartas para o modo cripta; abaixo de 4 (a compra inicial) é inválido |

No deploy, `config/deploy.yml` repassa as variáveis definidas na máquina que publica. Todas são inteiros positivos, com mínimo <= padrão <= máximo. Um valor inválido é trocado pelo padrão e registrado como aviso no log; se a ordem não valer, as três variáveis de amostras voltam ao padrão.

## Base de consulta e containers

Banco (pgvector), Ollama e aplicação rodam em containers; veja [docs/knowledge-base.md](docs/knowledge-base.md). O assistente de chat está em [docs/assistant.md](docs/assistant.md).

## Comandos

- `bin/setup`: instala as gems, prepara os bancos (`vtes_development` e `vtes_test`) e inicia o servidor. Use `bin/setup --skip-server` para não iniciar.
- `bin/dev`: sobe o servidor de desenvolvimento em `http://localhost:3000`. Os e-mails abrem no navegador via `letter_opener`.
- `bin/ci`: gate de qualidade local (Rubocop, auditorias de segurança, Brakeman, testes e seeds). Precisa sair com código 0 antes de cada merge.
- `bin/rails test`: roda só a suíte de testes.

## Versões

A versão está em `VERSION` e o histórico em `CHANGELOG.md` (tela `/changelog`). Como subir a versão e
publicar: [docs/versioning.md](docs/versioning.md).

## Catálogo de cartas (VEKN)

O catálogo vem do ZIP oficial da VEKN (`vtescsv_utf8.zip`, CSVs em UTF-8). Para importar:

```sh
bin/rails catalog:import FILE=/caminho/vtescsv_utf8.zip
```

O ZIP precisa conter as quatro entradas, com estes nomes exatos:

- `vtescrypt.csv`: cartas de cripta
- `vteslib.csv`: cartas de biblioteca
- `vteslibmeta.csv`: requisitos das cartas de biblioteca
- `vtessets.csv`: expansões

As entradas são lidas em memória, sem extrair nada para o disco. Cada entrada pode ter até 10 MB, e o conteúdo inteiro até 25 MB. Entradas e colunas extras geram aviso e são ignoradas.

Mensagens e código de saída:

- Sem `FILE`, o comando mostra `Uso: bin/rails catalog:import FILE=/caminho/vtescsv_utf8.zip` e sai com 1.
- Em caso de sucesso, mostra `Importação concluída: <n> cartas de cripta, <n> de biblioteca, <n> expansões e <n> impressões.` e sai com 0.
- Em caso de falha, mostra `Importação rejeitada; o catálogo publicado não foi alterado.` e sai com 1. Em seguida vem uma linha `Erro: …` por problema, com o arquivo, a linha e o ID quando houver.
- Os avisos aparecem nos dois casos, como linhas `Aviso: …`, e não impedem a importação. Os textos estão em `config/locales/pt-BR.yml` (`catalog.import`).
- Se outra importação estiver em andamento, mostra `Erro: importação em andamento; tente novamente mais tarde`.

Garantias:

- **Nenhuma alteração em caso de falha.** Os quatro arquivos são validados por inteiro antes de qualquer escrita: entradas, UTF-8, cabeçalhos, IDs, disciplinas, expansões e a relação entre os IDs do meta e da biblioteca. Se algo falhar, nada é gravado. A gravação acontece numa única transação, protegida por um advisory lock. Qualquer exceção desfaz tudo, e os leitores continuam vendo o catálogo anterior até o commit.
- **Reimportação idempotente.** Importar o mesmo arquivo de novo mantém as contagens e os IDs das cartas e impressões. Cartas e impressões que saíram da fonte são removidas.

### Extensão `unaccent` do PostgreSQL

A busca sem acentos usa a extensão `unaccent`. A migration `db/migrate/20261121120000_create_card_sets.rb` a habilita com `enable_extension "unaccent"`. No PostgreSQL 13 ou superior, `unaccent` é uma extensão *trusted*: o dono do banco consegue criá-la sem ser superusuário. Para conferir:

```sql
SELECT name, version, trusted FROM pg_available_extension_versions WHERE name = 'unaccent';
```

Antes do primeiro `db:migrate` em produção (ou em qualquer servidor novo):

1. Confirme que o usuário da aplicação é dono do banco, ou que tem `CREATE` nele.
2. Se não tiver, peça a um superusuário que rode `CREATE EXTENSION IF NOT EXISTS unaccent;` no banco da aplicação.
3. Rode `bin/rails db:migrate` e depois a importação acima.
