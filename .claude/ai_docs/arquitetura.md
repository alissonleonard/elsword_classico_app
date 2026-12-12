# Arquitetura em Camadas (Very Good Ventures)

> **Fonte:** <https://engineering.verygood.ventures/development/architecture/architecture/>
>
> Este documento é uma tradução fiel do guia de arquitetura em camadas da Very Good Ventures, adaptado ao vocabulário do projeto. Use-o como referência ao projetar novas features, criar repositories/data providers ou revisar acoplamentos entre camadas. O mapeamento concreto dessas camadas para **este** projeto está em [CLAUDE.md](../../CLAUDE.md) — este arquivo cobre os princípios gerais.

## Visão geral

A VGV adota uma arquitetura em camadas para construir aplicativos "altamente escaláveis, manuteníveis e testáveis". O modelo é composto por **quatro camadas distintas**:

1. **Data** (Dados)
2. **Repository** (Repositório)
3. **Business Logic** (Lógica de Negócio)
4. **Presentation** (Apresentação)

A principal vantagem dessa abordagem, segundo a documentação, é que ela "melhora significativamente a experiência do desenvolvedor" porque "cada camada pode ser desenvolvida independentemente por times diferentes sem impactar outras camadas".

## As quatro camadas

### Data Layer (Camada de Dados)

**Responsabilidade:** recuperar dados brutos de fontes externas e disponibilizá-los para a camada de Repository.

A camada de dados lida com integrações como "banco SQLite, armazenamento local, Shared Preferences, GPS, dados de bateria, sistema de arquivos ou uma API REST". Ela mantém independência total de domínio ou lógica de negócio — o que permite que pacotes dessa camada "sejam plugados em projetos não relacionados".

Características:

- Entrega dados brutos de **uma única fonte**.
- **Não carrega** regra de negócio.
- **Não depende** do Flutter SDK.

### Repository Layer (Camada de Repositório)

**Responsabilidade:** buscar dados de uma ou mais fontes (Data Providers), aplicar lógica específica de domínio e fornecer dados refinados para a camada de Business Logic.

Esta é uma camada **composicional**: ela cria repositories separados por domínio (ex.: `UserRepository`, `WeatherRepository`). Importante:

- Pacotes de repository **não devem importar dependências do Flutter**.
- Um repository **não deve depender de outro repository**.
- A camada traduz entre DTOs/dados brutos e os modelos de domínio.

### Business Logic Layer (Camada de Lógica de Negócio)

**Responsabilidade:** implementar as regras de negócio por feature utilizando o padrão da biblioteca **bloc** (Bloc/Cubit).

Esta camada:

- Recupera dados dos repositories.
- "Fornece um novo estado para a camada de Presentation".
- **Não deve ter dependência alguma do Flutter SDK**.

### Presentation Layer (Camada de Apresentação)

**Responsabilidade:** construir widgets, gerenciar o ciclo de vida da UI e solicitar atualizações de estado à Business Logic.

A camada de Presentation:

- "Inclui as dependências de UI do Flutter".
- É responsável por "construir widgets e gerenciar o ciclo de vida dos widgets".
- Dispara ações no bloc/cubit da feature e renderiza o estado resultante.

## Organização de projeto (como é feito neste projeto)

> Diferenças em relação ao guia da VGV: aqui **não usamos `packages/` separados** para Data e Repository — tudo vive dentro de `lib/` num único pacote Flutter. Os princípios de separação entre camadas e o fluxo "de baixo pra cima" continuam sendo seguidos à risca; só a organização física em pastas é diferente.

Mapeamento das camadas para as pastas do projeto:

```
nit_eletronico_new/
├── lib/
│   ├── main.dart                      # bootstrap → initServices() → NitApp
│   ├── app.dart                       # MultiRepositoryProvider + rotas
│   ├── routes.dart                    # tabela de rotas estática
│   ├── app_exceptions.dart            # TODAS as exceptions de domínio (AppException)
│   │
│   ├── features/                      # ─── Presentation + Business Logic ────────
│   │   ├── login/
│   │   │   ├── cubit/                 # Business Logic (cubits/blocs + states)
│   │   │   └── view/                  # Presentation (páginas, widgets)
│   │   ├── cadastro_ait/              # feature grande, subdividida por etapa
│   │   │   ├── cubit/
│   │   │   └── view/
│   │   │       ├── form_condutor/
│   │   │       ├── form_veiculo/
│   │   │       └── ...
│   │   └── ...                        # uma pasta por feature
│   │
│   ├── cubit/                         # Business Logic compartilhada entre features
│   │                                  # (ex.: CadastroAitCubit, provido em NitApp)
│   │
│   ├── shared_view/                   # Presentation reutilizável (widgets)
│   ├── themes/                        # Presentation (defaultTheme, theme_color)
│   │
│   ├── data/                          # ─── Repository + Data (exceto HTTP) ──────
│   │   ├── repository/                # Repositories (LoginRepository, etc.)
│   │   ├── dao/                       # Data Providers: SQLite DAOs
│   │   ├── dto/                       # DTOs de conversão linha-banco → model
│   │   ├── data_providers/            # Data Providers que não são DAO nem HTTP
│   │   │                              # (ex.: image_provider.dart)
│   │   └── database/
│   │       ├── sqflite_helper.dart    # schema + seed do banco local
│   │       └── sql/                   # assets de seed (.sql)
│   │
│   ├── services/                      # ─── Data (HTTP) ──────────────────────────
│   │   ├── *_client_api.dart          # Clients HTTP por recurso
│   │   ├── api_mixin.dart             # URLs base + OAuth comum
│   │   ├── http_auth_service.dart     # gestão de token
│   │   └── init_services.dart         # GetIt / DI (http.Client, Database, ...)
│   │
│   ├── models/                        # Classes de domínio (*.g.dart gerado)
│   ├── utils/                         # Helpers (Criptografia, formatadores, ...)
│   ├── constants/                     # Constantes
│   └── env/                           # Env.aesKey via envied
│
├── test/                              # Espelha a estrutura de lib/
│   ├── features/
│   ├── data/
│   ├── services/
│   └── test_utils.dart                # helpers compartilhados (mocks, etc.)
│
└── .cursor/rules/                     # Diretrizes adicionais por tópico
```

