# Pesquisa dos bosses (versão 2015)

Base do `assets/conteudo/bosses.json`, montada em 12/12/2026 com pesquisa na web. O servidor roda a versão 2015 do jogo, então a lista segue as dungeons de antes da reformulação de 2021.

## Como os dados foram obtidos

- O Elwiki (elwiki.net), a principal fonte, bloqueia leitura automática. Os dados dele vieram dos resumos que o buscador faz das páginas, sem leitura direta. Vale abrir as páginas no navegador para conferir.
- Fontes lidas por inteiro: CoboDex (cobodex.eu, só dados atuais), guias de fã de 2014 (codetsundereseraph.tumblr.com), Tentonhammer (2013), MMOHuts, Siliconera e um blog BR de 2014 (mmolordes.blogspot.com).
- Os nomes PT-BR vêm da tabela "Alternative Names" do Elwiki (linha "Brazil"). Nenhum foi confirmado por uma segunda fonte. Onde não havia nome PT-BR, ficou o nome em inglês.
- As mecânicas foram reescritas com palavras próprias, a partir das fontes.
- Nenhum nível foi preenchido: os números encontrados são de épocas diferentes e nenhum é garantidamente o de 2015.

## Pendências pedidas pelo usuário

- **Eltrion** (raid de campo): cadastrado em 12/12/2026 a partir do texto da página do Elsword Wiki (Fandom) que o usuário colou. A página não diz em qual campo o portão da raid abre.
- **Drabaki** (raid Fahrmann's Peak): cadastrado em 12/12/2026 a partir do texto da página do Elwiki que o usuário colou (https://elwiki.net/w/Fahrmann%27s_Peak).

## Anotado para Itens e Sets

- **Arma Warden of Darkness [Unique]** (raid do Drabaki, vem no Drabaki's Jewel): versões Lv70, Lv75 e Lv80, sempre +9 e intransferível. Efeitos fixos: Crítico +5%, Dano Adicional +3%, Resistência a Trevas +60, mais 2 efeitos não identificados. Status base por classe não estavam na página.
- **Arma Iron Guardian** (raid do Eltrion, vem do ticket Guardian of Gate of Time, trocado com a NPC Glave): Great Sword, Staff, Bow, Blade, Drones, Cannon, Spear, Claymore e Dynamo. A lista da página não tem arma de Lu/Ciel. Status não estavam na página.
- **Wedges** (feitas com a NPC Glave, uso único por equipamento, sem volta): Ancient Iron Wedge dá +1 soquete na arma; Ancient Guardian Wedge dá +1 soquete na armadura. Receitas da página: 100 Ancient Iron Stone + 100 Magic Ice Powder + 200 Alchemy Essence, e 40 Ancient Iron Stone + 50 Magic Ice Powder + 100 Alchemy Essence. A página dá o nome de Ancient Iron Wedge às duas receitas; a segunda deve ser a Guardian, com Ancient Guardian Stone. A confirmar.
- Os materiais têm nomes diferentes nas duas páginas: "Ancient Iron Stone / Ancient Guardian Stone" (Eltrion) e "Ancient Steel Gem / Ancient Guardian Gem" (Drabaki). Conferir o nome no servidor.

## Para conferir no servidor

### Faltou pesquisar
- **3-5 Richie Mine** e **3-6 Cargo Airship** (Bethma): a cota de buscas acabou antes. Nenhum boss delas está no JSON.
- **Sub-bosses sem nome confirmado:** comandante do 4-1 Corvo Negro; mid-boss do 8-1 Sander Árida (fixo ou sorteado entre três); Battle Chiefs do 8-4 Vila da Tribo Caluso; mid-boss sorteado do 8-5 Sandtilus (Incoolord, Anu ou Erilot); mid-boss do 9-3 e do 9-5.
- **Bosses sem mecânicas** (25 no total). Entre eles: Shadow Master, Taranvash, Giant Waldo, Karu, Karis, todos os de Ranox, Scorpion King, Stealthy Morfos, Invincible Vardon, Giant Linker e Assaulter Crash.

### Dúvidas de versão
- **Ranox:** não confirmei quais dungeons de 9-1 a 9-6 já existiam em 2015. A 9-6 Grand Cavern: Chasm of the Divided Land é a mais duvidosa.
- **8-X The Rage of Behemoth:** saiu em outubro de 2015 (servidor americano). Pode não existir no servidor.
- **Secreta de Ranox (Grand Cavern: The Source of Demonic Energy):** é de 2016 e ficou fora do JSON.
- **2-5 Castelo de Wally:** não se sabe se Wally's Guardian e Vergnert aparecem juntos como sub-bosses nesta versão.
- **5-6 Altar da Devoção:** uma fonte trata o Berthe como sub-boss; o Wise Dutor pode ter entrado depois de 2015.
- **7-4 Coração do Aqueduto Ancestral:** uma fonte diz que a Fallen Chloe foi removida como sub-boss.
- **7-7 Salões da Água:** o Victor aparece como sub-boss no Elwiki; a versão atual tem quatro sub-bosses possíveis.
- **3-3 Bethma Lake (Night):** o arremesso de espada do Shadow Warrior é dedução, não está confirmado.

### Nomes a conferir
- Regiões: usei Bethma e Feita (nomes internacionais). Os prints do jogo (pasta `imagens_consultas_sets/`) mostram "Ferreiro da Vila de Besma", então o servidor chama a região de **Besma**. Falta decidir se o JSON passa a usar Besma. Ranox é o nome BR de Lanox.
- "Planícies do Regresso" e "Coração da Cidadela" soam estranhos para PT-BR.
- "Reshiam Submersa" (7-2) veio de vídeos BR; o Elwiki tem um nome trocado nessa linha.
- "Aqueduto Ancestral" (7-3): o Elwiki escreve "Acestral", provável erro de digitação.
- "Templo das Provações" (7-X) só foi confirmado pelo blog BR.

## Fontes principais

- Elwiki, páginas por região e por dungeon: `https://elwiki.net/w/<Nome_da_Dungeon>` (ex.: https://elwiki.net/w/Wally's_Castle). Páginas "(Old)" e tabelas de mudanças mostram as versões antigas.
- Elwiki, dungeons secretas: https://elwiki.net/w/Secret_Dungeon
- Reorganização das secretas de 2013: https://elwiki.net/w/The_Evolution/3_-_Secret_Dungeon_Reorganization
- CoboDex (listas de bosses atuais): https://cobodex.eu
- Guias de 2014 (Magmanta, Avalanche, Ran, Garpai Rock, Trockta, Plant Overlords): https://codetsundereseraph.tumblr.com
- Guia antigo da Steam com a era clássica (não abriu na pesquisa automática): https://steamcommunity.com/sharedfiles/filedetails/?id=166196511
- Lançamento do Elsword no Brasil (julho de 2013): techtudo.com.br
- Secretas no Brasil (agosto de 2014): http://mmolordes.blogspot.com/2014/08/elsword-renovacao-e-novos-calaboucos.html
