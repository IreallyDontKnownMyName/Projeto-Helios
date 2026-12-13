# Lista de arte final para desenhar

## Como usar esta lista
A demo pode usar formas geométricas, cores e rótulos temporários. Esses placeholders servem apenas para validar tamanho, contraste, leitura e funcionamento. Desenhe a arte final depois que o jogo estiver jogável. Use versões orientadas para o mesmo ângulo top-down e mantenha projéteis inimigos, projéteis do jogador e itens coletáveis fáceis de distinguir.

## Arte já integrada

- [x] Sprite da nave de Elias e sprite do Drone de Manutenção.
- [x] Disparo básico e feixe vermelho da ultimate Raio Solar.
- [x] Fundo do menu, Sol morto, Alfa Centauri, faixas de Dyson e moldura do HUD.
- [x] 21 tiles selecionados do Claude. Cada arena tem duas paredes, quatro bordas direcionais e um obstáculo móvel. Os arquivos em `assets/tiles/` usam uma grade de 64 × 64 pixels.

A lista a seguir cobre a arte que ainda precisa ser desenhada ou finalizada. Quando há uma versão funcional em tela, o item descreve o acabamento que falta.

## Prioridade 1 — necessário para uma demo completa

### Jogador e nave
- [ ] Animação da nave em movimento, esquiva e parada, além da rotação já implementada.
- [ ] Estado de dano e estado de escudo ativo.
- [ ] Explosão/derrota do jogador.
- [ ] Perda de vida e reaparecimento com invencibilidade (piscar ou brilho).
- [ ] Ícone pequeno do jogador para HUD ou retrato.

### Três cenários
Para cada estágio, desenhar um fundo em loop ou uma composição que preencha a arena; um segundo plano/parallax é opcional.
- [ ] Cinturão das Cinzas: destroços, coletores solares quebrados, estruturas abandonadas.
- [ ] Coroa de Vidro: superfície/atmosfera luminosa, arcos elétricos e plasma.
- [ ] Coração da Fornalha: interior estelar abstrato, filamentos magnéticos e núcleo ao fundo.
- [ ] Sinais visuais dos perigos ambientais e do contato com os obstáculos. Paredes, bordas e obstáculos já usam os tiles selecionados.
- [ ] Transição ou imagem de entrada para cada estágio.

### Inimigos
Desenhar uma silhueta distinta para cada tipo; incluir animação de movimento ou ataque quando aplicável. Máquinas devem parecer mecânicas; a fauna estelar, orgânica e viva.
- [ ] Torreta Órfã, estacionária e giratória (Cinturão das Cinzas).
- [ ] Coletor Avariado, grande e lento, e seus fragmentos ao explodir (Cinturão das Cinzas).
- [ ] Sentinela da Estação (Coroa de Vidro).
- [ ] Medusa de Plasma, fauna estelar (Coroa de Vidro).
- [ ] Enxame Solar, criaturas pequenas e rápidas da fauna estelar (Coroa de Vidro).
- [ ] Variações de dano/destruição para os inimigos (ao menos efeito de impacto e explosão).

### Bosses
- [ ] Coletor-Mãe: estação coletora gigante e danificada.
- [ ] Painéis solares soltos que giram ao redor do Coletor-Mãe na fase 2.
- [ ] Rainha das Marés: criatura enorme de plasma, a "mãe" das Medusas.
- [ ] Guardião do Periastro, com corpo e silhueta reconhecíveis.
- [ ] Variações de aparência/sinalização que diferenciem as fases de cada boss, incluindo o núcleo exposto do Guardião.
- [ ] Partes/armas móveis ou elementos visuais que telegrafem ataques.
- [ ] Chamas nas bordas da arena que encolhe na fase 3 do Guardião.

### Projéteis e ataques
- [ ] Efeito de cada arma especial, todos distintos entre si:
  - [ ] Lança-Laser: feixe estreito e penetrante.
  - [ ] Bomba de Íons: carga e área de explosão.
  - [ ] Enxame de Drones: os drones aliados e seus tiros.
  - [ ] Arco Voltaico: raio que salta entre inimigos.
  - [ ] Canhão de Fragmentos: tiro em leque.
  - [ ] Anel de Contenção: círculo de laser ao redor da nave.
- [ ] Projéteis inimigos básicos em pelo menos três silhuetas ou cores.
- [ ] Projéteis rápidos, lentos, em leque, anéis, espirais e direcionados usados pelos bosses.
- [ ] Arcos elétricos da Rainha das Marés.
- [ ] Avisos de ataque na arena: linha, círculo, cone ou faixa, conforme os padrões implementados.
- [ ] Impactos, explosões pequenas e explosão de cada boss.

