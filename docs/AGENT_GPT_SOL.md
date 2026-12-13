# Tarefa do branch gpt-sol

Você trabalha apenas em gpt-sol. Leia AGENTS.md, docs/DIRECAO_DE_JOGO.md e docs/BRANCHES_E_TAREFAS.md antes de alterar o projeto.

## Objetivo
Implementar um único sistema de alta complexidade e escopo contido: o encontro com o chefe final, com três fases, padrões bullet hell legíveis e avisos antes dos ataques.

## Propriedade
Você é dono de scenes/bosses e scripts/bosses. Não edite project.godot, cenas principais, jogador, inimigos comuns, estágios, HUD, powerups ou armas. Use placeholders geométricos temporários em assets/placeholders/bosses.

## Entregas
- Guardião do Periastro, chefe final do estágio Coração da Fornalha.
- Um encontro com três fases; cada fase altera os padrões e o ritmo de maneira reconhecível.
- Combinar padrões radiais, leques, projéteis direcionados e zonas de perigo apenas quando permanecerem esquiváveis.
- Incluir intervalos de respiro e sinais visuais/temporais antes de ataques perigosos.
- O chefe final combina padrões introduzidos nos estágios anteriores. Não criar chefes completos para os estágios 1 e 2; eles podem terminar com ondas de inimigos comuns ou elites.
- Expor parâmetros e sinalizar derrota/conclusão sem assumir caminhos rígidos na cena principal.
- Incluir instruções de integração e como testar a cena isoladamente quando possível.

## Contrato
Esperar um Node2D do jogador em grupo player ou uma referência explícita passada por export. Não assumir nomes de nós internos. Disparos devem reutilizar interface comum documentada pelo DeepSeek; se ela ainda não existir, manter a lógica interna autocontida e registrar a interface necessária sem alterar arquivos de propriedade do outro branch.

## Critérios de aceite
- O chefe pode ser instanciado numa cena e os ataques funcionam com placeholders.
- Cada padrão perigoso possui aviso legível e rota de esquiva possível.
- As três fases são identificáveis sem depender de texto longo.
- Morte do boss emite conclusão uma única vez.
- Registrar verificação no Godot e todas as suposições de integração.
