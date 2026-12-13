# Branches e divisão de trabalho

## Regra de integração
Cada IA trabalha apenas na branch indicada. main continua estável e recebe mudanças somente depois que a integração abrir no Godot e passar as verificações manuais. Não faça merge entre branches sem revisar conflitos e limites de propriedade.

Antes de começar, traga a main atualizada para a sua branch (`git merge origin/main`): ela contém a versão atual de docs/DIRECAO_DE_JOGO.md, que é a fonte de verdade.

## Escopo atual (resumo de docs/DIRECAO_DE_JOGO.md)
- Elias tem 3 vidas por run; ao perder uma, reaparece no mesmo ponto com invencibilidade curta. Um escudo recarregável absorve dano antes da vida.
- Controles: WASD move, mouse mira, clique esquerdo segurado atira, Espaço faz dash, Q ativa a ultimate, Esc pausa.
- Estágio 1 (Cinturão das Cinzas): ondas, 2 escolhas de powerup durante a fase, boss Coletor-Mãe, recompensa de arma.
- Estágio 2 (Coroa de Vidro): ondas, 2 escolhas de powerup durante a fase, boss Rainha das Marés, recompensa de arma.
- Estágio 3 (Coração da Fornalha): apenas o Guardião do Periastro.
- Seis powerups acumuláveis, seis armas especiais e uma ultimate escolhida antes da partida (Pulso Solar, Raio Solar ou Escudo Solar).

## Branches

### main — estável
Direção do jogo, lista de artes finais, regras compartilhadas e, futuramente, apenas uma versão integrada que abre e funciona. Não implementar features experimentais diretamente aqui.

### safe — Parte 1

Versão integrada do shooter para a hackathon. Fonte do combate, da arte e do
balanceamento usados na `tempo`.

### tempo — Parte 2

Continuação a partir de `safe`. Mantém o combate e integra a tentativa de
extração e a simulação da cidade. O modelo, o mapa e as telas próprias ficam em
`scripts/city/` e `scenes/city/`. As cenas `CityTest` e `SmokeTest` verificam a
simulação e a transição a partir da campanha.

### deepseek — base jogável ampla
Leia docs/AGENT_DEEPSEEK.md. Estrutura Godot e fundação: project.godot, cena principal, menus, HUD, pausa, resultado/debrief, jogador (movimento, dash, mira, vidas, escudo, respawn), os seis inimigos comuns, fluxo dos três estágios e o estado da run entre estágios. Dono de project.godot, cenas principais, scripts/core, scripts/player, scripts/enemies, scripts/stages, scripts/ui e assets/placeholders/base.

### gpt-sol — os três bosses
Leia docs/AGENT_GPT_SOL.md. Coletor-Mãe, Rainha das Marés e Guardião do Periastro, com fases, padrões bullet hell e avisos, além do componente de ultimate (scripts/bosses/ultimate.gd). Dono de scenes/bosses, scripts/bosses e assets/placeholders/bosses.

### claude — powerups, armas e recompensas
Leia docs/AGENT_CLAUDE.md. Tela de escolha de powerup, os seis powerups, a arma básica, as seis armas especiais, a melhoria de arma e a tela de recompensa pós-boss. Dono de scenes/powerups, scenes/weapons, scripts/powerups, scripts/weapons e assets/placeholders/items.

## Contrato de integração
Todos os módulos seguem estes nomes. Se um contrato precisar mudar, documente a mudança na sua branch e avise no arquivo de tarefa antes de depender dela.

### Grupos
- `player`: o nó do jogador (um só).
- `enemies`: todo inimigo comum e todo boss que pode receber dano. Armas que miram sozinhas (drones, arco voltaico) procuram alvos neste grupo.
- `enemy_projectiles`: projéteis inimigos (opcional, para limpar a tela entre fases).

### Camadas de colisão (2D physics)
| Camada | Uso |
| --- | --- |
| 1 | mundo/bordas da arena |
| 2 | jogador (hurtbox) |
| 3 | projéteis do jogador |
| 4 | inimigos e bosses (hurtbox) |
| 5 | projéteis inimigos e perigos |

