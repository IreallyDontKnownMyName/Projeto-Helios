# Tarefa do branch deepseek

Você trabalha apenas em deepseek. Leia AGENTS.md, docs/DIRECAO_DE_JOGO.md e docs/BRANCHES_E_TAREFAS.md (especialmente o contrato de integração) antes de alterar o projeto.

## Objetivo
Construir a fundação jogável da demo com placeholders: o projeto abre, Elias se move, mira e atira, os inimigos aparecem, os três estágios podem ser percorridos e a partida termina em vitória ou derrota.

## Propriedade
Dono de project.godot, cenas principais, scripts/core, scripts/player, scripts/enemies, scripts/stages, scripts/ui e assets/placeholders/base. Não altere scripts/bosses, scripts/powerups, scripts/weapons nem as cenas desses módulos.

## Entregas
- Projeto Godot com cena principal, tela inicial, HUD, pausa (Esc), resultado/debrief, derrota e reinício.
- Elias como placeholder controlável: WASD, mira com mouse, tiro segurando o clique esquerdo, dash com Espaço.
- Escolha da ultimate antes da partida e ativação com Q, usando o componente do GPT-Sol conforme o contrato; recarga visível na HUD.
- 3 vidas por run; ao perder uma, Elias reaparece no mesmo ponto com alguns segundos de invencibilidade. Escudo com cargas que recarrega sozinho depois de alguns segundos sem dano.
- Interface pública do Player exatamente como no contrato (atributos por nome, vidas, sinais, montagem de arma). Até a arma do Claude chegar, pode usar um tiro temporário interno, que será trocado pela arma básica na integração.
- Os seis inimigos comuns da tabela do documento de direção, com comportamentos distintos e padrões legíveis.
- Fluxo dos três estágios: estágios 1 e 2 com ondas, duas aberturas da tela de powerup durante a fase, o boss e a tela de recompensa de arma depois do `defeated`; estágio 3 só com o boss final. Usar um boss placeholder enquanto os do GPT-Sol não estiverem integrados.
- Estado da run (vidas, atributos, arma) preservado entre estágios e zerado ao reiniciar.
- Debrief final mostrando a configuração de Elias e o texto de encerramento.
- README com versão do Godot, controles e passos de execução.

## Critérios de aceite
- Projeto abre no Godot sem erro de importação ou script.
- Iniciar, mover, mirar, atirar, dash, receber dano, perder vida e reaparecer, morrer e reiniciar funcionam.
- Os três estágios são alcançáveis e terminam em vitória; reiniciar não carrega estado ou recompensa da tentativa anterior.
- Todo visual é placeholder geométrico.
- Informar passos de verificação e limitações.