### Mapa camada → pasta

| Camada VGV         | Pasta neste projeto                                              | Observações                                                             |
|--------------------|------------------------------------------------------------------|-------------------------------------------------------------------------|
| **Presentation**   | `lib/features/*/view/`, `lib/shared_view/`, `lib/themes/`        | Widgets, telas, tema. Views permanecem "burras".                        |
| **Business Logic** | `lib/features/*/cubit/`, `lib/cubit/`                            | Cubits/blocs + states. Use `Equatable`. Não importa Flutter SDK.        |
| **Repository**     | `lib/data/repository/`                                           | Orquestra Data Providers. Não depende de outro Repository nem de Flutter. |
| **Data**           | `lib/data/dao/` (SQLite), `lib/services/` (HTTP), `lib/data/data_providers/` (outros) | Uma fonte por provider. Sem regra de negócio.                 |

### Convenções importantes

- **Exceptions de domínio** ficam centralizadas em [lib/app_exceptions.dart](../../lib/app_exceptions.dart), todas herdando de `AppException`. Nunca defina exceptions dentro de um `*_client_api.dart` ou DAO. Veja a seção "Exceptions" em `CLAUDE.md` para detalhes sobre a migração em andamento.
- **Injeção de dependência** é feita via `GetIt` em [lib/services/init_services.dart](../../lib/services/init_services.dart); Repositories são providos na raiz da árvore via `MultiRepositoryProvider` em [lib/app.dart](../../lib/app.dart).
- **Código gerado** (`*.g.dart` do `json_serializable`, `env.g.dart` do `envied`) **não é versionado** — rode `dart run build_runner build --delete-conflicting-outputs` após clonar.
- **Testes** espelham `lib/` dentro de `test/`. Use `mocktail` para mocks e `bloc_test` para cubits.

## Grafo de dependências e regras

### Regra crítica

> **"Os dados devem fluir apenas de baixo para cima, e uma camada só pode acessar a camada imediatamente abaixo dela."**

Fluxo válido:

```
Presentation  →  Business Logic  →  Repository  →  Data
  (View)         (Bloc/Cubit)       (Repository)   (Data Provider)
```

Nenhuma camada pode pular outra nem acessar implementações indiretamente.

### Padrão correto (válido)

- `LoginPage` chama `LoginBloc`
- `LoginBloc` chama `UserRepository`
- `UserRepository` chama `ApiClient` (camada de Data)

Cada camada **abstrai os detalhes de implementação** da camada inferior.

### Antipadrões (a evitar)

Evite acesso direto entre camadas que pulam níveis:

- ❌ `LoginBloc` chamando `ApiClient` diretamente.
- ❌ `LoginPage` acessando `SharedPreferences` diretamente.
- ❌ Detalhes de implementação "vazando" entre camadas (ex.: `Bloc` retornando um `Response` HTTP cru em vez de um modelo de domínio).

Citação do artigo:

> "Se o `ApiClient` mudar em algum momento, todo bloc que depende do `ApiClient` precisará ser atualizado e re-testado."

Isso ilustra por que a camada de Repository **existe**: ela absorve mudanças na Data Layer e protege a Business Logic de retrabalho em cascata.

## Benefícios da arquitetura em camadas

A separação rígida entre camadas traz, na prática:

- **Testabilidade**: cada camada é testada isoladamente. Blocs são testados mockando apenas o Repository (não o ApiClient). Repositories são testados mockando apenas o Data Provider.
- **Independência de Flutter**: as camadas de Data, Repository e Business Logic não dependem do Flutter SDK, o que significa que regras de negócio continuam válidas mesmo em outro runtime (ex.: Dart server, CLI, outra plataforma).
- **Substituibilidade**: trocar SQLite por outro banco ou trocar um endpoint REST por GraphQL afeta **apenas** a Data Layer. Repository, Business Logic e Presentation ficam intactos.
- **Escalabilidade de time**: times diferentes podem trabalhar em camadas diferentes sem colisão.
- **Reusabilidade**: Data Providers e Repositories podem virar pacotes reutilizáveis entre projetos.

## Checklist ao revisar código

Ao abrir um PR ou projetar uma feature, verifique:

- [ ] A View (`lib/features/*/view/`) conversa **apenas** com o Cubit/Bloc — nunca com Repository ou Data Provider.
- [ ] O Cubit/Bloc (`lib/features/*/cubit/`) conversa **apenas** com Repositories — nunca instancia Data Providers nem chama outro Cubit.
- [ ] O Cubit/Bloc **não importa** `package:flutter/*`.
- [ ] O Repository (`lib/data/repository/`) compõe Data Providers e traduz para modelos de domínio — **não depende de outro Repository** nem importa Flutter.
- [ ] O Data Provider (DAO / Client API / outro) entrega dados brutos de **uma única fonte** e **não carrega regra de negócio**.
- [ ] Os dados fluem **sempre de baixo para cima**. Nenhuma camada pula a camada imediatamente inferior.
