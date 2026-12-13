# Integração da branch claude — powerups, armas e recompensas

Módulos desta branch: `scripts/powerups`, `scripts/weapons`, `scenes/powerups`, `scenes/weapons` e `assets/placeholders/items`. Nenhum arquivo de outra branch foi alterado; o `project.godot` usado nos testes é local e não está versionado.

## O que existe

| Arquivo | Função |
| --- | --- |
| `scripts/weapons/weapon_base.gd` (`WeaponBase`) | Base de todas as armas: mira, gatilho, cadência, dano e nível. |
| `scripts/weapons/weapon_catalog.gd` (`WeaponCatalog`) | `create(id)`, `get_info(id)` e `roll_offer(atual, rng, 2)`. |
| `scripts/weapons/basic_weapon.gd` e as seis armas especiais | Canhão de Serviço (básica), Lança-Laser, Bomba de Íons, Enxame de Drones, Arco Voltaico, Canhão de Fragmentos, Anel de Contenção. |
| `scripts/weapons/combat.gd` (`WeaponCombat`) | Acerto por distância contra o grupo `enemies`. |
| `scenes/weapons/weapon_reward.tscn` | Recompensa pós-boss: melhorar a arma atual ou 2 armas sorteadas. |
| `scripts/powerups/powerup_catalog.gd` (`PowerupCatalog`) | Os seis powerups, valores, sorteio e aplicação. |
| `scenes/powerups/powerup_choice.tscn` | Escolha de powerup com 3 opções distintas. |
| `scripts/powerups/loadout.gd` (`RunLoadout`) | Registro da run e `describe(player)` para o debrief. |
| `scripts/powerups/run_rewards.gd` (`RunRewards`) | Gatilhos prontos para a campanha: escolhas por progresso de onda, recompensa pós-boss, fila e reinício. |
| `scenes/weapons/lab/weapon_lab.tscn` | Laboratório para testar tudo sem a base. |
| `scenes/weapons/lab/check_claude.tscn` | Checagem automática (regras de sorteio, acúmulo, telas, dano das armas). |

IDs das armas: `basic`, `laser_lance`, `ion_bomb`, `drone_swarm`, `voltaic_arc`, `fragment_cannon`, `containment_ring`.
IDs dos powerups: `damage`, `fire_rate`, `speed`, `shield`, `recharge`, `extra_life`.

## O que a base (DeepSeek) precisa fazer

### Player
Seguir o contrato de docs/BRANCHES_E_TAREFAS.md. Em resumo, o que estes módulos chamam:

- `get_stat(key) -> float` e `modify_stat(key, amount)`. Os powerups **somam** ao atributo: Dano duas vezes leva `damage_mult` de 1.0 para 1.5.
  - `move_speed_mult` e `dash_mult`: multiplicar a velocidade e a distância do dash.
  - `shield_max`: número máximo de cargas de escudo. Ao subir, conceder a carga nova.
  - `shield_recharge_mult`: velocidade de recarga (1.3 = 30% mais rápida); dividir o tempo de recarga por ele.
  - `damage_mult` e `fire_rate_mult`: lidos pela própria arma; o Player só guarda.
- `lives`, `max_lives` e `restore_life() -> bool` (Vida Extra só aparece se `lives < max_lives`).
- `equip_weapon(weapon)`: remover a arma anterior (`queue_free`), adicionar a nova como filha de um nó no centro da nave e, se quiser, chamar `weapon.setup(self, nó_do_mundo)` para os projéteis nascerem fora da nave. Sem `setup`, a arma encontra o jogador pelo grupo `player` e usa a cena atual como mundo.
- `get_weapon()`.
- A cada frame: `weapon.set_aim(mouse_global - global_position)` e `weapon.set_firing(Input.is_action_pressed("fire"))`.
- No início da run: `equip_weapon(WeaponCatalog.create(WeaponCatalog.BASIC))`.

O jogador falso `scripts/weapons/lab/lab_player.gd` é uma implementação de referência de tudo isso.

### Inimigos e bosses
As armas acertam por distância os nós do grupo `enemies` que tenham `take_damage(amount)`. Recomendado:
- `hit_radius: float` (ou `get_hit_radius()`) com o raio do corpo; sem isso, as armas usam 20.
- `is_dead: bool` opcional, para alvos que ficam na cena depois de morrer.
- Se `take_damage` aceitar um segundo parâmetro, as armas passam a posição de origem do acerto (o Guardião do Periastro usa isso nos painéis).

