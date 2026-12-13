# Apagão Solar — campanha e simulação

Elias Varga atravessa três estágios em busca da semente de ignição. Na branch
`tempo`, a tentativa de extração falha e Elias volta à Terra no presente, onde o
jogador prepara uma cidade para o próximo apagão. O combate se baseia na `safe`,
a versão da Parte 1.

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
   escolha de Legado Solar antes da tentativa de extração em Alfa Centauri.

Elias tem 3 vidas e um escudo com cargas recarregáveis. Ao perder uma vida, ele
continua/volta no ponto em que estava com invencibilidade curta. O jogador mantém
vidas, atributos e arma entre os estágios; perder as 3 vidas encerra a tentativa.
O Canhão de Serviço começa com 4,8 disparos por segundo. A melhoria de Cadência
continua disponível para todas as armas.

## Parte 2 — a cidade no presente

Depois do último Legado Solar, selecione **Tentar extrair a semente em Alfa
Centauri** e depois **Acordar na Terra**. A introdução explica o retorno ao presente antes de abrir o mapa. Para testar a simulação diretamente,
abra `scenes/city/CitySimulation.tscn` e pressione **F6**. A cena
`scenes/city/ExtractionPrompt.tscn` também abre a transição completa com **F6**.

1. No presente, use os 8 créditos para preparar o hospital, a água e as
   comunicações. O mapa mostra a cobertura prevista. Você pode remover medidas
   e recuperar os créditos até iniciar o teste.
2. Teste o apagão e confira a cobertura de cada serviço. Avance cinco anos para
   investir o novo orçamento em geração local, armazenamento, eficiência ou
   reaproveitamento.
3. Simule o segundo apagão. O relatório compara a cobertura e o índice de
   pressão extrativa. **Jogar de novo** conserva a última tentativa para uma
   comparação na mesma sessão.

Para reproduzir um plano com cobertura total, combine gerador solar móvel,
proteção de transformadores e equipe comunitária no presente. Depois, escolha
eficiência, reaproveitamento e armazenamento comunitário. Um plano de emergência
com gerador a diesel, reserva de combustível e bomba manual deixa as comunicações
sem cobertura.

A simulação usa um índice didático de 0 a 100 e uma cidade fictícia. O contexto
real vem dos efeitos de tempestades geomagnéticas na rede e da capacidade de
redes locais de sustentar cargas essenciais durante interrupções.
[NOAA](https://www.spaceweather.gov/impacts/electric-power-transmission) ·
[Departamento de Energia dos EUA](https://www.energy.gov/cmei/systems/solar-integration-distributed-energy-resources-and-microgrids-basics)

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

- Os 13 efeitos gravados foram convertidos para WAV e ficam em `assets/audio/sfx/`.
  Cada efeito acompanha uma ação. A bomba tem um som no lançamento e outro ao
  explodir. O Lança-Laser e o Anel de Contenção soam quando o jogador pressiona
  o disparo, e o áudio para ao soltar.
- `Piu` é o tiro básico. `Piu 2 drone` acompanha os drones. `Pa 12` é o
  Canhão de Fragmentos, `Zap` é o Arco Voltaico e `Lazerzaooo max` é a
  ultimate Raio Solar.
- `Boozinho` acompanha inimigos comuns e a explosão da bomba. `Boon` sinaliza
  a destruição de um chefe ou a derrota da nave. `Shield ativando` toca ao
  recuperar um escudo vazio ou ativar Escudo Solar. `Shield desativar` toca
  quando uma carga é consumida e ainda resta escudo. O novo efeito de quebra
  acompanha a perda da última carga.
- O Godot procura arquivos `.ogg`, `.wav` ou `.mp3` pelo nome do efeito. Músicas e
  efeitos sem gravação continuam usando os sons procedurais do projeto.
- A música `space_ambient_mix.mp3` acompanha a exploração. Os novos efeitos indicam chegada, mudança de fase e derrota de chefe, perda de vida e quebra do escudo.
- Barramentos `Master`, `Music` e `SFX`; volumes configuráveis na tela inicial.
- Músicas finais devem ser escolhidas/licenciadas pela equipe conforme
  `docs/AUDIO_NECESSARIO.md`.

## Estrutura

```
project.godot                     configuração principal e autoloads
scenes/core/Game.tscn             partida/campanha
scenes/city/                      tentativa de extração e simulação
scripts/city/                     modelo, mapa e interface da cidade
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

# teste da cidade, cenários de cobertura e transição
"$GODOT" --headless --path . --scene res://tests/CityTest.tscn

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

O SmokeTest cobre os três estágios, o save e a passagem da tentativa de extração
para a cidade. O CityTest cobre orçamento, previsão e revisão do plano,
comparação entre tentativas e resultados com serviços ativos ou descobertos.

### Checklist manual

1. Abrir no Godot, conferir a tela inicial com o planeta, Dyson e estrela.
2. Abrir Configurações, mexer nos volumes, alternar tela cheia e voltar.
3. Iniciar, escolher ultimate, mover, atirar, usar dash e Q.
4. Receber dano, esvaziar o escudo, perder uma vida e confirmar o respawn.
5. Pausar com Esc, reiniciar e voltar ao menu.
6. Passar por uma escolha de powerup, derrotar o primeiro chefe, escolher arma e
   Legado.
7. Repetir nos estágios 2 e 3. Tentar a extração, entrar na cidade e simular os dois apagões.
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