### Dano
- Inimigos e bosses: `take_damage(amount: float, source_position: Vector2 = Vector2.INF) -> void`. Armas passam a posição global de origem do tiro quando houver (os painéis do Guardião usam isso para bloquear); ataques de área podem omitir. Um boss emite `defeated` uma única vez.
- Jogador: `take_damage(amount: int = 1) -> void`. O escudo absorve primeiro; durante a invencibilidade o dano é ignorado.

### Jogador (DeepSeek publica, os outros consomem)
- Sinais: `life_lost(lives_left: int)`, `died`, `shield_changed(current: int, maximum: int)`, `lives_changed(current: int, maximum: int)`.
- Atributos acumulados por powerups, lidos e alterados por nome:
  - `get_stat(key: StringName) -> float`
  - `modify_stat(key: StringName, amount: float) -> void`
  - Chaves: `damage_mult`, `fire_rate_mult`, `move_speed_mult`, `dash_mult` (começam em 1.0), `shield_max` (cargas, começa no valor base), `shield_recharge_mult` (começa em 1.0).
- Vidas: `lives`, `max_lives` (3) e `restore_life() -> bool`.
- Arma: o jogador tem um ponto de montagem e chama a arma equipada. `equip_weapon(weapon: Node2D) -> void` substitui a arma atual; `get_weapon() -> Node2D`. A cada frame o jogador informa a mira e o gatilho (ver interface da arma abaixo).

### Arma (Claude publica, o jogador consome)
Toda arma estende `scripts/weapons/weapon_base.gd`:
- `weapon_id: StringName`, `display_name: String`, `level: int`.
- `set_aim(direction: Vector2)` e `set_firing(pressed: bool)`; a arma cuida da própria cadência.
- Lê `damage_mult` e `fire_rate_mult` do jogador a cada disparo, então upgrades passam automaticamente para a arma nova.
- `upgrade()` sobe o nível (mais dano e o efeito extra da arma).
- Fábrica: `WeaponCatalog.create(id: StringName) -> Node2D`.

### Telas de escolha (Claude publica, o estágio consome)
- `scenes/powerups/powerup_choice.tscn`: `open(player)`, sinal `closed(powerup_id: StringName)`. Pausa o jogo enquanto aberta.
- `scenes/weapons/weapon_reward.tscn`: `open(player)`, sinal `closed(choice: StringName)`. Também pausa o jogo.
- O estágio decide quando abrir: duas escolhas de powerup em cada um dos estágios 1 e 2, e a recompensa de arma depois do `defeated` dos bosses 1 e 2.
- Resumo para o debrief: `scripts/powerups/loadout.gd` expõe `describe(player) -> PackedStringArray`.

### Ultimate (GPT-Sol publica, DeepSeek integra)
- Componente `scripts/bosses/ultimate.gd`, documentado em docs/INTEGRACAO_PERIASTRO.md na branch gpt-sol.
- A base mostra a escolha da ultimate antes da partida, chama `choose(id)` e, com Q, `activate(origin, direction, targets)` passando os nós do grupo `enemies`.
- `shield_requested(amount)` é aplicado pelo Player; a base decide como converter esse valor em proteção temporária.
- `charge_changed(remaining, maximum)` alimenta a HUD. Criar uma instância nova ao reiniciar.

### Boss (GPT-Sol publica, o estágio consome)
- Sinais: `defeated`, `health_changed(current: float, maximum: float)`, `phase_changed(phase: int)`.
- `arena_rect: Rect2` exportado, em coordenadas globais; jogador encontrado pelo grupo `player` ou por `player_path`.
- O boss não remove a si mesmo; o estágio cuida da transição.

## Antes de integrar
Abrir o projeto no Godot, jogar até onde o módulo permite e registrar falhas conhecidas no relatório da branch.


## Pendências para terminar o projeto

Estas tarefas ainda precisam ser verificadas e implementadas. A arena existente é um protótipo, não a campanha completa. Antes de trabalhar, incorpore a main atual à sua branch, preservando seus próprios commits.

