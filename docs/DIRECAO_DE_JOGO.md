# Apagão Solar
## Documento de direção narrativa e gameplay

Este documento é a fonte de verdade do protótipo. Use-o para orientar implementação, escrita, arte e áudio, inclusive quando o trabalho for feito por outras IAs. Se um detalhe não estiver definido aqui, escolha a solução mais simples que preserve a ficção científica épica, o tom esperançoso e o escopo de uma demo curta.

## 1. Conceito

**Gênero:** shooter roguelike 2D de visão superior com bullet hell, seguido de uma simulação urbana de resiliência energética na branch `tempo`.

**Plataforma inicial:** PC. O projeto deve ser feito em Godot e publicado como código-fonte no GitHub, acompanhado de instruções para abrir e executar.

**Premissa em uma frase:** Um piloto tenta extrair uma semente estelar para salvar o Sol e, após a falha, volta à Terra no presente para ajudar uma cidade a enfrentar apagões.

**Fantasia do jogador:** sobreviver à expedição de Elias e tomar decisões coletivas que mantenham os serviços essenciais da cidade funcionando.

## 2. História — fonte de verdade

### O passado

A humanidade deixou de depender de planetas. Ao longo de muitos séculos, construiu habitats, cidades orbitais e redes de transporte por todo o Sistema Solar. Essa expansão transformou a humanidade numa supercivilização: milhões de pessoas viviam fora da Terra, e quase toda a infraestrutura dependia de energia abundante e previsível.

Para sustentar esse mundo, foi construída a **Malha Hélio**, uma rede de coletores e estações que capturava uma fração crescente da energia solar. No início, a Malha parecia inesgotável. Cada crise energética era resolvida com mais coletores, mais transmissão e mais consumo. Os sinais de instabilidade do Sol foram tratados como ruído ou problema futuro.

O Sol não está literalmente sem combustível. A extração descontrolada da Malha Hélio perturbou seus campos magnéticos e os ciclos que mantinham a estrela estável. A atividade solar tornou-se errática. A produção útil da Malha caiu, as redes começaram a falhar e um escurecimento gradual ameaçou todas as colônias. Esse evento é chamado de **Apagão Solar**.

### A missão

Os cientistas descobrem que uma estrela de Alfa Centauri possui um **núcleo de ignição**: uma estrutura ficcional extremamente densa e estável que pode servir como catalisador para reorganizar os campos do Sol. O núcleo não substitui o Sol nem contém uma estrela inteira. É uma pequena semente de energia e estabilidade, capaz de iniciar a recuperação se for integrada ao coração da Malha Hélio.

Extrair a semente é perigoso. A operação pode ferir a estrela próxima e, se executada sem precisão, não salvará ninguém. A equipe prepara uma nave automatizada para a travessia, mas as falhas da Malha e as tempestades eletromagnéticas impedem o controle remoto. Um piloto precisa conduzir a nave, abrir caminho e executar a extração manualmente.

O protagonista é **Elias Varga**, piloto e especialista em operações de risco. Ele não parte porque acredita que uma pessoa possa resolver tudo sozinha; parte porque a missão exige alguém presente no local, capaz de tomar decisões quando a comunicação e os sistemas automáticos falharem. Elias sabe que talvez não volte, mas sua motivação é preservar a chance de que outras pessoas tenham um futuro.

### A fauna estelar

A estrela próxima abriga **formas de vida nativas** feitas de plasma e energia. Elas não têm relação com o Apagão Solar e não são invasoras: são criaturas que vivem ali e reagem à aproximação da nave e à extração do núcleo como uma ameaça ao seu ambiente. Combatê-las reforça que a missão tem um custo para outros além da humanidade.

### Jornada em três estágios

1. **Cinturão das Cinzas** — Elias cruza destroços de satélites, coletores solares avariados e naves de resgate à deriva. Os perigos são máquinas de manutenção descontroladas e armamentos que continuam seguindo protocolos antigos. O estágio apresenta movimento, disparo, esquiva e leitura de padrões. Termina no boss **Coletor-Mãe**.
2. **Coroa de Vidro** — A nave entra na atmosfera externa da estrela próxima. Plasma, arcos elétricos e distorções magnéticas criam perigos ambientais e padrões de projéteis mais densos. A defesa automatizada da estação de extração interpreta qualquer aproximação como ameaça, e a fauna estelar reage à presença da nave. Termina na boss **Rainha das Marés**.
3. **Coração da Fornalha** — Elias chega ao núcleo e enfrenta o **Guardião do Periastro**, uma máquina construída para impedir qualquer extração. Este estágio é apenas a luta contra o chefe. Ao derrotá-lo, Elias escolhe o último Legado Solar e chega ao ponto de extração da semente.

### Desfecho

