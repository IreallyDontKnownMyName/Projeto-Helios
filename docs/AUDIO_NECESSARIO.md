# Áudio necessário — Apagão Solar

Guia de produção e seleção para a demo de PC em Godot. As músicas serão escolhidas na internet; os efeitos e ambientes podem ser produzidos pela equipe ou obtidos de bibliotecas com permissão adequada. Nenhum item desta lista significa que o arquivo já existe.

**Prioridades:** P1 = necessário para uma demo legível; P2 = importante para identidade e acabamento; P3 = opcional. Combinar e reutilizar sons é permitido para terminar a tempo do hackathon. Durações são sugestões, não exigências.

## 1. Músicas — procurar na internet

Buscar faixas instrumentais que não escondam avisos de combate. Identidade geral: ficção científica, escala cósmica, tensão e esperança; evitar clima puramente aterrorizante ou vitorioso o tempo inteiro. Escolher versões que possam ser distribuídas com o jogo e verificar se o loop é permitido.

| Prioridade | Uso | Sensação / características procuradas | Duração ou formato sugerido |
| --- | --- | --- | --- |
| P1 | Menu principal e briefing | Espaço amplo, melancolia e esperança; entrada tranquila. | Loop de 1–3 min. |
| P1 | Estágio 1 — Cinturão das Cinzas | Eletrônico mecânico, exploração entre destroços, tensão crescente. | Loop de 2–4 min. |
| P1 | Estágio 2 — Coroa de Vidro | Misterioso e energético, timbres brilhantes/orgânicos, sensação de calor e perigo. | Loop de 2–4 min. |
| P1 | Chefes 1 e 2 | Ritmo intenso e legível, urgência; uma faixa compartilhada basta para a demo. | Loop de 2–4 min. |
| P1 | Estágio 3 / Guardião do Periastro | Tema de confronto final: grandioso, ritmo forte e espaço para os avisos dos ataques. | Loop de 2–4 min. |
| P1 | Vitória / retorno | Alívio e esperança, com algum peso emocional; sem parecer que todos os problemas acabaram. | 45–120 s ou loop. |
| P1 | Derrota | Breve, sóbrio, sinaliza fim da tentativa. | 5–20 s, ou reutilizar trecho autorizado. |
| P2 | Tema próprio do Coletor-Mãe | Mecânico, industrial, com sensação de máquina danificada. | Loop; pode usar tema de chefes. |
| P2 | Tema próprio da Rainha das Marés | Fluido, orgânico e energético; não retratar a fauna como maligna. | Loop; pode usar tema de chefes. |
| P3 | Pausa e recompensas | Calmo e discreto; pode simplesmente reduzir volume da música atual. | Opcional. |

### Registro de cada música e recurso externo

- [ ] Registrar título, autor, link original, licença e versão da licença, data de acesso e texto de atribuição exigido.
- [ ] Confirmar que a licença permite uso no jogo e distribuição dos arquivos no GitHub e no executável; conferir também alterações, uso comercial, vídeos e eventuais restrições que se apliquem.
- [ ] Guardar uma cópia ou referência da licença e colocar os créditos no projeto e na distribuição.
- [ ] Se uma faixa não permitir distribuição no repositório, procurar outra ou obter autorização adequada. Estar disponível na internet não significa estar liberada para uso.
- [ ] Fazer a mesma conferência para efeitos ou ambientes obtidos de terceiros.

## 2. Jogador e nave

