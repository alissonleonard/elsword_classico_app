# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Visão Geral do Projeto

Elsword Clássico é um app Flutter de guia para a comunidade do servidor privado Elsword Clássico: bosses, itens e sets, o que cada status faz e guias de up. É de uso privado, sem fins comerciais.

- Flutter SDK: `^3.5.0` (desenvolvido no Flutter 3.24).
- Somente Android, offline, locale fixado em `pt-BR`, modo retrato.
- A estrutura segue o `nit_eletronico_new` (`C:\Aplicativos\nit_eletronico_new`). Na dúvida sobre um padrão, veja como o NIT faz.

## Comandos Comuns

```bash
# Instalar dependências
flutter pub get

# Gerar código dos models (json_serializable). Os .g.dart não são versionados.
dart run build_runner build --delete-conflicting-outputs

# Rodar o app
flutter run

# Análise estática
flutter analyze

# Testes
flutter test                                   # todos
flutter test test/conteudo/                    # só a validação dos JSON de conteúdo
flutter test test/data/repository/boss_repository_test.dart   # arquivo único

# Relatório de cobertura (Windows + WSL) — roda testes, filtra view/, gera HTML e abre
./gerar_cobertura.bat

# Build de release
flutter build apk --release

# Site estático: atualizar os dados depois de mexer em assets/
dart run tool/gerar_site.dart
```

## Arquitetura

