# Relatório de integração — branch deepseek

## Ambiente

- Godot **4.7.2 stable** (macOS, GL Compatibility).
- Base: `main` mais recente (arena de chefes, armas/powerups e tarefas) mesclada
  na `deepseek`.
- Módulos de chefes/armas/powerups mantidos a partir da `main`; a fundação,
  campanha, save, áudio e UI são da deepseek.

## O que foi implementado

- Projeto principal, menu inicial com arte fornecida, seleção de ultimate, HUD,
  pausa, opções, vitória, derrota e reinício.
- Jogador com 3 vidas, respawn no mesmo ponto, invencibilidade, escudo em cargas,
  dash, arma básica, armas especiais, ultimate e HUD.
- Seis inimigos comuns com comportamentos distintos.
- Estágios 1 e 2 com ondas, duas escolhas de powerup em-run, boss, recompensa de
  arma e legado; estágio 3 apenas com o Guardião do Periastro e legado.
- Chefes reais do branch GPT-Sol conectados por sinais, arena, fases, invocações
  e limpeza de projéteis.
- Escolhas de armas/powerups do branch Claude integradas ao Player real.
- **Legado Solar**: escolha permanente ao fim de cada estágio, salva em
  `user://apagao_solar.cfg`; aplicada nas runs futuras. Debrief mostra arma,
  melhorias e legado.
- `SaveData` com tolerância a arquivo ausente/inválido, recordes e volumes.
- `AudioManager` com barramentos Master/Music/SFX, volumes persistentes, música e
  efeitos procedurais; arquivos externos opcionais em `assets/audio/`.
- Tela inicial com planeta de lava animado no canto inferior esquerdo, centro
  exato, esferas de Dyson ao redor do sol morto e estrela pequena no canto
  superior direito, centro exato.
- README de execução, controles, save, áudio, testes e exportação.

## Verificação automatizada executada

Importação:

```sh
godot --headless --path . --import
```

Resultado: exit 0, sem erros de script/importação.

Smoke test integrado:

```sh
godot --headless --path . --scene res://tests/SmokeTest.tscn
```

Resultado: **198 verificações, 0 falhas**; cobre recursos, menu/opções, jogador,
dash, armas, vidas, escudo, morte, powerups, recompensa, ultimate, chefes,
PowerupChoice, WeaponReward, LegacyChoice, save válido/inválido, áudio, fluxo dos
três estágios, game over, vitória, nova tentativa e aplicação do legado.

Módulos da main:

```sh
godot --headless --path . --script res://scripts/bosses/check_periastro.gd
godot --headless --path . --script res://scripts/bosses/check_weapons_integration.gd
godot --headless --path . --script res://scripts/bosses/check_powerup_boss_integration.gd
godot --headless --path . --script res://scripts/bosses/check_restart.gd
godot --headless --path . --scene res://scenes/weapons/lab/check_claude.tscn
```

Resultados: 0 falhas; laboratório Claude com 3033 verificações.

Também foram iniciados o menu e uma partida headless sem erros de script e
geradas capturas GUI da tela inicial, configurações, gameplay, escolha de
powerup, recompensa, chefe e pausa.

## Verificação manual pendente

Não foi feito um playtest humano completo de balanceamento. Recomenda-se:

1. Jogar os três estágios com mouse/teclado reais e avaliar dificuldade.
2. Testar as seis armas contra os três chefes e as ondas.
3. Ouvir a mixagem de música/efeitos e ajustar volumes padrão.
4. Fechar e abrir o jogo para confirmar legado/volumes; testar save ausente,
   corrompido e o botão de apagar progresso.
5. Exportar um executável de PC e testar fora do editor.

## Limitações conhecidas

- O áudio é procedural provisório; músicas/licenças finais ainda não existem.
- Balanceamento e legibilidade dos ataques precisam de playtest.
- O save é local e de perfil único; não há nuvem/múltiplos perfis.
- Não há preset de exportação versionado; as instruções estão no README.
- Não há suporte a gamepad nem opções gráficas além de tela cheia.
- As artes de gameplay/chefes ainda são placeholders; a tela inicial, a moldura e
  o tiro básico usam a arte fornecida.