| Prioridade | Arquivo sugerido | Quando toca | Direção e duração sugeridas |
| --- | --- | --- | --- |
| P1 | player_shoot | Cada disparo da arma básica. | Pulso eletrônico curto, 0,08–0,2 s; não cansativo ao repetir. |
| P1 | player_dash | No início da esquiva. | Impulso rápido, varredura de ar/energia, 0,15–0,35 s. |
| P2 | player_dash_ready | Quando a esquiva volta a ficar disponível. | Bip curto e discreto; evitar tocar durante pausas. |
| P1 | shield_hit | Escudo absorve um impacto. | Estalo energético distinto de dano direto, 0,1–0,3 s. |
| P1 | shield_break | Última carga de escudo é consumida. | Vidro/energia rompendo, mais forte que shield_hit, 0,3–0,6 s. |
| P2 | shield_recharge | Uma carga de escudo é restaurada. | Brilho ascendente curto; limitar repetição. |
| P1 | player_hit | Dano direto ao jogador. | Impacto grave e claro, diferente dos impactos inimigos. |
| P1 | player_life_lost | Perda de uma vida. | Alerta curto com peso; diferenciar da derrota final. |
| P2 | player_respawn | Reaparecimento e início da invencibilidade. | Som ascendente de reinício, 0,3–0,7 s. |
| P1 | player_death | Perda da última vida / destruição. | Explosão da nave e queda de energia, 0,8–1,5 s. |
| P3 | player_engine_loop | Nave em movimento. | Motor suave em loop, pouco audível sob combate; opcional. |

## 3. Ultimates

| Prioridade | Arquivo sugerido | Quando toca | Direção sugerida |
| --- | --- | --- | --- |
| P1 | ultimate_ready | Carga chega ao máximo. | Sinal curto e reconhecível, não confundir com escudo. |
| P1 | ultimate_solar_pulse | Ativar Pulso Solar. | Onda de energia expansiva, impacto forte e dissipação curta. |
| P1 | ultimate_solar_beam_start | Ativar Raio Solar. | Acúmulo breve seguido de disparo poderoso, distinto da arma laser. |
| P2 | ultimate_solar_beam_loop | Enquanto o raio persistir, se houver duração. | Energia sustentada em loop sem estalos na emenda. |
| P1 | ultimate_solar_shield | Ativar Escudo Solar. | Campo protetor envolvendo a nave, brilhante e grave. |
| P2 | ultimate_solar_shield_end | Termina a proteção temporária. | Descarga descendente discreta. |
| P3 | ultimate_unavailable | Jogador tenta ativar sem carga, se o jogo comunicar isso. | Clique abafado, curto e limitado para não repetir. |

## 4. Armas e combate

Sons de armas frequentes precisam ser curtos; não criar uma explosão longa para cada projétil. Usar variações pequenas se possível, sem comprometer a leitura.

| Prioridade | Arquivo sugerido | Quando toca | Direção sugerida |
| --- | --- | --- | --- |
| P1 | laser_fire | Lança-Laser dispara. | Feixe fino, penetrante e agudo; diferente do Raio Solar. |
| P2 | laser_impact | Laser acerta. | Estalo energético contido. |
| P1 | ion_bomb_launch | Bomba de Íons é lançada. | Lançamento pesado de carga energética. |
| P2 | ion_bomb_charge | Durante carregamento, se existir. | Zumbido crescente que termina antes da explosão. |
| P1 | ion_bomb_explode | Bomba explode. | Impacto grave com dispersão elétrica, 0,4–1 s. |
| P1 | drones_activate | Enxame de Drones é equipado/ativado. | Pequenos motores ligando. |
| P2 | drones_shoot | Drone aliado dispara. | Pulso pequeno e discreto; limitar sons simultâneos. |
| P1 | arc_voltaic_fire | Arco Voltaico é disparado. | Descarga elétrica seca. |
| P2 | arc_voltaic_jump | Raio salta entre alvos. | Estalo mais curto e leve que a descarga inicial. |
| P1 | fragment_cannon_fire | Canhão de Fragmentos dispara. | Rajada mecânica/energética larga e curta. |
| P1 | containment_ring_activate | Anel de Contenção é ativado. | Campo circular energizando. |
| P2 | containment_ring_loop | Anel fica ativo. | Zumbido baixo e discreto; loop opcional. |
| P2 | containment_ring_contact | Anel causa dano por contato. | Faísca curta, com intervalo mínimo entre repetições. |
| P1 | enemy_hit | Um inimigo sofre dano. | Impacto curto; variação mecânica ou energética. |
| P1 | enemy_destroy | Inimigo comum é destruído. | Explosão breve; não confundir com derrota do jogador. |
| P2 | enemy_projectile_fire | Inimigo dispara. | Um ou dois timbres para diferenciar projéteis dos aliados. |
| P1 | danger_telegraph | Ataque perigoso recebe aviso visual. | Alerta claro antes do impacto, com tempo de reação. |
| P2 | danger_impact | Área perigosa é ativada. | Impacto correspondente, mais forte que o aviso. |

