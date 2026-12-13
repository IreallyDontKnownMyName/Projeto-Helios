# Apagão Solar

O projeto combina um shooter 2D de três estágios com uma simulação de resiliência urbana na `tempo`. A campanha introduz a crise pela missão de Elias. Depois da tentativa de extração em Alfa Centauri, o jogador decide como manter hospital, abastecimento de água e comunicações funcionando durante um apagão e cinco anos depois.

## Como o projeto funciona

| Parte | Implementação |
| --- | --- |
| Motor e projeto | Godot 4.7.2, GDScript, cenas `.tscn`, renderização GL Compatibility e área lógica de 1280 × 720. Cenas agregam nós de jogo e interface. Scripts respondem a entradas e coordenam as mudanças de estado. |
| Menu e abertura | `MainMenu.tscn` chama `intro.gd` ao iniciar. A abertura desenha a animação do Sol e do campo estelar por código. Ao terminar ou pular, emite `finished` e o menu abre a escolha de ultimate. |
| Campanha | `Game` troca cenas e coordena o fim da partida. `Stage` controla ondas e chefes e emite sinais para atualizar o HUD e apresentar recompensas. O estado da partida e o progresso permanente têm responsabilidades próprias em `GameState` e `SaveData`. |
| Combate | O jogador cuida de movimento, mira, escudo e invencibilidade. Armas e projéteis aplicam dano, com melhorias por arma e modificadores do jogador. Pausa e recompensas passam o foco para a interface. |
| Arenas | `stage_tiles.gd` desenha bordas e paredes com os tiles do Claude. `stage_obstacles.gd` move os obstáculos, rebate nas bordas e resolve o contato com jogador e inimigos comuns. Os obstáculos interceptam projéteis, e ataques de acerto direto como laser, arco e anel continuam alcançando os inimigos. |
| Persistência | `SaveData` lê e grava o Legado Solar, recordes e volumes em um arquivo local. A simulação da cidade mantém a comparação de tentativas na sessão. |
| Capítulo da cidade | Na `tempo`, a conclusão do combate registra o recorde e abre a tentativa de extração. `CityModel` calcula custos, cobertura e pressão extrativa. `CitySimulation` liga essas decisões aos cartões, ao mapa e ao relatório do apagão. |

## O que aprendemos na prática

- **Integrar por responsabilidades ajuda a preservar o trabalho das branches.** A mesma abertura pode levar à mesma campanha, e a `tempo` consegue mudar o desfecho para chegar à cidade por meio do fluxo de cenas. A junção dessa abertura com o tutorial exigiu tratar quem tem o foco enquanto a animação está na tela.
- **Arte provisória permite ajustar o combate mais cedo.** Os tiles cabem na mesma grade, enquanto a colisão do obstáculo usa um raio ajustado ao desenho. Com isso, é possível conferir espaço de esquiva e bloqueio de tiros antes do acabamento.
- **Separar regras e interface facilita validar decisões.** O modelo da cidade permite testar, por exemplo, a devolução de créditos ao remover uma medida, a falta de cobertura de um serviço e a diferença entre os dois períodos. Os testes da campanha exercitam a transição e as recompensas, enquanto os do Claude verificam movimento dos obstáculos, colisões e armas dentro do jogo.
- **O caminho completo importa.** Uma cena pode abrir corretamente sozinha e ainda ter problemas no menu, nas transições ou ao pausar. A integração precisa conferir os recursos importados e os caminhos usados pelo jogador.

## O que aprendemos sobre sustentabilidade

A emergência e o planejamento de cinco anos respondem a necessidades diferentes. Um gerador e uma reserva de combustível podem ajudar em uma emergência. Treinamento comunitário, proteção de equipamentos, eficiência, reparo, reaproveitamento e investimentos em geração local e armazenamento contribuem de formas diferentes para a capacidade futura. A simulação torna visível o efeito dessas escolhas por serviço e no índice didático de pressão extrativa.

O jogo também mostra por que é importante medir cada serviço. No cenário de teste com gerador a diesel, reserva de combustível e bomba manual, dois serviços ficam ativos no primeiro apagão e as comunicações ficam sem cobertura. Outro cenário combina gerador solar móvel, proteção de transformadores e equipe comunitária no presente, seguido de eficiência, reaproveitamento e armazenamento comunitário. Nesse cenário simulado, os três serviços ficam ativos nos dois testes e o índice baixa de 20 para 17 ao final.

O ponto de partida físico é que tempestades geomagnéticas podem induzir correntes nas linhas e afetar transformadores. Microrredes projetadas para operar isoladas da rede maior podem ajudar a manter cargas essenciais durante interrupções. A viagem no tempo é ficção. Os créditos e o índice de 0 a 100 são unidades didáticas do jogo. [NOAA](https://www.spaceweather.gov/impacts/electric-power-transmission) · [Departamento de Energia dos EUA](https://www.energy.gov/cmei/systems/solar-integration-distributed-energy-resources-and-microgrids-basics)

## Arte e demonstração

O [inventário de arte](ARTE_PARA_DESENHAR.md) lista o que está em uso e os recursos que ainda precisam de desenho ou acabamento. No Godot, use **F5**, selecione **Iniciar** e confira a abertura. Use **Pular abertura** ou **Esc** para chegar à escolha de ultimate. Na arena, veja os obstáculos em movimento e teste disparos contra eles. Na `tempo`, abra `scenes/city/CitySimulation.tscn` e use **F6** para testar diretamente os dois apagões.