Três camadas, como no NIT (ver <https://bloclibrary.dev/architecture/> e [.claude/ai_docs/arquitetura.md](.claude/ai_docs/arquitetura.md)): **Presentation**, **Business Logic** e **Data** (Repository + Data Provider). Fluxo: **View → Cubit → Repository → Data Provider**.

- Cada camada só conhece a camada imediatamente inferior.
- A View só conversa com o Cubit; é burra (sem `initState` com lógica, sem regra de negócio).
- O Cubit só conversa com Repositories, recebidos pelo construtor; não depende do SDK do Flutter nem de outros cubits. Estados com `Equatable`.
- Só o Repository conhece Data Providers e traduz os dados crus em models. Um Repository não depende de outro nem importa pacotes do Flutter.
- Data Providers entregam dados crus de uma única fonte e não têm regra de negócio.

### Pastas

- **[lib/features/abertura/](lib/features/abertura/)** — vinheta de abertura, a rota `/`. É um único `TweenAnimationBuilder` de 0 a 1: `CenaAbertura` e o `AberturaPainter` usam trechos dele (`faseAbertura`) para cada efeito. No fim, ou num toque, troca para a tela inicial (`/inicio`) com fade. Não tem cubit: é só apresentação.
- **[lib/features/](lib/features/)** — uma pasta por domínio, com `view/` e `cubit/`. A `tela_inicial` (rota `/inicio`) é estática (sem cubit): os cards vêm da lista `opcoesTelaInicial` em [opcao_tela_inicial.dart](lib/features/tela_inicial/view/opcao_tela_inicial.dart). Opção com `rota` nula mostra o selo "Em breve"; ao criar a tela de uma opção, preencha a `rota` e registre-a em [lib/routes.dart](lib/routes.dart).
- **[lib/features/bosses/cubit/](lib/features/bosses/cubit/)** — `BossesCubit.carregarBosses()` busca no `BossRepository`, agrupa em `RegiaoBosses` → `DungeonBosses` (ordem do arquivo; secretas no fim da região; sub-bosses antes do final) e traduz as exceptions de conteúdo em `mensagemErro`. Telas em `view/`: `BossesPage` (rota `/bosses`, cria o cubit e carrega; uma aba por região) e `BossDetalhePage` (sem cubit, aberta com `BossDetalhePage.route(boss)`).
- **[lib/features/aprimoramento/utilities/calculadora_aprimoramento.dart](lib/features/aprimoramento/utilities/calculadora_aprimoramento.dart)** — regra de aprimoramento do servidor (ver `regra_calculo_aprimoramento.txt` na raiz): `piso(base × multiplicador)` de +0 a +12. O arquivo fala só do ataque, mas o usuário definiu que a mesma tabela vale para os cinco status da peça (ataque físico e mágico, defesa física e mágica, HP); a conta usa `StatusItem.mapear`. Os multiplicadores ficam em porcentagem inteira e a conta é feita só com inteiros: com double, `100 * 1.16` dá 115.999… e o piso erra. O `AprimoramentoCubit` recebe a peça, calcula todos os níveis uma vez e guarda o nível escolhido (`aumentarNivel`, `diminuirNivel`, `selecionarNivel`). A tela `AprimoramentoPage` abre com `AprimoramentoPage.route(peca)`, pelo card da peça no detalhe do set. O simulador mostra só os status que a peça tem no +0 (`StatusItem.atributosPresentes`); os nomes de cada atributo ficam na extension `AtributoItemVisual` em `shared_view`.
- **[lib/features/conjuntos/](lib/features/conjuntos/)** — Itens e Sets. `ConjuntosCubit.carregarConjuntos()` busca no `ConjuntoRepository` e agrupa em `GrupoConjuntos` por categoria (ordem do enum; categorias vazias ficam de fora). Telas: `ConjuntosPage` (rota `/conjuntos`) e `ConjuntoDetalhePage` (sem cubit, aberta com `ConjuntoDetalhePage.route(conjunto)`). Textos, ícone e cor de cada categoria ficam na extension `CategoriaConjuntoVisual`.
- **[lib/features/guia_up/](lib/features/guia_up/)** — Guia de Up em forma de mapa (rota `/guia-up`). O `GuiaUpCubit` carrega o guia e guarda o nível escolhido e o tamanho de grupo; a etapa de cada nível vem de `GuiaUp.indicePassoDoNivel` (as faixas se encostam, então no nível 12 de "9~12" e "12~13" já vale a seguinte). O mapa é desenhado em `view/mapa/`: `LayoutMapaGuia` calcula onde fica cada faixa, cidade e etapa e o caminho entre elas, e os `CustomPainter` de `pintores_mapa_guia.dart` pintam o fundo e a trilha dourada. As animações são todas implícitas (`TweenAnimationBuilder`, `AnimatedScale`, `AnimatedSwitcher`), sem `StatefulWidget`. Cada etapa tem um `BlocListener` que rola o mapa até ela (`Scrollable.ensureVisible`) quando ela vira a atual. Cor e ícone de cada cidade ficam em `guia_up_visual.dart`, pelo `id` da região.
- **[lib/features/perfil_personagem/](lib/features/perfil_personagem/)** — "Meu Personagem" (rota `/perfis`), o antigo card "Status" da tela inicial. O jogador manda o print do painel de status do jogo, o app lê os números no aparelho (ML Kit, sem internet), monta um perfil e deixa simular trocas de peças e combinações de sets. Vários perfis, cada um com nick, personagem, classe e foto. Personagem e classe são escolhidos em listas (`personagens.json`); o perfil guarda o nome do personagem e o da 2ª classe, e os perfis salvos antes das listas ficam com `personagem` vazio até serem editados. Só entram peças do catálogo (`conjuntos.json`); os extras de cada peça (efeito adicional, soquetes) são digitados pelo jogador, se quiser. A conta do simulador é por diferença: total do print − peças vestidas + peças simuladas.
  - Telas: `PerfisPage` (lista; o toque no card abre o simulador), `EdicaoPerfilPage.route(perfil: ...)` (cria ou edita; fecha devolvendo o perfil salvo e pede confirmação antes de sair com alterações, via `EdicaoPerfilState.alterado`), `SimuladorBuildPage.route(perfil)` (abas Peças, Status e Bônus de set) e `EscolhaPecaPage.route(...)` (sem cubit, devolve a `PecaCatalogo` tocada). Nomes dos 21 atributos e o formato dos números ficam em `view/atributo_personagem_visual.dart`. Antes de abrir seletor, folha ou câmera a partir do formulário, tire o foco do campo (`FocusManager.instance.primaryFocus?.unfocus()`): na volta, o Flutter devolve o foco e rola a tela até o campo.
  - Cubits: `PerfisCubit` (lista e exclusão), `EdicaoPerfilCubit` (formulário, leitura do print, peças vestidas no print) e `SimuladorBuildCubit` (simulação). Em `utilities/`, `CatalogoPecas` organiza as peças dos sets por encaixe (o texto de `tipo`) e `CalculadoraBuild` soma peças no nível de aprimoramento, extras e bônus de set de valor fixo. Bônus em % e efeitos com chance não entram na soma (aparecem como "não somado"); o teste de `conjuntos.json` falha se surgir um efeito "Atributo +N" que o `EfeitoBonus` não sabe somar.
  - Camada de dados:
    - `PerfilRepository` ([lib/data/repository/perfil_repository.dart](lib/data/repository/perfil_repository.dart)) lista, salva e apaga perfis (perfil com `id` vazio é novo e ganha id), escolhe imagens (o print vem no tamanho original e a foto do perfil vem reduzida) e lê o print (`lerStatus`). A foto só é copiada para a pasta do app ao salvar, e a foto substituída é apagada depois da gravação.
    - [InterpretadorPainelStatus](lib/data/repository/interpretador_painel_status.dart) transforma as palavras lidas em `StatusPersonagem`. O painel (exemplo em [imagem_status/imagem1.png](imagem_status/imagem1.png), aba "Dungeon Stat.") tem rótulos em inglês numa grade "rótulo número" e, embaixo, uma linha de seis resistências só com ícones (fogo, água, natureza, vento, luz e trevas). As palavras são agrupadas em linhas pela altura, e cada número fica com o rótulo à esquerda (aceita cerca de 30% de letras trocadas e O→0, l→1). Número sem rótulo reconhecido (o "H P" espaçado não é lido) fica com o lugar dele na grade, calibrado pelos vizinhos. O que não for reconhecido fica fora do resultado (`StatusPersonagem.atributosFaltando`), para o jogador completar na tela de revisão. Mesmo assim, o ML Kit erra dígitos da fonte do jogo (no print de exemplo, 16000 vira 6000 e o "0%" some); ampliar a imagem antes da leitura foi testado e não melhora, só troca os erros de lugar.
    - Models em [lib/models/perfil_personagem.dart](lib/models/perfil_personagem.dart): `AtributoPersonagem` (os 21 números do painel, na ordem dele), `StatusPersonagem`, `PecaEquipada` e `PerfilPersonagem`. São os únicos models com `toJson` (`createToJson: true` na anotação), porque são gravados no aparelho.
- **[lib/shared_view/](lib/shared_view/)** — widgets reutilizáveis entre features (ex.: `Selo`, `TituloSecao`, `IconePeca`). O `marca_app.dart` tem a marca do app (`EmblemaApp`, `TituloMarca`, `SubtituloMarca`), usada na vinheta e no cabeçalho da tela inicial. O `IconePeca` desenha o tipo da peça (`PecaConjunto.tipoPeca`, deduzido do texto de `tipo`) com os SVGs de `assets/icones/pecas/`, via `flutter_svg`. Asset ou pacote novo só aparece no app depois de parar e rodar de novo: o hot reload não pega.
- **[lib/themes/](lib/themes/)** — tema escuro (`defaultTheme`), cores em `ThemeColor` e tokens `AppSpacing`, `AppRadius`, `AppIconSize` (mesmos nomes do NIT). Use os tokens em vez de números soltos nas telas. O tema alinha as abas no início (`tabAlignment: start`), o que só vale para `TabBar` rolável: aba fixa precisa de `tabAlignment: TabAlignment.fill`, senão a tela quebra. Composição de tela é sempre com classes de Widget, nunca função que retorna Widget.
- **[lib/data/data_providers/](lib/data/data_providers/)**:
  - Leitura dos JSON de conteúdo em `assets/conteudo/` (`BossAssetProvider`, `ConjuntoAssetProvider`, `GuiaUpAssetProvider`, `PersonagemAssetProvider`). Recebem o `AssetBundle` pelo construtor (padrão `rootBundle`) para poderem ser testados.
  - Do perfil: `PerfilLocalProvider` (lista JSON numa chave do `shared_preferences`), `ImagemProvider` (câmera e galeria via `image_picker`, cópias em `fotos_perfil/` na pasta do app; recebe a pasta e o relógio pelo construtor para os testes) e `LeitorTextoProvider` (ML Kit, devolve `FragmentoTexto` com a posição de cada palavra; fica fora da cobertura).
- **[lib/data/repository/](lib/data/repository/)** — `BossRepository`, `ConjuntoRepository`, `GuiaUpRepository`, `PerfilRepository` e `PersonagemRepository`. Todos estão registrados no `MultiRepositoryProvider` em [lib/app.dart](lib/app.dart) e instanciados em [lib/main.dart](lib/main.dart).
- **[lib/models/](lib/models/)** — models de domínio com `json_serializable`. O [build.yaml](build.yaml) usa `field_rename: snake`, `create_to_json: false` e `checked: true`.
- **[lib/services/init_services.dart](lib/services/init_services.dart)** — bootstrap. Hoje só define o `Bloc.observer`; quando houver infra compartilhada (http, SQLite), registre-a ali com GetIt, como no NIT.
- **[lib/routes.dart](lib/routes.dart)** — tabela de rotas estática.

### Exceptions

Centralizadas em [lib/app_exceptions.dart](lib/app_exceptions.dart), todas herdando de `AppException`:

- `ConteudoArquivoNaoEncontrado` — o asset de conteúdo não existe (lançada pelo Data Provider).
- `ConteudoFormatoInvalido` — a raiz do JSON não é uma lista de objetos (Data Provider) ou um registro não bate com o model (Repository, com o id do registro e o campo no `detalhe`).
- JSON com erro de sintaxe propaga `FormatException` do Dart, sem reembrulhar.
- `ImagemFalhaNaPlataforma` — a câmera ou a galeria falhou (ex.: permissão negada), com o `codigo` da plataforma.
- `LeituraImagemFalhou` — o leitor de texto do aparelho falhou.
- `PainelStatusNaoReconhecido` — a imagem foi lida, mas nenhum número do painel de status foi reconhecido.
- `PerfisSalvosInvalidos` — os perfis gravados no aparelho não puderam ser lidos. Aqui o `PerfilRepository` reembrulha o `FormatException`.

O Cubit trata essas exceptions com `on ... catch`, importando-as sempre de `app_exceptions.dart`.

## Conteúdo (assets/conteudo/)

O conteúdo do app fica em arquivos JSON declarados um a um no `pubspec.yaml`. Ao editar um arquivo, rode `flutter test test/conteudo/` para validar.

### bosses.json

Lista de objetos. Campos:

| Campo | Tipo | Obrigatório |
|---|---|---|
| `id` | texto, único, sem espaços (ex.: `boss_floresta`) | sim |
| `nome` | texto | sim |
| `regiao` | texto | sim |
| `dungeon` | texto, começando pelo código (ex.: `2-5 Castelo de Wally`, `2-X ...` para secreta) | sim |
| `sub_boss` | `true` para sub-boss/mid-boss; padrão `false` (boss final) | não |
| `secreta` | `true` para boss de dungeon secreta; padrão `false` | não |
| `nivel` | número inteiro | não |
| `descricao` | texto | não |
| `mecanicas` | lista de textos | não |
| `dicas` | lista de textos | não |
| `drops` | lista de textos | não |

O servidor roda a **versão 2015** do jogo: o conteúdo segue as dungeons de antes da reformulação de 2021, e a região Lanox se chama **Ranox** (nome BR). Bosses de raid (ex.: Drabaki) usam `"regiao": "Raids"` e `"dungeon": "Raid: <nome da raid>"`, e ficam no fim do arquivo para a aba Raids ser a última. Os registros vieram de pesquisa na web; as dúvidas, o que falta e as fontes estão em [docs/pesquisa_bosses.md](docs/pesquisa_bosses.md). Textos com "A confirmar" na `descricao` dependem de conferência no servidor. Não invente status, níveis ou drops: os dados vêm de fonte ou do usuário/staff do servidor.

### conjuntos.json

Lista de sets, transcritos dos prints do jogo em `imagens_consultas_sets/` (uma subpasta por set). Dúvidas e o que falta estão em [docs/pesquisa_conjuntos.md](docs/pesquisa_conjuntos.md). Campos do set:

| Campo | Tipo | Obrigatório |
|---|---|---|
| `id` | texto, único, sem espaços (ex.: `grendizado_mecanico_mk4`) | sim |
| `nome` | texto | sim |
| `categoria` | `secreta`, `henir` ou `raid` | sim |
| `regiao` | texto | não |
| `como_obter` | texto | não |
| `nivel_item` / `nivel_necessario` | número inteiro | não |
| `pecas` | lista de peças (abaixo), não vazia | sim |
| `bonus` | lista de `{ "pecas": n, "efeitos": [textos] }`, em ordem crescente de `pecas` | não |

Cada peça tem `nome`, `tipo` (ex.: `Parte de Cima`, `Arma`) e `status` com os valores **+0** do jogo: `ataque_fisico`, `ataque_magico`, `defesa_fisica`, `defesa_magica`, `hp`. Status ausente vale 0. A arma é uma peça só, com os nomes de cada classe em `variantes`. O `tipo` decide o ícone da peça: `Parte de Cima`, `Parte de Baixo`, `Luvas`, `Sapatos`, `Arma` ou qualquer texto começando com `Acessório`; o teste do conteúdo falha se aparecer outro tipo.

### guia_up.json

Um objeto, transcrito da imagem `guia_up/image.png` enviada pelo usuário. Dúvidas e decisões estão em [docs/pesquisa_guia_up.md](docs/pesquisa_guia_up.md).

| Campo | Tipo | Obrigatório |
|---|---|---|
| `partes` | lista de `{ "nome", "regioes" }` (ex.: Lurensia, Fluone) | sim |
| `partes[].regioes` | lista de `{ "id", "nome", "etapas" }`; o `id` escolhe a cor e o ícone da cidade | sim |
| `etapas` | lista de `{ "nivel_minimo", "nivel_maximo", "onde", "local", "marcos" }` | sim |
| `marcos` | lista de `{ "tipo": "classe" \| "pet" \| "missao" \| "grupo", "texto" }` | não |
| `tempos_ate_nivel_maximo` | lista de `{ "grupo", "tempo" }` (ex.: Solo, 4h00) | não |
| `dica_grupo` | texto | não |

Cada etapa começa no nível em que a anterior termina; o teste do conteúdo cobra isso.

### personagens.json

Lista dos 10 personagens da versão 2015 (Elsword a Lu/Ciel), na ordem do jogo, usada nas listas de personagem e classe do perfil. Fontes e dúvidas dos nomes estão em [docs/pesquisa_personagens.md](docs/pesquisa_personagens.md).

| Campo | Tipo | Obrigatório |
|---|---|---|
| `id` | texto, único, sem espaços (ex.: `lu_ciel`) | sim |
| `nome` | texto | sim |
| `classes` | lista de 3 caminhos `{ "primeira", "segunda" }`: 1ª classe (nível 15) e 2ª classe (nível 36) | sim |

O nome da 2ª classe é o que vai para o perfil, então não pode se repetir entre personagens; o teste do conteúdo cobra isso. Trocar um nome depois de publicado faz os perfis que usavam o nome antigo pedirem a classe de novo.

## Site estático (site/)

Versão web do app em HTML, CSS e JavaScript puros, sem build e sem framework: abre com dois cliques em `site/index.html` (funciona em `file://`) e pode ser publicada em qualquer hospedagem estática, copiando a pasta `site/`. Tem as mesmas telas e as mesmas regras do app, com duas diferenças: o print é lido por um leitor próprio, que ainda não lê as resistências (o jogador digita essas seis), e os perfis ficam só no navegador (`localStorage`, chave `elsword-classico:perfis`, no mesmo formato JSON do app, com a foto reduzida como data URL).

- **Sem módulos ES**: os scripts são clássicos e compartilham constantes globais (`DADOS`, `ICONES`, `Regras`, `UI`, `h`, `Curvas`, `LeitorPainel`, `Telas`, `Rotas`). A ordem dos `<script>` em [site/index.html](site/index.html) importa, e o [site/js/app.js](site/js/app.js) é sempre o último.
- **[site/js/dados.js](site/js/dados.js)** é gerado: tem o conteúdo de `assets/conteudo/`, os SVGs das peças e o emblema. Mudou algo em `assets/`? Rode `dart run tool/gerar_site.dart`. O teste [test/conteudo/site_test.dart](test/conteudo/site_test.dart) falha enquanto o site estiver desatualizado.
- **[site/js/leitor_painel.js](site/js/leitor_painel.js)** lê o print do painel ("Dungeon Stat.") sem OCR genérico e sem internet, comparando cada caractere com o desenho da fonte do jogo. Os números da grade são coloridos com contorno preto: a cor só localiza as manchas (o JPEG borra a cor em blocos de 2 × 2), a grade 5 × 3 é achada pelo desenho do painel (o que dá a escala do print) e os dígitos são lidos no brilho, por correlação com o gabarito e programação dinâmica. O gabarito sai, no navegador, do print de exemplo: o `tool/gerar_site.dart` grava `imagem_status/imagem1.png` como data URL em `site/js/print_exemplo.js` (carregado só na primeira leitura; data URL não bloqueia o canvas em `file://`), e os 15 números dele estão em `TEXTOS_DO_EXEMPLO`. No exemplo, o HP é **258305** (o 4º dígito é igual aos outros "3" do print, pixel a pixel). Leitura com nota abaixo de `NOTA_MINIMA` fica em branco para o jogador. Testado com o print de exemplo e com painéis montados com os dígitos dele, em PNG, JPEG (até qualidade 0,5) e escalas de 0,67 a 2, recortado ou no meio de uma tela cheia. A linha das resistências usa outra fonte, cinza e sem contorno, e ainda não é lida: faltam prints com os dígitos 3, 4, 5, 7, 8 e 9 nela. Ao ler, a edição troca os 15 números da grade e mantém as resistências já digitadas.
- **[site/js/icones.js](site/js/icones.js)** é gerado da fonte Material Icons do Flutter SDK (os mesmos desenhos do app). Ícone novo no site: acrescente o nome (o de `Icons.<nome>`) em `ICONES` no [tool/extrair_icones_site.py](tool/extrair_icones_site.py) e rode `python tool/extrair_icones_site.py` (precisa do `fonttools`).
- **[site/js/regras.js](site/js/regras.js)** é a cópia, em JS, das regras de `lib/` (agrupamento dos bosses e sets, aprimoramento com inteiros, guia de up, catálogo de peças, `CalculadoraBuild` e `EfeitoBonus`). **Ao mudar uma regra no app, mude aqui também.** Nenhuma tela calcula nada: elas só mostram o que sai de `Regras`.
- **[site/js/ui.js](site/js/ui.js)** tem o `h()` (cria elementos; texto vira nó de texto, nunca HTML), as peças de tela reutilizáveis (como `shared_view/`) e as sobreposições (folha, diálogo, página por cima, menu, aviso rápido). Cada sobreposição entra no histórico, para o botão voltar do navegador fechá-la.
- **[site/js/telas/](site/js/telas/)**: um arquivo por feature, cada tela devolve `{ titulo, elemento, aoMontar?, aoSair? }`. As rotas ficam em `app.js`, pelo endereço depois do `#` (`#/bosses`, `#/perfil/<id>` etc.). A vinheta só abre quem chega sem endereço e sem `prefers-reduced-motion`.
- **[site/css/site.css](site/css/site.css)**: o tema do app em variáveis CSS (cores de `ThemeColor`, `AppSpacing`, `AppRadius`).
- `replaceChildren()` escreve "null" para um filho nulo: filtre a lista antes (o `h()` já ignora nulos).
- Para conferir no navegador sem janela: o Edge headless (`msedge --headless=new --screenshot`) tem largura mínima de uns 500 px e, com `--virtual-time-budget`, não avança animações nem transições de CSS. Use `--force-prefers-reduced-motion` para ver o estado final.

## Marca, ícone e splash

O emblema do app é um SVG só: [assets/marca/emblema.svg](assets/marca/emblema.svg). Os PNGs do ícone e da splash nativa ficam em [marca/](marca/) e saem dele. Para mudar o emblema:

```bash
powershell -File marca/gerar_pngs.ps1           # SVG → PNGs (usa o Edge headless)
dart run flutter_launcher_icons                 # ícone normal e adaptativo do Android
dart run flutter_native_splash:create           # splash nativa (inclusive Android 12+)
```

As configurações estão no fim do `pubspec.yaml`. A splash nativa usa a cor de fundo do app (`#0F1020`), então a passagem para a vinheta não pisca. Ícone e splash novos só aparecem depois de reinstalar o app.

## Android

- Configuração alinhada à do NIT: AGP 8.3.2, Kotlin 1.9.24, Gradle 8.6 e Java 17. Com a versão anterior (AGP 7.3, Kotlin 1.7) o `shared_preferences_android` não compila.
- `compileSdk = 35`, porque o plugin do ML Kit compila contra o SDK 35. O `targetSdk` continua o do Flutter: mirar o 35 força o edge-to-edge no Android 15 e mexe no layout.
- O ML Kit usa o modelo embutido (`com.google.mlkit:text-recognition`), então a leitura funciona offline desde o primeiro uso. Ele referencia os modelos de chinês, japonês etc., que não vão no APK. O [android/app/proguard-rules.pro](android/app/proguard-rules.pro) tem os `-dontwarn` que fazem o R8 do release passar.
- Mudou algo no Android ou entrou plugin nativo? Rode `flutter build apk --release`: o R8 só roda no release.

## Testes

- Espelham `lib/` dentro de `test/`. `mocktail` para mocks; `bloc_test` entra junto com o primeiro cubit.
- `test/conteudo/` valida os JSON reais (ids únicos, campos obrigatórios preenchidos).
- [test/test_utils.dart](test/test_utils.dart) tem o `AssetBundleFake`, usado nos testes dos Data Providers de conteúdo.
- O `PerfilLocalProvider` é testado com `SharedPreferences.setMockInitialValues`, e o `ImagemProvider` com uma pasta temporária de verdade. Os testes do `InterpretadorPainelStatus` reproduzem, palavra por palavra, as posições do print de exemplo (`painelDoExemplo()`), e [leituras_reais_painel.dart](test/data/repository/leituras_reais_painel.dart) guarda o que o ML Kit devolveu de verdade para esse print, com os erros dele.
- Não escrever testes de view. A cobertura exclui `view/` e os trechos marcados com `// coverage:ignore-start`/`end` (bootstrap e construtores com valores padrão); preserve os marcadores.

## Convenções de Código

- Código, comentários e mensagens de commit em **português (pt-BR)**. `snake_case` para arquivos, variáveis e funções; `PascalCase` para tipos.
- Os lints em [analysis_options.yaml](analysis_options.yaml) seguem os do NIT.
- Todo `BlocBuilder` precisa de `buildWhen`, guiado pelo status do estado (ex.: `(anterior, atual) => anterior.status != atual.status` ou `(_, atual) => atual.status.isNivelAlterado`).
- Cada fase/PR entrega uma camada só (dados → cubit → telas), sem adiantar código da próxima.

## Referências

- [.claude/ai_docs/arquitetura.md](.claude/ai_docs/arquitetura.md) — guia de arquitetura em camadas (copiado do NIT).
- [.claude/ai_docs/layout.md](.claude/ai_docs/layout.md) — boas práticas de layout em Flutter (copiado do NIT). Consulte ao construir telas.