### deepseek — maior volume: base e campanha
- [ ] Criar projeto principal, menus, controles, pausa, opções, HUD, telas de vitória/derrota e reinício.
- [ ] Completar jogador: movimento, mira, arma, dash, escudo, vidas, respawn e invencibilidade; integrar ultimate e HUD.
- [ ] Implementar os seis inimigos comuns, ondas dos dois primeiros estágios, cenários provisórios e transição ao terceiro chefe.
- [ ] Conectar ondas, chefes, escolhas, recompensas e encerramento; preservar estado da run e limpar projéteis.
- [ ] Implementar progresso permanente entre tentativas com gravação local, distinto do reinício da run; tolerar save ausente ou inválido.
- [ ] Integrar eventos de áudio e volumes geral, música e efeitos, com placeholders e tolerância a arquivos ausentes. Seguir docs/AUDIO_NECESSARIO.md.
- [ ] Documentar execução e exportação no PC; testar campanha, derrota, reinício, pausa e save.

### gpt-sol — poucas tarefas difíceis: chefes e ultimate
- [ ] Integrar os três chefes existentes à campanha pelos contratos, incluindo sinais, colisões, limpeza e transições.
- [ ] Revisar padrões, avisos, fases, desempenho e justiça da arena e dos ataques; manter espaço para esquiva.
- [ ] Integrar as três ultimates ao jogador real: proteção temporária, recarga, HUD e reinício; testar sem alvos.
- [ ] Documentar verificações e corrigir os problemas identificados.

### claude — poucas tarefas difíceis: armas e escolhas
- [ ] Integrar armas e recompensas existentes ao jogador real, com mira, cadência, colisões, troca e preservação de melhorias.
- [x] Validar as seis armas, sorteios sem duplicatas, três opções de powerup, vida extra, pausa e reinício.
- [x] Ajustar interface e descrições e tornar os gatilhos de escolha reutilizáveis pela campanha.
- [x] Testar interações entre armas, chefes e melhorias acumuladas; documentar contrato e limitações.

### main — integração estável
- [ ] Revisar e integrar o trabalho das branches após testes no Godot e resolução de conflitos.
- [ ] Testar run completa, derrota, reinício, controles, áudio e save.
- [ ] Integrar arte final feita pela equipe, registrar créditos/licenças de músicas e atualizar README e exportação.

### Alinhar regras antes de concluir
O pedido original inclui melhorias permanentes e escolher uma entre três opções de powerup ao fim de cada estágio. A direção atual exclui progresso permanente e prevê duas escolhas durante cada um dos dois primeiros estágios, nenhuma no terceiro. O trabalho acima inclui o save solicitado. Atualizar a direção e o fluxo para refletir o pedido original e definir como a escolha após o terceiro estágio será útil depois da vitória.

**Decisão da equipe (13/12):** manter 2 escolhas de powerup durante cada um dos estágios 1 e 2 e nenhuma no estágio 3, como em docs/DIRECAO_DE_JOGO.md. O fluxo de escolhas da branch claude (`RunRewards`) segue essa regra. O progresso permanente continua com a branch deepseek.

Consultar docs/ARTE_PARA_DESENHAR.md e docs/AUDIO_NECESSARIO.md. As IAs devem usar somente artes provisórias; a arte definitiva é feita pela equipe.

### Decisão de alinhamento aplicada na branch deepseek

A campanha implementada mantém as duas escolhas de powerup em-run dos estágios 1
e 2 e acrescenta uma escolha **Legado Solar** ao fim de cada um dos três
estágios. O Legado é aplicado na tentativa atual e salvo em
`user://apagao_solar.cfg` para as próximas tentativas; a escolha após o terceiro
estágio fica registrada para runs futuros. Vida Extra continua apenas nas
escolhas em-run, pois o teto de vidas é 3. O debrief mostra arma, melhorias e
legado. `SaveData` tolera arquivo ausente/inválido e a tela de Configurações
permite apagar o progresso permanente.
