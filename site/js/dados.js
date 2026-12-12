const DADOS = {
 "bosses": [
  {
   "id": "1_1_giant_white_phoru",
   "nome": "Giant White Phoru",
   "regiao": "Ruben",
   "dungeon": "1-1 Árvore de El",
   "sub_boss": true,
   "descricao": "Phoru gigante que o Banthus chama quando está enfraquecido."
  },
  {
   "id": "1_1_banthus",
   "nome": "Banthus",
   "regiao": "Ruben",
   "dungeon": "1-1 Árvore de El",
   "descricao": "Bandido que roubou o El de Ruben.",
   "mecanicas": [
    "Golpe de espada simples.",
    "Salta na direção do jogador e desce com a espada.",
    "Power Smash: o golpe mais forte dele."
   ]
  },
  {
   "id": "1_2_william_phoru",
   "nome": "William Phoru",
   "regiao": "Ruben",
   "dungeon": "1-2 Forest Ruins",
   "mecanicas": [
    "Combo de cinco cortes seguidos.",
    "Investida para a frente com super armor, que não é interrompida por golpes.",
    "William Slash: imitação do Mega Slash do Elsword e o golpe mais forte dele."
   ]
  },
  {
   "id": "1_3_monkey_king",
   "nome": "Monkey King",
   "regiao": "Ruben",
   "dungeon": "1-3 Pântano da Névoa Branca",
   "sub_boss": true,
   "mecanicas": [
    "Sequência de três golpes.",
    "Rola pelo chão na direção do jogador.",
    "Pancada forte no chão."
   ],
   "dicas": [
    "Pule por cima da rolagem e da pancada no chão."
   ]
  },
  {
   "id": "1_3_ancient_phoru",
   "nome": "Ancient Phoru",
   "regiao": "Ruben",
   "dungeon": "1-3 Pântano da Névoa Branca",
   "descricao": "Fera sagrada de Ruben.",
   "mecanicas": [
    "Combo de garras.",
    "Investida pelo chão.",
    "Sopro de fogo: o ataque mais forte, com aviso antes."
   ],
   "dicas": [
    "Pule por cima da investida.",
    "Quando ele preparar o sopro de fogo, suba na plataforma de cima e ataque à distância."
   ]
  },
  {
   "id": "2_1_enraged_ent",
   "nome": "Enraged Ent",
   "regiao": "Elder",
   "dungeon": "2-1 Floresta das Sombras",
   "descricao": "Árvore antiga corrompida pelo El contaminado.",
   "mecanicas": [
    "Golpe duplo com os braços.",
    "Pancada com força total no chão.",
    "Bola de sombra que persegue o jogador devagar.",
    "Raízes que brotam do chão e empurram o alvo."
   ]
  },
  {
   "id": "2_2_giant_red_phoru",
   "nome": "Giant Red Phoru",
   "regiao": "Elder",
   "dungeon": "2-2 Banthus Cave",
   "sub_boss": true,
   "mecanicas": [
    "Sequência de três garradas.",
    "Investida com super armor.",
    "Golpe de fúria (Rage)."
   ]
  },
  {
   "id": "2_2_awakened_banthus",
   "nome": "Awakened Banthus",
   "regiao": "Elder",
   "dungeon": "2-2 Banthus Cave",
   "mecanicas": [
    "Golpe de espada e sequência de corte, estocada e corte final.",
    "Power Smash: o golpe mais forte.",
    "Invoca uma vez um grupo de capangas."
   ]
  },
  {
   "id": "2_3_giant_black_phoru",
   "nome": "Giant Black Phoru",
   "regiao": "Elder",
   "dungeon": "2-3 Underground Waterway",
   "sub_boss": true,
   "mecanicas": [
    "Sequência de três garradas.",
    "Investida com super armor."
   ]
  },
  {
   "id": "2_3_nasod_banthus",
   "nome": "Nasod Banthus",
   "regiao": "Elder",
   "dungeon": "2-3 Underground Waterway",
   "descricao": "Banthus modificado com tecnologia Nasod.",
   "mecanicas": [
    "Chute seguido de espadada.",
    "Sequência tripla de cortes.",
    "Laser disparado pelo colar."
   ]
  },
  {
   "id": "2_4_william_phoru",
   "nome": "William Phoru",
   "regiao": "Elder",
   "dungeon": "2-4 Suburbs of Wally's Castle",
   "descricao": "Aparece duas vezes na dungeon. No segundo encontro usa só o combo de cortes e a investida.",
   "mecanicas": [
    "Combo de cortes e investida.",
    "Combo longo com super armor que imita o Elsword.",
    "William Slash: o golpe mais forte."
   ]
  },
  {
   "id": "2_5_wallys_guardian",
   "nome": "Wally's Guardian",
   "regiao": "Elder",
   "dungeon": "2-5 Castelo de Wally",
   "sub_boss": true,
   "descricao": "Cavaleiro de espada grande. A confirmar: não se sabe se ele e o Vergnert aparecem juntos nesta versão.",
   "mecanicas": [
    "Chute.",
    "Ataque de rajada de vento."
   ]
  },
  {
   "id": "2_5_vergnert",
   "nome": "Vergnert",
   "regiao": "Elder",
   "dungeon": "2-5 Castelo de Wally",
   "sub_boss": true,
   "descricao": "Líder dos mercenários do Wally. A confirmar: não se sabe se ele e o Wally's Guardian aparecem juntos nesta versão.",
   "mecanicas": [
    "Pancada de clava de cima para baixo.",
    "Golpe duplo.",
    "Mortal Blow: onda de choque pelo chão."
   ]
  },
  {
   "id": "2_5_wally_no_8",
   "nome": "Wally No. 8",
   "regiao": "Elder",
   "dungeon": "2-5 Castelo de Wally",
   "mecanicas": [
    "Dispara dois mísseis teleguiados contra um jogador aleatório.",
    "Laser de alcance horizontal enorme: só sai com o MP cheio e zera o MP."
   ],
   "dicas": [
    "Fugir para longe não adianta contra o laser: fique colado nele ou atrás dele."
   ]
  },
  {
   "id": "2_x_wally_no_7_mk2",
   "nome": "Wally No. 7 Mk.II",
   "regiao": "Elder",
   "dungeon": "2-X Laboratório Subterrâneo do Wally",
   "sub_boss": true,
   "secreta": true,
   "descricao": "Versão melhorada do Wally No. 8.",
   "mecanicas": [
    "Os mesmos golpes do Wally No. 8, mais rápidos e com super armor em quase todos.",
    "Estocada, voo, pancada e míssil teleguiado.",
    "Laser: o golpe mais perigoso."
   ]
  },
  {
   "id": "2_x_nasod_inspector",
   "nome": "Nasod Inspector",
   "regiao": "Elder",
   "dungeon": "2-X Laboratório Subterrâneo do Wally",
   "secreta": true,
   "descricao": "Robô azul gigante.",
   "mecanicas": [
    "A luz no peito mostra a defesa ativa: amarela resiste a dano físico, azul resiste a dano mágico. Ele troca de modo em certos pontos da vida e se cura um pouco a cada troca.",
    "Está sempre com super armor e não fica atordoado, mas pode ser congelado.",
    "Laser de longo alcance, tiro de canhão de perto e pancada no chão com explosões.",
    "Solta sinalizadores: os amarelos caem perto dele e os azuis caem longe e explodem com atraso."
   ],
   "dicas": [
    "Use o tipo de dano que a luz do peito não está defendendo.",
    "Evite ficar parado no chão quando ele soltar os sinalizadores."
   ]
  },
  {
   "id": "3_1_scorpion_king",
   "nome": "Scorpion King",
   "regiao": "Bethma",
   "dungeon": "3-1 Dragon Road",
   "sub_boss": true,
   "descricao": "O mais forte dos escorpiões."
  },
  {
   "id": "3_1_lizardman_warriors",
   "nome": "Lizardman Warrior (dupla)",
   "regiao": "Bethma",
   "dungeon": "3-1 Dragon Road",
   "descricao": "Dois guerreiros lagarto enfrentados ao mesmo tempo.",
   "mecanicas": [
    "Combo giratório de espada que arremessa o jogador.",
    "Contra-ataque."
   ]
  },
  {
   "id": "3_2_berauk",
   "nome": "Berauk",
   "regiao": "Bethma",
   "dungeon": "3-2 Lago de Besma",
   "descricao": "Ancião dos Lizardmen.",
   "mecanicas": [
    "Bola de energia e míssil mágico teleguiado.",
    "Curse Lightning: raio que cai à frente dele.",
    "Aumenta o próprio ataque e invoca Lizardmen.",
    "Com o MP cheio, Lightning Storm: vários raios ao redor dele."
   ],
   "dicas": [
    "Empurre o Berauk com golpes como o Kick e ocupe o lugar onde ele estava."
   ]
  },
  {
   "id": "3_3_saurus_supervisor",
   "nome": "Saurus Supervisor",
   "regiao": "Bethma",
   "dungeon": "3-3 Bethma Lake (Night)",
   "sub_boss": true,
   "mecanicas": [
    "Golpe de clava com super armor."
   ]
  },
  {
   "id": "3_3_shadow_warrior",
   "nome": "Shadow Warrior",
   "regiao": "Bethma",
   "dungeon": "3-3 Bethma Lake (Night)",
   "descricao": "Lagarto das sombras com duas espadas.",
   "mecanicas": [
    "Corre até o jogador e ataca várias vezes seguidas.",
    "Arremessa a espada como um bumerangue (a confirmar)."
   ]
  },
  {
   "id": "3_4_dark_berauk",
   "nome": "Dark Berauk",
   "regiao": "Bethma",
   "dungeon": "3-4 Dragon Nest",
   "sub_boss": true,
   "descricao": "Versão mais forte do Berauk, com os mesmos golpes.",
   "mecanicas": [
    "Bola de energia, raio e míssil mágico.",
    "Aumenta o próprio ataque e invoca Lizardmen.",
    "Lightning Storm com o MP cheio."
   ]
  },
  {
   "id": "3_4_kayak",
   "nome": "Kayak",
   "regiao": "Bethma",
   "dungeon": "3-4 Dragon Nest",
   "descricao": "Xamã lagarto.",
   "mecanicas": [
    "Bolas de fogo e míssil.",
    "Paredes de fogo.",
    "Quattro Geyser: gêiseres que brotam do chão.",
    "Com o HP baixo, invoca um Shadow Warrior."
   ]
  },
  {
   "id": "3_x_kayak",
   "nome": "Kayak the Shadow Shaman",
   "regiao": "Bethma",
   "dungeon": "3-X Ninho de Dragões: Abismo",
   "sub_boss": true,
   "secreta": true,
   "mecanicas": [
    "Logo no início cria um clone com metade da vida dele. O clone some quando o original morre.",
    "Gêiseres e pilares de fogo.",
    "Com pouca vida, invoca um Shadow Warrior.",
    "Ao ser derrotado, invoca o dragão."
   ],
   "dicas": [
    "Foque no Kayak original: derrotá-lo derruba o clone junto."
   ]
  },
  {
   "id": "3_x_ancient_bone_dragon",
   "nome": "Ancient Bone Dragon",
   "regiao": "Bethma",
   "dungeon": "3-X Ninho de Dragões: Abismo",
   "secreta": true,
   "mecanicas": [
    "Voa pela caverna cuspindo fogo no chão, no início e de tempos em tempos.",
    "Pisa na plataforma, joga o jogador para cima e atira lanças de osso.",
    "Cabeçada que lança para o alto, geralmente seguida de um sopro de fogo longo.",
    "Com cerca de 1/4 da vida superaquece: quem bate nele leva dano e pega fogo."
   ]
  },
  {
   "id": "4_1_raven",
   "nome": "Raven",
   "regiao": "Altera",
   "dungeon": "4-1 Corvo Negro",
   "descricao": "Capitão dos Corvos Negros, com braço Nasod.",
   "mecanicas": [
    "Combos de espada e salto com corte.",
    "Estica o braço Nasod e dispara uma explosão de fogo giratória.",
    "Investida em alta velocidade que atravessa o cenário.",
    "Faz um sinal com a garra e chove mísseis pelo mapa todo."
   ]
  },
  {
   "id": "4_2_supervisor_of_nasod_miners",
   "nome": "Supervisor of Nasod Miners",
   "regiao": "Altera",
   "dungeon": "4-2 Planícies do Regresso",
   "sub_boss": true
  },
  {
   "id": "4_2_corrupt_nasod_driller",
   "nome": "Corrupt Nasod Driller",
   "regiao": "Altera",
   "dungeon": "4-2 Planícies do Regresso",
   "mecanicas": [
    "Cruza os braços em guarda com super armor e passa a tomar menos dano.",
    "Estocadas repetidas com a broca.",
    "Abre distância e lança várias bombas pelo cenário."
   ]
  },
  {
   "id": "4_3_parasitic_alterasia_turret",
   "nome": "Parasitic Alterasia Turret",
   "regiao": "Altera",
   "dungeon": "4-3 Túnel de Transporte B4-1",
   "descricao": "Flor Alterasia que tomou uma torre Nasod.",
   "mecanicas": [
    "Torres de mísseis em cima e embaixo protegem o boss: enquanto existirem, ele não toma dano.",
    "Laser amarelo, o ataque mais forte, disparado em sequência pelas torres e pelo núcleo.",
    "Esporos de Alterasia ficam espalhados pelo cenário."
   ],
   "dicas": [
    "Destrua as torres primeiro."
   ]
  },
  {
   "id": "4_4_ignis",
   "nome": "Fire Nasod Ignis",
   "regiao": "Altera",
   "dungeon": "4-4 Planícies de Altera",
   "descricao": "Luta junto com o Leviathan.",
   "mecanicas": [
    "Combo com os braços longos que derruba.",
    "Onda de choque vermelha do canhão que cobre o palco inteiro.",
    "Bate o canhão no chão e levanta uma coluna de fogo giratória.",
    "Lança-chamas e chuva de meteoros."
   ],
   "dicas": [
    "Cuidado com o obstáculo Electrifying Tong: ele atordoa quem chega perto."
   ]
  },
  {
   "id": "4_4_leviathan",
   "nome": "Water Nasod Leviathan",
   "regiao": "Altera",
   "dungeon": "4-4 Planícies de Altera",
   "descricao": "Luta junto com o Ignis.",
   "mecanicas": [
    "Combo com os braços longos que derruba.",
    "Onda de choque azul do canhão que cobre o palco inteiro.",
    "Espinhos e chuva de gelo que congelam e deixam lento.",
    "Barreira que o deixa imune por um tempo."
   ]
  },
  {
   "id": "4_5_nasod_scorpion_king",
   "nome": "Nasod Scorpion King",
   "regiao": "Altera",
   "dungeon": "4-5 Fábrica Nasod",
   "sub_boss": true,
   "mecanicas": [
    "Golpes de pinça e garra.",
    "Salta e pisa em cima do jogador.",
    "Põe lâminas de laser nas pinças e ganha alcance e dano.",
    "Rajada de orbes pela cauda, com dano muito alto."
   ]
  },
  {
   "id": "4_5_crow_rider",
   "nome": "Crow Rider",
   "regiao": "Altera",
   "dungeon": "4-5 Fábrica Nasod",
   "descricao": "Cópia mecânica do Raven. A luta acontece no elevador.",
   "mecanicas": [
    "Cortes, investida e disparo de canhão no estilo do Raven.",
    "Avança, agarra com o braço Nasod, atordoa e emenda um combo.",
    "Depois de perder cerca de 1/3 da vida, ou com o MP cheio, se teleporta e deixa protótipos que lutam igual, mas sem os especiais."
   ]
  },
  {
   "id": "4_6_king_nasod",
   "nome": "King Nasod",
   "regiao": "Altera",
   "dungeon": "4-6 Núcleo de Altera",
   "mecanicas": [
    "É preciso destruir 4 extratores para expor o ponto fraco, o Powertrain.",
    "O Powertrain lança mísseis teleguiados e carrega um raio amarelo de energia, o golpe mais forte.",
    "Surtos de energia, bola de fogo rolando, raios e terremoto.",
    "Invoca Nasods para se proteger quando os extratores caem."
   ],
   "dicas": [
    "Em grupo, destrua o Powertrain primeiro."
   ]
  },
  {
   "id": "4_x_alterasia_type_h",
   "nome": "Alterasia Type-H",
   "regiao": "Altera",
   "dungeon": "4-X Túnel de Transporte: CA",
   "secreta": true,
   "descricao": "Nasod espadachim tomado pela planta Alterasia.",
   "mecanicas": [
    "Golpes que misturam os estilos Sword Knight e Magic Knight do Elsword.",
    "Em certos pontos da vida usa o Storm Blade e fica invencível durante o golpe.",
    "Plantas no alto do mapa soltam esporos, e ele se cura comendo esses esporos.",
    "Fica com super armor enquanto ataca, mas pode ser atordoado ou congelado. Resiste muito a dano elemental."
   ],
   "dicas": [
    "Destrua os esporos ou divida o grupo: uma parte limpa os esporos e a outra bate no boss."
   ]
  },
  {
   "id": "5_1_durahan_knight",
   "nome": "Durahan Knight",
   "regiao": "Feita",
   "dungeon": "5-1 Entrada do Templo da Devoção",
   "descricao": "Cavaleiro sem cabeça, com escudo e espada.",
   "mecanicas": [
    "Corre pelo palco derrubando todos com o escudo.",
    "Combo de espada que joga para o alto e estocada forte quando você está encurralado.",
    "Se você foge para uma plataforma, lâminas sobem do chão.",
    "Carrega o escudo e dispara um feixe roxo enorme."
   ],
   "dicas": [
    "Ele se defende atrás do escudo esperando o contra-ataque: ataque pelo flanco ou pelas costas."
   ]
  },
  {
   "id": "5_2_teach_the_tyrant",
   "nome": "Teach the Tyrant",
   "regiao": "Feita",
   "dungeon": "5-2 Galeria Espiral",
   "descricao": "Golem.",
   "mecanicas": [
    "Corre, salta e esmaga com o corpo.",
    "De perto, bate as duas mãos com dano alto.",
    "Quando cercado, gira com super armor e termina com um golpe de braço.",
    "Arremessa pedras flutuantes em quem foge."
   ]
  },
  {
   "id": "5_3_amethyst",
   "nome": "Amethyst",
   "regiao": "Feita",
   "dungeon": "5-3 Capela Subterrânea",
   "descricao": "Necromante de alto escalão.",
   "mecanicas": [
    "Projétil sombrio que vai e volta como um bumerangue.",
    "Tapas com mãos espectrais.",
    "Teleporta pelo palco e solta uma explosão sombria quando é cercado.",
    "Golpe mais forte: vai ao centro, fica invencível e faz gêiseres sombrios irromperem do chão."
   ]
  },
  {
   "id": "5_4_proxy_the_nimble",
   "nome": "Proxy the Nimble",
   "regiao": "Feita",
   "dungeon": "5-4 Jardim Subterrâneo",
   "sub_boss": true,
   "descricao": "Soldado demoníaco furtivo.",
   "mecanicas": [
    "Ataca usando furtividade e agilidade.",
    "Rola para trás para escapar quando fica preso num combo ou cercado."
   ]
  },
  {
   "id": "5_4_plant_overlords",
   "nome": "Plant Overlords (trio)",
   "regiao": "Feita",
   "dungeon": "5-4 Jardim Subterrâneo",
   "mecanicas": [
    "Três plantas lutam ao mesmo tempo e balançam os apêndices em quem chega perto.",
    "Quando só resta uma, ela se transforma e fica mais rápida, mais forte e mais resistente.",
    "O ponto fraco é a cabeça; bater nas raízes reduz muito o dano."
   ],
   "dicas": [
    "Baixe a vida das três juntas para derrotar a última antes da transformação."
   ]
  },
  {
   "id": "5_5_assaulter_crash",
   "nome": "Assaulter Crash",
   "regiao": "Feita",
   "dungeon": "5-5 Coração da Cidadela",
   "sub_boss": true,
   "descricao": "Cavaleiro Glitter de armadura pesada, com martelo."
  },
  {
   "id": "5_5_cutty_sark",
   "nome": "Cutty Sark",
   "regiao": "Feita",
   "dungeon": "5-5 Coração da Cidadela",
   "descricao": "Gárgula de pedra gigante.",
   "mecanicas": [
    "Sobe voando e dá rasantes pelo campo.",
    "Grita e invoca gárgulas de pedra.",
    "Golpes de muitos acertos fazem ele ativar o super armor mais cedo."
   ],
   "dicas": [
    "Acerte ele com os arpões do cenário: com até 4 acertos ele cai no chão com a defesa reduzida, e essa é a hora das skills."
   ]
  },
  {
   "id": "5_6_wise_dutor",
   "nome": "Wise Dutor",
   "regiao": "Feita",
   "dungeon": "5-6 Altar da Devoção",
   "sub_boss": true,
   "descricao": "Necromante Glitter de alto escalão. A confirmar: pode ter entrado nesta dungeon depois de 2015.",
   "mecanicas": [
    "Projétil sombrio em bumerangue.",
    "Energia sombria que sobe do chão, com dano alto e dreno de MP.",
    "Nuvem que drena o MP de quem está perto."
   ]
  },
  {
   "id": "5_6_berthe",
   "nome": "Berthe",
   "regiao": "Feita",
   "dungeon": "5-6 Altar da Devoção",
   "descricao": "A confirmar: uma das fontes o trata como sub-boss.",
   "mecanicas": [
    "Ajoelha e salta na diagonal: é o único golpe dele sem super armor.",
    "Corte duplo ajoelhado e arremesso de terra.",
    "Uiva como contra-ataque quando alguém usa skill de Bravery.",
    "Invoca Glitter Snipers."
   ],
   "dicas": [
    "Ataque enquanto ele está no ar, depois do salto.",
    "Solte as skills depois do uivo."
   ]
  },
  {
   "id": "6_1_uno_hound",
   "nome": "Uno Hound",
   "regiao": "Velder",
   "dungeon": "6-1 Distrito Residencial Nº3",
   "descricao": "Glitter enorme no estilo lutador. Quase todos os golpes têm super armor.",
   "mecanicas": [
    "Soco para baixo, que erra quem está colado ao lado dele.",
    "Lariat duplo, salto esmagador e soco correndo.",
    "Esmurra o chão várias vezes e, no 4º golpe, causa um terremoto."
   ],
   "dicas": [
    "Ataque logo depois do soco para baixo ou do salto."
   ]
  },
  {
   "id": "6_2_stealthy_morfos",
   "nome": "Stealthy Morfos",
   "regiao": "Velder",
   "dungeon": "6-2 Ponte da Esperança",
   "sub_boss": true
  },
  {
   "id": "6_2_chloe",
   "nome": "Chloe",
   "regiao": "Velder",
   "dungeon": "6-2 Ponte da Esperança",
   "descricao": "Líder dos Elfos Negros.",
   "mecanicas": [
    "Dispara 3 flechas em leque, inclusive para baixo durante o salto.",
    "Se defende dando vários mortais para trás.",
    "Pula para uma plataforma fora de alcance e chama 4 Elfos Negros."
   ]
  },
  {
   "id": "6_3_mcgard",
   "nome": "Mcgard the Blitzkrieg",
   "regiao": "Velder",
   "dungeon": "6-3 Entrada do Palácio",
   "sub_boss": true,
   "descricao": "Lanceiro Glitter de elite que monta a ave Polka.",
   "mecanicas": [
    "A pé: salto com golpe amplo de lança, estocada com corte por cima e investida de vários acertos.",
    "Contra-ataca se for atingido no ar; com o MP cheio, arremessa a lança.",
    "Montado: golpes giratórios e investida. A ave bica e dispara um laser no chão."
   ]
  },
  {
   "id": "6_3_glitter_vanguard",
   "nome": "Glitter Vanguard",
   "regiao": "Velder",
   "dungeon": "6-3 Entrada do Palácio",
   "descricao": "Tanque Glitter com 3 formas.",
   "mecanicas": [
    "Investida rápida que bate nas paredes e estocadas com lança.",
    "Atiradores Glitter fora de alcance dão apoio do alto do palácio.",
    "A partir da 2ª forma usa canhões; com a armadura quebrada, dispara um laser."
   ]
  },
  {
   "id": "6_4_invincible_vardon",
   "nome": "Invincible Vardon",
   "regiao": "Velder",
   "dungeon": "6-4 Ponte da Esperança em Chamas",
   "sub_boss": true
  },
  {
   "id": "6_4_crazy_puppet",
   "nome": "Crazy Puppet",
   "regiao": "Velder",
   "dungeon": "6-4 Ponte da Esperança em Chamas",
   "descricao": "Boneco piromaníaco.",
   "mecanicas": [
    "Põe fogo em partes do mapa.",
    "Transfere a alma e invoca Puppet Stones.",
    "Se a Triple Bell Doll não for destruída rápido, entra em Overdrive: super armor e mais velocidade por 30 segundos."
   ],
   "dicas": [
    "Destrua a Triple Bell Doll o quanto antes."
   ]
  },
  {
   "id": "6_5_spriggan",
   "nome": "Spriggan",
   "regiao": "Velder",
   "dungeon": "6-5 Distrito Comercial Nº1",
   "mecanicas": [
    "Com super armor, dá 3 cortes e fecha com um grande corte sombrio.",
    "Saltita duas vezes e deixa uma armadilha de sombra.",
    "A sombra dele abre um buraco negro que puxa todos."
   ]
  },
  {
   "id": "6_6_mcgard",
   "nome": "Mcgard the Blitzkrieg",
   "regiao": "Velder",
   "dungeon": "6-6 Portão Sul",
   "sub_boss": true,
   "descricao": "O mesmo lanceiro da Entrada do Palácio, com os mesmos golpes a pé e montado na Polka."
  },
  {
   "id": "6_6_stealthy_morfos",
   "nome": "Stealthy Morfos",
   "regiao": "Velder",
   "dungeon": "6-6 Portão Sul",
   "sub_boss": true
  },
  {
   "id": "6_6_dark_nephilim",
   "nome": "Dark Nephilim",
   "regiao": "Velder",
   "dungeon": "6-6 Portão Sul",
   "mecanicas": [
    "Bate a garra no chão e levanta pilares de destroços.",
    "Laser roxo pela boca, com uma versão reforçada.",
    "Uiva e faz cair fragmentos de escuridão no centro da tela."
   ],
   "dicas": [
    "Ficar bem na frente dele, colado no queixo, evita os lasers e os fragmentos.",
    "As armadilhas do castelo podem imobilizá-lo por um tempo."
   ]
  },
  {
   "id": "6_x_joaquin",
   "nome": "Joaquin Alucinado",
   "regiao": "Velder",
   "dungeon": "6-X Alucinação de Velder",
   "secreta": true,
   "mecanicas": [
    "Levanta um escudo mágico e toma uma poção que recupera muita vida.",
    "Na forma anã, solta fantasmas em todas as direções. São projéteis mágicos e podem ser bloqueados ou refletidos.",
    "Abre portais que jogam prédios na arena; os prédios causam dano e viram barreiras.",
    "Em grupo, faz um jogador alucinar, e os golpes dele passam a ferir os aliados."
   ],
   "dicas": [
    "Um golpe na hora certa cancela a poção de cura."
   ]
  },
  {
   "id": "7_1_shadow_stinger",
   "nome": "Shadow Stinger",
   "regiao": "Hamel",
   "dungeon": "7-1 Subúrbios de Reshiam",
   "sub_boss": true,
   "descricao": "Usa ataques chamados Spike Fall e Crystal Stinger."
  },
  {
   "id": "7_1_shadow_master",
   "nome": "Shadow Master",
   "regiao": "Hamel",
   "dungeon": "7-1 Subúrbios de Reshiam",
   "descricao": "Líder dos demônios Shadow."
  },
  {
   "id": "7_2_coral_serpent",
   "nome": "Coral Serpent",
   "regiao": "Hamel",
   "dungeon": "7-2 Reshiam Submersa",
   "descricao": "Duas serpentes gigantes ao mesmo tempo, numa dungeon quase toda submersa.",
   "mecanicas": [
    "Pancada com a cabeça no chão; depois disso a cabeça fica estendida e atordoada.",
    "Sopro que suga quem está perto da cabeça."
   ],
   "dicas": [
    "Use skills de alcance horizontal largo enquanto a cabeça estiver no chão.",
    "Não fique na frente da cabeça."
   ]
  },
  {
   "id": "7_3_taranvash",
   "nome": "Taranvash",
   "regiao": "Hamel",
   "dungeon": "7-3 Aqueduto Ancestral",
   "descricao": "Besta sagrada que protegia Hamel e enlouqueceu sem a Sacerdotisa da Água."
  },
  {
   "id": "7_4_fallen_chloe",
   "nome": "Fallen Chloe",
   "regiao": "Hamel",
   "dungeon": "7-4 Coração do Aqueduto Ancestral",
   "sub_boss": true,
   "descricao": "A confirmar: uma das fontes diz que ela foi removida desta dungeon."
  },
  {
   "id": "7_4_victor",
   "nome": "Victor",
   "regiao": "Hamel",
   "dungeon": "7-4 Coração do Aqueduto Ancestral",
   "descricao": "Lutador demoníaco gigante. Antes dele há armadilhas no núcleo mecânico (engrenagens e elevador).",
   "mecanicas": [
    "Abre a luta caindo do alto e esmagando o centro da arena.",
    "De perto, combo de 3 golpes e soco que joga o alvo para cima.",
    "De longe, faz uma investida contra o jogador mais próximo.",
    "Salto esmagador."
   ]
  },
  {
   "id": "7_5_magmanta",
   "nome": "Magmanta",
   "regiao": "Hamel",
   "dungeon": "7-5 Caverna de Magmanta",
   "mecanicas": [
    "Depois de uns 60 acertos, entra em super armor e recua para o fundo, onde fica invulnerável: cospe ácido 3 vezes, invoca Mantares e Mantaray e volta com um golpe cortante.",
    "Salto com queda, investida, golpe duplo que derruba pedras do teto e jato de ácido.",
    "Abaixo de cerca de 1/4 da vida, fica com os olhos vermelhos, para de recuar e Mantares e Mantaray caem sem parar."
   ],
   "dicas": [
    "Guarde as skills de muitos acertos para quando ela já estiver em super armor: esses acertos não contam para o recuo."
   ]
  },
  {
   "id": "7_6_giant_linker",
   "nome": "Giant Linker",
   "regiao": "Hamel",
   "dungeon": "7-6 Templo Congelado da Água",
   "sub_boss": true
  },
  {
   "id": "7_6_avalanche",
   "nome": "Avalanche",
   "regiao": "Hamel",
   "dungeon": "7-6 Templo Congelado da Água",
   "descricao": "Sacerdote da água corrompido pelos demônios.",
   "mecanicas": [
    "A cada 1/4 da vida recua para o fundo e não leva dano; enquanto isso, estátuas disparam estilhaços de gelo teleguiados ou fazem chover gelo.",
    "Frozen Tomb: ergue blocos de gelo e atira estilhaços dos cantos de cima.",
    "Lança um grande bloco de gelo, faz chover gelo e espalha armadilhas de gelo no chão."
   ],
   "dicas": [
    "No Frozen Tomb, esconda-se atrás dos blocos de gelo."
   ]
  },
  {
   "id": "7_7_victor",
   "nome": "Victor",
   "regiao": "Hamel",
   "dungeon": "7-7 Salões da Água",
   "sub_boss": true,
   "descricao": "O mesmo Victor do Coração do Aqueduto Ancestral, com os mesmos golpes."
  },
  {
   "id": "7_7_ran",
   "nome": "Ran",
   "regiao": "Hamel",
   "dungeon": "7-7 Salões da Água",
   "descricao": "Líder dos demônios em Hamel, no corpo do Aren.",
   "mecanicas": [
    "Desperta duas vezes, ao perder 1/4 e 1/2 da vida. Cada despertar começa com Reverse Gravity, e depois ele fica mais rápido.",
    "Invoca garras em três alturas: no chão, acima dele e abaixo dele quando está flutuando.",
    "Cria clones de sombra perto de quem está longe; são lentos e dão pouco dano."
   ],
   "dicas": [
    "Afaste-se quando ele despertar.",
    "Garra no chão: pule. Garra acima dele: não pule.",
    "Quase todos os golpes vão para a frente: o lugar seguro é atrás dele."
   ]
  },
  {
   "id": "7_x_guardian_knight_of_trials",
   "nome": "Guardian Knight of Trials",
   "regiao": "Hamel",
   "dungeon": "7-X Templo das Provações",
   "sub_boss": true,
   "secreta": true,
   "descricao": "Provação da Força.",
   "mecanicas": [
    "Avança com o martelo, golpeando o chão várias vezes.",
    "Combo de martelo que termina com uma pancada extra.",
    "Impact Hammer: quase impossível de esquivar."
   ],
   "dicas": [
    "Vencê-lo dá um buff de escudo ao grupo."
   ]
  },
  {
   "id": "7_x_guardian_magician_of_trials",
   "nome": "Guardian Magician of Trials",
   "regiao": "Hamel",
   "dungeon": "7-X Templo das Provações",
   "sub_boss": true,
   "secreta": true,
   "descricao": "Provação da Mente.",
   "mecanicas": [
    "Atira uma grande esfera mágica.",
    "Gira e se teleporta com facilidade."
   ],
   "dicas": [
    "Congelar ou imobilizar corta o teleporte.",
    "Vencê-lo dá um buff de capa mágica ao grupo."
   ]
  },
  {
   "id": "7_x_helputt",
   "nome": "Fallen Guardian: Helputt",
   "regiao": "Hamel",
   "dungeon": "7-X Templo das Provações",
   "secreta": true,
   "descricao": "Pai do Chung, corrompido. A NPC Sasha acompanha o grupo na dungeon, cura e dá escudo.",
   "mecanicas": [
    "Luta no estilo do Chung: ogiva que cai e explode, bombardeio aéreo, chuva de mísseis e míssil teleguiado.",
    "Grito que atordoa, seguido de outro grito cujo dano cresce com os debuffs do jogador.",
    "Na postura pesada fica com super armor e quase não toma dano.",
    "Com pouca vida usa o Death Howling, que deixa todos com 1 de HP."
   ],
   "dicas": [
    "Prense ele contra a parede."
   ]
  },
  {
   "id": "8_1_giant_waldo",
   "nome": "Giant Waldo",
   "regiao": "Sander",
   "dungeon": "8-1 Sander Árida"
  },
  {
   "id": "8_2_aello",
   "nome": "Aello",
   "regiao": "Sander",
   "dungeon": "8-2 Garpai Rock",
   "sub_boss": true,
   "descricao": "Harpia voadora. O sub-boss é sorteado entre ela e a Okypete.",
   "mecanicas": [
    "Ataca para a frente e vira com frequência.",
    "Mergulhos em diagonal.",
    "Disparo frontal difícil de esquivar."
   ],
   "dicas": [
    "Bata por trás.",
    "Contra o mergulho, corra na direção dela para o golpe passar por você.",
    "Use mana break contra o disparo frontal."
   ]
  },
  {
   "id": "8_2_okypete",
   "nome": "Okypete",
   "regiao": "Sander",
   "dungeon": "8-2 Garpai Rock",
   "sub_boss": true,
   "descricao": "Harpia voadora. O sub-boss é sorteado entre ela e a Aello.",
   "mecanicas": [
    "Ataca para a frente e vira com frequência.",
    "Mergulhos em diagonal."
   ],
   "dicas": [
    "Bata por trás.",
    "Contra o mergulho, corra na direção dela para o golpe passar por você."
   ]
  },
  {
   "id": "8_2_kelaino",
   "nome": "Kelaino",
   "regiao": "Sander",
   "dungeon": "8-2 Garpai Rock",
   "descricao": "Harpia de asas de aço.",
   "mecanicas": [
    "Recua criando um tornado que empurra para fora e bloqueia pulo e skills; depois caem lanças marcadas por círculos, que explodem.",
    "Solta ciclones para a frente e para trás; dois deles atingem as plataformas.",
    "Cruza o mapa largando bombas de vento em cada metade.",
    "Com 8 barras de vida restantes, fica mais rápida e mais forte."
   ],
   "dicas": [
    "Fique fora dos círculos das lanças.",
    "Quando ela largar as bombas de vento, vá para o lado oposto."
   ]
  },
  {
   "id": "8_3_chieftain_trockta",
   "nome": "Chieftain Trockta",
   "regiao": "Sander",
   "dungeon": "8-3 Covil de Trock",
   "descricao": "Os estágios antes dele têm água amaldiçoada que drena HP e MP.",
   "mecanicas": [
    "Drena vida: deixa todos indefesos e suga o jogador mais próximo, com uma máscara aparecendo como aviso.",
    "Prende os jogadores em jaulas de osso que explodem.",
    "Em certos níveis de vida, ergue um escudo que o deixa imune e invoca lacaios."
   ],
   "dicas": [
    "Cause dano suficiente nele para quebrar o dreno.",
    "Escape da jaula com pulo duplo na hora certa ou quebre-a na pancada."
   ]
  },
  {
   "id": "8_4_great_battle_chief_karu",
   "nome": "Great Battle Chief Karu",
   "regiao": "Sander",
   "dungeon": "8-4 Vila da Tribo Caluso",
   "descricao": "Chefe da tribo Caluso, dominado por uma influência sombria."
  },
  {
   "id": "8_5_karis",
   "nome": "Karis",
   "regiao": "Sander",
   "dungeon": "8-5 Sandtilus",
   "descricao": "A demônia por trás do caos em Sander. Antes dela, o sub-boss é sorteado entre Incubus Incoolord, Slayer Anu e Succubus Erilot."
  },
  {
   "id": "8_6_karis_true_form",
   "nome": "Karis' True Form",
   "regiao": "Sander",
   "dungeon": "8-6 Coração de Behemoth",
   "descricao": "Karis fundida ao Behemoth.",
   "mecanicas": [
    "O corpo principal fica atrás de um núcleo de tentáculos, e só o núcleo pode ser atacado.",
    "A arena tem armadilhas da Karis e órgãos do Behemoth."
   ]
  },
  {
   "id": "8_x_enraged_archon",
   "nome": "Enraged Archon",
   "regiao": "Sander",
   "dungeon": "8-X The Rage of Behemoth",
   "sub_boss": true,
   "secreta": true,
   "descricao": "Versão mais forte e mais rápida do Trock Cerberus. A confirmar: esta dungeon saiu em outubro de 2015 e pode não existir no servidor.",
   "mecanicas": [
    "Ataques de garra.",
    "Investida de cabeçada."
   ]
  },
  {
   "id": "8_x_enraged_manifestation",
   "nome": "Enraged Manifestation",
   "regiao": "Sander",
   "dungeon": "8-X The Rage of Behemoth",
   "secreta": true,
   "descricao": "A raiva do Behemoth em forma física. A confirmar: esta dungeon saiu em outubro de 2015 e pode não existir no servidor.",
   "mecanicas": [
    "Garras e uma grande patada que cobre um lado da arena.",
    "Onda que puxa os jogadores e orbe roxo que persegue o alvo.",
    "Prisão de areia: fica invulnerável até a jaula ser quebrada.",
    "No fim, puxa todos, volta para o corpo do Behemoth e invoca cópias sombrias do grupo."
   ],
   "dicas": [
    "Quebre a prisão de areia para voltar a causar dano."
   ]
  },
  {
   "id": "9_1_dryad_kenta",
   "nome": "Dryad Kenta",
   "regiao": "Ranox",
   "dungeon": "9-1 Burnt Forest",
   "descricao": "Líder dos espíritos das árvores da floresta."
  },
  {
   "id": "9_2_foreman_alminu",
   "nome": "Foreman Alminu",
   "regiao": "Ranox",
   "dungeon": "9-2 Vila Cinzenta",
   "sub_boss": true
  },
  {
   "id": "9_2_sdeing",
   "nome": "The Steel Anvil Sdeing",
   "regiao": "Ranox",
   "dungeon": "9-2 Vila Cinzenta"
  },
  {
   "id": "9_3_entranced_sirena",
   "nome": "Entranced Sirena",
   "regiao": "Ranox",
   "dungeon": "9-3 Phantasmal Geyser"
  },
  {
   "id": "9_4_berserker_armageddon",
   "nome": "Berserker Armageddon",
   "regiao": "Ranox",
   "dungeon": "9-4 Volcanic Flame Entrance",
   "sub_boss": true,
   "descricao": "Titã de magma blindado que luta ao lado da Ignia."
  },
  {
   "id": "9_4_traitor_ignia",
   "nome": "Traitor Ignia",
   "regiao": "Ranox",
   "dungeon": "9-4 Volcanic Flame Entrance",
   "descricao": "A sacerdotisa errante."
  },
  {
   "id": "9_5_bound_ifritan",
   "nome": "Bound Ifritan",
   "regiao": "Ranox",
   "dungeon": "9-5 Collapsing Temple of Fire",
   "descricao": "Besta sagrada do Templo do Fogo, controlada pelos demônios."
  },
  {
   "id": "9_6_demon_general_scar",
   "nome": "Demon General Scar",
   "regiao": "Ranox",
   "dungeon": "9-6 Grand Cavern: Chasm of the Divided Land"
  },
  {
   "id": "raid_eltrion",
   "nome": "Iron Guardian Eltrion",
   "regiao": "Raids",
   "dungeon": "Raid: Eltrion",
   "descricao": "Boss de raid de campo, uma máquina voadora com duas garras. Os drops dependem do dano que cada jogador causa. Em qual campo o portão da raid dele abre: A confirmar.",
   "mecanicas": [
    "Garras, cabeça e corpo levam dano separadamente: um golpe que acerta duas partes ao mesmo tempo causa dano nas duas.",
    "Golpes de garra: uma pancada de cima para baixo que solta uma onda de choque (Electron Crush), uma varrida pelo campo (Slash) e um fechamento das garras que arremessa os jogadores (Repel).",
    "Energy Scan: as duas garras disparam um laser ligado entre elas, varrendo as plataformas ao alcance.",
    "Dual Gleam: as duas garras disparam lasers de cima, varrendo o campo.",
    "Posição A: voa para a direita do campo. Ali continua com Electron Crush e Slash, pisa duas vezes e dispara um laser dos olhos (Searing Laser) ou carrega rápido e dispara um laser do núcleo (Energy Stream).",
    "Strafe Run: ao deixar a Posição A, avança para a esquerda disparando lasers das asas e do núcleo. Depois volta ao lugar original ou vai para a Posição B.",
    "Posição B: agarra-se a um dos objetos que flutuam no fundo e usa um dos seus dois golpes mais perigosos, Particle Rain ou Final Exemption.",
    "Particle Rain: lança uma enxurrada de mísseis que perseguem os jogadores.",
    "Final Exemption: carrega toda a energia e solta um laser enorme do núcleo. Se ele brilha vermelho ao carregar, o laser sai roxo e vai para a direita; se brilha verde, sai azul e vai para a esquerda."
   ],
   "dicas": [
    "Na posição inicial, golpes longos na horizontal acertam as duas garras. No Dual Gleam, acertam as duas garras e a cabeça. Depois que ele desperta, um golpe de área grande pega a cabeça e uma garra.",
    "Na Posição A, golpes longos na vertical acertam o corpo e a garra direita. O corpo é grande, o que facilita acertar o combo inteiro.",
    "Electron Crush: não fique embaixo das garras. Slash: suba para a plataforma mais alta. Repel: fique entre as garras ou na plataforma mais alta.",
    "Energy Scan: quando as garras virarem para dentro e brilharem verde, afaste-se. Dual Gleam: afaste-se ou fique perto da cabeça.",
    "Searing Laser empurra: esquive ou use super armadura. Se for empurrado, volte rápido para o corpo ou a garra, ou então se afaste de vez. Energy Stream: quando o núcleo brilhar verde, saia de perto na hora.",
    "Strafe Run: se a plataforma de baixo brilhar, vá para a plataforma mais alta de uma das pontas. Se a segunda de cima brilhar, desça para a mais baixa e saia da montaria. Add e Aisha podem flutuar acima da plataforma mais alta.",
    "Particle Rain é muito difícil de evitar. Na plataforma mais baixa, tenha HP, defesas e redução de dano para aguentar um míssil: a queda que ele causa ajuda a escapar dos outros. Na plataforma alta isso não funciona, porque os mísseis fazem a volta. Skills com 100% de esquiva, o despertar e a invencibilidade de Special Actives também ajudam.",
    "Contra um míssil só, a super armadura forte da Elesis e o modo de aniquilação do Elsword anulam o dano. O Atomic Shield segura 1 ou 2 mísseis, e a Eve pode usar as invocações como escudo.",
    "Final Exemption: com ele vermelho, vá para a metade esquerda do mapa ou para a plataforma mais alta da ponta direita. Com ele verde, vá para a metade direita ou para a plataforma mais alta da ponta esquerda."
   ],
   "drops": [
    "Raid Boss Cube: 6 com contribuição de dano alta, 3 com contribuição baixa",
    "Ancient Iron Stone e Ancient Guardian Stone: 2 de cada com contribuição alta, 1 com baixa. São materiais das Wedges, feitas com a NPC Glave",
    "Ticket da arma Guardian of Gate of Time (chance muito baixa): trocado com a NPC Glave pela arma Iron Guardian da sua classe"
   ]
  },
  {
   "id": "raid_drabaki",
   "nome": "Warden of Darkness Drabaki",
   "regiao": "Raids",
   "dungeon": "Raid: Fahrmann's Peak",
   "descricao": "Boss de raid de campo. O Portão do Tempo abre nos campos de Hamel e Sander depois que os jogadores caçam uma certa quantidade de monstros, e fica aberto por 15 minutos. Entram até 12 jogadores por campo, com 12 minutos para derrotá-lo. Os drops dependem do dano que cada um causa.",
   "mecanicas": [
    "Chama meteoros de tempos em tempos sobre a área ao redor.",
    "Golpes de cauda: uma pancada vertical (Crush) e uma varrida pelo campo (Swipe).",
    "Blitz: mira num jogador e enterra a cabeça no chão.",
    "Troca de posição 120 segundos após o início e depois a cada 60 segundos, deslizando para a ponta esquerda (Posição A) ou direita (Posição B) e deixando poças que causam dano contínuo (Atrium).",
    "Na Posição A, solta um orbe sombrio que desce atravessando as plataformas e gera ondas de choque no chão (Vile Shockwave).",
    "Na Posição B, sopra fogo sombrio (Dusk Blaze) e cria um vazio que puxa e fere os jogadores (Abyss).",
    "A partir de 70% da vida, varre o campo duas vezes com fogo sombrio (Dusk Inferno) e lança um orbe ao céu que faz chover muitos meteoros (Corrupt Downfall).",
    "Com 40% da vida, na posição original, desperta e fica mais forte.",
    "Ao morrer, abre poças enormes com dano letal durante uma cena em que ninguém consegue se mover."
   ],
   "dicas": [
    "Meteoros, Crush e Blitz mostram um aviso luminoso no chão antes: saia de cima dele.",
    "Não fique na poça que ele deixa ao trocar de posição.",
    "Contra o Swipe, a plataforma de cima é segura na posição original e na Posição A. Na Posição B, fique na 2ª plataforma de baixo para cima.",
    "Dusk Inferno: na plataforma de cima, vá para a direita e troque para a esquerda quando ele começar a varrer para a direita.",
    "Vile Shockwave: não fique embaixo da cabeça dele; a plataforma de cima é segura.",
    "Dusk Blaze: use uma Special Active com invencibilidade ou fique embaixo da cabeça dele.",
    "Abyss: vá para a esquerda da cauda ou use uma skill com invencibilidade longa.",
    "Quando a vida dele estiver acabando, saia do meio do campo: depois que a cena final começa, não dá para escapar."
   ],
   "drops": [
    "Field Boss Cube",
    "Ancient Steel Gem e Ancient Guardian Gem (materiais das Wedges, feitas com a NPC Glave)",
    "Drabaki's Jewel (chance baixa): arma Warden of Darkness da sua classe, já +9 e intransferível"
   ]
  }
 ],
 "conjuntos": [
  {
   "id": "grendizado_mecanico_mk4",
   "nome": "Grendizado Mecânico MK-4",
   "categoria": "secreta",
   "regiao": "Elder",
   "como_obter": "Feito na Forja da Vila de Elder, transferindo as propriedades de uma peça Secret de nível 70. A arma é descrita como feita no Laboratório Subterrâneo de Wally.",
   "nivel_item": 98,
   "nivel_necessario": 80,
   "pecas": [
    {
     "nome": "Parte de Cima Grendizada Mecânica MK-4",
     "tipo": "Parte de Cima",
     "status": {
      "ataque_fisico": 179,
      "defesa_fisica": 417,
      "defesa_magica": 293,
      "hp": 7646
     }
    },
    {
     "nome": "Parte de Baixo Grendizada Mecânica MK-4",
     "tipo": "Parte de Baixo",
     "status": {
      "ataque_magico": 275,
      "defesa_fisica": 347,
      "defesa_magica": 351,
      "hp": 6554
     }
    },
    {
     "nome": "Luvas Grendizadas Mecânicas MK-4",
     "tipo": "Luvas",
     "status": {
      "ataque_fisico": 301,
      "defesa_fisica": 281,
      "defesa_magica": 296,
      "hp": 2313
     }
    },
    {
     "nome": "Sapatos Grendizados Mecânicos MK-4",
     "tipo": "Sapatos",
     "status": {
      "ataque_magico": 165,
      "defesa_fisica": 347,
      "defesa_magica": 234,
      "hp": 3277
     }
    },
    {
     "nome": "Visor Grendizado Mecânico MK-4",
     "tipo": "Acessório de rosto (meio)",
     "status": {
      "defesa_fisica": 30,
      "defesa_magica": 30
     }
    },
    {
     "nome": "Arma Grendizada Mecânica MK-4",
     "tipo": "Arma",
     "status": {
      "ataque_fisico": 6026,
      "ataque_magico": 5553,
      "hp": 2313
     },
     "variantes": [
      "Espada Grendizada Mecânica MK-4 (Elsword)",
      "Cajado Grendizado Mecânico MK-4 (Aisha)",
      "Arco Grendizado Mecânico MK-4 (Rena)",
      "Lâmina Grendizada Mecânica MK-4 (Raven)",
      "Drones Grendizados Mecânicos MK-4 (Eve)",
      "Canhão Grendizado Mecânico MK-4 (Chung)",
      "Lança Grendizada Mecânica MK-4 (Ara)",
      "Claymore Grendizada Mecânica MK-4 (Elesis)",
      "Dínamos Grendizados Mecânicos MK-4 (Add)",
      "Arma Dupla Grendizada Mecânica MK-4 (Lu/Ciel)"
     ]
    }
   ],
   "bonus": [
    {
     "pecas": 2,
     "efeitos": [
      "Dano Adicional +384",
      "HP +7710"
     ]
    },
    {
     "pecas": 4,
     "efeitos": [
      "+2% de Poder de Ataque Físico",
      "+2% de Poder de Ataque Mágico",
      "+2% de Poder de Defesa Física",
      "+2% de Poder de Defesa Mágica"
     ]
    },
    {
     "pecas": 5,
     "efeitos": [
      "Ao ser atacado: 7% de chance de aumentar a Defesa Física e Mágica em 1,5 vez (intervalo de 5 s)",
      "Ao ser atacado com 35% de HP ou menos: 100% de resistência a Crítico, 100% de resistência a Dano Adicional e +15% de MP ao atacar, por 5 s (intervalo de 10 s)",
      "MP Máximo +10%"
     ]
    }
   ]
  },
  {
   "id": "grendizado_draconico",
   "nome": "Grendizado Dracônico",
   "categoria": "secreta",
   "regiao": "Bethma",
   "como_obter": "Feito no Ferreiro da Vila de Besma, transferindo as propriedades de uma peça Secret de nível 70.",
   "nivel_item": 98,
   "nivel_necessario": 80,
   "pecas": [
    {
     "nome": "Parte de Cima Grendizada Dracônica",
     "tipo": "Parte de Cima",
     "status": {
      "ataque_fisico": 179,
      "defesa_fisica": 417,
      "defesa_magica": 293,
      "hp": 7646
     }
    },
    {
     "nome": "Parte de Baixo Grendizada Dracônica",
     "tipo": "Parte de Baixo",
     "status": {
      "ataque_magico": 275,
      "defesa_fisica": 347,
      "defesa_magica": 351,
      "hp": 6554
     }
    },
    {
     "nome": "Luvas Grendizadas Dracônicas",
     "tipo": "Luvas",
     "status": {
      "ataque_fisico": 301,
      "defesa_fisica": 281,
      "defesa_magica": 296,
      "hp": 2313
     }
    },
    {
     "nome": "Sapatos Grendizados Dracônicos",
     "tipo": "Sapatos",
     "status": {
      "ataque_magico": 165,
      "defesa_fisica": 347,
      "defesa_magica": 234,
      "hp": 3277
     }
    },
    {
     "nome": "Braçadeira Grendizada Dracônica",
     "tipo": "Acessório (braço)",
     "status": {
      "ataque_fisico": 26,
      "ataque_magico": 26,
      "defesa_fisica": 10,
      "defesa_magica": 10
     }
    },
    {
     "nome": "Arma Grendizada Dracônica",
     "tipo": "Arma",
     "status": {
      "ataque_fisico": 6026,
      "ataque_magico": 5553,
      "hp": 2313
     },
     "variantes": [
      "Espada Grendizada Dracônica (Elsword)",
      "Cajado Grendizado Dracônico (Aisha)",
      "Arco Grendizado Dracônico (Rena)",
      "Lâmina Grendizada Dracônica (Raven)",
      "Drones Grendizados Dracônicos (Eve)",
      "Canhão Grendizado Dracônico (Chung)",
      "Lança Grendizada Dracônica (Ara)",
      "Claymore Grendizada Dracônica (Elesis)",
      "Dínamos Grendizados Dracônicos (Add)",
      "Arma Dupla Grendizada Dracônica (Lu/Ciel)"
     ]
    }
   ],
   "bonus": [
    {
     "pecas": 2,
     "efeitos": [
      "Crítico +768"
     ]
    },
    {
     "pecas": 4,
     "efeitos": [
      "+2% de Poder de Ataque Físico",
      "+2% de Poder de Ataque Mágico",
      "+2% de Poder de Defesa Física",
      "+2% de Poder de Defesa Mágica"
     ]
    },
    {
     "pecas": 5,
     "efeitos": [
      "5% de chance de soltar Fogos de Artifício durante o ataque",
      "Velocidade de carga do Despertar +10% durante o modo Despertar",
      "No modo Despertar: Chance de Crítico 100% por 7 s (intervalo de 30 s)",
      "No modo Despertar: Chance de Crítico 20% por 7 s (intervalo de 30 s)",
      "No modo Despertar: Dano Crítico +20% por 7 s (intervalo de 30 s)"
     ]
    }
   ]
  },
  {
   "id": "grendizado_alterasia_tipo_r",
   "nome": "Grendizado Alterasia Tipo-R",
   "categoria": "secreta",
   "regiao": "Altera",
   "como_obter": "Feito no Ferreiro da Vila de Altera, transferindo as propriedades de uma peça Secret de nível 70.",
   "nivel_item": 98,
   "nivel_necessario": 80,
   "pecas": [
    {
     "nome": "Parte de Cima Grendizada Alterasia Tipo-R",
     "tipo": "Parte de Cima",
     "status": {
      "ataque_fisico": 179,
      "defesa_fisica": 417,
      "defesa_magica": 293,
      "hp": 7646
     }
    },
    {
     "nome": "Parte de Baixo Grendizada Alterasia Tipo-R",
     "tipo": "Parte de Baixo",
     "status": {
      "ataque_magico": 275,
      "defesa_fisica": 347,
      "defesa_magica": 351,
      "hp": 6554
     }
    },
    {
     "nome": "Luvas Grendizadas Alterasia Tipo-R",
     "tipo": "Luvas",
     "status": {
      "ataque_fisico": 301,
      "defesa_fisica": 281,
      "defesa_magica": 296,
      "hp": 2313
     }
    },
    {
     "nome": "Sapatos Grendizados Alterasia Tipo-R",
     "tipo": "Sapatos",
     "status": {
      "ataque_magico": 165,
      "defesa_fisica": 347,
      "defesa_magica": 234,
      "hp": 3277
     }
    },
    {
     "nome": "Espora Grendizada Alterasia Tipo-R",
     "tipo": "Acessório (peça de baixo)",
     "status": {
      "ataque_fisico": 20,
      "ataque_magico": 20,
      "defesa_fisica": 15,
      "defesa_magica": 15
     }
    },
    {
     "nome": "Arma Grendizada Alterasia Tipo-R",
     "tipo": "Arma",
     "status": {
      "ataque_fisico": 6026,
      "ataque_magico": 5553,
      "hp": 2313
     },
     "variantes": [
      "Espada Grendizada Alterasia Tipo-R (Elsword)",
      "Cajado Grendizado Alterasia Tipo-R (Aisha)",
      "Arco Grendizado Alterasia Tipo-R (Rena)",
      "Lâmina Grendizada Alterasia Tipo-R (Raven)",
      "Drones Grendizados Alterasia Tipo-R (Eve)",
      "Canhão Grendizado Alterasia Tipo-R (Chung)",
      "Lança Grendizada Alterasia Tipo-R (Ara)",
      "Claymore Grendizada Alterasia Tipo-R (Elesis)",
      "Dínamos Grendizados Alterasia Tipo-R (Add)",
      "Arma Dupla Grendizada Alterasia Tipo-R (Lu/Ciel)"
     ]
    }
   ],
   "bonus": [
    {
     "pecas": 2,
     "efeitos": [
      "Velocidade de Ataque +768"
     ]
    },
    {
     "pecas": 4,
     "efeitos": [
      "+2% de Poder de Ataque Físico",
      "+2% de Poder de Ataque Mágico",
      "+2% de Poder de Defesa Física",
      "+2% de Poder de Defesa Mágica"
     ]
    },
    {
     "pecas": 5,
     "efeitos": [
      "Ao atacar: 5% de chance de MP +7",
      "Ao atacar: 3% de chance de aumentar a aquisição de MP e a velocidade por 7 s",
      "+5% de chance de desencadear sozinho um efeito elemental (só ao usar o mesmo efeito elemental)"
     ]
    }
   ]
  },
  {
   "id": "grendizado_guilito_berserker",
   "nome": "Grendizado do Guilito Berserker",
   "categoria": "secreta",
   "regiao": "Velder",
   "como_obter": "Feito na Forja dos Subúrbios, em Velder, transferindo as propriedades de uma peça Secret de nível 70.",
   "nivel_item": 98,
   "nivel_necessario": 80,
   "pecas": [
    {
     "nome": "Parte de Cima Grendizada do Guilito Berserker",
     "tipo": "Parte de Cima",
     "status": {
      "ataque_fisico": 179,
      "defesa_fisica": 417,
      "defesa_magica": 293,
      "hp": 7646
     }
    },
    {
     "nome": "Parte de Baixo Grendizada do Guilito Berserker",
     "tipo": "Parte de Baixo",
     "status": {
      "ataque_magico": 275,
      "defesa_fisica": 347,
      "defesa_magica": 351,
      "hp": 6554
     }
    },
    {
     "nome": "Luvas Grendizadas do Guilito Berserker",
     "tipo": "Luvas",
     "status": {
      "ataque_fisico": 301,
      "defesa_fisica": 281,
      "defesa_magica": 296,
      "hp": 2313
     }
    },
    {
     "nome": "Sapatos Grendizados do Guilito Berserker",
     "tipo": "Sapatos",
     "status": {
      "ataque_magico": 165,
      "defesa_fisica": 347,
      "defesa_magica": 234,
      "hp": 3277
     }
    },
    {
     "nome": "Lentes Grendizadas do Guilito Berserker",
     "tipo": "Acessório de rosto (meio)",
     "status": {
      "ataque_fisico": 40,
      "ataque_magico": 40
     }
    },
    {
     "nome": "Arma Grendizada do Guilito Berserker",
     "tipo": "Arma",
     "status": {
      "ataque_fisico": 6026,
      "ataque_magico": 5553,
      "hp": 2313
     },
     "variantes": [
      "Espada Grendizada do Guilito Berserker (Elsword)",
      "Cajado Grendizado do Guilito Berserker (Aisha)",
      "Arco Grendizado do Guilito Berserker (Rena)",
      "Lâmina Grendizada do Guilito Berserker (Raven)",
      "Drones Grendizados do Guilito Berserker (Eve)",
      "Canhão Grendizado do Guilito Berserker (Chung)",
      "Lança Grendizada do Guilito Berserker (Ara)",
      "Claymore Grendizada do Guilito Berserker (Elesis)",
      "Dínamos Grendizados do Guilito Berserker (Add)",
      "Arma Dupla Grendizada do Guilito Berserker (Lu/Ciel)"
     ]
    }
   ],
   "bonus": [
    {
     "pecas": 2,
     "efeitos": [
      "Dano Adicional +768"
     ]
    },
    {
     "pecas": 4,
     "efeitos": [
      "+2% de Poder de Ataque Físico",
      "+2% de Poder de Ataque Mágico",
      "+2% de Poder de Defesa Física",
      "+2% de Poder de Defesa Mágica"
     ]
    },
    {
     "pecas": 5,
     "efeitos": [
      "Ao atacar: 4% de chance de ganhar Chance de Crítico 25% e Gigante por 10 s",
      "Ao atacar: 5% de chance de invocar a Nuvem de Trovões de Joakin",
      "Ao atacar: 5% de chance de arremessar uma bomba",
      "Ao ser atacado: 2% de chance de Dano Reduzido 100% por 5 s (intervalo de 5 s)"
     ]
    }
   ]
  },
  {
   "id": "grendizado_realeza_ancestral",
   "nome": "Grendizado da Realeza Ancestral",
   "categoria": "secreta",
   "regiao": "Hamel",
   "como_obter": "Feito no Ferreiro da Capital de Hamel, transferindo as propriedades de uma peça Secret de nível 70.",
   "nivel_item": 98,
   "nivel_necessario": 80,
   "pecas": [
    {
     "nome": "Parte de Cima Grendizada da Realeza Ancestral",
     "tipo": "Parte de Cima",
     "status": {
      "ataque_fisico": 179,
      "defesa_fisica": 417,
      "defesa_magica": 293,
      "hp": 7646
     }
    },
    {
     "nome": "Parte de Baixo Grendizada da Realeza Ancestral",
     "tipo": "Parte de Baixo",
     "status": {
      "ataque_magico": 275,
      "defesa_fisica": 347,
      "defesa_magica": 351,
      "hp": 6554
     }
    },
    {
     "nome": "Luvas Grendizadas da Realeza Ancestral",
     "tipo": "Luvas",
     "status": {
      "ataque_fisico": 301,
      "defesa_fisica": 281,
      "defesa_magica": 296,
      "hp": 2313
     }
    },
    {
     "nome": "Sapatos Grendizados da Realeza Ancestral",
     "tipo": "Sapatos",
     "status": {
      "ataque_magico": 165,
      "defesa_fisica": 347,
      "defesa_magica": 234,
      "hp": 3277
     }
    },
    {
     "nome": "Asas Grendizadas da Realeza Ancestral",
     "tipo": "Acessório (peça de baixo)",
     "status": {
      "ataque_fisico": 28,
      "ataque_magico": 28,
      "defesa_fisica": 9,
      "defesa_magica": 9
     }
    },
    {
     "nome": "Arma Grendizada da Realeza Ancestral",
     "tipo": "Arma",
     "status": {
      "ataque_fisico": 6026,
      "ataque_magico": 5553,
      "hp": 2313
     },
     "variantes": [
      "Espada Grendizada da Realeza Ancestral (Elsword)",
      "Cajado Grendizado da Realeza Ancestral (Aisha)",
      "Arco Grendizado da Realeza Ancestral (Rena)",
      "Lâmina Grendizada da Realeza Ancestral (Raven)",
      "Drones Grendizados da Realeza Ancestral (Eve)",
      "Canhão Grendizado da Realeza Ancestral (Chung)",
      "Lança Grendizada da Realeza Ancestral (Ara)",
      "Claymore Grendizada da Realeza Ancestral (Elesis)",
      "Dínamos Grendizados da Realeza Ancestral (Add)",
      "Arma Dupla Grendizada da Realeza Ancestral (Lu/Ciel)"
     ]
    }
   ],
   "bonus": [
    {
     "pecas": 2,
     "efeitos": [
      "Crítico +384",
      "Redução de Dano +576"
     ]
    },
    {
     "pecas": 4,
     "efeitos": [
      "+2% de Poder de Ataque Físico",
      "+2% de Poder de Ataque Mágico",
      "+2% de Poder de Defesa Física",
      "+2% de Poder de Defesa Mágica"
     ]
    },
    {
     "pecas": 5,
     "efeitos": [
      "Ao ser atacado: 7% de chance de Defesa Aumentada por 12 s (intervalo de 12 s)",
      "Ao atacar: 5% de chance de Recuperação de MP por 12 s",
      "Ao atacar: 5% de chance de Ataque Aumentado por 12 s"
     ]
    }
   ]
  },
  {
   "id": "henir_4a_dimensao",
   "nome": "4ª Dimensão",
   "categoria": "henir",
   "como_obter": "Feito na lista de criação do Administrador de Tempo e Espaço de Henir.",
   "nivel_item": 100,
   "nivel_necessario": 80,
   "pecas": [
    {
     "nome": "Parte de Cima da 4ª Dimensão",
     "tipo": "Parte de Cima",
     "status": {
      "ataque_fisico": 188,
      "defesa_fisica": 438,
      "defesa_magica": 308,
      "hp": 9894
     }
    },
    {
     "nome": "Parte de Baixo da 4ª Dimensão",
     "tipo": "Parte de Baixo",
     "status": {
      "ataque_magico": 289,
      "defesa_fisica": 365,
      "defesa_magica": 369,
      "hp": 8481
     }
    },
    {
     "nome": "Luvas da 4ª Dimensão",
     "tipo": "Luvas",
     "status": {
      "ataque_fisico": 313,
      "defesa_fisica": 292,
      "defesa_magica": 308,
      "hp": 2827
     }
    },
    {
     "nome": "Sapatos da 4ª Dimensão",
     "tipo": "Sapatos",
     "status": {
      "ataque_magico": 173,
      "defesa_fisica": 365,
      "defesa_magica": 246,
      "hp": 4241
     }
    },
    {
     "nome": "Arma da 4ª Dimensão",
     "tipo": "Arma",
     "status": {
      "ataque_fisico": 6330,
      "ataque_magico": 5833,
      "hp": 2956
     },
     "variantes": [
      "Espada da 4ª Dimensão (Elsword)",
      "Cajado da 4ª Dimensão (Aisha)",
      "Arco da 4ª Dimensão (Rena)",
      "Lâmina da 4ª Dimensão (Raven)",
      "Drones da 4ª Dimensão (Eve)",
      "Canhão da 4ª Dimensão (Chung)",
      "Lança da 4ª Dimensão (Ara)",
      "Claymore da 4ª Dimensão (Elesis)",
      "Dínamos da 4ª Dimensão (Add)",
      "Arma Dupla da 4ª Dimensão (Lu/Ciel)"
     ]
    }
   ],
   "bonus": [
    {
     "pecas": 2,
     "efeitos": [
      "+100 pontos de resistência a todos os atributos",
      "+2% de chance de desencadear sozinho um efeito elemental (só ao usar o mesmo efeito elemental)"
     ]
    },
    {
     "pecas": 3,
     "efeitos": [
      "Ao atacar ou ser atacado, o MP aumenta em 10%",
      "Dano Adicional +640"
     ]
    },
    {
     "pecas": 4,
     "efeitos": [
      "Crítico +640",
      "Velocidade de Ataque +640",
      "Redução de Dano +1280"
     ]
    },
    {
     "pecas": 5,
     "efeitos": [
      "5% de chance de causar dano duplo",
      "+10% de Poder de Ataque Físico",
      "+10% de Poder de Ataque Mágico"
     ]
    }
   ]
  }
 ],
 "guiaUp": {
  "dica_grupo": "Para upar em PT, formem o grupo só quando todos estiverem no nível 9, no Field de Elder.",
  "tempos_ate_nivel_maximo": [
   {
    "grupo": "Solo",
    "tempo": "4h00"
   },
   {
    "grupo": "Duo",
    "tempo": "3h00"
   },
   {
    "grupo": "Trio",
    "tempo": "2h15"
   },
   {
    "grupo": "Full",
    "tempo": "1h45"
   }
  ],
  "partes": [
   {
    "nome": "Lurensia",
    "regioes": [
     {
      "id": "ruben",
      "nome": "Ruben",
      "etapas": [
       {
        "nivel_minimo": 2,
        "nivel_maximo": 9,
        "onde": "Field de Ruben",
        "local": "Lago de Noah"
       }
      ]
     },
     {
      "id": "elder",
      "nome": "Elder",
      "etapas": [
       {
        "nivel_minimo": 9,
        "nivel_maximo": 12,
        "onde": "1º Field de Elder",
        "local": "Ponte Memorial do Wally",
        "marcos": [
         {
          "tipo": "grupo",
          "texto": "Nível 9: já dá para formar PT"
         }
        ]
       },
       {
        "nivel_minimo": 12,
        "nivel_maximo": 13,
        "onde": "Missão do Cubo de Up / Pet",
        "local": "Floresta Sombria e Caverna do Benders",
        "marcos": [
         {
          "tipo": "missao",
          "texto": "Missão do Cubo de Up e do Pet"
         }
        ]
       },
       {
        "nivel_minimo": 13,
        "nivel_maximo": 15,
        "onde": "1º Field de Elder",
        "local": "Ponte Memorial do Wally",
        "marcos": [
         {
          "tipo": "classe",
          "texto": "Ir à Entrada do Castelo do Wally e pegar a 1ª classe"
         }
        ]
       },
       {
        "nivel_minimo": 15,
        "nivel_maximo": 19,
        "onde": "2º Field de Elder",
        "local": "Torre de Guarda Gêmea",
        "marcos": [
         {
          "tipo": "pet",
          "texto": "Alimentar o pet"
         }
        ]
       }
      ]
     },
     {
      "id": "besma",
      "nome": "Besma",
      "etapas": [
       {
        "nivel_minimo": 19,
        "nivel_maximo": 26,
        "onde": "1º Field de Besma",
        "local": "Cataratas de Bethagara"
       },
       {
        "nivel_minimo": 26,
        "nivel_maximo": 32,
        "onde": "3º Field de Besma",
        "local": "Garganta Toretugera",
        "marcos": [
         {
          "tipo": "pet",
          "texto": "1ª evolução do pet"
         }
        ]
       }
      ]
     },
     {
      "id": "altera",
      "nome": "Altera",
      "etapas": [
       {
        "nivel_minimo": 32,
        "nivel_maximo": 36,
        "onde": "3º Field de Altera",
        "local": "Fortaleza no Céu",
        "marcos": [
         {
          "tipo": "classe",
          "texto": "Pegar a 2ª classe só no nível 36, quando for para Peyita"
         }
        ]
       }
      ]
     },
     {
      "id": "peyita",
      "nome": "Peyita",
      "etapas": [
       {
        "nivel_minimo": 36,
        "nivel_maximo": 40,
        "onde": "4º Field de Besma",
        "local": "Entrada do Peregrino"
       },
       {
        "nivel_minimo": 40,
        "nivel_maximo": 42,
        "onde": "1º Field de Peyita",
        "local": "Terreno do Peregrino"
       },
       {
        "nivel_minimo": 42,
        "nivel_maximo": 45,
        "onde": "2º Field de Peyita",
        "local": "Colina do Homem Morto"
       }
      ]
     },
     {
      "id": "velder",
      "nome": "Velder",
      "etapas": [
       {
        "nivel_minimo": 45,
        "nivel_maximo": 47,
        "onde": "1º Field de Velder",
        "local": "Estrada da Prosperidade"
       },
       {
        "nivel_minimo": 47,
        "nivel_maximo": 48,
        "onde": "3º Field de Velder",
        "local": "Estrada da Harmonia"
       },
       {
        "nivel_minimo": 48,
        "nivel_maximo": 52,
        "onde": "4º Field de Velder",
        "local": "Porto de Lurensia",
        "marcos": [
         {
          "tipo": "pet",
          "texto": "2ª evolução do pet"
         }
        ]
       }
      ]
     }
    ]
   },
   {
    "nome": "Fluone",
    "regioes": [
     {
      "id": "hamel",
      "nome": "Hamel",
      "etapas": [
       {
        "nivel_minimo": 52,
        "nivel_maximo": 55,
        "onde": "1º Field de Hamel",
        "local": "Onda de Elime"
       },
       {
        "nivel_minimo": 55,
        "nivel_maximo": 57,
        "onde": "2º Field de Hamel",
        "local": "Cidade Assolada"
       },
       {
        "nivel_minimo": 57,
        "nivel_maximo": 59,
        "onde": "3º Field de Hamel",
        "local": "Canal Circular"
       },
       {
        "nivel_minimo": 59,
        "nivel_maximo": 61,
        "onde": "4º Field de Hamel",
        "local": "Túmulo de Noah"
       }
      ]
     },
     {
      "id": "sander",
      "nome": "Sander",
      "etapas": [
       {
        "nivel_minimo": 61,
        "nivel_maximo": 63,
        "onde": "1º Field de Sander",
        "local": "Templo do Vento"
       },
       {
        "nivel_minimo": 63,
        "nivel_maximo": 66,
        "onde": "2º Field de Sander",
        "local": "Território da Tribo Caluso"
       },
       {
        "nivel_minimo": 66,
        "nivel_maximo": 68,
        "onde": "3º Field de Sander",
        "local": "Cova de Sandtilus"
       },
       {
        "nivel_minimo": 68,
        "nivel_maximo": 72,
        "onde": "4º Field de Sander",
        "local": "Cratera de Behemoth"
       }
      ]
     },
     {
      "id": "ranox",
      "nome": "Ranox",
      "etapas": [
       {
        "nivel_minimo": 72,
        "nivel_maximo": 73,
        "onde": "1º Field de Ranox",
        "local": "Terra Cinzenta"
       },
       {
        "nivel_minimo": 73,
        "nivel_maximo": 76,
        "onde": "2º Field de Ranox",
        "local": "Planície das Fontes",
        "marcos": [
         {
          "tipo": "pet",
          "texto": "3ª evolução do pet"
         }
        ]
       },
       {
        "nivel_minimo": 76,
        "nivel_maximo": 79,
        "onde": "3º Field de Ranox",
        "local": "Beirada do Desfiladeiro Vulcânico"
       },
       {
        "nivel_minimo": 79,
        "nivel_maximo": 80,
        "onde": "4º Field de Ranox",
        "local": "Ruínas Distantes"
       }
      ]
     }
    ]
   }
  ]
 },
 "personagens": [
  {
   "id": "elsword",
   "nome": "Elsword",
   "classes": [
    {
     "primeira": "Cavaleiro Duelista",
     "segunda": "Lorde"
    },
    {
     "primeira": "Cavaleiro Arcano",
     "segunda": "Cavaleiro Rúnico"
    },
    {
     "primeira": "Cavaleiro Artífice",
     "segunda": "Insurgente"
    }
   ]
  },
  {
   "id": "aisha",
   "nome": "Aisha",
   "classes": [
    {
     "primeira": "Maga Elemental",
     "segunda": "Mestra Elemental"
    },
    {
     "primeira": "Maga do Oculto",
     "segunda": "Princesa das Trevas"
    },
    {
     "primeira": "Maga de Combate",
     "segunda": "Feiticeira Dimensional"
    }
   ]
  },
  {
   "id": "rena",
   "nome": "Rena",
   "classes": [
    {
     "primeira": "Arqueira de Combate",
     "segunda": "Dama dos Ventos"
    },
    {
     "primeira": "Arqueira de Elite",
     "segunda": "Mestra Arqueira"
    },
    {
     "primeira": "Arqueira de Caça",
     "segunda": "Guardiã da Noite"
    }
   ]
  },
  {
   "id": "raven",
   "nome": "Raven",
   "classes": [
    {
     "primeira": "Mercenário Espadachim",
     "segunda": "Mestre da Espada"
    },
    {
     "primeira": "Mercenário do Abismo",
     "segunda": "Renegado"
    },
    {
     "primeira": "Mercenário Artilheiro",
     "segunda": "General Bélico"
    }
   ]
  },
  {
   "id": "eve",
   "nome": "Eve",
   "classes": [
    {
     "primeira": "Código Devastação",
     "segunda": "Código Nêmesis"
    },
    {
     "primeira": "Código Arquitetura",
     "segunda": "Código Imperatriz"
    },
    {
     "primeira": "Código Electra",
     "segunda": "Código Serafim"
    }
   ]
  },
  {
   "id": "chung",
   "nome": "Chung",
   "classes": [
    {
     "primeira": "Guardião Defensor",
     "segunda": "Paladino"
    },
    {
     "primeira": "Guardião Atirador",
     "segunda": "Executor"
    },
    {
     "primeira": "Guardião Bélico",
     "segunda": "Comandante"
    }
   ]
  },
  {
   "id": "ara",
   "nome": "Ara",
   "classes": [
    {
     "primeira": "Shien Aprendiz",
     "segunda": "Sakra Devanam"
    },
    {
     "primeira": "Mahra Aprendiz",
     "segunda": "Yama Raja"
    },
    {
     "primeira": "Yokai Aprendiz",
     "segunda": "Asura"
    }
   ]
  },
  {
   "id": "elesis",
   "nome": "Elesis",
   "classes": [
    {
     "primeira": "Cavaleira Duelista",
     "segunda": "Grande Mestra"
    },
    {
     "primeira": "Cavaleira das Chamas",
     "segunda": "Coração Flamejante"
    },
    {
     "primeira": "Cavaleira das Trevas",
     "segunda": "Vingadora Escarlate"
    }
   ]
  },
  {
   "id": "add",
   "nome": "Add",
   "classes": [
    {
     "primeira": "Rastreador Psíquico",
     "segunda": "Psyker"
    },
    {
     "primeira": "Rastreador Arquiteto",
     "segunda": "Regente"
    },
    {
     "primeira": "Rastreador Temporal",
     "segunda": "Esper Diabólico"
    }
   ]
  },
  {
   "id": "lu_ciel",
   "nome": "Lu/Ciel",
   "classes": [
    {
     "primeira": "Quiliarca",
     "segunda": "Lorde das Trevas"
    },
    {
     "primeira": "Guarda Real",
     "segunda": "Aristocrata"
    },
    {
     "primeira": "Diabla",
     "segunda": "Profano"
    }
   ]
  }
 ],
 "svgPecas": {
  "bota": "<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 24 24\"><g fill=\"#FFFFFF\"><rect x=\"5.6\" y=\"1.6\" width=\"9.8\" height=\"2.4\" rx=\"0.6\"/><path d=\"M6.3 4.8H14.7V12.2L19.9 14.7C21.3 15.4 22.1 16.6 22.1 18.1V19.2H6.3Z\"/><rect x=\"5.6\" y=\"20\" width=\"16.8\" height=\"2.2\" rx=\"0.6\"/></g></svg>",
  "calca": "<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 24 24\"><path fill=\"#FFFFFF\" d=\"M5.6 1.8H18.4V4.2H5.6Z\"/><path fill=\"#FFFFFF\" d=\"M5.6 5H18.4L20.4 21.8H14.6L12 9.8L9.4 21.8H3.6Z\"/></svg>",
  "camisa": "<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 24 24\"><path fill=\"#FFFFFF\" d=\"M8 2.8C8.9 4.7 10.3 5.6 12 5.6S15.1 4.7 16 2.8L21.2 4.9L23.3 9.6L19.6 11.5L18.1 10.3V21.2H5.9V10.3L4.4 11.5L0.7 9.6L2.8 4.9Z\"/></svg>",
  "colar": "<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 24 24\"><path d=\"M4 2.5C4 9.8 7.5 13.6 12 14.4C16.5 13.6 20 9.8 20 2.5\" fill=\"none\" stroke=\"#FFFFFF\" stroke-width=\"1.8\" stroke-linecap=\"round\"/><path fill=\"#FFFFFF\" d=\"M8.8 16.8L10.6 14.6H13.4L15.2 16.8L12 21.8Z\"/></svg>",
  "escudo": "<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 24 24\"><path fill=\"#FFFFFF\" d=\"M12 1.8L20.2 5V11C20.2 16.4 16.7 20.6 12 22.2C7.3 20.6 3.8 16.4 3.8 11V5Z\"/></svg>",
  "espada": "<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 24 24\"><g fill=\"#FFFFFF\" transform=\"rotate(45 12 12)\"><path d=\"M12 0.8L14.1 3.6V15H9.9V3.6Z\"/><rect x=\"6.4\" y=\"15.6\" width=\"11.2\" height=\"2.1\" rx=\"0.9\"/><rect x=\"11\" y=\"18.2\" width=\"2\" height=\"3.6\" rx=\"0.4\"/><circle cx=\"12\" cy=\"23\" r=\"1.3\"/></g></svg>",
  "luvas": "<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 24 24\"><g fill=\"#FFFFFF\"><rect x=\"7.3\" y=\"5\" width=\"2.3\" height=\"9\" rx=\"1.15\"/><rect x=\"10.1\" y=\"3\" width=\"2.3\" height=\"10\" rx=\"1.15\"/><rect x=\"12.9\" y=\"4\" width=\"2.3\" height=\"10\" rx=\"1.15\"/><rect x=\"15.7\" y=\"6.4\" width=\"2.1\" height=\"8\" rx=\"1.05\"/><path d=\"M7.3 10.5H17.8V16C17.8 17.3 16.9 18.2 15.6 18.2H9.5C8.2 18.2 7.3 17.3 7.3 16Z\"/><path d=\"M7.6 12.2L4.5 9.1C3.9 8.5 3.1 8.5 2.6 9.1C2.2 9.6 2.2 10.3 2.7 10.8L7.6 16.4Z\"/><rect x=\"6.8\" y=\"19\" width=\"11.4\" height=\"3.4\" rx=\"0.8\"/></g></svg>"
 },
 "svgEmblema": "<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 512 512\">\n  <defs>\n    <linearGradient id=\"escudo\" x1=\"0\" y1=\"0\" x2=\"0\" y2=\"1\">\n      <stop offset=\"0\" stop-color=\"#4B3BA0\"/>\n      <stop offset=\"1\" stop-color=\"#1B1646\"/>\n    </linearGradient>\n    <linearGradient id=\"ouro\" x1=\"0\" y1=\"0\" x2=\"0\" y2=\"1\">\n      <stop offset=\"0\" stop-color=\"#FFE7A8\"/>\n      <stop offset=\"0.5\" stop-color=\"#E6B450\"/>\n      <stop offset=\"1\" stop-color=\"#B07A26\"/>\n    </linearGradient>\n    <linearGradient id=\"lamina\" x1=\"0\" y1=\"0\" x2=\"1\" y2=\"0\">\n      <stop offset=\"0\" stop-color=\"#FFFFFF\"/>\n      <stop offset=\"0.5\" stop-color=\"#DCE3F2\"/>\n      <stop offset=\"0.51\" stop-color=\"#A9B4D0\"/>\n      <stop offset=\"1\" stop-color=\"#7F8AAE\"/>\n    </linearGradient>\n    <linearGradient id=\"cristal\" x1=\"0\" y1=\"0\" x2=\"1\" y2=\"1\">\n      <stop offset=\"0\" stop-color=\"#C9FBFF\"/>\n      <stop offset=\"0.45\" stop-color=\"#5FD3FF\"/>\n      <stop offset=\"1\" stop-color=\"#6B3CFF\"/>\n    </linearGradient>\n    <radialGradient id=\"brilho\" cx=\"0.5\" cy=\"0.5\" r=\"0.5\">\n      <stop offset=\"0\" stop-color=\"#7FE9FF\" stop-opacity=\"0.75\"/>\n      <stop offset=\"1\" stop-color=\"#7FE9FF\" stop-opacity=\"0\"/>\n    </radialGradient>\n  </defs>\n\n  <!-- escudo -->\n  <path d=\"M132 150 Q256 112 380 150 L380 268 C380 352 324 414 256 452 C188 414 132 352 132 268 Z\"\n        fill=\"url(#escudo)\" stroke=\"url(#ouro)\" stroke-width=\"16\" stroke-linejoin=\"round\"/>\n  <path d=\"M156 168 Q256 138 356 168 L356 268 C356 338 310 392 256 424 C202 392 156 338 156 268 Z\"\n        fill=\"none\" stroke=\"#E6B450\" stroke-opacity=\"0.35\" stroke-width=\"3\"/>\n\n  <!-- lâmina -->\n  <path d=\"M256 28 L280 72 L280 326 L232 326 L232 72 Z\" fill=\"url(#lamina)\" stroke=\"#3A3F63\" stroke-width=\"4\" stroke-linejoin=\"round\"/>\n  <path d=\"M256 80 L256 312\" stroke=\"#6E7AA3\" stroke-width=\"5\" stroke-linecap=\"round\" stroke-opacity=\"0.7\"/>\n\n  <!-- guarda, empunhadura e pomo -->\n  <path d=\"M168 322 Q256 300 344 322 Q356 326 352 338 Q344 350 330 348 Q256 334 182 348 Q168 350 160 338 Q156 326 168 322 Z\"\n        fill=\"url(#ouro)\" stroke=\"#6E4A14\" stroke-width=\"4\"/>\n  <rect x=\"243\" y=\"346\" width=\"26\" height=\"74\" rx=\"6\" fill=\"#4A2E14\" stroke=\"#6E4A14\" stroke-width=\"3\"/>\n  <path d=\"M243 366 H269 M243 386 H269 M243 406 H269\" stroke=\"#E6B450\" stroke-width=\"4\"/>\n  <circle cx=\"256\" cy=\"434\" r=\"18\" fill=\"url(#ouro)\" stroke=\"#6E4A14\" stroke-width=\"4\"/>\n\n  <!-- cristal -->\n  <circle cx=\"256\" cy=\"336\" r=\"58\" fill=\"url(#brilho)\"/>\n  <path d=\"M256 296 L286 336 L256 378 L226 336 Z\" fill=\"url(#cristal)\" stroke=\"#FFFFFF\" stroke-opacity=\"0.85\" stroke-width=\"4\" stroke-linejoin=\"round\"/>\n  <path d=\"M226 336 H286 M256 296 L246 336 L256 378 M256 296 L266 336 L256 378\" stroke=\"#FFFFFF\" stroke-opacity=\"0.45\" stroke-width=\"2.5\" fill=\"none\"/>\n\n  <!-- brilhos -->\n  <path d=\"M318 78 L323 92 L337 97 L323 102 L318 116 L313 102 L299 97 L313 92 Z\" fill=\"#FFE7A8\"/>\n  <path d=\"M182 92 L185 101 L194 104 L185 107 L182 116 L179 107 L170 104 L179 101 Z\" fill=\"#FFE7A8\" fill-opacity=\"0.8\"/>\n</svg>"
};
