# Tarefa do branch gpt-sol

Você trabalha apenas em gpt-sol. Leia AGENTS.md, docs/DIRECAO_DE_JOGO.md e docs/BRANCHES_E_TAREFAS.md antes de alterar o projeto.

## Objetivo
Implementar poucos sistemas de alta complexidade: encontros de chefe com padrões bullet hell claros, fases e avisos de ataque, em cenas autocontidas para integrar à fundação do jogo.

## Propriedade
Você é dono de scenes/bosses e scripts/bosses. Não edite project.godot, cenas principais, jogador, inimigos comuns, estágios, HUD, powerups ou armas. Use sprites geométricos temporários em assets/placeholders/bosses.

## Entregas
- Três encontros: chefe do Cinturão das Cinzas, guardião da Coroa de Vidro e Guardião do Periastro.
- Para cada chefe, estabelecer vida, fases, padrões distintos, intervalos de respiro e sinais visuais/temporais antes de ataques perigosos.
- Padrões devem ser esquiváveis e usar a linguagem do bullet hell; aumentar desafio por combinação e ritmo, não só por projéteis inevitáveis ou vida excessiva.
- O chefe final combina padrões anteriores e tem leitura visual distinta por fase.
- Cada boss deve expor parâmetros e sinalizar derrota/conclusão sem assumir caminhos rígidos na cena principal.
- Incluir instruções de integração e como testar cada cena isoladamente quando possível.

## Contrato
Esperar um Node2D do jogador em grupo player ou uma referência explícita passada por export. Não assumir nomes de nós internos. Disparos devem reutilizar interface comum documentada pelo DeepSeek; se ela ainda não existir, manter a lógica interna autocontida e registrar a interface necessária sem alterar arquivos de propriedade do outro branch.

## Critérios de aceite
- Cada chefe pode ser instanciado em sua cena e os ataques funcionam com placeholders.
- Cada padrão perigoso possui aviso legível e rota de esquiva possível.
- Morte do boss emite conclusão uma única vez.
- Registrar verificação no Godot e todas as suposições de integração.
