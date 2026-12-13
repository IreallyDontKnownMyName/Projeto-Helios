# Tarefa do branch gpt-sol

Você trabalha apenas em gpt-sol. Leia AGENTS.md, docs/DIRECAO_DE_JOGO.md e docs/BRANCHES_E_TAREFAS.md (especialmente o contrato de integração) antes de alterar o projeto.

## Objetivo
Implementar os três bosses da demo, com fases, padrões bullet hell legíveis e avisos antes dos ataques perigosos.

## Propriedade
Dono de scenes/bosses, scripts/bosses (inclusive scripts/bosses/ultimate.gd) e assets/placeholders/bosses. Não edite project.godot, cenas principais, jogador, inimigos comuns, estágios, HUD, powerups ou armas.

## Entregas
- **Coletor-Mãe** (estágio 1): fase 1 lança Drones de Manutenção e círculos de tiros girando; fase 2, a partir da metade da vida, painéis solares giram ao redor como escudos e o jogador precisa achar as brechas.
- **Rainha das Marés** (estágio 2): fase 1 com ondas densas de anéis; fase 2 chama o Enxame Solar e dispara arcos elétricos que cortam a tela, sempre com aviso visual antes.
- **Guardião do Periastro** (estágio 3, chefe final), em três fases:
  1. Protocolo de Defesa: padrões dos inimigos comuns.
  2. Ecos: escudos giratórios do Coletor-Mãe com os anéis da Rainha das Marés.
  3. Fornalha Exposta: núcleo exposto, arena encolhe com chamas até cerca de 60%, espirais com caminho livre e janelas de dano extra quando o núcleo pulsa. As chamas avançam devagar e com aviso, a espiral nunca fecha e a arena para de encolher se a luta demorar.
- Para invocar inimigos comuns (drones, enxame), receber a cena por export em vez de caminho fixo.
- Manter o componente de ultimate (Pulso Solar, Raio Solar e Escudo Solar) independente do Player e documentado para a integração.
- Instruções de integração e uma forma de testar cada boss isoladamente.

## Contrato
Seguir o contrato em docs/BRANCHES_E_TAREFAS.md: sinais `defeated`, `health_changed`, `phase_changed`, método `take_damage(amount)`, grupo `enemies`, `arena_rect` exportado e jogador pelo grupo `player`. Projéteis inimigos na camada 5 e no grupo `enemy_projectiles`.

## Critérios de aceite
- Cada boss pode ser instanciado numa cena e os ataques funcionam com placeholders.
- Cada padrão perigoso tem aviso legível e rota de esquiva possível.
- As fases são identificáveis sem depender de texto longo.
- Morte do boss emite `defeated` uma única vez.
- Registrar a verificação no Godot e as suposições de integração.
