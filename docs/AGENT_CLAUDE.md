# Tarefa do branch claude

Você trabalha apenas em claude. Leia AGENTS.md, docs/DIRECAO_DE_JOGO.md e docs/BRANCHES_E_TAREFAS.md antes de alterar o projeto.

## Objetivo
Implementar poucos sistemas de alta complexidade e alto impacto: recompensas com escolha de powerups e duas armas lendárias com comportamentos diferentes.

## Propriedade
Você é dono de scenes/powerups, scenes/weapons, scripts/powerups e scripts/weapons. Use placeholders geométricos/visuais simples em assets/placeholders/items. Não edite project.godot, cenas principais, jogador, estágios, HUD ou bosses.

## Entregas
- Tela/recompensa de fim de estágio que apresenta exatamente três opções distintas e aplica a escolhida. A recompensa é exibida após cada um dos três estágios; após o último combate, registrar a escolha no resultado/debrief sem acrescentar outro combate.
- Melhorias para velocidade, dano, tiros adicionais/espalhados, escudo e uma melhoria de cadência ou alcance. Valores devem ser configuráveis e combináveis sem um upgrade tornar os demais inúteis.
- Drops raros de chefe de duas armas: Lança-Laser penetrante e Bomba de Íons de área.
- Arma lendária substitui a arma equipada e mostra o novo comportamento claramente. A arma básica continua válida se nenhum drop ocorrer.
- Módulos autocontidos, efeitos e dados configuráveis, sem hardcode de caminhos de cena fora do módulo.
- Instruções de integração e um método simples de testar recompensas e armas isoladamente.

## Contrato
Usar a interface pública do Player documentada pelo DeepSeek para aplicar upgrades e equipar armas. Se ela ainda não estiver publicada, não editar o jogador: definir um adaptador dentro do módulo e registrar a interface esperada para integração posterior.

## Critérios de aceite
- Sempre mostrar três opções diferentes por recompensa e aplicar somente a opção escolhida.
- Upgrades de velocidade, dano, quantidade de tiros e escudo alteram o jogo de forma observável.
- Laser e bomba têm comportamento, alcance e efeito visual distintos; uma lendária substitui a arma atual.
- Verificar os recursos no Godot e documentar qualquer ajuste de balanceamento pendente.
