# Apagão Solar

Apagão Solar é um shooter roguelike 2D de ficção científica. Elias Varga enfrenta as defesas de uma estrela próxima para recuperar a semente que pode estabilizar o Sol.

## Arena jogável no Windows

A arena reúne os três chefes, três ultimates, a arma básica, seis armas especiais, powerups e recompensas. Ela usa um piloto e artes provisórias. A campanha precisa das ondas e dos inimigos de cada estágio, da integração do jogador e do encerramento.

1. Baixe ou clone a branch `main` e abra a pasta do repositório no PowerShell.
2. Execute `./scripts/bosses/prepare_demo.ps1`. O script mostra o caminho da nova pasta.
3. Importe o `project.godot` dessa pasta no Godot 4. A arena foi verificada com o Godot 4.8. Pressione **F6** com a cena da arena aberta ou **F5** para executar o projeto.

Use **7, 8 ou 9** para escolher um chefe ou **T** para enfrentar os três em sequência. Escolha a ultimate com **1, 2 ou 3**. Em combate, use **WASD**, **mouse e clique esquerdo**, **Espaço** para esquivar, **Q** para a ultimate e **Esc** para pausar. **P** abre powerups para teste e **Tab** alterna armas na arena. Use **Enter** após escolher uma recompensa e **R** após vitória ou derrota.

## Documentação

- [Direção narrativa e gameplay](docs/DIRECAO_DE_JOGO.md)
- [Arena, integração e verificações](docs/INTEGRACAO_PERIASTRO.md)
- [Armas, powerups e recompensas](docs/INTEGRACAO_CLAUDE.md)
- [Lista de artes finais](docs/ARTE_PARA_DESENHAR.md)
- [Branches e responsabilidades](docs/BRANCHES_E_TAREFAS.md)
- [Regras para agentes](AGENTS.md)
