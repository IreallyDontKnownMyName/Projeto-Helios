# Integração da campanha — branch deepseek

Este documento resume os pontos que os módulos das outras branches consomem na
campanha. A fonte de verdade continua em `docs/BRANCHES_E_TAREFAS.md`.

## Cena e fluxo

- Cena principal: `res://scenes/ui/MainMenu.tscn`.
- Menu → `UltimateSelect.tscn` → `Game.tscn`.
- `Game.tscn` controla a run, HUD, pausa, save, áudio e os estágios.
- Estágios: `scenes/stages/Stage1.tscn`, `Stage2.tscn`, `Stage3.tscn`.
- A tela de legado pós-estágio está em `scenes/ui/LegacyChoice.tscn`.

## Jogador

`res://scenes/player/Player.tscn`, grupo `player`, camada de física 2.

Sinais:

```gdscript
signal life_lost(lives_left: int)
signal lives_changed(current: int, maximum: int)
signal shield_changed(current: int, maximum: int)
signal died
signal weapon_changed(weapon_id: String, display_name: String)
```

Métodos principais:

```gdscript
func take_damage(amount: int = 1) -> void
func restore_life() -> bool
func get_lives() -> int
func get_max_lives() -> int
func get_shield() -> int
func get_shield_max() -> int
func grant_ultimate_shield(amount: float) -> void
func get_stat(key: StringName) -> float
func modify_stat(key: StringName, amount: float) -> void
func equip_weapon(weapon: Node2D) -> void
func get_weapon() -> Node2D
func get_aim_direction() -> Vector2
```

Atributos: `damage_mult`, `fire_rate_mult`, `move_speed_mult`, `dash_mult`,
`shield_max`, `shield_recharge_mult`. O escudo absorve cargas antes da vida; a
vida perdida mantém Elias no local com invencibilidade curta.

O save permanente é aplicado pelo `Game` no início da run via
`SaveData.apply_to_player(player)`. O jogador em si não grava arquivo.

## Armas (Claude)

Toda arma estende `scripts/weapons/weapon_base.gd` e é montada por
`equip_weapon`. O Player chama `set_aim(direction)` e `set_firing(pressed)` a
cada frame; a arma controla a própria cadência. O sinal `fired` alimenta o
áudio; `upgraded` atualiza o HUD.

A campanha usa `WeaponCatalog.create(WeaponCatalog.BASIC)` no início e abre
`scenes/weapons/weapon_reward.tscn` após os chefes 1 e 2.

## Powerups, recompensa e legado

- `scenes/powerups/powerup_choice.tscn`: escolha em-run; duas por estágio nos
  estágios 1 e 2.
- `scenes/weapons/weapon_reward.tscn`: recompensa de arma após os chefes 1 e 2.
- `scenes/ui/LegacyChoice.tscn`: escolha permanente ao fim de **cada** estágio.
  A opção aplica o efeito na run e é salva por `SaveData.add_permanent(id)`.
  Vida Extra não entra no legado permanente porque o teto de vidas é 3.
- O debrief de vitória usa `RunLoadout.describe(player)` e o resumo de
  `SaveData.permanent_summary()`.

## Save e áudio

- `SaveData` (autoload): `user://apagao_solar.cfg`, legado, recordes e volumes.
  Tolera arquivo ausente/inválido. `reset_progress()` limpa o legado; volumes
  continuam.
- `AudioManager` (autoload): barramentos `Master`, `Music`, `SFX`; tons/música
  procedurais e arquivos opcionais em `assets/audio/music|sfx/<nome>.ogg|wav`.
  Eventos usados pela campanha: `shoot`, `hit`, `shield`, `dash`, `life_lost`,
  `pickup`, `ultimate`, `boss_warning`, `boss_phase`, `ui_click`, `pause`,
  `victory`, `defeat`.

## Bosses (GPT-Sol)

O estágio instancia os bosses reais, configura `arena_rect` global, `max_health`
e as cenas de invocação (`drone_scene`/`swarm_scene`). Conecta:

- `defeated` → recompensa/legado/fim do estágio;
- `health_changed` → HUD;
- `phase_changed` → banner e áudio;
- `summon_requested(scene, where)` → instancia o inimigo comum na arena.

A hurtbox dos chefes na camada 4 e os projéteis na camada 5/grupo
`enemy_projectiles` são limpos entre estágios.

## Testes

- `tests/SmokeTest.tscn`: fluxo integrado, armas, chefes, save, áudio, legado,
  derrota e reinício.
- Laboratório Claude: `scenes/weapons/lab/check_claude.tscn`.
- Verificações da main: `scripts/bosses/check_*.gd`.
