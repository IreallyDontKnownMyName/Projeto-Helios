# Contratos de integração — fundação DeepSeek

Este arquivo é a fonte de verdade para os outros branches integrarem a fundação.
A fundação usa Godot **4.7.2** e GDScript. O jogador, inimigos, chefes, fundos e
projéteis inimigos são placeholders geométricos desenhados por código. A moldura
de interface e o tiro básico usam arte fornecida pelo usuário em `assets/art/`;
o restante da UI continua placeholder.

## Estrutura pública

- Cena do menu: `res://scenes/ui/MainMenu.tscn`
- Cena da partida: `res://scenes/core/Game.tscn`
- Jogador: `res://scenes/player/Player.tscn` (grupo `player`)
- Inimigos comuns: `res://scenes/enemies/*.tscn` (grupo `enemies`)
- Projéteis: `res://scenes/core/PlayerBullet.tscn`, `res://scenes/core/EnemyBullet.tscn`
- Estágios: `res://scenes/stages/Stage1.tscn`, `Stage2.tscn`, `Stage3.tscn`
- Chefe placeholder atual: `res://scenes/stages/PlaceholderBoss.tscn`
- Testes automatizados: `res://tests/`

## Player

`Player` estende `CharacterBody2D`, entra no grupo `player` e desenha o próprio
placeholder. Encontre-o com `get_tree().get_first_node_in_group("player")`.

### Sinais

```gdscript
signal health_changed(current: int, maximum: int)
signal shield_changed(current: float, maximum: float)
signal died
signal weapon_changed(weapon_id: String, display_name: String)
signal upgrade_applied(upgrade_id: String, level: int)
```

`died` é emitido uma única vez por vida. Depois disso o jogador fica invisível,
sem colisão e sem controle.

### Dano, vida e escudo

```gdscript
func take_damage(amount: float, source_position: Vector2 = Vector2.ZERO) -> void
func heal(amount: int) -> void
func restore_shield(amount: float) -> void
func is_alive() -> bool

func get_health() -> int
func get_max_health() -> int
func get_shield() -> float
func get_max_shield() -> float
```

O escudo absorve dano antes da vida e regenera após alguns segundos sem levar
dano. `take_damage` respeita invulnerabilidade temporária. `source_position` é
opcional e existe para efeitos de knockback/feedback futuros.

### Upgrades

```gdscript
func apply_upgrade(upgrade_id: String, levels: int = 1) -> bool
func get_upgrade_level(upgrade_id: String) -> int
```

IDs aceitos:

- `move_speed` — +12% de velocidade por nível.
- `damage` — +20% de dano por nível.
- `extra_projectiles` — +1 projétil por nível.
- `shield` — +25 de escudo máximo e restaura 25 por nível.
- `fire_rate` — intervalo de tiro cai 12% por nível (mínimo de 0,05 s).
- `range` — +15% de alcance (tempo de vida do projétil) por nível.

`apply_upgrade` devolve `false` para ID desconhecido ou nível inválido. O módulo
de upgrades do branch Claude deve chamar esta função. Leituras úteis para UI:

```gdscript
func get_current_move_speed() -> float
func get_current_damage() -> float
func get_current_shot_interval() -> float
func get_projectile_count() -> int
```

### Armas

```gdscript
func equip_weapon(weapon_id: String, definition: Dictionary = {}) -> bool
func get_weapon_id() -> String
func get_weapon_display_name() -> String
```

O jogador começa com `basic`. A definição de arma aceita:

| Chave | Tipo | Uso |
|---|---|---|
| `display_name` | `String` | Nome mostrado no HUD. |
| `bullet_scene` | `PackedScene` | Projétil customizado. Sem isso usa o projétil básico. |
| `weapon_scene` | `PackedScene` | Módulo de arma externo, alternativa ao disparo genérico. |
| `damage` | `float` | Dano base. |
| `interval` | `float` | Intervalo entre disparos. |
| `projectile_count` | `int` | Quantidade base de projéteis. |
| `spread_degrees` | `float` | Abertura total do leque em graus. |
| `projectile_speed` | `float` | Velocidade do projétil. |
| `lifetime` | `float` | Tempo de vida do projétil. |
| `piercing` | `int` | Quantos inimigos extras o projétil atravessa. |
| `color` | `Color` | Cor do placeholder. |
| `scale` | `float` | Escala visual/colisão do projétil. |

Um `bullet_scene` deve ter raiz `Node2D` (por exemplo `Area2D`) e expor:

```gdscript
func setup(damage: float, direction: Vector2, speed: float, lifetime: float,
        piercing: int, color: Color, bullet_scale: float) -> void
```

Um `weapon_scene` deve ser um `Node` com:

```gdscript
func setup_weapon(player: Node2D) -> void   # opcional
func fire(direction: Vector2) -> void        # obrigatório
```

Quando `weapon_scene` é usado, o Player continua controlando o intervalo entre
disparos e chama `fire()` na direção da mira. Assim uma arma lendária pode
implementar laser contínuo, bomba de área ou qualquer comportamento próprio sem
editar o Player. Arma lendária substitui a arma anterior. `basic` restaura o
disparo interno.

## Boss e fluxo de estágio

Cada cena de estágio expõe:

```gdscript
signal stage_started(stage_index: int, stage_name: String)
signal wave_changed(current: int, total: int)
signal boss_spawned(boss_name: String, max_health: float)
signal boss_health_changed(current: float, maximum: float)
signal stage_cleared

func start_stage(player: Node2D) -> void
func stop_stage() -> void
func set_boss_scene(scene: PackedScene) -> void
```

O estágio instancia a cena de chefe configurada. Um chefe integrado precisa:

- ser um `Node2D` ou `CharacterBody2D` na camada de física 2 (inimigos);
- emitir `signal defeated` exatamente uma vez;
- emitir `signal health_changed(current: float, maximum: float)` quando levar dano;
- aceitar opcionalmente `func setup_boss(player: Node2D, stage_index: int) -> void`;
- possuir opcionalmente `display_name` e `max_health`.

O placeholder atual cumpre esse contrato. Para trocar por um chefe do branch
gpt-sol, use `set_boss_scene()` antes de `start_stage()` ou altere o export
`boss_scene` na cena do estágio. A cena de chefe não deve assumir caminhos
internos da cena principal.

No escopo atual, o encontro completo pertence somente ao terceiro estágio. Os
chefes placeholder dos estágios 1 e 2 existem apenas para testar o fluxo da
fundação e podem ser substituídos por ondas de elites ou removidos na integração.

## Recompensa pós-estágio

A fundação mostra uma tela simples de “Estágio concluído” apenas para testar o
fluxo, sem sistema de powerups. O branch Claude pode substituir o conteúdo dessa
tela ou conectar-se ao sinal de conclusão do estágio. O jogador persiste entre
os estágios, incluindo vida, escudo e upgrades aplicados.

## Grupos, camadas e colisão

- Grupo `player`, camada de física 1.
- Grupo `enemies`, camada de física 2.
- Projéteis do jogador: camada 3, máscara 2.
- Projéteis inimigos: camada 4, máscara 1.
- Contato corpo a corpo é resolvido por distância nos inimigos; os corpos não se
  empurram.