### Powerups e armas
Desenhar ícones quadrados simples e legíveis em tamanho pequeno.
- [ ] Powerup Dano.
- [ ] Powerup Cadência.
- [ ] Powerup Velocidade.
- [ ] Powerup Escudo Reforçado.
- [ ] Powerup Recarga Rápida.
- [ ] Powerup Vida Extra.
- [ ] Ícone da arma básica.
- [ ] Ícone do Lança-Laser.
- [ ] Ícone da Bomba de Íons.
- [ ] Ícone do Enxame de Drones.
- [ ] Ícone do Arco Voltaico.
- [ ] Ícone do Canhão de Fragmentos.
- [ ] Ícone do Anel de Contenção.
- [ ] Ícone ou selo de "melhorar arma atual" e indicador de nível da arma.

### Ultimates
- [ ] Ícone de escolha do Pulso Solar.
- [ ] Ícone de escolha do Raio Solar.
- [ ] Ícone de escolha do Escudo Solar.
- [ ] Efeito circular do pulso e dissipação de projéteis.
- [ ] Efeito de ativação e aparência do escudo da ultimate.
- [ ] Indicador de recarga e estado pronto da ultimate na HUD.

### Interface
- [ ] Logo/título Apagão Solar.
- [ ] Acabamento visual dos botões novos de tutorial, voltar, continuar e reiniciar, incluindo foco e toque visual ao pressionar.
- [ ] HUD: 3 vidas, cargas de escudo e recarga, arma equipada, estágio e chefe.
- [ ] Indicador legível de powerup escolhido e ícones das melhorias acumuladas.
- [ ] Três cartões de opção de powerup, incluindo estado normal e selecionado.
- [ ] Tela de recompensa pós-boss: cartão de melhorar arma e dois cartões de arma nova.
- [ ] Aviso de boss e indicador de fase/vida do boss.
- [ ] Telas de pausa, derrota e resultado/vitória.
- [ ] Elementos gráficos para controles e dicas de esquiva.

## Prioridade 2 — acabamento narrativo e feedback
- [ ] Retrato de Elias para diálogos, briefing ou tela de resultado.
- [ ] Ilustrações de briefing para os três estágios.
- [ ] Ilustração do retorno ao Sistema Solar e das colônias reacendendo, para o final da `safe`.
- [ ] Retratos/ícones dos três bosses para avisos.
- [ ] Retratos ou emblemas da Malha Hélio e das colônias.
- [ ] Partículas de plasma, faíscas, rastros, distorção térmica e brilho do núcleo.
- [ ] Animações de disparo, recarga, troca de arma e escudo quebrando.
- [ ] Elementos de fundo em parallax para dar profundidade sem reduzir a leitura dos projéteis.

## Abertura animada

- [ ] Quadro da humanidade espalhada pelas estrelas.
- [ ] Quadro da Malha Hélio e seus coletores ao redor do Sol.
- [ ] Quadro do Apagão Solar e das colônias escurecendo.
- [ ] Quadro do briefing de Elias e do núcleo de ignição.
- [ ] Quadro da partida da nave para Alfa Centauri.

A versão integrada gera estrelas, Sol e transições por código. As ilustrações podem substituir os quadros provisórios ao longo da sequência.

## Capítulo da cidade na `tempo`

- [ ] Ilustração da tentativa de extração em Alfa Centauri.
- [ ] Efeito de ressonância e transição para a Terra no presente.
- [ ] Mapa final da cidade com quarteirões, ruas, rede elétrica e pontos de serviço.
- [ ] Hospital e seus estados ativo, parcial e sem cobertura.
- [ ] Sistema de abastecimento de água e seus três estados.
- [ ] Central de comunicações e seus três estados.
- [ ] Ícones das medidas de emergência: gerador a diesel, bomba manual e reservatório, rádio com bateria, proteção de transformadores, gerador solar móvel, equipe comunitária e reserva de combustível.
- [ ] Ícones dos investimentos: microrrede solar, eficiência, reparo e reaproveitamento, armazenamento comunitário, rede inteligente, microrrede eólica e expansão extrativa.
- [ ] Efeitos de tempestade geomagnética, queda e restauração da rede no mapa.
- [ ] Acabamento dos cartões de medidas, selos de estado dos serviços e indicador de pressão extrativa.
- [ ] Acabamento das telas de resultado do apagão e da comparação entre tentativas.

## Prioridade 3 — polimento opcional
- [ ] Variações visuais de inimigos e recolorações por estágio.
- [ ] Arte para upgrades raros ou combinações especiais, se forem implementadas.
- [ ] Molduras e transições animadas para menus e recompensas.
- [ ] Efeitos de tela para mudanças de fase do chefe, usados com moderação.
- [ ] Créditos e agradecimentos em uma tela final.

## Especificações a decidir ao produzir a arte
- Confirmar resolução interna, tamanho de sprite, proporção da arena e estilo (pixel art, vetorial ou pintado) antes de exportar o conjunto.
- Entregar imagens com fundo transparente para personagens, inimigos, projéteis, pickups e interface; fundos de estágio podem ser opacos ou em camadas.
- Nomear arquivos de modo descritivo e consistente, sem depender de nomes temporários de placeholder.
- Priorizar contraste e leitura em movimento: a arte de projéteis precisa continuar clara sobre os três fundos.
