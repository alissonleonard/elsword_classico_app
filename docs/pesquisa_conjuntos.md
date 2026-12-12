# Pesquisa dos sets

Base do `assets/conteudo/conjuntos.json`. Os dados foram transcritos de prints do jogo, feitos no próprio servidor, que o usuário colocou em `imagens_consultas_sets/` (uma subpasta por set). Os status são os do item **+0**.

## Sets cadastrados

### Dungeons secretas

| Set | Pasta | Região | Onde é feito | Acessório |
|---|---|---|---|---|
| Grendizado Mecânico MK-4 | `ELDER - MK4/` | Elder | Forja da Vila de Elder | Visor (rosto, meio) |
| Grendizado Dracônico | `Besma- Draconico/` | Bethma | Ferreiro da Vila de Besma | Braçadeira (braço) |
| Grendizado Alterasia Tipo-R | `Altera- Alterasia TIPO-R/` | Altera | Ferreiro da Vila de Altera | Espora (peça de baixo) |
| Grendizado do Guilito Berserker | `Velder- Guilito Berserker/` | Velder | Forja dos Subúrbios | Lentes (rosto, meio) |
| Grendizado da Realeza Ancestral | `Hamel- Realeza Ancestral/` | Hamel | Ferreiro da Capital de Hamel | Asas (peça de baixo) |

Todos são da categoria "secreta", feitos transferindo as propriedades de uma peça Secret de nível 70. Item nível 98, exigem nível 80 e não podem ser trocados. No arquivo, ficam na ordem das regiões.

### Henir

| Set | Pasta | Onde é feito | Peças |
|---|---|---|---|
| 4ª Dimensão | `Henir -4 Dimensão/` | Lista de criação do Administrador de Tempo e Espaço de Henir | 4 de armadura e a arma, sem acessório |

Item nível 100, exige nível 80 e não pode ser trocado. Tem bônus de 2, 3, 4 e 5 peças. Fica sem `regiao` no JSON, porque o cabeçalho "Henir" da lista já diz de onde é. Os status são um pouco maiores que os dos Grendizados: cerca de 5% no ataque e na defesa e até 29% no HP.

## O que os prints mostraram

- **As peças de armadura e a arma têm os mesmos status base nos cinco sets.** O que muda de um set para outro é o acessório e o bônus de 2 e de 5 peças. O bônus de 4 peças (+2% nos quatro poderes) também é igual em todos.
- **Arma:** cada set tem print só da Lâmina (Raven). O JSON guarda uma peça "Arma" com esses status e lista o nome da arma de cada classe em `variantes`. A suposição é que todas as classes têm os mesmos status.
- **HP da arma:** é **+2313** nos prints nítidos de MK-4, Alterasia, Guilito e Realeza. O "+2913" lido no print tremido do Dracônico foi corrigido para 2313 por essa comparação.
- **Bônus de set:** os textos foram resumidos sem mudar números.

## Para conferir no servidor

- **Dracônico, bônus de 5 peças:** o tooltip lista "Chance de Crítico 100% por 7 s" e também "Chance de Crítico 20% por 7 s", os dois no modo Despertar. Foram transcritos como aparecem.
- **Região do Dracônico:** o JSON usa "Bethma", como o `bosses.json`, mas o jogo escreve "Besma" (Vila de Besma).
- **Henir, 1ª a 3ª Dimensão:** a lista de criação também mostra os sets da 1ª, 2ª e 3ª Dimensão. Faltam os prints deles.
- **4ª Dimensão, bônus de 3 peças:** o jogo diz "o MP aumentará em 10%" ao atacar ou ser atacado. Não está claro se é o ganho de MP que sobe 10% ou se são 10% do MP. Foi transcrito como aparece.
- **Raids:** ainda não há prints de sets dessa categoria.
