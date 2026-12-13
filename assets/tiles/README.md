# Tiles dos estágios

Tiles 64×64 gerados proceduralmente por `tools/tilegen/gerador_procedural.py` e escolhidos pela equipe entre 24 candidatos de cada tipo. Para regenerar ou escolher outros, veja as instruções no topo do script.

| Estágio | Paredes | Borda | Obstáculo |
| --- | --- | --- | --- |
| Cinturão das Cinzas (`cinturao_*`) | #14, #17 | #5 | #21 |
| Coroa de Vidro (`coroa_*`) | #9, #10 | #15 | #10 |
| Coração da Fornalha (`fornalha_*`) | #23, #21 | #4 | #16 |

## Arquivos por estágio
- `<estágio>_parede_1.png` e `<estágio>_parede_2.png`: miolo da parede; alterne os dois para evitar repetição. Emendam em qualquer direção.
- `<estágio>_borda_cima/baixo/esq/dir.png`: beirada da parede virada para a arena. O nome indica onde fica a parede (ex.: `borda_cima` é a parede no topo da arena).
- `<estágio>_obstaculo.png`: obstáculo com fundo transparente e sombra projetada. Usa paleta própria para se destacar da parede.

## Como usar no Godot 4
1. Na cena do estágio, adicione um **TileMapLayer** e crie um **TileSet** com Tile Size 64×64.
2. Na aba TileSet, adicione os PNGs do estágio como fontes de atlas (um arquivo por fonte).
3. Adicione uma **Physics Layer** ao TileSet usando a camada 1 (mundo, conforme o contrato em docs/BRANCHES_E_TAREFAS.md) e pinte a colisão dos tiles de parede, borda e obstáculo.
4. Em Project Settings → Rendering → Textures, use **Default Texture Filter = Nearest** para não borrar os pixels.

## Onde estão em uso
`scripts/stages/stage_tiles.gd` desenha as paredes em volta da arena de cada estágio: miolo alternando `parede_1` e `parede_2`, a borda virada para a arena e 4 obstáculos decorativos sobre a parede de baixo. É só visual; a área jogável continua definida pelo `arena_rect` do Player e dos chefes. `stage.gd` cria esse nó em `_add_tile_walls()`.
