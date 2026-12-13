# Tarefa do branch claude

Você trabalha apenas em claude. Leia AGENTS.md, docs/DIRECAO_DE_JOGO.md e docs/BRANCHES_E_TAREFAS.md (especialmente o contrato de integração) antes de alterar o projeto.

## Objetivo
Implementar tudo que muda o poder de Elias durante a run: escolha de powerups, arma básica, seis armas especiais, melhoria de arma e a recompensa depois dos bosses.

## Propriedade
Dono de scenes/powerups, scenes/weapons, scripts/powerups, scripts/weapons e assets/placeholders/items. Não edite project.godot, cenas principais, jogador, estágios, HUD ou bosses.

## Entregas
- Tela de escolha de powerup com 3 opções distintas sorteadas entre: Dano (+25%), Cadência (+20%), Velocidade (+15% de movimento e dash mais longo), Escudo Reforçado (+1 carga), Recarga Rápida (escudo recarrega 30% mais rápido) e Vida Extra (recupera 1 vida, máximo 3). Vida Extra só entra no sorteio se o jogador já perdeu uma vida. Efeitos acumulam. Valores configuráveis em um único lugar.
- Arma básica, a usada no início de toda run.
- Seis armas especiais com comportamento, alcance e efeito visual próprios: Lança-Laser, Bomba de Íons, Enxame de Drones, Arco Voltaico, Canhão de Fragmentos e Anel de Contenção (descrições na tabela de armas do documento de direção).
- Melhoria de arma: mais dano e um efeito extra próprio de cada arma.
- Tela de recompensa pós-boss com 3 opções: melhorar a arma atual ou pegar uma de 2 armas novas. A arma equipada não entra no sorteio e as duas oferecidas são diferentes. Uma arma recusada pode reaparecer no boss seguinte.
- Ao trocar de arma, os upgrades obtidos continuam valendo (a arma lê os atributos do jogador).
- Resumo da configuração final para o debrief.
- Cena de teste isolada, com jogador e alvos falsos, para experimentar powerups e armas sem a base do DeepSeek.

## Contrato
Seguir o contrato em docs/BRANCHES_E_TAREFAS.md. Enquanto o Player do DeepSeek não existir, usar um jogador falso dentro do módulo de teste que implemente a mesma interface; não editar o jogador real.

## Critérios de aceite
- Toda escolha de powerup mostra 3 opções diferentes e aplica somente a escolhida; Vida Extra respeita a regra de sorteio.
- Dano, cadência, velocidade, escudo e recarga alteram o jogo de forma observável e acumulam.
- A recompensa pós-boss segue as regras do sorteio, e a troca de arma preserva os upgrades.
- As seis armas especiais são visualmente distintas e a partida continua vencível só com a arma básica.
- Verificar no Godot e documentar balanceamento pendente.
