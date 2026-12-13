# Guardião do Periastro e ultimates — integração

## Chefe
Instancie scenes/bosses/periastro.tscn no terceiro estágio e posicione-o na arena. Configure arena_rect em coordenadas globais e player_path, ou coloque o jogador no grupo player antes da cena entrar na árvore. Os limites da arena devem estar em coordenadas globais.

Conecte defeated para concluir o encontro; o sinal é emitido uma única vez. Conecte health_changed(current, maximum) e phase_changed(phase) à HUD. Para atingir o chefe, a arma do jogador chama take_damage(amount, source_position_global); informe a origem global para que os painéis da segunda fase bloqueiem tiros corretamente. A origem é opcional para ataques de área; a hurtbox na camada 4 encaminha essa chamada ao boss. O estágio remove o chefe após a transição.

Projéteis são Area2D na camada 5, detectam a camada 2, entram no grupo enemy_projectiles e chamam take_damage(amount) no nó player ou no ancestral pertencente ao grupo. A hurtbox do jogador precisa estar na camada 2. O retângulo exportado limita os projéteis; velocidade, dano e vida são configuráveis.

As fases mudam em 2/3 e 1/3 da vida. Na fase 2, dois painéis giratórios bloqueiam ataques vindos de suas direções e o Guardião usa o anel de plasma da Rainha. Na fase 3, após 3 segundos de aviso, a área segura encolhe ao longo de 40 segundos até 60% da largura e altura; fora dela o jogador recebe dano uma vez por segundo. A cada 8 segundos o núcleo fica vulnerável por 2 segundos e recebe 50% a mais de dano. As espirais têm dois braços separados e duas brechas amplas; no aviso anterior ao ataque, arcos ciano indicam as direções livres. A orientação das brechas permanece estável durante a terceira fase. O chefe anuncia padrões durante 0,9 a 1,1 segundo e faz pausas entre ataques. O arco ciano aponta a abertura do anel; linhas amarelas delimitam o leque; o círculo anuncia o padrão radial e o círculo vermelho com arcos ciano anuncia a espiral. As cores e formas são placeholders.

## Chefes dos estágios 1 e 2

Instancie scenes/bosses/collector.tscn ou scenes/bosses/tide_queen.tscn. Ambos usam os mesmos sinais, jogador, dano, arena e regras de remoção do Guardião. O Coletor muda de fase em metade da vida e usa painéis giratórios; a Rainha muda de fase em metade da vida e alterna anéis e um arco elétrico anunciado por uma linha amarela. O arco pode causar dano uma vez ao jogador enquanto permanece visível.

Configure drone_scene no Coletor e swarm_scene na Rainha com a PackedScene de inimigo correspondente. Conecte summon_requested(scene, where) no controlador do estágio e instancie a cena recebida na posição global where; sem essa conexão ou sem cena configurada, a invocação não acontece. A Rainha só pede invocações na segunda fase; por padrão solicita três inimigos separados, configuráveis em swarm_size. O Coletor solicita um drone. Antes das invocações, círculos temporários indicam os pontos de surgimento por um segundo (configurável em summon_warning_duration). As posições são limitadas à arena e distribuídas para evitar empilhamento sempre que houver espaço. A demonstração isolada usa um inimigo geométrico temporário para representar as invocações; o jogo final deve substituí-lo pelas cenas dos inimigos comuns.

Todos os bosses vivos entram no grupo enemies e possuem uma Area2D filha BossHurtbox na camada 4, que encaminha take_damage ao boss. A hurtbox não entra no grupo enemies para evitar alvo duplicado; armas com colisão podem chamar take_damage diretamente nela. Passe a origem dos disparos para permitir que os painéis bloqueiem os ataques. Os projéteis pertencem ao grupo enemy_projectiles e à camada 5.

## Ultimates
O componente scripts/bosses/ultimate.gd é independente do Player. Antes da partida, crie o componente como filho de um nó ativo e chame choose com uma das opções:
- &"pulse": 100 de dano a alvos em raio de 300 unidades e remoção de projéteis compatíveis na área.
- &"beam": 150 de dano em uma linha de largura total 130, na direção da mira.
- &"shield": solicita 40 de escudo por meio de shield_requested(amount); o Player é responsável por aplicar o escudo e seu limite.

Ao pressionar o botão de ultimate, chame activate(origin_global, direction, targets), passando um Array[Node] contendo todos os inimigos e chefes relevantes. Recebe true se ativou. Alvos precisam ser Node2D e implementar take_damage(amount); o pulso remove projéteis no grupo enemy_projectiles dentro de 300 unidades, inclusive de inimigos comuns. Os projéteis precisam entrar nesse grupo para responder ao pulso.

A recarga padrão é de 18 segundos. O jogador pode escolher antes da primeira ativação; após a primeira ativação a escolha fica travada pelo restante da instância. Crie uma instância nova ao reiniciar a partida. activated(id, origin, direction) permite exibir o efeito; charge_changed(remaining, maximum) atualiza a HUD. A lógica do escudo permanece com o Player para respeitar o contrato da base. Na arena de teste a proteção dura até 8 segundos ou até ser consumida; a implementação do Player deve definir sua proteção temporária na integração.

