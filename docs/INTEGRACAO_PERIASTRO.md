# Integração do Guardião do Periastro

Módulo independente para Godot 4. Instancie scenes/bosses/periastro.tscn no terceiro estágio e posicione-o dentro da arena. Configure arena_rect em coordenadas globais e player_path, ou coloque o jogador no grupo player antes da cena entrar na árvore. A área deve corresponder ao espaço global mesmo se o chefe estiver em um nó transformado.

Conecte defeated para concluir o encontro; o sinal é emitido uma única vez. Conecte health_changed(current, maximum) e phase_changed(phase) à HUD. Para atingir o chefe, a arma do jogador deve chamar take_damage(amount) diretamente; não há hitbox de arma definida enquanto o contrato da base não existe. O chefe permanece em cena após a derrota para permitir transição; o estágio é responsável por removê-lo.

Os projéteis usam colisão provisória por distância de 16 unidades ao centro do jogador e chamam take_damage(amount) quando o método existe. Configure e adapte essa interface ao Player do DeepSeek na integração. O retângulo exportado limita os projéteis; velocidade, dano e vida também são configuráveis.

As fases mudam em 2/3 e 1/3 da vida. O chefe anuncia padrões durante 0,9 a 1,1 segundo e faz pausas entre ataques. O arco ciano aponta a abertura do anel; linhas amarelas delimitam o leque; o círculo anuncia o padrão radial e a linha vermelha anuncia a rajada. As cores e formas são placeholders desenhados por código.

## Verificação manual quando a base existir
1. Instancie o chefe e um Player em grupo player, configure arena_rect e confirme que os padrões surgem e os projéteis causam dano.
2. Chame take_damage para ultrapassar os limiares de vida e confira três cores/fases e os sinais da HUD.
3. Esquive dos ataques, confira os avisos e derrote o chefe; confirme um único defeated e remoção dos projéteis.
4. Ajuste colisão, tamanho de arena e balanceamento na integração com o Player real.

O repositório ainda não contém project.godot nem Player. Este módulo não foi executado no Godot e não deve ser considerado validado até a integração.

## Arena de demonstração

A cena scenes/bosses/demo_periastro.tscn contém um piloto temporário, ataque e reinício. Abra a cena e execute-a no editor Godot 4 depois que o projeto principal existir. Na demonstração, use WASD ou setas para mover, mouse para mirar e botão esquerdo para disparar. Após vitória ou derrota, pressione R.

Para usar antes da base existir, copie as pastas scenes/bosses e scripts/bosses para um projeto Godot 4 vazio, mantendo os caminhos. Configure a janela com resolução de 1280 × 720, importe o projeto e execute a cena de demonstração. Ela usa acerto instantâneo simplificado e vida provisória apenas para avaliar padrões, não representa a implementação definitiva da arma ou do jogador.

**Estado de validação:** a cena e os scripts foram preparados, mas não executados: o Godot não estava instalado no ambiente e a rede estava indisponível para obtê-lo. Os passos acima precisam ser realizados e os erros corrigidos antes de integrar a main.