## 5. Inimigos comuns

Podem compartilhar efeitos de dano, morte e disparo; as identidades abaixo são um guia, não exigem um conjunto totalmente exclusivo.

| Prioridade | Arquivo sugerido | Inimigo / evento | Direção sugerida |
| --- | --- | --- | --- |
| P2 | drone_move_or_attack | Drone de Manutenção se aproxima ou ataca. | Motor pequeno e mecânico. |
| P2 | turret_fire | Torreta Órfã atira. | Clique de rotação e pulso eletrônico. |
| P2 | collector_move | Coletor Avariado se move. | Motor pesado, máquina com falhas; opcional em loop. |
| P2 | collector_fragment_burst | Coletor Avariado é destruído e libera fragmentos. | Explosão mecânica com metal se espalhando. |
| P2 | sentinel_burst | Sentinela dispara rajada em leque. | Sequência rápida de pulsos mecânicos. |
| P2 | jellyfish_pulse | Medusa de Plasma libera anel. | Pulso suave, orgânico e energético. |
| P2 | solar_swarm_move | Enxame Solar se aproxima ou ataca. | Pequenos sons vibrantes, discretos em grupo. |

## 6. Chefes e perigos

### Sons compartilháveis

- [ ] **P1 — boss_warning:** aviso de entrada de chefe, curto e inconfundível.
- [ ] **P1 — boss_phase_change:** transição de fase, crescendo de tensão ou impacto.
- [ ] **P1 — boss_defeat:** explosão/colapso prolongado, mais marcante que a derrota de inimigos comuns.
- [ ] **P2 — boss_hit:** impacto de dano reconhecível; limitar repetição.
- [ ] **P1 — boss_attack_warning:** sinal antes de ataques perigosos, sincronizado com aviso visual; jamais substituir o aviso visual.

### Coletor-Mãe

- [ ] **P2 — collector_mother_enter:** motores ou estrutura de estação despertando.
- [ ] **P2 — collector_mother_ring:** lançamento do círculo de projéteis.
- [ ] **P2 — collector_mother_drone_launch:** abertura mecânica e liberação de drones.
- [ ] **P1 — collector_mother_panels:** painéis entram em movimento na fase 2; metal e energia.
- [ ] **P2 — collector_mother_defeat:** colapso da estação; pode adaptar boss_defeat.

### Rainha das Marés

- [ ] **P2 — tide_queen_enter:** presença orgânica de plasma, ampla e misteriosa.
- [ ] **P2 — tide_queen_ring:** pulso que acompanha os anéis de projéteis.
- [ ] **P2 — tide_queen_summon:** chamado do enxame.
- [ ] **P1 — tide_queen_arc_warning:** aviso elétrico claro antes de os arcos atravessarem a arena.
- [ ] **P1 — tide_queen_arc_fire:** descarga dos arcos, depois do aviso.
- [ ] **P2 — tide_queen_defeat:** dissipação orgânica de energia, sem explosão mecânica obrigatória.

### Guardião do Periastro

- [ ] **P2 — guardian_enter:** máquina antiga ativa defesas perto do núcleo.
- [ ] **P2 — guardian_attack:** disparos ou mecanismos das fases; reutilizar sons anteriores quando fizer sentido.
- [ ] **P1 — guardian_phase_change:** transições legíveis entre as três fases.
- [ ] **P1 — guardian_core_exposed:** núcleo fica exposto; sinal de oportunidade.
- [ ] **P1 — guardian_flames_warning:** aviso antes do avanço das chamas.
- [ ] **P2 — guardian_flames_loop:** calor/chamas nas bordas, discreto e em loop.
- [ ] **P1 — guardian_core_pulse:** pulso que marca a janela de dano extra.
- [ ] **P2 — guardian_defeat:** desativação e liberação de energia, sem sugerir destruição da estrela.

## 7. Interface, recompensas e progressão

