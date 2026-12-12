# Boas Práticas de Layout em Flutter (Very Good Ventures)

> **Fonte:** <https://engineering.verygood.ventures/development/ui/layouts/>
>
> Este documento é uma tradução fiel do guia de layout da Very Good Ventures, adaptado ao vocabulário do projeto. Use-o como referência ao construir novas telas, revisar widgets de UI ou diagnosticar overflows. Os exemplos iterativos da fonte original foram omitidos — aqui ficam apenas as regras, definições e observações.

## Por que tamanhos indefinidos

> "Em um mundo ideal, todo telefone teria o mesmo tamanho físico e resolução... Infelizmente, existem inúmeros tamanhos de tela para todos os tipos de dispositivos, então nosso código precisa usar o espaço de forma inteligente para que os designs fiquem consistentes em múltiplos dispositivos."

Por isso o Flutter não trabalha com pixels fixos: ele compõe layouts a partir de **constraints** (restrições) que descem na árvore de widgets. Entender como essas restrições se propagam é o que separa um layout responsivo de um que quebra na primeira tela menor.

## Rows e Columns

`Row` e `Column` são descritos como "os blocos de construção de todos os layouts":

- **Row** organiza widgets horizontalmente.
- **Column** organiza widgets verticalmente.

Toda a discussão a seguir gira em torno de como esses dois widgets distribuem espaço para os filhos.

## A Regra de Ouro

> **Constraints go down. Sizes go up. Parent sets position.**
>
> *(Restrições descem. Tamanhos sobem. O pai define a posição.)*

Esses três princípios governam todo o comportamento de layout:

1. **Constraints descem (Constraints Go Down):** restrições definidas pelo pai são impostas aos filhos. Filhos **não podem** se expandir além do espaço fornecido pelo pai.
2. **Tamanhos sobem (Sizes Go Up):** "Filhos definem seus tamanhos dentro dos pais, mas não podem sobrescrever quaisquer restrições fornecidas pelo pai."
3. **O pai define a posição (Parent Sets Position):** filhos não determinam sua posição absoluta — quem controla isso é o pai, através de propriedades de alinhamento.

## Propriedades principais de Row/Column

### `MainAxisSize`

Determina se o `Row`/`Column` preenche o espaço disponível.

- **`MainAxisSize.max`** (padrão): tão grande quanto possível dentro das restrições.
- **`MainAxisSize.min`**: encolhe o container para caber apenas seus filhos.

### `MainAxisAlignment`

Controla o posicionamento dos filhos ao longo do eixo principal **quando há espaço sobrando**. Opções: `start`, `end`, `center`, `spaceAround`, `spaceBetween`, `spaceEvenly`.

> ⚠️ **Não tem efeito se não houver espaço extra disponível.** Se os filhos já preenchem o eixo principal, mudar o `MainAxisAlignment` não muda nada visualmente.

### `CrossAxisAlignment`

Organiza os widgets ao longo do eixo alternado. Por padrão, o container assume o tamanho do **maior filho** nesse eixo.

- `start`, `center`, `end`: apenas ajustam a posição do widget.
- `stretch`: redimensiona os widgets para preencher o espaço disponível no eixo cruzado.

## Widgets de tamanho flexível

### `Expanded`

> "Faz com que seu widget filho se expanda para preencher todo o espaço disponível no eixo principal de seu widget pai."

### `Spacer`

> "Cria um espaço vazio que preenche todo o espaço disponível no eixo principal de seu widget pai."

### `Flexible`

> "Uma versão mais flexível do widget Expanded que permite escolher se quer preencher o espaço expansível (ou não)."

Aceita `FlexFit.loose` ou `FlexFit.tight` para controlar esse comportamento.

### Fator `flex`

`Expanded`, `Spacer` e `Flexible` aceitam um parâmetro `flex` que define o tamanho **relativo** entre eles. O padrão é `1.0`.

> "Se dois widgets têm `flex` 1, eles têm o mesmo tamanho. Se um tem `flex` 4, ele será 4 vezes maior que o outro."

### ⚠️ Observação importante sobre `Expanded` / `Spacer`

> **"Usar `Expanded` e `Spacer` vai sobrescrever `MainAxisAlignment` e `MainAxisSize`, já que o espaço extra será consumido pelos widgets expandidos."**

Ou seja: assim que você adiciona um `Expanded` num `Row`/`Column`, configurar `MainAxisAlignment` ou `MainAxisSize` ali deixa de fazer sentido — o espaço já foi todo consumido.

## Soluções de quebra de linha e rolagem

### `Wrap`

Funciona como `Row`/`Column` (dependendo da `direction`), mas quebra os filhos para a próxima linha/coluna ao atingir o limite. Oferece as propriedades `alignment`, `crossAxisAlignment`, `runAlignment` e `runSpacing`.

### `ListView`

Cria uma lista rolável na `scrollDirection` especificada.

> 📝 **Atenção:** "o `ListView` vai se expandir tanto na largura quanto na altura, independentemente da `scrollDirection` especificada."

O parâmetro `shrinkWrap`, quando `true`, limita o `ListView` ao tamanho dos filhos no eixo primário — **mas não tem efeito se os filhos excedem o espaço disponível.**

### `SingleChildScrollView`

Envolve um único widget para torná-lo rolável.

> "Ideal para tornar outros tipos de widgets (além de `Row` e `Column`) roláveis. Quando se quer renderizar uma lista de filhos, no entanto, geralmente é mais performático usar um `ListView`."

## ⚠️ Aviso crítico sobre combinações de widgets

> **"Tenha cuidado ao usar widgets que tentam preencher todo o espaço disponível, como `Expanded`, `Spacer` etc., dentro de um `Wrap` ou `ListView`. Como `Wrap` e `ListView` não restringem os tamanhos de seus filhos (sem configuração adicional), você pode acabar com tamanhos não-limitados (unbounded) e erros de overflow."**

Esse é provavelmente o erro de layout mais comum em Flutter. A causa raiz quase sempre é a mesma: um widget que quer "preencher o espaço" colocado dentro de outro que **não tem espaço definido** para oferecer.

## Diretrizes de aninhamento

### ✅ Faça (Do's)

- **Aninhe rows e columns livremente** — eles são baratos.
- **Avalie o `mainAxisSize`** (`min` ou `max`) em todos os rows/columns.
- **Use `shrinkWrap: true`** ao aninhar `ListView`s.
- **Use o widget inspector** para visualizar limites e hierarquia.
- **Antecipe overflows** em dispositivos menores — teste em telas pequenas antes de fechar a feature.

### ❌ Não faça (Don'ts)

- **Não coloque `Expanded` dentro de `Wrap`, `ListView` ou `SingleChildScrollView`** (mesmo aninhado), a menos que o container intermediário tenha tamanho fixo.
- **Não use `SingleChildScrollView` quando um `ListView` comum resolveria** — questão de performance, especialmente para listas longas.

## Checklist rápido de revisão

Antes de aprovar um PR de UI, vale checar:

- [ ] Cada `Row`/`Column` da tela tem o `mainAxisSize` apropriado?
- [ ] Há algum `Expanded`/`Spacer` dentro de `Wrap`/`ListView`/`SingleChildScrollView` sem container intermediário de tamanho fixo?
- [ ] `MainAxisAlignment` está sendo configurado num eixo onde não sobra espaço (efeito nulo)?
- [ ] Listas longas estão em `ListView` (e não em `SingleChildScrollView` + `Column`)?
- [ ] A tela foi testada num dispositivo pequeno (ex.: 360×640) sem overflow?
