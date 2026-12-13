# Tarefa do branch deepseek

Você trabalha apenas em deepseek. Leia AGENTS.md, docs/DIRECAO_DE_JOGO.md e docs/BRANCHES_E_TAREFAS.md antes de alterar o projeto.

## Objetivo
Construir a fundação ampla de uma demo Godot 2D jogável com placeholders: projeto abre, jogador se move e atira, inimigos aparecem, três estágios podem ser percorridos e a partida termina em vitória ou derrota.

## Propriedade
Você é dono de project.godot, cenas principais e scripts/core, scripts/player, scripts/enemies, scripts/stages, scripts/ui e assets/placeholders/base. Não altere scripts/bosses, scripts/powerups, scripts/weapons ou as cenas desses módulos; eles pertencem aos outros branches.

## Entregas
- Estrutura inicial Godot com cena principal, tela inicial, HUD, pausa, resultado, derrota/reinício.
- Elias como placeholder geométrico controlável em arena top-down; movimento, mira/disparo básico, vida, escudo e dano.
- Inimigos comuns simples com comportamento distinto e padrões legíveis; waves suficientes para testar a sobrevivência.
- Fluxo sequencial de três estágios com fundos e inimigos placeholder diferentes. Use portas/saídas ou temporizador/ondas, a opção mais simples que funcione.
- Estrutura de boss placeholder somente para que o fluxo possa ser testado; não implementar os encontros reais.
- Separação explícita entre placeholder e arte final.
- README com versão de Godot usada, controles e passos de execução; inclua assinaturas de integração do Player para upgrades, armas e bosses.

## Interfaces a publicar
Antes de outros módulos integrarem, documente no README técnico:
- como encontrar o jogador e como ele recebe dano;
- como controlar vida/escudo e sinalizar morte;
- como aplicar um upgrade por identificador;
- como equipar uma arma por identificador;
- como uma cena de boss entra e sinaliza conclusão.

## Critérios de aceite
- Projeto abre no Godot sem erro de importação ou script.
- Iniciar, mover, disparar, receber dano, morrer e reiniciar funcionam.
- Os três estágios são alcançáveis e terminam num estado de vitória.
- Todo visual original é placeholder geométrico; não usar arte gerada como final.
- Informar passos de verificação e limitações.