O `periastro.gd` atual (branch gpt-sol) ainda não entra no grupo `enemies` nem define `hit_radius`; na integração basta `add_to_group("enemies")` e um `hit_radius` do tamanho do corpo do chefe.

### Estágio — jeito recomendado: `RunRewards`
`RunRewards` já aplica as regras da demo (2 escolhas de powerup durante os estágios 1 e 2, nenhuma no 3, recompensa de arma depois dos bosses 1 e 2) e põe as telas numa fila, sem nunca abrir duas ao mesmo tempo.

```gdscript
var rewards := RunRewards.new()

func _ready() -> void:
	add_child(rewards)
	rewards.setup(player)

func start_expedition() -> void:
	rewards.reset_run()            # zera o registro, os contadores e fecha telas pendentes

func on_wave_cleared(stage: int, waves_cleared: int, total_waves: int) -> void:
	rewards.report_progress(stage, float(waves_cleared) / total_waves)   # abre em 40% e 80%

func on_boss_defeated(stage: int) -> void:
	rewards.boss_defeated(stage)   # recompensa de arma nos estágios 1 e 2
	await rewards.wait_until_free()
	go_to_next_stage()
```

- Antes de começar o boss, `await rewards.wait_until_free()` garante que nenhuma escolha ficou aberta.
- `remaining_powerups(stage)` diz quantas escolhas ainda faltam, caso as ondas terminem antes de 80%.
- Sinais: `choice_opened(kind)`, `choice_finished(kind, choice)` (`kind` é `&"powerup"` ou `&"weapon"`) e `all_choices_finished`, úteis para áudio e HUD.
- Os limites ficam em `powerup_schedule` (`{1: [0.4, 0.8], 2: [0.4, 0.8], 3: []}`) e `weapon_reward_stages` (`[1, 2]`).

### Estágio — usando as telas diretamente
```gdscript
const PowerupChoice := preload("res://scenes/powerups/powerup_choice.tscn")
const WeaponReward := preload("res://scenes/weapons/weapon_reward.tscn")

func open_powerup_choice() -> void:
	var screen := PowerupChoice.instantiate()
	add_child(screen)
	screen.closed.connect(_on_powerup_chosen)   # closed(id: StringName)
	screen.open(player)

func open_weapon_reward() -> void:             # após o defeated dos bosses 1 e 2
	var screen := WeaponReward.instantiate()
	add_child(screen)
	screen.closed.connect(_on_reward_chosen)    # closed(&"upgrade" ou id da arma)
	screen.open(player)
```
As telas pausam a árvore enquanto abertas (`get_tree().paused = true`), restauram o estado anterior ao fechar e se removem sozinhas. Elas ficam com `process_mode = ALWAYS`; o resto do jogo deve ser pausável.

### Run e debrief
- Ao iniciar ou reiniciar uma expedição: `RunLoadout.reset()`.
- No debrief: `RunLoadout.describe(player)` devolve linhas como `Arma: Arco Voltaico (Nv. 2)`, `Melhorias: Dano ×2, Velocidade` e o histórico de trocas de arma.
- Se o Player for recriado entre estágios, copiar `stats`, `lives` e a arma (`weapon_id` e `level`, recriando com `WeaponCatalog.create` + `set_level`).

## Regras implementadas
- Escolha de powerup: sempre 3 opções diferentes; Vida Extra só com vida perdida; apenas a escolhida é aplicada; efeitos acumulam.
- Recompensa: "Melhorar arma" + 2 armas especiais diferentes, nunca a equipada; uma arma recusada pode voltar no boss seguinte. Se a arma já estiver no nível máximo (5), aparecem 3 armas.
- Troca de arma: os powerups continuam valendo (a arma lê os atributos do jogador). **Decisão:** a arma nova também herda o nível da anterior, para a troca nunca ser uma perda (`carry_level_on_swap` na cena da recompensa; desligue para começar no nível 1).
- Melhorar arma: +25% de dano por nível e um efeito próprio:

| Arma | Efeito ao melhorar |
| --- | --- |
| Canhão de Serviço | Disparos atravessam mais um inimigo |
| Lança-Laser | Feixe mais largo |
| Bomba de Íons | Explosão 25% maior |
| Enxame de Drones | Mais um drone (máximo 4) |
| Arco Voltaico | Salta para mais um alvo |
| Canhão de Fragmentos | Mais dois fragmentos |
| Anel de Contenção | Anel 20% maior |

