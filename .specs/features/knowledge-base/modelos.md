# Embeddings: modelos multilíngues no Ollama (SP-4, levantamento)

2026-12-28. Só fontes públicas; nenhum modelo foi baixado nem medido.

## Qualidade publicada

MTEB multilíngue, tabela do fabricante do Qwen (leaderboard de 2025-05-24, pesos sem quantização):

| Modelo | Recuperação | Média |
| --- | --- | --- |
| bge-m3 (referência) | 54,60 | 59,56 |
| qwen3-embedding 0.6B | 64,64 | 64,33 |
| qwen3-embedding 4B | 69,60 | 69,45 |
| qwen3-embedding 8B | 70,88 | 70,58 |

Ficha da Snowflake (arctic-embed-l-v2.0, o `snowflake-arctic-embed2`), contra o bge-m3: BEIR 55,6 × 48,8; MIRACL 55,8 × 56,8; CLEF 52,9 × 40,8.

Nenhuma ficha separa o resultado em português, e nenhuma mede as versões quantizadas do Ollama. Os números são do fabricante; o golden set é quem decide.

## Custo

| Modelo (tag) | Dimensão | Disco | RAM (estimativa) | Contexto no Ollama | Licença | Indexação inicial (estimativa) |
| --- | --- | --- | --- | --- | --- | --- |
| `bge-m3` | 1024 | 1,2 GB | 2 GB | 8K | MIT | 1 a 3 h |
| `qwen3-embedding:0.6b` | até 1024 | 639 MB | 1 a 2 GB | 32K | Apache 2.0 | 1 a 3 h |
| `qwen3-embedding:4b` | até 2560 | 2,5 GB (q4) / 4,3 GB (q8) | 4 a 6 GB | 40K | Apache 2.0 | 6 a 20 h |
| `qwen3-embedding:8b` | até 4096 | 4,7 GB (q4) / 8 GB (q8) | 7 a 10 GB | 40K | Apache 2.0 | 12 a 40 h |
| `snowflake-arctic-embed2` | 1024 | 1,2 GB | 2 GB | 8K | Apache 2.0 | 1 a 3 h |

Disco, contexto, dimensão e licença vêm das páginas `ollama.com/library/<modelo>` e das fichas no Hugging Face. RAM e tempo são estimativas sem medição, com erro possível de 3 vezes.

Base do tempo: máquina sem GPU (Core Ultra 7 165U, 30 GB); cerca de 1,4 milhão de tokens em uns 9,5 mil trechos (cartas 709 mil caracteres, comentários TWDA 925 mil, mais nomes de cartas e documentos). A indexação completa acontece uma vez; depois só muda o que mudou (KNW-15).

## Descartados

- `embeddinggemma` e `granite-embedding:278m`, `nomic-embed-text-v2-moe`: modelos pequenos, não avaliados: não foram levantados números comparáveis (a ficha do `embeddinggemma` exige login). O `embeddinggemma` tem contexto de 2K.
- `jina-embeddings-v3`: não está na biblioteca oficial do Ollama.

## Recomendação

`qwen3-embedding:4b` q4_K_M com `dimensions=1024` (índice menor). Sem quantização, a tabela dá +15 pontos de recuperação sobre o bge-m3 e +5 sobre o 0.6B; o 8B rende +1 sobre o 4B pelo dobro do custo. A perda com q4 e com 1024 dimensões não foi medida. Com busca exata, 2560 também é possível: 1024 é escolha de tamanho e velocidade. O Qwen pede uma instrução prefixada só na consulta (1% a 5% de diferença, segundo a ficha); o design trata no adaptador.
