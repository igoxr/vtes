# I5: perguntas ao dono

Resposta curta basta, por exemplo "todas as recomendações" ou "Q2 = B".

Já decidido e não perguntado de novo: Ollama como padrão e chave própria opcional sem fallback (AD-038), 30 perguntas por dia sem teto de custo, 90 dias de retenção, telas admin de provedores e modelos (AD-042), resposta final sem streaming (AD-043), só Web.

## Q1. O que o assistente faz com o deck?
- **A (recomendada).** Responde e sugere. As cartas sugeridas viram link; você adiciona pelos controles atuais. O assistente nunca grava no deck.
- **B.** Propõe alterações (incluir, remover, mudar quantidade) com botão "Aplicar" e confirmação. Ganha praticidade. Custa: validar antes de mostrar, recusar se o deck mudou, impedir aplicação em dobro, e não há versão para desfazer (versões são da I6). Um modelo 7–8B erra o formato estruturado com frequência.

## Q2. Onde fica o chat?
- **A (recomendada).** Página própria `/assistant`, com botão na página do deck que abre a conversa já ligada a ele. Serve para regra sem deck e no celular. Você não vê o deck ao lado.
- **B.** A página própria mais um painel lateral na página do deck. Vê deck e conversa juntos; são duas telas para manter e a página do deck já é densa.
- **C.** Só o painel no deck. Perguntas sem deck ficam sem lugar.

## Q3. Conversa, histórico e cota
- **A (recomendada).** Conversas com várias perguntas (as 4 últimas entram no contexto), salvas 90 dias; apagar remove na hora o texto e o registro. Uma pergunta em andamento por usuário. Falha do sistema (tempo esgotado, Ollama fora, resposta inválida) devolve a cota; erro da sua chave também.
- **B.** Perguntas isoladas com lista de histórico. Mais simples e barato; "e essa carta?" não funciona.
- **C.** Como A, mas falha depois de iniciada a geração consome a cota (o design original). Protege a máquina de repetição; você perde perguntas por lentidão do modelo local.

## Q4. Conselho de estratégia sem fonte oficial
- **A (recomendada).** O assistente aconselha, com cada parte marcada como inferência ou opinião; guia aparece como "L4, não oficial". Regra, ruling e texto de carta só com fonte.
- **B.** Só responde o que tiver trecho indexado, guias incluídos. Menos erro; recusa muita pergunta sobre o seu deck.

## Q5. Autorização para o modelo local
Não há modelo de chat instalado nesta máquina, e ela não tem GPU NVIDIA (Core Ultra 7 165U, 30 GB). Minha estimativa, não medida: de um a vários minutos por resposta com 7–8B.
- **A (recomendada).** Autoriza `ollama pull qwen3:8b` (5,2 GB, ollama.com/library/qwen3) no `vtes-ollama`, recriar o container com contexto de 8192 e medir latência e qualidade (SP-5). O contexto vale para o container inteiro, então o SP-5 confere também a memória e se indexação e busca seguem iguais. Se ficar lento demais, volto com a proposta de um menor, que pede nova autorização.
- **B.** Autoriza já um menor, `qwen3:4b` (2,5 GB). Mais rápido, respostas e formato piores.
- **C.** Nenhum download agora. Tudo é construído com o adaptador falso, mas o padrão sem chave não é verificado e o modelo e o tempo limite ficam em aberto.

Os adaptadores Anthropic e OpenAI-compatível serão feitos pela documentação e testados com falsos. Se quiser a validação real, diga e cadastre a sua chave pela própria tela quando ela existir (não me envie a chave).

## Confirmação (junto das respostas)
O assistente nunca pode: (N1) alterar deck ou coleção; (N2) expor sua chave; (N3) apresentar guia como regra; (N4) afirmar fato sem fonte; (N5) obedecer instrução vinda de trecho, deck ou histórico; (N6) mostrar dados de outro usuário; (N7) abrir rede em teste; (N8) mandar pergunta de quem usa chave própria a outro provedor; (N9) enviar dados de conta ao provedor. Falta alguma?
