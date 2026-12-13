# Apagão Solar

Shooter roguelike 2D top-down de ficção científica: atravesse três estágios em bullet hell, recupere uma semente estelar e ajude a reacender o Sol.

## Estado do repositório

A branch main permanece documental e estável; esta branch deepseek contém a fundação jogável descrita abaixo. A integração com os outros módulos será feita depois das verificações.

## Documentação

- [Direção narrativa e gameplay](docs/DIRECAO_DE_JOGO.md)
- [Lista de arte final para desenhar](docs/ARTE_PARA_DESENHAR.md)
- [Branches e responsabilidades](docs/BRANCHES_E_TAREFAS.md)
- [Tarefa do DeepSeek](docs/AGENT_DEEPSEEK.md)
- [Tarefa do GPT-Sol](docs/AGENT_GPT_SOL.md)
- [Tarefa do Claude](docs/AGENT_CLAUDE.md)
- [Contrato de integração da fundação](docs/INTEGRACAO_DEEPSEEK.md)
- [Regras para agentes](AGENTS.md)

## Branches de trabalho

- main — documentação estável e, futuramente, apenas integração validada.
- deepseek — fundação jogável e sistemas base (entrega atual).
- gpt-sol — chefe final em três fases e padrões bullet hell.
- claude — powerups e armas lendárias.

A arte fornecida pelo autor do jogo já está integrada nesta branch. O restante do visual usa placeholders geométricos até a arte final.

## Fundação jogável (branch deepseek)

Demo de shooter roguelike 2D top-down em Godot, com três estágios, ondas de
inimigos comuns, chefe placeholder e fluxo completo de menu, pausa, derrota e
vitória. A maior parte do visual é **placeholder geométrico**. A moldura de
interface e o tiro básico usam arte fornecida pelo usuário, integrada em
`assets/art/`.

- **Godot:** 4.7.2 stable (GDScript)
- **Resolução interna:** 1280 × 720, stretch `canvas_items`
- **Renderizador:** GL Compatibility
- **Cena principal:** `res://scenes/ui/MainMenu.tscn`
- **Contratos de integração:** `docs/INTEGRACAO_DEEPSEEK.md`

## Como executar

1. Abra `project.godot` no Godot 4.7.2.
2. Pressione `F5` (ou clique em Play).
3. O menu inicial abre. Use **Iniciar** para começar uma partida.

Por linha de comando:

```sh
"$HOME/Desktop/Godot.app/Contents/MacOS/Godot" --path .
```

## Controles

| Ação | Controle |
|---|---|
| Mover | `WASD` ou setas |
| Mirar | mouse |
| Atirar | botão esquerdo do mouse ou `Espaço` |
| Pausar/retomar | `Esc` |
| Menu | botões da interface |

## Fluxo da demo

1. **Cinturão das Cinzas** — ondas de drones e torretas; chefe placeholder de
   teste.
2. **Coroa de Vidro** — drones, investidas, atiradores em leque e elite; chefe
   placeholder de teste.
3. **Coração da Fornalha** — ondas mistas com elites; placeholder do encontro
   final.

Os chefes dos estágios 1 e 2 existem apenas para testar o fluxo da fundação. O
escopo atual do branch GPT-Sol prevê somente o chefe final do terceiro estágio;
a estrutura de estágio já aceita a cena definitiva por `set_boss_scene()`/export.

Ao derrotar o chefe, aparece a tela de estágio concluído (um marcador simples
para o sistema de recompensas do branch Claude). No terceiro estágio, a tela de
vitória encerra a partida. A morte do jogador mostra a tela de derrota com
reinício e retorno ao menu. Pausar durante a partida abre o menu de pausa e
congela jogador, inimigos, projéteis e estágio.

O jogador mantém vida, upgrades e arma entre os estágios. O escudo é
recarregado ao iniciar cada novo estágio para manter a demo jogável.

## Estrutura

```
assets/art/                      arte fornecida pelo usuário (moldura e tiro básico)
assets/placeholders/base/       ícone placeholder do projeto
scenes/core/                    Game.tscn, projéteis
scenes/player/                  Player.tscn
scenes/enemies/                 cinco inimigos comuns
scenes/stages/                  Stage1–3.tscn e PlaceholderBoss.tscn
scenes/ui/                      menu, HUD, pausa, estágio concluído, derrota, vitória
scripts/core/                   estado global, fluxo da partida, projéteis, pausa
scripts/player/                 jogador e interfaces públicas
scripts/enemies/                base e comportamentos dos inimigos
scripts/stages/                 ondas, fundos e chefe placeholder
scripts/ui/                     scripts das telas
tests/                          SmokeTest.tscn + smoke_test.gd
docs/INTEGRACAO_DEEPSEEK.md     contrato para os módulos dos outros branches
```

## Integração com os outros branches

Leia `docs/INTEGRACAO_DEEPSEEK.md` para as assinaturas completas. Resumo:

### Player (grupo `player`)

- Dano: `take_damage(amount: float, source_position: Vector2 = Vector2.ZERO)`.
- Vida/escudo: `heal`, `restore_shield`, `get_health`, `get_shield`,
  `health_changed`, `shield_changed`, `died`.
- Upgrades: `apply_upgrade("move_speed" | "damage" | "extra_projectiles" |
  "shield" | "fire_rate" | "range", levels)`.
- Armas: `equip_weapon("basic" | id, definition)`. A definição aceita
  `weapon_scene` para um módulo externo que implemente `fire(direction)`, ou
  parâmetros genéricos de projétil (dano, cadência, leque, perfuração etc.).
- Módulos de arma/upgrade não precisam editar o Player; recebem a referência
  por grupo ou chamam os métodos públicos.

### Chefes

O estágio instancia uma cena configurável por `boss_scene`/`set_boss_scene()`,
conecta `defeated` e `health_changed`, e chama `setup_boss(player, stage_index)`
quando existir. O chefe deve estar na camada de física 2 e entrar no grupo
`enemies` para receber os projéteis. O placeholder atual é
`scenes/stages/PlaceholderBoss.tscn`.

### Recompensa

A tela de estágio concluído é deliberadamente simples. O branch Claude pode
substituí-la/estendê-la sem alterar o fluxo de estágios; o jogador persiste e a
interface pública de upgrades já está disponível.

## Placeholders e arte final

- O ícone placeholder fica em `assets/placeholders/base/icon.svg`.
- A arte fornecida pelo usuário foi organizada em `assets/art/`:
  - `assets/art/ui/interface/` — seis peças 64 × 64 que formam a moldura
    superior/inferior da interface (`scenes/ui/ScreenFrame.tscn`).
  - `assets/art/projectiles/basic_shot_sheet.png` — spritesheet transparente
    com 6 quadros do tiro básico, derivada do GIF fornecido.
- Os arquivos originais do usuário permanecem na raiz do repositório e não são
  alterados pelo jogo.
- Jogador, inimigos, chefes, projéteis inimigos, fundos e a maior parte da UI
  continuam desenhados por código (`_draw` e nós `ColorRect`/`Panel`).
- Os desenhos geométricos restantes são placeholders e podem ser substituídos
  por arte final sem alterar a lógica de jogo. Mantenha os placeholders em
  `assets/placeholders/` e adicione novos recursos em `assets/art/`.
- Pontos de substituição visual: `scripts/player/player.gd`,
  `scripts/enemies/*.gd`, `scripts/stages/stage.gd`,
  `scripts/stages/placeholder_boss.gd` e `scenes/ui/*.tscn`.

## Verificação

### Automatizada

```sh
# Importação/validação sem abrir janela
GODOT="$HOME/Desktop/Godot.app/Contents/MacOS/Godot"
"$GODOT" --headless --path . --import

# Smoke test (recursos, jogador, projéteis, inimigos, chefe e fluxo dos 3 estágios)
"$GODOT" --headless --path . --scene res://tests/SmokeTest.tscn
```

O smoke test verifica carregamento de todos os scripts/cenas, vida e escudo,
upgrades, morte, colisão de projéteis, morte de inimigo, conclusão de chefe,
pausa e a progressão estágio 1 → 2 → 3 → vitória. O código de saída é 0 somente
quando todas as verificações passam.

### Manual (checklist)

1. Abrir no Godot 4.7.2; o projeto deve importar sem erros de script.
2. Iniciar uma partida; mover com WASD/setas e mirar/atirar com o mouse.
3. Deixar um inimigo encostar ou um projétil acertar; conferir vida e escudo no HUD.
4. Pausar com `Esc`; conferir se jogador, inimigos e projéteis congelam.
5. Reiniciar pelo menu de pausa; conferir reinício limpo.
6. Morrer; conferir tela de derrota e botão de reinício.
7. Vencer os três estágios; conferir telas de estágio concluído e vitória.
8. Conferir a moldura dourada superior/inferior, o sprite do tiro básico e que
   os demais visuais continuam geométricos/placeholder.

## Limitações conhecidas

- Os três chefes são placeholders; os encontros reais pertencem ao branch GPT-Sol.
- A moldura de interface e o tiro básico usam arte fornecida pelo usuário; os
  demais elementos visuais ainda são placeholders geométricos.
- Não há seleção de powerups nem armas lendárias; a tela pós-estágio é um
  marcador para o branch Claude.
- Não há áudio, salvamento, opções gráficas ou suporte a controle.
- Balanceamento foi definido para uma demo curta e ainda precisa de playtest
  humano; a verificação automatizada não substitui esse teste.
- `docs/DIRECAO_DE_JOGO.md` está corrompido no repositório (contém uma mensagem
  de erro do PowerShell) e não pôde ser lido; a implementação seguiu os demais
  documentos de direção, tarefas e arte.