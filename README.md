# Apagão Solar — campanha jogável

Shooter roguelike 2D top-down de ficção científica. Elias Varga atravessa três
estágios, enfrenta os três chefes e recupera a semente de ignição para estabilizar
o Sol. A branch `safe` fecha o escopo da Parte 1 para a hackathon. A campanha usa
save local, áudio procedural, arte fornecida pela equipe e imagens provisórias.

## Requisitos e execução

- **Godot 4.7.2** (verificado; o código dos módulos também tem verificações em 4.8).
- O projeto abre em `project.godot`; a cena principal é `scenes/ui/MainMenu.tscn`.

1. Abra o projeto no Godot e pressione **F5**.
2. Escolha a tela inicial e selecione **INICIAR**.
3. Escolha uma ultimate antes da expedição.
4. A partida começa no Cinturão das Cinzas.

Pela linha de comando:

```sh
"$HOME/Desktop/Godot.app/Contents/MacOS/Godot" --path .
```

## Controles

| Ação | Controle |
| --- | --- |
| Mover | `WASD` ou setas |
| Mirar | mouse |
| Atirar | clique esquerdo segurado |
| Dash | `Espaço` |
| Ultimate | `Q` |
| Pausar/retomar | `Esc` |
| Telas | mouse, setas e `Enter` |

## Fluxo da campanha

1. **Cinturão das Cinzas** — ondas de 7, 9 e 10 Drones, Torretas e Coletores; duas escolhas de
   powerup durante a fase; chefe Coletor-Mãe; recompensa de arma; escolha de
   Legado Solar.
2. **Coroa de Vidro** — ondas de 8, 10 e 12 Sentinelas, Medusas e Enxames; duas escolhas de
   powerup; chefe Rainha das Marés; recompensa de arma; Legado Solar.
3. **Coração da Fornalha** — apenas o Guardião do Periastro, em três fases;
   escolha de Legado Solar antes do debrief final.

Elias tem 3 vidas e um escudo com cargas recarregáveis. Ao perder uma vida, ele
continua/volta no ponto em que estava com invencibilidade curta. O jogador mantém
vidas, atributos e arma entre os estágios; perder as 3 vidas encerra a tentativa.
O Canhão de Serviço começa com 4,8 disparos por segundo. A melhoria de Cadência
continua disponível para todas as armas.

## Progresso permanente e save

- Ao fim de cada estágio, a tela **Legado Solar** oferece 3 powerups permanentes
  (Dano, Cadência, Velocidade, Escudo, Recarga).
- A escolha vale para a tentativa atual **e** é somada ao legado salvo para as
  próximas tentativas. A escolha após o terceiro chefe continua útil no próximo
  run.
- O arquivo fica em `user://apagao_solar.cfg` e guarda legado, recordes e volumes.
  Ele tolera ausência ou conteúdo inválido sem impedir o jogo.
- **Configurações** na tela inicial mostra o legado atual, permite ajustar
  volumes, alternar tela cheia e apagar o progresso permanente.
- Reiniciar uma tentativa zera os powerups temporários, a arma e a ultimate, mas
  preserva o Legado Solar e os volumes.

## Áudio

- O projeto usa áudio **procedural placeholder** para tiros, dano, escudo, vidas,
  ultimate, chefes, interface e jingles; não depende de arquivos externos.
- Se existirem arquivos em `assets/audio/music/<nome>.ogg|wav` ou
  `assets/audio/sfx/<nome>.ogg|wav`, eles têm prioridade. Arquivos ausentes são
  ignorados sem bloquear o jogo.
- Barramentos `Master`, `Music` e `SFX`; volumes configuráveis na tela inicial.
- Músicas finais devem ser escolhidas/licenciadas pela equipe conforme
  `docs/AUDIO_NECESSARIO.md`.

## Estrutura

```
project.godot                     configuração principal e autoloads
scenes/core/Game.tscn             partida/campanha
scenes/player/Player.tscn         Elias
scenes/enemies/                   seis inimigos comuns
scenes/stages/Stage1–3.tscn       ondas e fluxo dos estágios
scenes/bosses/                    chefes fornecidos pelo branch GPT-Sol
scenes/powerups/                  escolha de powerup
scenes/weapons/                   recompensa e laboratório de armas
scenes/ui/                        menu, ultimate, HUD, pausa, legado e resultados
scripts/core/                     save, áudio, estado e fluxo da partida
scripts/player/                   jogador e contrato de arma/ultimate
scripts/enemies/                  comportamentos dos inimigos
scripts/stages/                   ondas, escolhas, chefes e transições
scripts/ui/                       telas e configurações
assets/art/ui/main_menu/          arte fornecida para a tela inicial
assets/art/ui/interface/          moldura dourada fornecida
assets/art/player/                nave de Elias fornecida
assets/art/enemies/               arte fornecida para o Drone de Manutenção
assets/art/projectiles/           tiro básico e arte da ultimate Raio Solar
assets/placeholders/items/        ícones provisórios de armas/powerups
tests/SmokeTest.tscn              teste integrado headless
docs/                             direção, contratos, arte e áudio
```

