# Branches e divisão de trabalho

## Regra de integração
As três branches de trabalho partem do primeiro commit de main. Cada IA deve trabalhar apenas na branch indicada. main continua estável e recebe mudanças somente depois que a integração abrir no Godot e passar as verificações manuais. Não faça merge entre branches sem revisar conflitos e limites de propriedade.

O repositório começou vazio. O primeiro commit de main contém documentação e contratos, não uma build jogável. Até existir uma build funcional, trate main como baseline documental estável.

## Branches

### main — estável
Contém a direção do jogo, a lista de artes finais, as regras compartilhadas e, futuramente, apenas uma versão integrada que abre e funciona. Não implementar features experimentais diretamente aqui.

### deepseek — base jogável ampla
Leia docs/AGENT_DEEPSEEK.md. Responsável pela estrutura Godot e pelo maior volume da fundação: cena inicial, movimento e disparo básico do jogador, vida/escudo, inimigos comuns, fluxo de estágios, HUD, menus, derrota/reinício e placeholders geométricos. É dono de project.godot, cenas principais e módulos scripts/core, scripts/player, scripts/enemies, scripts/stages e scripts/ui. Não implemente o chefe completo nem o sistema final de powerups/armas lendárias.

### gpt-sol — sistema difícil e contido: chefe final
Leia docs/AGENT_GPT_SOL.md. Responsável por um encontro de chefe final complexo, com três fases e padrões bullet hell, telegraphs e placeholders. É dono de scenes/bosses e scripts/bosses. Criar componentes autocontidos e comunicar a interface esperada. Não editar project.godot, cenas principais, jogador, inimigos comuns, powerups ou armas.

### claude — sistemas difíceis e contidos: upgrades e armas
Leia docs/AGENT_CLAUDE.md. Responsável por seleção de powerups e armas lendárias (Lança-Laser e Bomba de Íons), incluindo dados, efeitos e placeholders. É dono de scenes/powerups, scenes/weapons, scripts/powerups e scripts/weapons. Não editar project.godot, cenas principais, bosses, jogador ou fluxo de estágios.

## Contrato de integração
- Projeto Godot 2D top-down; usar recursos nativos e manter cenas/scripts modulares.
- A fundação do DeepSeek deve fornecer um Player em grupo player com vida, escudo, movimento e métodos públicos para receber dano e aplicar upgrades/equipar arma; registrar nomes e assinaturas no README técnico antes de estabilizar a integração.
- O chefe do GPT-Sol e os módulos do Claude devem evitar caminhos ou nós rígidos fora de seus módulos. Usar sinais, exports e dependências explícitas, e documentar o ponto de integração.
- Os três agentes devem manter os placeholders em assets/placeholders, sem desenhar arte final.
- Se um contrato precisar mudar, documentar a mudança no mesmo branch e avisar nos arquivos de tarefa antes de depender dela.
- Antes de integrar, abrir o projeto no Godot, executar uma partida até onde o módulo permite e registrar falhas conhecidas.