Ao acionar a tentativa de extração, o campo da nave entra em ressonância com o núcleo. A tentativa desestabiliza a estrela de Alfa Centauri, que explode junto com a semente e a fauna local. A ressonância da Malha Hélio devolve Elias à Terra no presente, oferecendo uma segunda chance para prevenir a crise. Uma tempestade geomagnética ameaça a rede da cidade, que precisa preparar o hospital, o abastecimento de água e as comunicações.

A cidade decide o que instalar com os recursos disponíveis e testa sua resposta a um apagão. Cinco anos depois, um segundo teste mostra o que os investimentos conseguiram manter e o custo extrativo do caminho escolhido. A Malha Hélio e a viagem no tempo pertencem à ficção da campanha. O clima espacial e a resiliência elétrica fornecem a base educativa da simulação. [NOAA](https://www.spaceweather.gov/impacts/electric-power-transmission)

## 3. Regras de tom e continuidade para IAs

- Manter um tom épico, tenso e esperançoso. O perigo é real, mas a história não deve ser cínica nem terminar em desespero.
- Elias é competente, humano e determinado. Evitar transformá-lo num herói invulnerável, escolhido por profecia ou movido por vingança.
- A crise foi causada por decisões e sistemas humanos, especialmente a extração sem limites. Não atribuir o Apagão a uma invasão alienígena ou a uma entidade maligna.
- Os inimigos são máquinas, drones, defesas automatizadas, fenômenos estelares e a fauna nativa da estrela próxima. Os aliens são criaturas do ambiente, não uma civilização invasora nem vilões: não dar a eles planos, motivações malignas ou culpa pelo Apagão.
- Não introduzir facções ou personagens centrais novos sem necessidade para a demo.
- A semente de ignição é tecnologia especulativa, não uma explicação científica real. Tratá-la com consistência como catalisador, não como combustível infinito ou cura instantânea.
- A estrela de Alfa Centauri e a semente são destruídas na tentativa de extração. A volta ao presente oferece uma chance de prevenir a crise.
- Manter nomes e fatos deste documento consistentes em diálogos, menus, descrições, arte e textos de encerramento.

## 4. Estrutura de gameplay

### Loop da partida

1. Iniciar uma expedição com Elias, a arma básica e 3 vidas.
2. **Estágio 1 (Cinturão das Cinzas):** sobreviver às ondas e escolher **2 powerups** durante a fase. Derrotar o boss Coletor-Mãe, escolher a recompensa de arma e escolher o **Legado Solar**.
3. **Estágio 2 (Coroa de Vidro):** sobreviver às ondas e escolher **2 powerups** durante a fase. Derrotar a boss Rainha das Marés, escolher a recompensa de arma e o **Legado Solar**.
4. **Estágio 3 (Coração da Fornalha):** apenas a luta contra o Guardião do Periastro, seguida da escolha de **Legado Solar**.
5. Registrar a conclusão do combate e mostrar a tentativa de extrair a semente. Sua falha abre a simulação no presente. O relatório da cidade inclui a configuração final de Elias.
6. Se Elias perder as 3 vidas, encerrar a tentativa e permitir reiniciar a expedição do zero, preservando o legado permanente.

Total por run: 4 escolhas de powerup em-run, 2 recompensas de arma e 3 escolhas de Legado Solar.

### Simulação no presente

- **Hoje.** O jogador investe 8 créditos em medidas de emergência, revê o plano e testa o primeiro apagão.
- **Cinco anos depois.** Um novo orçamento de 8 créditos financia investimentos duráveis. A previsão da cobertura combina o que permaneceu das medidas de emergência com o plano atual.
- **Resultado.** Mostrar os serviços ativos, parciais e descobertos, suas contribuições e a evolução do índice de pressão extrativa. Uma nova tentativa permite comparar o desempenho na mesma sessão.

### Vida e escudo

- Elias tem **3 vidas por run**. Perdeu as três, a tentativa termina.
- Ao perder uma vida, Elias **reaparece no mesmo ponto** onde estava, com alguns segundos de invencibilidade.
- Por cima das vidas há um **escudo** que absorve dano antes de uma vida ser perdida. O escudo **recarrega sozinho com o tempo** depois de alguns segundos sem receber dano.

### Combate bullet hell

- Usar visão superior 2D e controle direto de movimento em tempo real.
- O jogador deve conseguir distinguir projéteis inimigos, projéteis aliados, perigos ambientais, vidas e escudo.
- Padrões intensos precisam continuar legíveis: usar formas, cores e velocidades distintas, oferecer espaço para esquiva e evitar ataques inevitáveis.
- Cada estágio deve introduzir ou combinar padrões de ataque próprios. O chefe final deve testar leitura e movimento, não depender apenas de vida elevada.

### Controles (PC)

| Ação | Comando |
| --- | --- |
| Mover | WASD |
| Mirar | Mouse |
| Atirar | Clique esquerdo (o tiro sai enquanto o botão é pressionado) |
| Dash/esquiva | Espaço |
| Ultimate | Q |
| Pausar | Esc |

Registrar os controles no README e exibi-los no jogo.

### Powerups

Em cada escolha, apresentar **3 opções distintas** sorteadas da lista abaixo; o jogador escolhe uma. Os efeitos se acumulam (ex.: Dano duas vezes = +50%). A oferta deve ser legível antes da seleção.

| Powerup | Efeito |
| --- | --- |
| Dano | +25% de dano |
| Cadência | +20% de velocidade de ataque |
| Velocidade | +15% de movimento e dash mais longo |
| Escudo Reforçado | +1 carga de escudo |
| Recarga Rápida | Escudo recarrega 30% mais rápido |
| Vida Extra | Recupera 1 vida perdida (máximo de 3) |

- **Vida Extra** só entra no sorteio se o jogador já perdeu ao menos uma vida.
- As opções devem ser balanceadas para que cada escolha represente um estilo útil, sem tornar uma única melhoria obrigatória.

### Legado Solar (progresso permanente)

Ao fim de cada um dos três estágios, o jogador escolhe **1 entre 3** opções de
Legado Solar: Dano, Cadência, Velocidade, Escudo Reforçado ou Recarga Rápida. A
escolha:

- vale imediatamente para a tentativa atual;
- é somada ao progresso permanente salvo;
- é aplicada no início das próximas tentativas;
- depois do terceiro estágio, continua útil no próximo run.

Vida Extra não entra no Legado permanente porque o teto é 3 vidas; ela continua
disponível nas escolhas durante a fase. O progresso fica em
`user://apagao_solar.cfg`, com tolerância a arquivo ausente/inválido. A tela de
Configurações permite ver o legado, ajustar volumes e apagar o progresso
permanente. As duas escolhas em-run dos estágios 1 e 2 continuam existindo; o
Legado Solar é a recompensa de fim de estágio prevista no pedido original.

### Armas e recompensa de boss

Após derrotar o boss dos estágios 1 e 2, o jogador escolhe uma entre três opções:

- **Melhorar a arma atual:** mais dano e um efeito extra próprio da arma (ex.: laser mais largo, bomba com raio maior).
- **Pegar uma de 2 armas novas**, sorteadas entre as 6 armas especiais.

Regras do sorteio:

- A arma atualmente equipada não entra no sorteio.
- As duas armas oferecidas por um mesmo boss são sempre diferentes.
- Uma arma oferecida e recusada no boss 1 pode aparecer de novo no boss 2.
- Ao trocar de arma, os upgrades já obtidos **passam para a arma nova**.
- A partida deve continuar vencível usando apenas a arma básica com upgrades.

| Arma | Comportamento | Papel |
| --- | --- | --- |
| **Lança-Laser** | Feixe estreito e penetrante | Inimigos alinhados |
| **Bomba de Íons** | Carga que explode em área | Grupos e alvos próximos |
| **Enxame de Drones** | 2–3 drones reprogramados que miram sozinhos | Permite focar na esquiva |
| **Arco Voltaico** | Raio que salta de um inimigo para o próximo, até 3–4 alvos | Inimigos espalhados |
| **Canhão de Fragmentos** | Tiro em leque, forte de perto | Estilo agressivo |
| **Anel de Contenção** | Círculo de laser sempre ligado ao redor da nave; causa dano por contato e não destrói projéteis | Combate de perto |

Cada arma precisa ter comportamento, alcance e efeito visual próprios.

### Ultimate

Antes da partida, o jogador escolhe uma ultimate, que fica fixa durante a run. Ela é ativada com Q e recarrega com o tempo (18 s por padrão).

| Ultimate | Efeito |
| --- | --- |
| Pulso Solar | Dano em área ao redor da nave e remoção de projéteis próximos |
| Raio Solar | Feixe largo e forte na direção da mira, distinto do Lança-Laser |
| Escudo Solar | +2 cargas de escudo extras por 8 segundos; o dano gasta as extras primeiro |

### Inimigos

| Estágio | Inimigo | Comportamento |
| --- | --- | --- |
| Cinturão das Cinzas | Drone de Manutenção | Avança em direção ao jogador e atira devagar em linha reta |
| Cinturão das Cinzas | Torreta Órfã | Estacionária; gira para acompanhar a nave e dispara em sua direção após um aviso |
| Cinturão das Cinzas | Coletor Avariado | Grande e lento; explode em fragmentos ao ser destruído |
| Coroa de Vidro | Sentinela da Estação | Rajadas em leque mirando o jogador |
| Coroa de Vidro | Medusa de Plasma (fauna estelar) | Flutua devagar e solta anéis de projéteis que se expandem |
| Coroa de Vidro | Enxame Solar (fauna estelar) | Grupos pequenos e rápidos que tentam cercar o jogador |

### Bosses

**Coletor-Mãe (Cinturão das Cinzas)** — estação coletora gigante e danificada que segue protocolos antigos.
- Fase 1: lança Drones de Manutenção e solta círculos de tiros girando.
- Fase 2 (metade da vida): painéis solares soltos giram ao redor dele como escudos; o jogador precisa achar as brechas.

**Rainha das Marés (Coroa de Vidro)** — criatura enorme de plasma da fauna estelar, a "mãe" das Medusas.
- Fase 1: ondas densas de anéis de projéteis.
- Fase 2: chama o Enxame Solar e dispara arcos elétricos que cortam a tela, sempre com aviso visual antes de acertar.

**Guardião do Periastro (Coração da Fornalha)** — chefe final.
- Fase 1, Protocolo de Defesa: usa padrões dos inimigos comuns já enfrentados.
- Fase 2, Ecos: combina os escudos giratórios do Coletor-Mãe com os anéis de plasma da Rainha das Marés.
- Fase 3, Fornalha Exposta: o núcleo fica exposto e a arena encolhe com chamas nas bordas, até cerca de 60% do tamanho original. O núcleo dispara espirais de projéteis com um caminho livre entre os braços. A cada ciclo, o núcleo pulsa e recebe dano extra por alguns segundos.
- Regras de justiça da fase 3: as chamas avançam devagar e com aviso visual; a espiral nunca fecha totalmente; se a luta passar de um certo tempo, a arena para de encolher.

## 5. Direção visual e áudio

- Contrastar o vazio escuro do espaço com o brilho ameaçador da estrela e os pontos de luz frágeis das colônias.
- Dar a cada estágio uma paleta e silhueta reconhecíveis: destroços frios no Cinturão das Cinzas, plasma branco e dourado na Coroa de Vidro, e calor vermelho intenso no Coração da Fornalha.
- A fauna estelar deve parecer orgânica e viva, diferente das silhuetas mecânicas das máquinas.
- Comunicar dano, escudo, perda de vida, coleta de powerup e arma equipada com efeitos imediatos e fáceis de distinguir durante o caos.
- Usar áudio para sinalizar ataques perigosos, mudança de fase do chefe, dano recebido e escolha de melhoria. A música pode crescer em escala ao longo da jornada, reservando um tema mais aberto e calmo para o retorno.

## 6. Escopo do protótipo

**Obrigatório:** três estágios; combate bullet hell; arma básica; 3 vidas e escudo recarregável; os inimigos listados; os três bosses; 2 escolhas de powerup (3 opções cada) nos estágios 1 e 2; recompensa de arma após os bosses 1 e 2 com as 6 armas especiais; escolha de Legado Solar ao fim de cada estágio com save local; ultimate escolhida antes da partida; áudio com volumes; vitória, derrota e reinício; telas de início, opções, pausa e resultado; README para PC e instruções de exportação.

**Fora do escopo inicial:** multiplayer, campanha longa, vários personagens jogáveis, árvore extensa de habilidades, narrativa ramificada, publicação em loja ou adaptação para celular. O progresso permanente agora faz parte da demo como Legado Solar.

## 7. Critérios de aceite

- Uma pessoa consegue abrir e executar o projeto no Godot seguindo o README.
- É possível completar uma partida pelos três estágios, entender os padrões e derrotar o chefe final com a arma básica.
- Os estágios 1 e 2 apresentam 2 escolhas de powerup com 3 opções diferentes cada e aplicam a escolha feita.
- Ao fim de cada estágio há uma escolha de Legado Solar com 3 opções; a escolha é salva e aplicada nas próximas tentativas.
- Após os bosses 1 e 2, o jogador pode melhorar a arma atual ou escolher uma de 2 armas sorteadas, seguindo as regras do sorteio; os upgrades passam para a arma nova.
- Cada uma das 6 armas especiais tem comportamento visualmente distinto.
- Perder uma vida faz Elias reaparecer no mesmo ponto; perder as 3 permite iniciar uma nova tentativa sem estado quebrado ou recompensa indevida.
- O Guardião e o último Legado levam à tentativa de extração. Ela falha, destrói a estrela de Alfa Centauri e leva Elias à cidade no presente.
- A cidade apresenta previsões atualizadas pelo plano, dois testes e reinício. Planos distintos produzem coberturas e pressões extrativas diferentes.
- Os textos e recursos do jogo respeitam a história e as regras de continuidade deste documento.

## 8. Ideias futuras

Ideias registradas para depois do protótipo. Não implementar na demo.

- Nenhuma no momento. A ultimate, antes listada aqui, entrou na demo (seção 4).
