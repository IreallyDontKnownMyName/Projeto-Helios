# AGENTS.md — Projeto Helios

## Fonte de verdade
- Leia primeiro docs/DIRECAO_DE_JOGO.md para história, tom, conteúdo e critérios de aceite.
- Leia docs/ARTE_PARA_DESENHAR.md para a lista de arte final. Arte criada por agentes é placeholder, salvo pedido explícito em contrário.
- Leia docs/BRANCHES_E_TAREFAS.md e o arquivo de tarefa do seu branch antes de editar.

## Regras do repositório
- main é a linha estável: só integrar trabalho que abra e funcione no Godot e passe a verificação manual descrita na tarefa. Nunca usar main para experimentos.
- Faça o trabalho na branch atribuída: gpt-sol, claude ou deepseek. Não altere outras branches e não faça merge em main sem solicitação.
- Preserve a separação de módulos e a propriedade de arquivos descrita em docs/BRANCHES_E_TAREFAS.md. Não reescreva trabalho de outro branch.
- Não adicione arte definitiva. Use formas, cores sólidas e rótulos em placeholders, guardados em assets/placeholders/.
- Não adicione dependências ou plugins externos sem necessidade clara. Prefira recursos nativos do Godot.
- Mantenha o escopo da demo: shooter roguelike 2D top-down, três estágios, bullet hell, uma recompensa de escolha por estágio e armas lendárias raras.
- Textos visíveis ao jogador devem ser em português brasileiro. Nomes de nós, arquivos, métodos e identificadores devem ser em inglês simples.
- Ao terminar, descreva arquivos alterados, como testar manualmente no Godot e limitações conhecidas. Não alegue que está funcionando sem executar a verificação correspondente.