A tela inicial usa a arte fornecida pelo autor. O Sol morto animado aparece no
canto inferior esquerdo, dentro das faixas de Dyson. Alfa Centauri aparece
inteira no canto superior direito.
O Raio Solar usa `solar_beam.png`, exportado de `solar_beam.aseprite`. Para
conferir o efeito, selecione **Raio Solar** antes de iniciar e pressione `Q`.

## Integração

Os contratos atualizados estão em `docs/BRANCHES_E_TAREFAS.md` e no resumo da
branch em `docs/INTEGRACAO_DEEPSEEK.md`.

- Jogador: grupo `player`, camada 2; `take_damage(amount:int)`, vidas, escudo,
  `get_stat`/`modify_stat`, `equip_weapon(Node2D)` e `get_weapon`.
- Armas: `WeaponBase` com `set_aim`, `set_firing`, `fired` e `upgraded`.
- Chefes: grupo `enemies`, `take_damage(amount, source)`, `defeated`,
  `health_changed`, `phase_changed`, `arena_rect` e `summon_requested` quando
  aplicável.
- Escolhas: `powerup_choice.tscn`, `weapon_reward.tscn` e `LegacyChoice.tscn`.

## Verificação

```sh
# importar e compilar
GODOT="$HOME/Desktop/Godot.app/Contents/MacOS/Godot"
"$GODOT" --headless --path . --import

# teste integrado da campanha, save, áudio, armas e chefes
"$GODOT" --headless --path . --scene res://tests/SmokeTest.tscn

# laboratório de armas/powerups
"$GODOT" --headless --path . --scene res://scenes/weapons/lab/check_claude.tscn
```

Também foram executadas as verificações da main:

```sh
"$GODOT" --headless --path . --script res://scripts/bosses/check_periastro.gd
"$GODOT" --headless --path . --script res://scripts/bosses/check_weapons_integration.gd
"$GODOT" --headless --path . --script res://scripts/bosses/check_powerup_boss_integration.gd
"$GODOT" --headless --path . --script res://scripts/bosses/check_restart.gd
```

O SmokeTest verifica a transição pelos três estágios e o debrief. Ele também
confere vidas, escudo, recompensas, gravação do legado e o efeito do Raio Solar.
Em Godot 4.7.2 no macOS, foram **214 verificações e 0 falhas**. Uma
partida automatizada com eventos de teclado e mouse também percorreu as ondas e
venceu os três chefes com o Canhão de Serviço, fazendo as nove escolhas e
testando pausa, movimento, dash e Raio Solar.

### Checklist manual

1. Abrir no Godot, conferir a tela inicial com o planeta, Dyson e estrela.
2. Abrir Configurações, mexer nos volumes, alternar tela cheia e voltar.
3. Iniciar, escolher ultimate, mover, atirar, usar dash e Q.
4. Receber dano, esvaziar o escudo, perder uma vida e confirmar o respawn.
5. Pausar com Esc, reiniciar e voltar ao menu.
6. Passar por uma escolha de powerup, derrotar o primeiro chefe, escolher arma e
   Legado.
7. Repetir nos estágios 2 e 3; conferir vitória/debrief.
8. Fechar e abrir o jogo; conferir que legado e volumes permaneceram.
9. Testar save ausente/inválido e o botão de apagar progresso.

## Exportação para Windows e macOS

Use os presets **Windows Desktop** (x64) e **macOS** (universal) no Godot.

1. Instale os export templates da mesma versão em **Editor → Gerenciar Templates
   de Exportação**.
2. Crie a pasta `build/` no projeto e abra **Projeto → Exportar**.
3. Escolha o preset da máquina de destino e exporte para `build/`.
4. Teste o executável fora do editor, incluindo save em `user://`.

```sh
mkdir -p build
"$GODOT" --headless --path . --export-release "Windows Desktop"
"$GODOT" --headless --path . --export-release macOS
```

O preset de macOS usa `codesign` das ferramentas de linha de comando da Apple
para assinar a build ad hoc, destinada ao teste local. O pacote abre como
`Apagao Solar.app` e usa a mesma pasta de save do projeto no editor.

## O que falta para a apresentação da Parte 1

- Fazer uma partida humana na máquina da apresentação para ajustar a dificuldade,
  a leitura dos ataques, o volume e a duração dos três estágios.
- No Windows, abrir o executável exportado e conferir controles, áudio e
  persistência do Legado Solar fora do editor.
- Caso a apresentação exija acabamento final, substituir os placeholders de
  cenários, chefes, inimigos restantes e ícones, e registrar os créditos da arte
  e as licenças do áudio. A lista está em `docs/ARTE_PARA_DESENHAR.md`.