- O Enxame de Drones atira sozinho, mesmo sem o botão pressionado. O Anel de Contenção fica sempre ligado; segurar o botão expande o anel.
- Entrada das telas bloqueada por 0,5 s ao abrir, para o clique de tiro segurado não escolher um cartão sem querer.

## Interface
- As duas telas mostram no rodapé a configuração atual de Elias (arma, nível e melhorias acumuladas).
- O cartão de Vida Extra mostra quantas vidas o jogador tem agora.

## Como testar
O jogo completo abre pelo `project.godot` da base. Para testar só as armas, abra `scenes/weapons/lab/weapon_lab.tscn` e rode a cena atual (F6):
- WASD move, mouse mira, clique esquerdo atira.
- 1 a 7 equipam as armas, U melhora a arma, P abre a escolha de powerup, B abre a recompensa de boss, K perde uma vida (para Vida Extra aparecer), R reinicia a run.
- O canto inferior esquerdo mostra o dano por segundo, os atributos e o resumo do debrief.

Checagens automáticas, sem tela:
```
godot --headless --path . --import
godot --headless --path . res://scenes/weapons/lab/check_claude.tscn
godot --headless --path . res://scenes/weapons/lab/check_bosses.tscn
godot --headless --path . --fixed-fps 60 res://scenes/weapons/lab/check_real_game.tscn
```
- `check_claude`: sorteios, acúmulo, Vida Extra, telas, recompensa, fluxo `RunRewards` (fila, regras por estágio, reinício) e dano das armas. Sai com código 0 quando tudo passa.
- `check_real_game`: abre o `Game.tscn` de verdade e testa as armas e escolhas com o Player e os inimigos da base (ver a seção abaixo). Com `--fixed-fps 60` termina em segundos.
- `check_bosses`: luta de cada arma contra os três chefes reais, com a carga típica de cada momento da run, e imprime o tempo para vencer. Roda em tempo real (alguns minutos).

## Verificação feita
Godot 4.3 (Compatibility). A checagem automática passou (3033 verificações, 0 falhas): sorteios, acúmulo, Vida Extra, telas pausando e aplicando só a escolha, recompensa seguindo as regras e as sete armas causando dano. Também conferi por captura de tela as telas de escolha e o visual de cada arma. Depois, no Godot 4.8 e com o código da base junto: `check_claude` 3049 verificações, `check_real_game` 85 e o teste da base (`tests/SmokeTest.tscn`) 201, todos sem falhas. Ainda não foi jogado com mouse por uma pessoa.

Dano em 4 s contra alvos de treino (1 s mirando em cada grupo), sem powerups:

| Arma | Nv | Fila | Grupo | Espalhados | Perto | DPS |
| --- | --- | --- | --- | --- | --- | --- |
| Canhão de Serviço | 1 | 60 | 50 | 60 | 50 | 55 |
| Lança-Laser | 1 | 180 | 90 | 80 | 45 | 99 |
| Bomba de Íons | 1 | 136 | 136 | 68 | 34 | 94 |
| Enxame de Drones | 1 | 0 | 0 | 0 | 140 | 35 |
| Arco Voltaico | 1 | 123 | 82 | 0 | 165 | 93 |
| Canhão de Fragmentos | 1 | 8 | 46 | 6 | 128 | 47 |
| Anel de Contenção | 1 | 0 | 0 | 0 | 405 | 101 |

## Armas contra os chefes reais
`check_bosses` no Godot 4.8, com o jogador parado, invulnerável e atirando sem parar. As armas de curto alcance (Anel e Fragmentos) lutam a 150–180 px do chefe; as outras, a 360 px. Carga de cada momento da run: Coletor-Mãe com arma Nv. 1 + Dano + Cadência; Rainha com Nv. 2 + Dano ×2, Cadência e Velocidade; Guardião com Nv. 3 e os mesmos 4 powerups.

Segundos para vencer:

| Arma | Coletor-Mãe | Rainha das Marés | Guardião do Periastro |
| --- | --- | --- | --- |
| Canhão de Serviço | 8.6 | 5.0 | 4.1 |
| Lança-Laser | 10.4 | 6.3 | 4.8 |
| Bomba de Íons | 9.7 | 6.1 | 4.9 |
| Enxame de Drones | 13.2 | 5.3 | 3.6 |
| Arco Voltaico | 12.7 | 7.3 | 5.8 |
| Canhão de Fragmentos | 8.2 | 3.4 | 2.8 |
| Anel de Contenção | 13.7 | 8.4 | 6.8 |