## Arena de demonstração
scenes/bosses/demo_periastro.tscn inclui um piloto temporário. Antes da escolha de ultimate, use 7 para Coletor-Mãe, 8 para Rainha das Marés ou 9 para Guardião. Antes de começar, use 4, 5 ou 6 para selecionar a fase inicial; a fase 3 existe somente no Guardião. Escolha 1 (pulso), 2 (raio) ou 3 (escudo) para iniciar, mova com WASD ou setas, mire com o mouse, atire com o botão esquerdo, use Espaço para esquivar, Esc para pausar ou retomar, Tab para alternar entre a arma básica e as seis especiais, P para abrir a tela de powerups para testes, e Q para a ultimate. A esquiva provisória dura 0,16 segundo, fornece invulnerabilidade durante o movimento e tem recarga de 1,4 segundo; sem direção pressionada, usa a última direção de movimento. Após vitória ou derrota, pressione R.

Para usar antes da base existir, abra o PowerShell na raiz do repositório na branch gpt-sol e execute `./scripts/bosses/prepare_demo.ps1`. O script cria uma pasta nova temporária, mostra seu caminho e copia as cenas e scripts dos chefes, as armas, as telas de escolha, um piloto de laboratório e os ícones temporários necessários. No Godot 4, importe o project.godot dessa pasta e execute o projeto. Opcionalmente, passe `-Destination` seguido do caminho de uma pasta que ainda não exista. A arena usa o código das armas da main; a seleção por Tab é exclusiva deste ambiente de testes e não representa a recompensa da campanha.

## Verificação
Em Godot 4.8, a cena foi iniciada sem erros no modo headless. Verificações programáticas confirmaram que o chefe encontra o jogador, gera e limpa projéteis, muda de fase e emite derrota uma vez; também verificaram bloqueio e brecha dos painéis, limite da arena e as três ativações, dano do raio, sinal de escudo, travamento da escolha e recarga. A seleção de chefe, o início do combate, a ativação da ultimate e a primeira invocação com placeholder foram verificados visualmente na versão anterior da arena do Coletor. A troca entre as sete armas foi verificada automaticamente na nova versão. Testes automatizados também conferiram a interrupção de ataques na mudança de fase, a limpeza de inimigos e projéteis ao terminar a demonstração e a movimentação, invulnerabilidade e recarga da esquiva provisória. O aviso de borda e a espiral inicial da terceira fase do Guardião também foram observados visualmente. A sequência, as duas recompensas reais (melhoria e troca), a preservação de nível, as transições, a derrota, a escolha de powerup e os efeitos das seis melhorias no piloto temporário foram verificados automaticamente na cópia independente. O balanceamento, as demais fases e a integração com a base ainda exigem partidas manuais.

A execução headless também confirmou uma colisão física real entre o projétil na camada 5 e uma hurtbox de jogador na camada 2, com um único dano. Ainda é necessário jogar visualmente e verificar com o Player e as armas definitivos.

## Teste com as armas da main

O teste scripts/bosses/check_weapons_integration.gd exige as cenas dos bosses e os scripts de armas no mesmo projeto. Importe o projeto no Godot para registrar as classes globais e execute, na raiz do projeto:

`godot --headless --path . --script res://scripts/bosses/check_weapons_integration.gd`

Em Godot 4.8, com o código de armas da main no commit ec3724f1c51782744f7551a10ce1cd8967321a30, a arma básica e as seis especiais causaram dano aos três chefes (21 combinações). O teste também verificou raio de acerto, bloqueio e brecha dos painéis. Na arena isolada sem o módulo de armas, a verificação informa SKIP. Isso não substitui uma partida completa nem valida as armas contra os demais inimigos.

## Teste de powerups com chefes

Após importar a arena independente no Godot, execute `godot --headless --path . --script res://scripts/bosses/check_powerup_boss_integration.gd` na pasta do projeto gerado. O teste usa o piloto de laboratório de Claude, não o jogador definitivo. Ele confere as três opções, aplicação de uma escolha, acúmulo de atributos, vida extra, dano e cadência de armas antes e depois da troca, incluindo disparos contra o Guardião. O teste não cobre ondas ou momentos de escolha na campanha, que dependem da base.

## Teste de reinício e entrada

No projeto independente importado no Godot, execute `godot --headless --path . --script res://scripts/bosses/check_restart.gd`. A verificação usa a arena como cena principal, passa por derrota e reinício, confere vidas, escudo, arma, ultimate, powerups e projéteis e envia teclas para abrir e selecionar uma melhoria. Também verifica a pausa manual com Esc, reinício após vitória, pausa da ultimate e do chefe durante a escolha de powerup, e a escolha de recompensa por teclado antes de avançar para o próximo chefe. Isso não substitui uma partida manual completa.
