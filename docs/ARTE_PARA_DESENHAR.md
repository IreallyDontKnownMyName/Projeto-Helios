# Artes para substituir na branch tempo

## Medidas dos ícones

Desenhe os ícones de powerups e armas em **16 × 16 px**, com transparência e sem antialiasing. Os cartões exibem a arte em **48 × 48 px**, com ampliação de 3× por vizinho mais próximo. Deixe 1 px livre nas bordas e use uma silhueta que continue legível a 16 px. Pode enviar PNGs individuais ou os arquivos Aseprite. Para uma troca direta no projeto, mantenha os nomes e o formato SVG de 16 × 16 px usados hoje.

### Os 14 ícones em `assets/placeholders/items/`

| Arte | Arquivo atual |
| --- | --- |
| Dano | `powerup_damage.svg` |
| Cadência | `powerup_fire_rate.svg` |
| Velocidade | `powerup_speed.svg` |
| Escudo Reforçado e Escudo Solar | `powerup_shield.svg` |
| Recarga Rápida | `powerup_recharge.svg` |
| Vida Extra | `powerup_extra_life.svg` |
| Canhão de Serviço | `weapon_basic.svg` |
| Lança-Laser e Raio Solar | `weapon_laser_lance.svg` |
| Bomba de Íons | `weapon_ion_bomb.svg` |
| Enxame de Drones | `weapon_drone_swarm.svg` |
| Arco Voltaico | `weapon_voltaic_arc.svg` |
| Canhão de Fragmentos | `weapon_fragment_cannon.svg` |
| Anel de Contenção e Pulso Solar | `weapon_containment_ring.svg` |
| Melhorar arma | `weapon_upgrade.svg` |

O Legado Solar também reaproveita ícones desse conjunto.

## Elementos provisórios em uso

As artes abaixo substituem formas e efeitos que já aparecem nas cenas. Entregue apenas as peças que quiser finalizar.

| Área | Elementos a substituir |
| --- | --- |
| Inimigos | Torreta Órfã, Coletor Avariado, Sentinela da Estação, Medusa de Plasma e Enxame Solar. |
| Chefes | Corpo do Coletor-Mãe e painéis giratórios, corpo da Rainha das Marés, corpo e núcleo exposto do Guardião do Periastro. |
| Combate | Um projétil inimigo compartilhado por recoloração, efeitos existentes de impacto e explosão, escudo e esquiva da nave, avisos de ataque, arco elétrico da Rainha e chamas da arena final. |
| Armas e ultimates | Feixe do Lança-Laser, carga e explosão da Bomba de Íons, drone aliado, Arco Voltaico, fragmento, Anel de Contenção, Pulso Solar e Escudo Solar. O feixe do Raio Solar já tem arte. |
| Cenários | Fundos atuais do Cinturão das Cinzas, da Coroa de Vidro e do Coração da Fornalha. |
| Cidade | Mapa atual com ruas, quadras e rede. Hospital, água e comunicações, cada um com as mesmas três cores de estado. |
| Marcadores da cidade | Gerador, reservatório, rádio, proteção da rede, unidade solar móvel, equipe de reparo e combustível. Microrrede solar, eficiência, reaproveitamento, armazenamento, modernização da rede, turbinas eólicas e expansão extrativa. Reaproveite os mesmos desenhos no mapa sempre que couber. |
| Interface | Se for finalizar as molduras atuais, reutilize o mesmo estilo entre cartões de escolha, menus e resultado da cidade. |

## Arte integrada

Na revisão atual, a abertura e o retorno usam o mesmo Sol animado do menu. Os arquivos a seguir já estão integrados e só precisam ser exportados novamente se forem retocados.

- `assets/art/ui/main_menu/` tem o fundo, as faixas de Dyson e as duas animações. O Sol usa `planet_lava_sheet.png`, com 64 quadros de 160 × 160 px em grade 8 × 8. Alfa Centauri usa `planet_star_sheet.png`, com 66 quadros de 64 × 64 px em grade 8 × 9.
- `assets/art/player/elias_ship.png` e `assets/art/enemies/maintenance_drone.png` são a nave de Elias e o Drone de Manutenção.
- `assets/art/projectiles/` tem o tiro básico `basic_shot_sheet.png`, com seis quadros de 7 × 17 px, e o feixe `solar_beam.png`, de 8 × 64 px.
- `assets/art/stages/planet_1_sheet.png` até `planet_4_sheet.png` são os quatro planetas de cenário. Cada folha tem quadros de 96 × 96 px em grade 10 × 6.
- `assets/art/ui/interface/` tem as seis partes da moldura. `assets/tiles/` tem os 21 tiles das três arenas em 64 × 64 px.