Todas as armas vencem os três chefes, `defeated` é emitido uma única vez e as armas ficam numa faixa parecida entre si (nenhuma é obrigatória). **Mas as lutas são curtas demais:** os três chefes têm 600 de vida, e a arma básica causa cerca de 60 de dano por segundo no início, chegando a uns 150 com as melhorias. Mesmo contando a esquiva, uma luta real duraria uns 10 a 20 segundos.

Sugestão para lutas de 1 a 1,5 minuto, considerando que o jogador acerta cerca de 60% do tempo enquanto esquiva: **Coletor-Mãe ~3500, Rainha das Marés ~6000, Guardião do Periastro ~9000** de vida. `max_health` é exportado, então dá para ajustar na cena do chefe ou na integração sem mexer no código. A referência de dano das armas para os inimigos comuns é a mesma: arma básica ≈ 60 de dano por segundo sem melhorias.

## Integração com o jogo real
A base (branch deepseek) já usa o módulo diretamente:
- `Player` cria o Canhão de Serviço com `WeaponCatalog.create()`, monta a arma em `WeaponMount` com `equip_weapon()` e implementa `get_stat`/`modify_stat`, `restore_life()` e `get_weapon()`.
- `Stage` abre `powerup_choice.tscn` entre as ondas (2 vezes nos estágios 1 e 2, nenhuma no 3) e `weapon_reward.tscn` depois dos chefes 1 e 2. A tela de legado permanente (`legacy_choice.gd`) estende a mesma `choice_screen.gd`.
- `Game` zera `RunLoadout` a cada run e mostra `RunLoadout.describe()` no debrief.

Como a base tem o próprio gatilho entre ondas, o `RunRewards` ficou opcional. Ele continua testado e serve se a campanha quiser abrir as escolhas por progresso em vez de por onda.

`check_real_game` (Godot 4.8, 85 verificações, 0 falhas) confere, no `Game.tscn` real:
- as 7 armas equipadas no `Player` real e causando dano nos 6 inimigos comuns;
- os 6 powerups mudando o `Player` real (dano e cadência da arma, velocidade e dash, escudo máximo com carga nova cheia, recarga, Vida Extra só com vida perdida e avisando o HUD por `lives_changed`);
- a recompensa trocando a arma no `WeaponMount`, mantendo o nível e os powerups, removendo a arma antiga e oferecendo "Melhorar arma" primeiro;
- Esc não abre a pausa por cima de uma escolha, e a pausa normal volta a funcionar depois;
- ao passar para o estágio 2, a mesma arma, o nível e os powerups continuam.

Dano por segundo contra os inimigos reais (1,5 s, sem powerups, cada arma no seu alcance):

| Arma | Drone | Torreta | Coletor | Sentinela | Medusa | Enxame |
| --- | --- | --- | --- | --- | --- | --- |
| Canhão de Serviço | 53 | 47 | 47 | 53 | 47 | 47 |
| Lança-Laser | 43 | 43 | 43 | 43 | 43 | 43 |
| Bomba de Íons | 45 | 23 | 23 | 23 | 45 | 45 |
| Enxame de Drones | 28 | 28 | 28 | 28 | 28 | 33 |
| Arco Voltaico | 43 | 32 | 32 | 43 | 32 | 32 |
| Canhão de Fragmentos | 46 | 31 | 58 | 31 | 36 | 20 |
| Anel de Contenção | 33 | 33 | 33 | 33 | 33 | 33 |

Em 1,5 s as armas lentas disparam poucas vezes, então os números variam com o momento do primeiro tiro; a tabela serve para confirmar que todas acertam todos os inimigos, não para comparar armas. Os inimigos comuns têm de 15 a 160 de vida, então morrem em menos de 1 a 3 s com qualquer arma.

A base define a vida dos chefes no `Stage` (520, 720 e 900). A observação de "Armas contra os chefes reais" continua valendo: com melhorias, as lutas ficam curtas.

## Balanceamento pendente
- Valores tirados só dos alvos de treino; ajustar com a vida real dos inimigos e bosses. Os números ficam no `_init()` de cada arma e em `PowerupCatalog.POWERUPS`.
- O Anel de Contenção é muito forte contra quem encosta; depende de quantos inimigos de contato a base tiver.
- O Enxame de Drones mira sempre no mais próximo; contra o boss com inimigos invocados, pode se distrair.
- Sem áudio: as armas emitem o sinal `fired` e as telas emitem `closed`, para a base tocar sons.
