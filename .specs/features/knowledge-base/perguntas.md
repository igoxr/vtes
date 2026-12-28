# I4 knowledge-base: perguntas abertas

Q1 a Q12 foram respondidas em 2026-12-29 (ver `## Answers` da spec). Restam:

## Q13. Qual modelo de embeddings?

Comparação em [modelos.md](modelos.md).

- **A (rec.) `qwen3-embedding:4b` q4_K_M**, 1024 dimensões. 2,5 GB, Apache 2.0. Indexação inicial em horas; a consulta pode passar de 1 s em CPU.
- **B `qwen3-embedding:0.6b`**: 639 MB, indexa em cerca de 1 a 3 horas, consulta rápida. Ainda acima do bge-m3 nos números do fabricante.
- **C `snowflake-arctic-embed2`**: ganho sobre o bge-m3 só em inglês e CLEF; empata ou perde no MIRACL.

Os padrões aprovados na Q11 valiam para o bge-m3. Com um modelo maior, um lote de decks leva minutos: a spec passa a separar o tempo limite da consulta (30 s) e o da indexação (600 s) e reduz o lote de 32 para 8. São provisórios até o SP-4.

Junto: autoriza baixar o modelo escolhido para o SP-4? Se a consulta medida passar de 2 s, o SP-4 mede também o 0.6b e a decisão volta ao dono.

## Q14. Até onde vai "tudo containerizado"?

A frase "subir em ambiente de estejam logo" ficou incompleta: que ambiente (homologação, produção, outro)?

- **A (rec.)** scripts sobem a stack completa (imagem de produção, banco, Ollama) e o `deploy.yml` ganha os acessórios, sem deploy. Desenvolvimento e `bin/ci` seguem com Ruby no host. A stack usa o banco `vtes_production` do container: a cópia também o alimenta (o script recebe o banco de destino); `cache`, `queue` e `cable` nascem vazios. Sem a cópia, a aplicação da stack sobe sem dados.
- **B** também o desenvolvimento e o `bin/ci` em container: imagem de dev nova e gate diferente em toda branch.

## Q15. Downloads

Autoriza `ollama/ollama` (3,5 GB comprimidos) e as imagens base do `Dockerfile` (`ruby:4.0.10-slim`, mais pacotes apt dentro do build)? Sem isso a stack não é testada de verdade.

## Q16. Must never novos

N7 (cópia nunca altera o original nem sobrescreve banco populado) e N8 (banco e Ollama só em `127.0.0.1`). **Rec.:** aceitar.

## Nota: rulings

`vtes_development` tem 0 rulings e 0 traduções. Para indexar a fonte L2 é preciso rodar `sources:import_krcg_cards` com o `vtes.json` da KRCG antes da ingestão.

## Versão

**Rec.:** 0.4.0, com entrada neutra dizendo que o sistema passou a preparar a base de consulta para o futuro assistente.
