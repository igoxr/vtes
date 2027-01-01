# Perguntas dos anexos (item 88)

**Respondidas em 2026-12-31:** opção A em Q6 a Q18 (spec.md `## Answers`).

Responda, por exemplo, "aceito as recomendações" ou "Q7 B, resto A". A opção A é a recomendada.

## Mudam o produto

**Q7. A resposta lê só uma fração do relato.** Com seu tipo de deck, o modelo local lê cerca de 8 de 200 trechos (4%); com chave própria, cerca de 12 (6%). "Joguei poucas ações?" pede a partida inteira, e o assistente não conta ações.
- A: aceitar resposta parcial, com "N de M trechos lidos" na tela e sempre o começo e o fim do arquivo.
- B: só os trechos que casam com a pergunta, sem forçar começo e fim.
- C: não aceitar; rever a resposta 3 (contar por código ou ler o arquivo em várias chamadas), o que muda o escopo.

**Q8. Espaço no modelo local.** Medido nesta máquina: 12000 caracteres levam 148 s só para ler e até uns 7 min numa resposta cheia, contra 10 min de prazo.
- A: 12000 quando há anexo (cerca de 8 trechos).
- B: manter 6000 (cerca de 3 trechos, resposta bem mais rápida).

**Q9. Perguntas seguintes na mesma conversa.**
- A: usam o anexo mais recente.
- B: o anexo vale só para a pergunta que o trouxe.

**Q10. Depois de 90 dias (limpeza de perguntas antigas).**
- A: o anexo é apagado com a pergunta que o trouxe; respostas posteriores mostram "Anexo já apagado".
- B: o anexo dura enquanto a conversa existir.

**Q13. Chave própria.**
- A: trechos vão ao provedor da chave, com aviso junto ao composer.
- B: pergunta com anexo não usa chave própria (vai só ao modelo local, com aviso).

## Padrões, corrija se discordar

**Q6. Busca nos trechos.**
- A: por palavras, instantânea.
- B: por significado (embedding); cerca de 8 min para o seu relato nesta máquina, não cabe no prazo atual.

**Q11. Fato tirado do anexo.** (revisada em 2026-12-31: Inferência; ver spec.md `## Answers`)
- A: aparece como "fato", fonte "Seu anexo"; nunca vale como regra.
- B: aparece como "opinião".

**Q12. Trechos mostrados.**
- A: todos os lidos pelo modelo, inclusive em recusa.
- B: só os citados na resposta.

**Q14. "Seu estilo de pressão".**
- A: vem da estratégia do deck ligado e do que você escrever.
- B: enviar também seu perfil de estilo de jogador ao assistente.

**Q15. Formato do relato.** A conversa 4 não existe no banco local.
- A: texto em linhas, português ou inglês.
- B: outro formato (diga qual, ou mande um pedaço).

**Q16. Arquivo que não é UTF-8.**
- A: recusar com mensagem clara.
- B: tentar converter de Latin-1.

**Q17. 300 KB.**
- A: 307200 bytes.
- B: 300000 bytes.

**Q18. O que nunca pode acontecer?**
- A: esta lista basta: obedecer instrução do anexo; anexo virar regra oficial; outro usuário ler; conteúdo ou nome em log; HTML executado; anexo sobreviver à conversa; anexo entrar na base compartilhada; gravar no deck sem confirmação.
- B: acrescentar item (diga qual).
