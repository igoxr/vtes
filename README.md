# VTES

Aplicação Rails para Vampire: The Eternal Struggle (deckbuilder, coleção e simulador).

## Requisitos

- Ruby 4.0.10 (`.tool-versions` para asdf e `.ruby-version`)
- Rails 8.1.4
- PostgreSQL 14 ou superior

## Variáveis de ambiente do PostgreSQL

`config/database.yml` não guarda usuário nem senha. A conexão vem do ambiente:

```sh
export PGHOST=localhost   # ou o diretório do socket Unix, por exemplo /var/run/postgresql
export PGUSER=<usuario>
export PGPASSWORD=<senha>
```

Nunca versione esses valores.

## Comandos

- `bin/setup`: instala as gems, prepara os bancos (`vtes_development` e `vtes_test`) e inicia o servidor. Use `bin/setup --skip-server` para não iniciar.
- `bin/dev`: sobe o servidor de desenvolvimento em `http://localhost:3000`. Os e-mails abrem no navegador via `letter_opener`.
- `bin/ci`: gate de qualidade local (Rubocop, auditorias de segurança, Brakeman, testes e seeds). Precisa sair com código 0 antes de cada merge.
- `bin/rails test`: roda só a suíte de testes.
