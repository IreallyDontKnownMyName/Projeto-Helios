# Lista de arte final para desenhar

## Como usar esta lista
A demo pode usar formas geométricas, cores e rótulos temporários. Esses placeholders servem apenas para validar tamanho, contraste, leitura e funcionamento. Desenhe a arte final depois que o jogo estiver jogável. Use versões orientadas para o mesmo ângulo top-down e mantenha projéteis inimigos, projéteis do jogador e itens coletáveis fáceis de distinguir.

## Prioridade 1 — necessário para uma demo completa

### Jogador e nave
- [ ] Elias Varga: nave/silhueta jogável vista de cima.
- [ ] Animação ou variações direcionais de movimento da nave (mínimo: parada, movimento e esquiva).
- [ ] Estado de dano e estado de escudo ativo.
- [ ] Explosão/derrota do jogador.
- [ ] Ícone pequeno do jogador para HUD ou retrato.

### Três cenários
Para cada estágio, desenhar um fundo em loop ou uma composição que preencha a arena; um segundo plano/parallax é opcional.
- [ ] Cinturão das Cinzas: destroços, coletores solares quebrados, estruturas abandonadas.
- [ ] Coroa de Vidro: superfície/atmosfera luminosa, arcos elétricos e plasma.
- [ ] Coração da Fornalha: interior estelar abstrato, filamentos magnéticos e núcleo ao fundo.
- [ ] Bordas, obstáculos e perigos ambientais que tenham colisão ou sinalização visual.
- [ ] Transição ou imagem de entrada para cada estágio.

### Inimigos
Desenhar uma silhueta distinta para cada tipo usado na demo; incluir animação de movimento ou ataque quando aplicável.
- [ ] Drone de manutenção descontrolado.
- [ ] Torreta/sonda de defesa da Malha Hélio.
- [ ] Inimigo rápido de investida.
- [ ] Inimigo que dispara padrões em leque.
- [ ] Inimigo resistente ou de elite.
- [ ] Variações de dano/destruição para os inimigos (ao menos efeito de impacto e explosão).

### Chefe final
O escopo pede um chefe final com três fases, não um chefe por estágio.
- [ ] Guardião do Periastro, com corpo e silhueta reconhecíveis.
- [ ] Variações de aparência/sinalização que diferenciem as três fases.
- [ ] Partes/armas móveis ou elementos visuais que telegráfem ataques.

### Projéteis e ataques
- [ ] Disparo padrão do jogador.
- [ ] Disparo do laser lendário.
- [ ] Projétil/bomba de íons e área de explosão.
- [ ] Projéteis inimigos básicos em pelo menos três silhuetas ou cores.
- [ ] Projéteis rápidos, lentos, em leque e direcionados usados pelo chefe.
- [ ] Avisos de ataque no chão/arena: linha, círculo, cone ou faixa, conforme os padrões implementados.
- [ ] Impactos, explosões pequenas e explosão do chefe.

### Itens, powerups e armas
Desenhar ícones quadrados simples e legíveis em tamanho pequeno.
- [ ] Powerup de velocidade.
- [ ] Powerup de dano.
- [ ] Powerup de tiros adicionais/espalhados.
- [ ] Powerup de escudo.
- [ ] Powerup de cadência ou alcance.
- [ ] Coletável ou efeito de recarga de escudo, caso essa opção exista.
- [ ] Ícone da arma básica.
- [ ] Ícone do Lança-Laser.
- [ ] Ícone da Bomba de Íons.
- [ ] Brilho/anel de coleta comum e brilho de drop lendário.

### Interface
- [ ] Logo/título Apagão Solar.
- [ ] Fundo da tela inicial.
- [ ] Botões: iniciar, continuar/reiniciar, controles e sair.
- [ ] HUD: vida, escudo, arma equipada, estágio e chefe.
- [ ] Indicador legível de powerup escolhido e ícones das melhorias acumuladas.
- [ ] Três cartões/ícones de opção de powerup, incluindo estado normal e selecionado.
- [ ] Aviso de chefe e indicador de fase/vida do chefe.
- [ ] Telas de pausa, derrota e resultado/vitória.
- [ ] Elementos gráficos para controles e dicas de esquiva.

### Ultimates
- [ ] Ícones de escolha para Pulso Solar, Raio Solar e Escudo Solar.
- [ ] Efeito circular do pulso e dissipação de projéteis.
- [ ] Feixe da ultimate Raio Solar, distinguível do Lança-Laser lendário.
- [ ] Efeito de ativação e aparência do escudo da ultimate.
- [ ] Indicador de recarga e estado pronto da ultimate na HUD.

## Prioridade 2 — acabamento narrativo e feedback
- [ ] Retrato de Elias para diálogos, briefing ou tela de resultado.
- [ ] Ilustrações de briefing para os três estágios.
- [ ] Ilustração do retorno ao Sistema Solar e das colônias reacendendo.
- [ ] Retrato/ícone do Guardião do Periastro para avisos.
- [ ] Retratos ou emblemas da Malha Hélio e das colônias.
- [ ] Partículas de plasma, faíscas, rastros, distorção térmica e brilho do núcleo.
- [ ] Animações de disparo, recarga, troca de arma e escudo quebrando.
- [ ] Elementos de fundo em parallax para dar profundidade sem reduzir a leitura dos projéteis.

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
