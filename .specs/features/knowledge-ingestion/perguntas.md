# I4.1: perguntas ao dono

Resposta curta basta, por exemplo "todas as recomendações" ou "Q5 = B".

## Q1. Os guias e o regulamento são de terceiros. Onde ficam os arquivos?

- **A (recomendada).** Só locais: `resources/knowledge/` no gitignore e no dockerignore, com README e manifesto de exemplo versionados; o `bin/stack` monta a pasta só para leitura. Nada de terceiros é publicado. Em outra máquina você precisa copiar a pasta, e o backup é seu.
- **B.** Versionados no git. Chegam a qualquer clone e à imagem. O texto passa a ser redistribuído por quem tiver o repositório, e apagar do histórico depois exige reescrevê-lo. Contraria a Q7 da I4 para o texto oficial.
- **C.** Versionar só os seus três `.md` e manter os PDFs e o HTML oficial locais. Os `.md` são resumos de textos de terceiros e cairiam no risco de B.

## Q2. Onde é o staging e como o índice nasce lá?

Diga se o staging é (a) esta máquina, (b) outra máquina em que você copia arquivos, ou (c) outra sem acesso seu.

- **A (recomendada, se for esta máquina).** A rotina calcula o índice no próprio staging, em janelas (Q9). Sem passo manual; o índice completo fica pronto em cerca de 14 h de relógio (11 h de cálculo em janelas de 50 min).
- **B.** Copiar o banco do desenvolvimento já indexado. Evita o cálculo, mas é um passo manual, só funciona com o destino vazio e o `bin/db-copy` precisa mudar: o `pg_dump` do host é 14, o banco é 17, e o dump teria de rodar dentro do container.

Em outra máquina, o modelo de embeddings (2,5 GB) e as imagens teriam de ser baixados lá: isso pede sua autorização. Em (c), a pasta montada não serve e a entrada dos arquivos precisa ser redesenhada.

## Q3. O rulebook em PDF é a mesma versão (1.1, outubro de 2023) do HTML que a I4 já usa. O que fazer com ele?

- **A (recomendada).** Não indexar; fica em `originals/`. O HTML segue canônico, com seções e referências que o golden set já usa.
- **B.** Converter e indexar como segunda fonte oficial. Cada regra aparece duas vezes e ocupa as vagas do resultado.
- **C.** Substituir o HTML pelo PDF convertido. Ganha número de página; exige revisar 56 páginas em duas colunas e refazer as referências do golden set.

## Q4. A pasta também tem o rulebook PT-BR, que você não pediu. Entra?

- **A (recomendada).** Não.
- **B.** Entra como tradução oficial. Ajuda perguntas em português, duplica a regra e pede conversão e revisão de 56 páginas.

## Q5. O seu guia condensado resume Williams e Scribner, cujos PDFs também estão na lista. O que indexar?

- **A (recomendada).** Os cinco arquivos (três `.md` e dois PDFs convertidos), como você listou. Mais detalhe, inclusive em inglês; a mesma ideia pode aparecer duas vezes no resultado, e os PDFs são anteriores a erratas e banimentos.
- **B.** Só os três `.md`; os PDFs ficam guardados. Menos ruído e sem conversão, perde o detalhe dos originais.

## Q6. Como um guia aparece na busca e na citação?

A spec guarda-chuva (Q10) deixou fontes da comunidade fora do MVP, e a I4 (KNW-10) só permite documentos oficiais, cartas, rulings e TWDA. Sua demanda muda as duas; confirme.

- **A (recomendada).** Nível L4 (comunidade). Entra em qualquer busca; em pergunta de regra fica sempre abaixo do oficial; a citação traz autor, ano, aviso do manifesto e "não oficial".
- **B.** Como A, mas guia nunca aparece em pergunta de regra. Mais seguro; perguntas mistas ("como funciona e quando usar") perdem a parte de estratégia.
- **C.** Nível L3, junto dos decks TWDA. Guias antigos passam a valer como resultado de torneio.

## Q7. Como um arquivo novo é reconhecido?

- **A (recomendada).** Precisa de entrada no `manifest.yml`; sem ela aparece como "sem manifesto". Autoria e autoridade nunca são adivinhadas.
- **B.** Entra sozinho, com título do primeiro cabeçalho e autoridade "comunidade". Menos trabalho; citação sem autor e qualquer rascunho na pasta é indexado.

Nos três `.md` o manifesto exige um autor. Como creditar: diga o nome, ou aceite "compilação do dono a partir do Codex of the Damned e outros" (recomendado; nas cartas de cripta, também os dados do vtescsv).

## Q8. Quando a rotina roda?

- **A (recomendada).** De hora em hora (variável), depois do sync diário das fontes e por `bin/rails knowledge:sync`. Sem mudança, não faz nada visível.
- **B.** Uma vez por dia, de madrugada. Arquivo novo espera até um dia.
- **C.** Só por comando ou botão. Não atende o staging sem operador.

## Q9. O índice completo leva cerca de 11 h. Como executar? (Guias: estimativa de menos de 1 h.)

- **A (recomendada).** Janelas de 50 min (variável), uma por hora, arquivos novos primeiro. O índice completo leva cerca de 14 h de relógio; um guia novo entra em até cerca de 2 h mesmo durante ele; o que já foi calculado não se perde em reinício. Cartas, rulings ou TWDA só são publicados quando o conjunto termina.
- **B.** Rodar até o fim. Termina antes; um guia novo espera o índice grande acabar.
- **C.** Só de madrugada (por exemplo 0h às 6h). Poupa a máquina de dia; o primeiro índice leva duas noites.

Em qualquer opção, enquanto o índice roda o Ollama em CPU é disputado com as consultas (limite de 30 s): a busca pode cair para o modo só textual. C reduz isso durante o dia.

## Q10. Como você vê o estado?

- **A (recomendada).** Página `/admin/knowledge` (admin e moderador) com estado por fonte e botão "Sincronizar agora" (admin).
- **B.** Página só de leitura.
- **C.** Só log e `bin/rails`. Exige shell no staging.

## Q11. Como retirar uma fonte do índice?

- **A (recomendada).** Só com `retired: true` no manifesto. Apagar o arquivo não retira nada, então uma pasta não montada não esvazia o índice. As versões ficam guardadas.
- **B.** Apagar o arquivo retira os trechos. Mais intuitivo; um engano de montagem retira tudo.

## Q12. "Nunca pode acontecer": aceita a lista?

N1 ausência de arquivo ou pasta retirar trechos; N2 execução falha substituir o publicado; N3 guia acima da regra oficial; N4 manifesto tornar oficial um arquivo da comunidade; N5 arquivo de terceiros no git ou na imagem; N6 apagar versão anterior; N7 a rotina baixar modelo, imagem ou documento.

- **A (recomendada).** Aceitar.
- **B.** Aceitar com acréscimos (diga quais).

## Q13. Versão 0.5.0, CHANGELOG sem data e com texto neutro?

- **A (recomendada).** Sim.
- **B.** Outra versão.