| Prioridade | Arquivo sugerido | Evento | Direção sugerida |
| --- | --- | --- | --- |
| P1 | ui_move | Mudar opção no menu/cartões. | Clique curto e suave. |
| P1 | ui_confirm | Confirmar escolha. | Bip claro, positivo e curto. |
| P1 | ui_cancel | Voltar/cancelar. | Bip descendente, diferente da confirmação. |
| P2 | ui_pause / ui_resume | Pausar e retomar. | Dois sinais relacionados; podem reutilizar sons de interface. |
| P1 | powerup_choices_open | Três opções aparecem. | Pequeno sinal de recompensa. |
| P1 | powerup_select | Jogador escolhe uma melhoria. | Confirmação energética curta. |
| P2 | powerup_apply | Efeito é aplicado, se separado da seleção. | Brilho ascendente; pode reutilizar powerup_select. |
| P1 | weapon_reward_open | Recompensa após chefe é exibida. | Sinal de conquista, sem encobrir a música. |
| P1 | weapon_upgrade | Melhoria da arma atual. | Energia e confirmação mecânica. |
| P1 | weapon_equip | Troca de arma. | Encaixe eletrônico distinto da melhoria. |
| P2 | stage_start | Entrada em estágio. | Transição curta; pode compartilhar aviso de missão. |
| P1 | victory_stinger | Vitória final. | Frase musical curta antes ou integrada à música de vitória. |
| P1 | defeat_stinger | Derrota. | Frase curta, sóbria; pode compartilhar a música de derrota. |
| P2 | progress_upgrade | Melhoria permanente adquirida, quando implementada. | Confirmação clara e positiva, sem confundir com powerup da run. |

## 8. Ambientes

- [ ] **P2 — ambience_ash_belt_loop:** vibração distante de máquinas, rádio e destroços no Cinturão das Cinzas; não precisa simular som real no vácuo.
- [ ] **P2 — ambience_glass_corona_loop:** plasma, eletricidade distante e presença orgânica na Coroa de Vidro.
- [ ] **P2 — ambience_furnace_heart_loop:** pressão energética, calor e pulsos graves no Coração da Fornalha.
- [ ] **P3 — ambience_ship_loop:** zumbido interno da nave durante briefing/menu.
- [ ] **P3 — stage_transition:** subida ou queda de energia entre regiões.
- [ ] Manter ambientes discretos, sem mascarar tiros, dano ou avisos. Conferir transições e emendas de loops.

## 9. Entrega e integração no Godot

- [ ] Efeitos: preferir WAV sem compressão para arquivos curtos; sons longos e músicas podem usar Ogg Vorbis. Confirmar formato e tamanho na importação do Godot.
- [ ] Entregar efeitos sem silêncio excessivo no início; manter finais naturais e loops sem cliques. Usar nomes descritivos como os sugeridos acima.
- [ ] Preferir arquivos mono para efeitos simples e estéreo para música/ambientes quando fizer sentido; não há resolução obrigatória antes de testar.
- [ ] Separar volumes geral, música e efeitos; permitir silenciar e preservar configuração quando o sistema de opções estiver pronto.
- [ ] Limitar vozes simultâneas e frequência de repetição, especialmente tiros, hits, drones e enxames.
- [ ] Durante combate, priorizar aviso de ataque, dano, perda de escudo e mudança de fase; música e ambientes devem ceder espaço.
- [ ] Ao pausar, interromper ou reduzir áudio conforme o contexto; ao reiniciar, parar loops e não acumular tocadores.
- [ ] Testar transições de menu → estágio → chefe → recompensa → estágio → vitória/derrota, inclusive reinício e áudio ausente.
- [ ] Anotar arquivo, origem, licença, créditos e status de cada recurso. Sem dublagem obrigatória na demo.

## 10. Pacote mínimo para o hackathon

Começar com 7 faixas: menu, estágio 1, estágio 2, chefes 1/2, chefe final, vitória e derrota. Reutilizar faixas quando necessário e permitido. Para efeitos, priorizar tiro, dash, acerto no escudo, quebra de escudo, dano, perda de vida, derrota, aviso e impacto de ataque, morte de inimigo, entrada/mudança de fase/derrota de chefe, ativação das três ultimates, sons distinguíveis das armas e confirmação de escolhas. Completar os demais quando o fluxo do jogo estiver integrado.
