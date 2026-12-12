import 'package:bloc_test/bloc_test.dart';
import 'package:elsword_classico_app/app_exceptions.dart';
import 'package:elsword_classico_app/data/repository/conjunto_repository.dart';
import 'package:elsword_classico_app/data/repository/perfil_repository.dart';
import 'package:elsword_classico_app/data/repository/personagem_repository.dart';
import 'package:elsword_classico_app/features/perfil_personagem/cubit/edicao_perfil_cubit.dart';
import 'package:elsword_classico_app/features/perfil_personagem/cubit/edicao_perfil_state.dart';
import 'package:elsword_classico_app/features/perfil_personagem/utilities/catalogo_pecas.dart';
import 'package:elsword_classico_app/models/conjunto.dart';
import 'package:elsword_classico_app/models/origem_imagem.dart';
import 'package:elsword_classico_app/models/perfil_personagem.dart';
import 'package:elsword_classico_app/models/personagem.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../catalogo_de_teste.dart' as teste;

class MockPerfilRepository extends Mock implements PerfilRepository {}

class MockConjuntoRepository extends Mock implements ConjuntoRepository {}

class MockPersonagemRepository extends Mock implements PersonagemRepository {}

void main() {
  late MockPerfilRepository mockPerfilRepository;
  late MockConjuntoRepository mockConjuntoRepository;
  late MockPersonagemRepository mockPersonagemRepository;

  const List<Personagem> personagens = [
    Personagem(id: 'raven', nome: 'Raven', classes: [
      ClassePersonagem(primeira: 'Sword Taker', segunda: 'Blade Master'),
      ClassePersonagem(primeira: 'Over Taker', segunda: 'Reckless Fist'),
    ]),
    Personagem(id: 'eve', nome: 'Eve', classes: [
      ClassePersonagem(primeira: 'Code: Exotic', segunda: 'Code: Nemesis'),
    ]),
  ];

  final CatalogoPecas catalogo = CatalogoPecas(teste.conjuntosDeTeste);
  final StatusPersonagem statusCompleto = StatusPersonagem(valores: {
    for (final AtributoPersonagem atributo in AtributoPersonagem.values) atributo: 10,
  });
  const PecaEquipada cimaA = PecaEquipada(conjuntoId: 'a', nomePeca: 'Cima A', nivelAprimoramento: 5);
  const PecaEquipada armaA = PecaEquipada(conjuntoId: 'a', nomePeca: 'Arma A');
  final PerfilPersonagem perfilSalvo = PerfilPersonagem(
    id: 'p1',
    nick: 'Nick',
    personagem: 'Raven',
    classe: 'Blade Master',
    caminhoFoto: '/fotos/p1.jpg',
    status: statusCompleto,
    equipamento: const [armaA, cimaA, PecaEquipada(conjuntoId: 'x', nomePeca: 'Sumiu')],
  );

  setUpAll(() {
    registerFallbackValue(OrigemImagem.galeria);
    registerFallbackValue(const PerfilPersonagem(id: '', nick: '', classe: '', status: StatusPersonagem()));
  });

  setUp(() {
    mockPerfilRepository = MockPerfilRepository();
    mockConjuntoRepository = MockConjuntoRepository();
    mockPersonagemRepository = MockPersonagemRepository();
    when(() => mockConjuntoRepository.buscarConjuntos()).thenAnswer((_) async => teste.conjuntosDeTeste);
    when(() => mockPersonagemRepository.buscarPersonagens()).thenAnswer((_) async => personagens);
  });

  EdicaoPerfilCubit criarCubit({PerfilPersonagem? perfil}) => EdicaoPerfilCubit(
        perfilRepository: mockPerfilRepository,
        conjuntoRepository: mockConjuntoRepository,
        personagemRepository: mockPersonagemRepository,
        perfil: perfil,
      );

  EdicaoPerfilState pronto({
    PerfilPersonagem? perfil,
    Map<String, PecaEquipada> equipamento = const {},
    StatusPersonagem? valores,
    String nick = '',
    String personagem = '',
    String classe = '',
  }) {
    return EdicaoPerfilState.de(perfil).copyWith(
      status: EdicaoPerfilStatus.pronto,
      catalogo: catalogo,
      personagens: personagens,
      equipamento: equipamento,
      valores: valores,
      nick: nick,
      personagem: personagem,
      classe: classe,
    );
  }

  group('estado inicial', () {
    test('perfil novo começa vazio', () {
      final EdicaoPerfilState state = criarCubit().state;

      expect(state, const EdicaoPerfilState());
      expect(state.editando, isFalse);
      expect(state.encaixes, isEmpty);
      expect(state.tipoDoEncaixe('Arma'), TipoPeca.outro);
      expect(state.pecaNoEncaixe('Arma'), isNull);
    });

    test('edição começa com os dados do perfil', () {
      final EdicaoPerfilState state = criarCubit(perfil: perfilSalvo).state;

      expect(state.editando, isTrue);
      expect(state.nick, 'Nick');
      expect(state.personagem, 'Raven');
      expect(state.classe, 'Blade Master');
      expect(state.caminhoFoto, '/fotos/p1.jpg');
      expect(state.valores, statusCompleto);
      expect(state.podeSalvar, isTrue);
    });

    test('cada getter de status só é verdadeiro para o próprio status', () {
      for (final EdicaoPerfilStatus status in EdicaoPerfilStatus.values) {
        expect(status.isCarregando, status == EdicaoPerfilStatus.carregando);
        expect(status.isPronto, status == EdicaoPerfilStatus.pronto);
        expect(status.isDadosAlterados, status == EdicaoPerfilStatus.dadosAlterados);
        expect(status.isFotoAlterada, status == EdicaoPerfilStatus.fotoAlterada);
        expect(status.isLendoPrint, status == EdicaoPerfilStatus.lendoPrint);
        expect(status.isPrintLido, status == EdicaoPerfilStatus.printLido);
        expect(status.isValorAlterado, status == EdicaoPerfilStatus.valorAlterado);
        expect(status.isEquipamentoAlterado, status == EdicaoPerfilStatus.equipamentoAlterado);
        expect(status.isFalha, status == EdicaoPerfilStatus.falha);
        expect(status.isSalvando, status == EdicaoPerfilStatus.salvando);
        expect(status.isSalvo, status == EdicaoPerfilStatus.salvo);
      }
    });
  });

  group('podeSalvar', () {
    test('exige nick, personagem, classe e todos os status', () {
      expect(pronto(nick: 'N', personagem: 'P', classe: 'C', valores: statusCompleto).podeSalvar, isTrue);
      expect(pronto(nick: '  ', personagem: 'P', classe: 'C', valores: statusCompleto).podeSalvar, isFalse);
      expect(pronto(nick: 'N', personagem: '', classe: 'C', valores: statusCompleto).podeSalvar, isFalse);
      expect(pronto(nick: 'N', personagem: 'P', classe: '', valores: statusCompleto).podeSalvar, isFalse);
      expect(
        pronto(
          nick: 'N',
          personagem: 'P',
          classe: 'C',
          valores: const StatusPersonagem(valores: {AtributoPersonagem.hp: 1}),
        ).podeSalvar,
        isFalse,
      );
    });
  });

  group('alterado', () {
    test('perfil novo fica alterado com qualquer campo preenchido', () {
      expect(pronto().alterado, isFalse);
      expect(pronto(nick: '  ').alterado, isFalse);
      expect(pronto(nick: 'N').alterado, isTrue);
      expect(pronto(personagem: 'P').alterado, isTrue);
      expect(pronto(classe: 'C').alterado, isTrue);
      expect(pronto().copyWith(caminhoFoto: () => '/f.jpg').alterado, isTrue);
      expect(pronto(valores: const StatusPersonagem(valores: {AtributoPersonagem.hp: 1})).alterado, isTrue);
      expect(pronto(equipamento: const {'Arma': armaA}).alterado, isTrue);
    });

    test('edição só fica alterada quando algo difere do perfil salvo', () async {
      final EdicaoPerfilCubit cubit = criarCubit(perfil: perfilSalvo);
      expect(cubit.state.alterado, isFalse, reason: 'sem catálogo o equipamento não conta');

      await cubit.carregarCatalogo();
      expect(cubit.state.alterado, isFalse);

      cubit.alterarNick('Outro');
      expect(cubit.state.alterado, isTrue);
      cubit.alterarNick('Nick');
      expect(cubit.state.alterado, isFalse);

      cubit.escolherClasse('Reckless Fist');
      expect(cubit.state.alterado, isTrue);
      cubit.escolherClasse('Blade Master');
      expect(cubit.state.alterado, isFalse);

      cubit.escolherPersonagem('Eve');
      expect(cubit.state.alterado, isTrue);
      cubit
        ..escolherPersonagem('Raven')
        ..escolherClasse('Blade Master');
      expect(cubit.state.alterado, isFalse);

      cubit.removerFoto();
      expect(cubit.state.alterado, isTrue);
    });

    test('edição fica alterada ao mudar status ou equipamento', () async {
      final EdicaoPerfilCubit cubit = criarCubit(perfil: perfilSalvo);
      await cubit.carregarCatalogo();

      cubit.alterarValor(AtributoPersonagem.hp, '11');
      expect(cubit.state.alterado, isTrue);
      cubit.alterarValor(AtributoPersonagem.hp, '10');
      expect(cubit.state.alterado, isFalse);

      cubit.alterarNivelPeca('Arma', 3);
      expect(cubit.state.alterado, isTrue);
      cubit.alterarNivelPeca('Arma', 0);
      expect(cubit.state.alterado, isFalse);

      cubit.definirPeca('Luvas', const PecaCatalogo(conjunto: teste.conjuntoB, peca: teste.luvasB));
      expect(cubit.state.alterado, isTrue);
    });
  });

  group('carregarCatalogo', () {
    blocTest<EdicaoPerfilCubit, EdicaoPerfilState>(
      'monta o equipamento do perfil por encaixe, sem as peças que saíram do catálogo',
      build: () => criarCubit(perfil: perfilSalvo),
      act: (cubit) => cubit.carregarCatalogo(),
      expect: () => [
        EdicaoPerfilState.de(perfilSalvo).copyWith(
          status: EdicaoPerfilStatus.pronto,
          catalogo: catalogo,
          equipamento: const {'Arma': armaA, 'Parte de Cima': cimaA},
          personagens: personagens,
        ),
      ],
      verify: (cubit) {
        expect(cubit.state.encaixes, ['Parte de Cima', 'Luvas', 'Arma', 'Acessório (braço)']);
        expect(cubit.state.tipoDoEncaixe('Arma'), TipoPeca.arma);
        expect(cubit.state.pecaNoEncaixe('Arma'), const PecaCatalogo(conjunto: teste.conjuntoA, peca: teste.armaA));
        expect(cubit.state.pecaNoEncaixe('Luvas'), isNull);
      },
    );

    blocTest<EdicaoPerfilCubit, EdicaoPerfilState>(
      'sem catálogo, abre o formulário com o aviso',
      setUp: () => when(() => mockConjuntoRepository.buscarConjuntos()).thenThrow(const FormatException('x')),
      build: criarCubit,
      act: (cubit) => cubit.carregarCatalogo(),
      expect: () => [
        const EdicaoPerfilState(
          status: EdicaoPerfilStatus.pronto,
          erroCatalogo: 'Não foi possível carregar os sets, então as peças não podem ser escolhidas agora.',
          personagens: personagens,
        ),
      ],
    );

    blocTest<EdicaoPerfilCubit, EdicaoPerfilState>(
      'sem a lista de personagens, abre o formulário com o aviso',
      setUp: () => when(() => mockPersonagemRepository.buscarPersonagens()).thenThrow(const FormatException('x')),
      build: criarCubit,
      act: (cubit) => cubit.carregarCatalogo(),
      expect: () => [
        EdicaoPerfilState(
          status: EdicaoPerfilStatus.pronto,
          catalogo: catalogo,
          erroPersonagens:
              'Não foi possível carregar a lista de personagens, então a classe não pode ser trocada agora.',
        ),
      ],
    );
  });

  group('dados', () {
    blocTest<EdicaoPerfilCubit, EdicaoPerfilState>(
      'altera nick, personagem e classe',
      build: criarCubit,
      seed: pronto,
      act: (cubit) => cubit
        ..alterarNick('Nick')
        ..escolherPersonagem('Raven')
        ..escolherClasse('Blade Master'),
      expect: () => [
        pronto(nick: 'Nick').copyWith(status: EdicaoPerfilStatus.dadosAlterados),
        pronto(nick: 'Nick', personagem: 'Raven').copyWith(status: EdicaoPerfilStatus.dadosAlterados),
        pronto(nick: 'Nick', personagem: 'Raven', classe: 'Blade Master')
            .copyWith(status: EdicaoPerfilStatus.dadosAlterados),
      ],
    );

    blocTest<EdicaoPerfilCubit, EdicaoPerfilState>(
      'trocar de personagem limpa a classe que não é dele',
      build: criarCubit,
      seed: () => pronto(personagem: 'Raven', classe: 'Blade Master'),
      act: (cubit) => cubit.escolherPersonagem('Eve'),
      expect: () => [pronto(personagem: 'Eve').copyWith(status: EdicaoPerfilStatus.dadosAlterados)],
    );

    blocTest<EdicaoPerfilCubit, EdicaoPerfilState>(
      'escolher o personagem mantém a classe salva antes quando ela é dele',
      build: criarCubit,
      seed: () => pronto(classe: 'Reckless Fist'),
      act: (cubit) => cubit.escolherPersonagem('Raven'),
      expect: () => [
        pronto(personagem: 'Raven', classe: 'Reckless Fist').copyWith(status: EdicaoPerfilStatus.dadosAlterados),
      ],
    );

    blocTest<EdicaoPerfilCubit, EdicaoPerfilState>(
      'escolher o mesmo personagem não muda nada',
      build: criarCubit,
      seed: () => pronto(personagem: 'Raven', classe: 'Blade Master'),
      act: (cubit) => cubit.escolherPersonagem('Raven'),
      expect: () => const <EdicaoPerfilState>[],
    );

    test('acha o personagem e a classe escolhidos na lista', () {
      final EdicaoPerfilState state = pronto(personagem: 'Raven', classe: 'Reckless Fist');

      expect(state.personagemEscolhido, personagens.first);
      expect(state.classesDisponiveis, personagens.first.classes);
      expect(state.classeEscolhida, personagens.first.classes[1]);
    });

    test('classe de outro personagem ou personagem fora da lista não contam como escolhidos', () {
      expect(pronto(personagem: 'Raven', classe: 'Code: Nemesis').classeEscolhida, isNull);
      expect(pronto(personagem: 'Raven', classe: 'Code: Nemesis').personagemEscolhido, personagens.first);

      final EdicaoPerfilState foraDaLista = pronto(personagem: 'Rose', classe: 'Blade Master');
      expect(foraDaLista.personagemEscolhido, isNull);
      expect(foraDaLista.classesDisponiveis, isEmpty);
      expect(foraDaLista.classeEscolhida, isNull);
    });
  });

  group('foto', () {
    blocTest<EdicaoPerfilCubit, EdicaoPerfilState>(
      'guarda o caminho da foto escolhida',
      setUp: () => when(() => mockPerfilRepository.escolherFotoPerfil(OrigemImagem.camera))
          .thenAnswer((_) async => '/cache/foto.jpg'),
      build: criarCubit,
      act: (cubit) => cubit.escolherFoto(OrigemImagem.camera),
      expect: () => const [
        EdicaoPerfilState(status: EdicaoPerfilStatus.fotoAlterada, caminhoFoto: '/cache/foto.jpg'),
      ],
    );

    blocTest<EdicaoPerfilCubit, EdicaoPerfilState>(
      'não muda nada quando o jogador desiste',
      setUp: () => when(() => mockPerfilRepository.escolherFotoPerfil(any())).thenAnswer((_) async => null),
      build: criarCubit,
      act: (cubit) => cubit.escolherFoto(OrigemImagem.galeria),
      expect: () => const <EdicaoPerfilState>[],
    );

    blocTest<EdicaoPerfilCubit, EdicaoPerfilState>(
      'avisa quando a câmera falha',
      setUp: () => when(() => mockPerfilRepository.escolherFotoPerfil(any()))
          .thenThrow(const ImagemFalhaNaPlataforma(codigo: 'camera_access_denied')),
      build: criarCubit,
      act: (cubit) => cubit.escolherFoto(OrigemImagem.camera),
      expect: () => const [
        EdicaoPerfilState(status: EdicaoPerfilStatus.falha, mensagem: 'Não foi possível abrir a câmera.'),
      ],
    );

    blocTest<EdicaoPerfilCubit, EdicaoPerfilState>(
      'avisa erro inesperado',
      setUp: () => when(() => mockPerfilRepository.escolherFotoPerfil(any())).thenThrow(Exception('x')),
      build: criarCubit,
      act: (cubit) => cubit.escolherFoto(OrigemImagem.galeria),
      expect: () => const [
        EdicaoPerfilState(status: EdicaoPerfilStatus.falha, mensagem: 'Erro inesperado ao escolher a foto.'),
      ],
    );

    blocTest<EdicaoPerfilCubit, EdicaoPerfilState>(
      'remove a foto',
      build: () => criarCubit(perfil: perfilSalvo),
      act: (cubit) => cubit.removerFoto(),
      expect: () => [
        EdicaoPerfilState.de(perfilSalvo).copyWith(status: EdicaoPerfilStatus.fotoAlterada, caminhoFoto: () => null),
      ],
    );
  });

  group('lerPrint', () {
    void printEscolhido() => when(() => mockPerfilRepository.escolherPrintStatus(any()))
        .thenAnswer((_) async => '/cache/print.png');

    blocTest<EdicaoPerfilCubit, EdicaoPerfilState>(
      'troca os valores pelos lidos e avisa quando todos foram lidos',
      setUp: () {
        printEscolhido();
        when(() => mockPerfilRepository.lerStatus('/cache/print.png')).thenAnswer((_) async => statusCompleto);
      },
      build: () => criarCubit(perfil: perfilSalvo.copyWith(status: const StatusPersonagem())),
      act: (cubit) => cubit.lerPrint(OrigemImagem.galeria),
      expect: () => [
        isA<EdicaoPerfilState>().having((s) => s.status, 'status', EdicaoPerfilStatus.lendoPrint),
        isA<EdicaoPerfilState>()
            .having((s) => s.status, 'status', EdicaoPerfilStatus.printLido)
            .having((s) => s.valores, 'valores', statusCompleto)
            .having((s) => s.leituras, 'leituras', 1)
            .having((s) => s.mensagem, 'mensagem', 'Os 21 status foram lidos. Confira os valores antes de salvar.'),
      ],
    );

    blocTest<EdicaoPerfilCubit, EdicaoPerfilState>(
      'leitura parcial substitui tudo e conta o que faltou',
      setUp: () {
        printEscolhido();
        when(() => mockPerfilRepository.lerStatus(any())).thenAnswer(
          (_) async => const StatusPersonagem(valores: {AtributoPersonagem.hp: 5, AtributoPersonagem.critico: 6}),
        );
      },
      build: () => criarCubit(perfil: perfilSalvo),
      act: (cubit) => cubit.lerPrint(OrigemImagem.camera),
      skip: 1,
      expect: () => [
        isA<EdicaoPerfilState>()
            .having(
              (s) => s.valores,
              'valores',
              const StatusPersonagem(valores: {AtributoPersonagem.hp: 5, AtributoPersonagem.critico: 6}),
            )
            .having((s) => s.mensagem, 'mensagem', '2 de 21 status lidos. Preencha os que ficaram em branco.'),
      ],
    );

    blocTest<EdicaoPerfilCubit, EdicaoPerfilState>(
      'não faz nada quando o jogador desiste',
      setUp: () => when(() => mockPerfilRepository.escolherPrintStatus(any())).thenAnswer((_) async => null),
      build: criarCubit,
      act: (cubit) => cubit.lerPrint(OrigemImagem.galeria),
      expect: () => const <EdicaoPerfilState>[],
      verify: (_) => verifyNever(() => mockPerfilRepository.lerStatus(any())),
    );

    for (final (String descricao, Object erro, String mensagem) in [
      (
        'painel não reconhecido',
        const PainelStatusNaoReconhecido(),
        'Não encontrei o painel de status nessa imagem. Use um print da aba "Dungeon Stat.".',
      ),
      ('falha do leitor', const LeituraImagemFalhou(codigo: 'x'), 'Não foi possível ler a imagem. Tente outro print.'),
      ('erro inesperado', Exception('x'), 'Erro inesperado ao ler o print.'),
    ]) {
      blocTest<EdicaoPerfilCubit, EdicaoPerfilState>(
        'avisa $descricao sem mexer nos valores',
        setUp: () {
          printEscolhido();
          when(() => mockPerfilRepository.lerStatus(any())).thenThrow(erro);
        },
        build: () => criarCubit(perfil: perfilSalvo),
        act: (cubit) => cubit.lerPrint(OrigemImagem.galeria),
        expect: () => [
          EdicaoPerfilState.de(perfilSalvo).copyWith(status: EdicaoPerfilStatus.lendoPrint),
          EdicaoPerfilState.de(perfilSalvo).copyWith(status: EdicaoPerfilStatus.falha, mensagem: () => mensagem),
        ],
      );
    }

    blocTest<EdicaoPerfilCubit, EdicaoPerfilState>(
      'avisa quando a galeria falha',
      setUp: () => when(() => mockPerfilRepository.escolherPrintStatus(any()))
          .thenThrow(const ImagemFalhaNaPlataforma(codigo: 'x')),
      build: criarCubit,
      act: (cubit) => cubit.lerPrint(OrigemImagem.galeria),
      expect: () => const [
        EdicaoPerfilState(status: EdicaoPerfilStatus.falha, mensagem: 'Não foi possível abrir a galeria.'),
      ],
    );

    blocTest<EdicaoPerfilCubit, EdicaoPerfilState>(
      'avisa erro inesperado ao escolher o print',
      setUp: () => when(() => mockPerfilRepository.escolherPrintStatus(any())).thenThrow(Exception('x')),
      build: criarCubit,
      act: (cubit) => cubit.lerPrint(OrigemImagem.galeria),
      expect: () => const [
        EdicaoPerfilState(status: EdicaoPerfilStatus.falha, mensagem: 'Erro inesperado ao escolher o print.'),
      ],
    );
  });

  group('alterarValor', () {
    blocTest<EdicaoPerfilCubit, EdicaoPerfilState>(
      'número preenche o atributo; vazio ou inválido deixa em branco',
      build: criarCubit,
      act: (cubit) => cubit
        ..alterarValor(AtributoPersonagem.hp, ' 1234 ')
        ..alterarValor(AtributoPersonagem.critico, '50')
        ..alterarValor(AtributoPersonagem.hp, '')
        ..alterarValor(AtributoPersonagem.critico, 'abc'),
      expect: () => const [
        EdicaoPerfilState(
          status: EdicaoPerfilStatus.valorAlterado,
          valores: StatusPersonagem(valores: {AtributoPersonagem.hp: 1234}),
        ),
        EdicaoPerfilState(
          status: EdicaoPerfilStatus.valorAlterado,
          valores: StatusPersonagem(valores: {AtributoPersonagem.hp: 1234, AtributoPersonagem.critico: 50}),
        ),
        EdicaoPerfilState(
          status: EdicaoPerfilStatus.valorAlterado,
          valores: StatusPersonagem(valores: {AtributoPersonagem.critico: 50}),
        ),
        EdicaoPerfilState(status: EdicaoPerfilStatus.valorAlterado),
      ],
    );
  });

  group('equipamento', () {
    const PecaCatalogo pecaCimaA = PecaCatalogo(conjunto: teste.conjuntoA, peca: teste.cimaA);
    const PecaCatalogo pecaCimaB = PecaCatalogo(conjunto: teste.conjuntoB, peca: teste.cimaB);
    const PecaEquipada cimaAComExtra = PecaEquipada(
      conjuntoId: 'a',
      nomePeca: 'Cima A',
      nivelAprimoramento: 5,
      extras: StatusPersonagem(valores: {AtributoPersonagem.critico: 30}),
    );

    Map<String, PecaEquipada> equipamentoApos(EdicaoPerfilCubit cubit) => cubit.state.equipamento;

    test('peça num encaixe vazio entra no +0', () {
      final EdicaoPerfilCubit cubit = criarCubit()..emit(pronto());

      cubit.definirPeca('Parte de Cima', pecaCimaB);

      expect(cubit.state.status, EdicaoPerfilStatus.equipamentoAlterado);
      expect(equipamentoApos(cubit), {'Parte de Cima': const PecaEquipada(conjuntoId: 'b', nomePeca: 'Cima B')});
    });

    test('trocar de peça mantém o nível e descarta os extras', () {
      final EdicaoPerfilCubit cubit = criarCubit()..emit(pronto(equipamento: {'Parte de Cima': cimaAComExtra}));

      cubit.definirPeca('Parte de Cima', pecaCimaB);

      expect(
        equipamentoApos(cubit)['Parte de Cima'],
        const PecaEquipada(conjuntoId: 'b', nomePeca: 'Cima B', nivelAprimoramento: 5),
      );
    });

    test('escolher a mesma peça mantém nível e extras', () {
      final EdicaoPerfilCubit cubit = criarCubit()..emit(pronto(equipamento: {'Parte de Cima': cimaAComExtra}));

      cubit.definirPeca('Parte de Cima', pecaCimaA);

      expect(equipamentoApos(cubit)['Parte de Cima'], cimaAComExtra);
    });

    test('peça nula esvazia o encaixe', () {
      final EdicaoPerfilCubit cubit = criarCubit()..emit(pronto(equipamento: {'Parte de Cima': cimaAComExtra}));

      cubit.definirPeca('Parte de Cima', null);

      expect(equipamentoApos(cubit), isEmpty);
    });

    test('altera o nível dentro de +0 a +12 e ignora o resto', () {
      final EdicaoPerfilCubit cubit = criarCubit()..emit(pronto(equipamento: {'Parte de Cima': cimaA}));

      cubit.alterarNivelPeca('Parte de Cima', 12);
      expect(equipamentoApos(cubit)['Parte de Cima']!.nivelAprimoramento, 12);

      cubit
        ..alterarNivelPeca('Parte de Cima', 13)
        ..alterarNivelPeca('Parte de Cima', -1)
        ..alterarNivelPeca('Luvas', 3);
      expect(equipamentoApos(cubit), {'Parte de Cima': cimaA.copyWith(nivelAprimoramento: 12)});
    });

    test('adiciona extra com 0, altera, conta texto inválido como 0 e remove', () {
      final EdicaoPerfilCubit cubit = criarCubit()..emit(pronto(equipamento: {'Parte de Cima': cimaA}));
      StatusPersonagem extras() => equipamentoApos(cubit)['Parte de Cima']!.extras;

      cubit.adicionarExtra('Parte de Cima', AtributoPersonagem.critico);
      expect(extras(), const StatusPersonagem(valores: {AtributoPersonagem.critico: 0}));

      cubit.alterarExtra('Parte de Cima', AtributoPersonagem.critico, '384');
      cubit.adicionarExtra('Parte de Cima', AtributoPersonagem.critico);
      expect(extras(), const StatusPersonagem(valores: {AtributoPersonagem.critico: 384}));

      cubit.alterarExtra('Parte de Cima', AtributoPersonagem.critico, '');
      expect(extras(), const StatusPersonagem(valores: {AtributoPersonagem.critico: 0}));

      cubit.removerExtra('Parte de Cima', AtributoPersonagem.critico);
      expect(extras(), const StatusPersonagem());
    });

    test('extras em encaixe vazio são ignorados', () {
      final EdicaoPerfilCubit cubit = criarCubit()..emit(pronto());

      cubit
        ..adicionarExtra('Luvas', AtributoPersonagem.critico)
        ..alterarExtra('Luvas', AtributoPersonagem.critico, '1')
        ..removerExtra('Luvas', AtributoPersonagem.critico);

      expect(cubit.state, pronto());
    });
  });

  group('salvar', () {
    final EdicaoPerfilState completo = pronto(
      nick: ' Nick ',
      personagem: 'Raven',
      classe: 'Blade Master',
      valores: statusCompleto,
      equipamento: const {'Arma': armaA, 'Parte de Cima': cimaA},
    ).copyWith(caminhoFoto: () => '/cache/foto.jpg');

    blocTest<EdicaoPerfilCubit, EdicaoPerfilState>(
      'salva o perfil novo com id vazio, nick sem espaços e peças na ordem dos encaixes',
      setUp: () => when(() => mockPerfilRepository.salvarPerfil(any())).thenAnswer((_) async => perfilSalvo),
      build: criarCubit,
      seed: () => completo,
      act: (cubit) => cubit.salvar(),
      expect: () => [
        completo.copyWith(status: EdicaoPerfilStatus.salvando),
        completo.copyWith(status: EdicaoPerfilStatus.salvo, perfilSalvo: perfilSalvo),
      ],
      verify: (_) => verify(
        () => mockPerfilRepository.salvarPerfil(PerfilPersonagem(
          id: '',
          nick: 'Nick',
          personagem: 'Raven',
          classe: 'Blade Master',
          caminhoFoto: '/cache/foto.jpg',
          status: statusCompleto,
          equipamento: const [cimaA, armaA],
        )),
      ).called(1),
    );

    blocTest<EdicaoPerfilCubit, EdicaoPerfilState>(
      'na edição mantém o id e, sem catálogo, o equipamento original',
      setUp: () => when(() => mockPerfilRepository.salvarPerfil(any())).thenAnswer((_) async => perfilSalvo),
      build: () => criarCubit(perfil: perfilSalvo),
      seed: () => EdicaoPerfilState.de(perfilSalvo).copyWith(status: EdicaoPerfilStatus.pronto),
      act: (cubit) => cubit.salvar(),
      verify: (_) => verify(() => mockPerfilRepository.salvarPerfil(perfilSalvo)).called(1),
    );

    blocTest<EdicaoPerfilCubit, EdicaoPerfilState>(
      'não salva sem os campos obrigatórios nem enquanto já está salvando',
      build: criarCubit,
      act: (cubit) async {
        await cubit.salvar();
        cubit.emit(completo.copyWith(status: EdicaoPerfilStatus.salvando));
        await cubit.salvar();
      },
      expect: () => [completo.copyWith(status: EdicaoPerfilStatus.salvando)],
      verify: (_) => verifyNever(() => mockPerfilRepository.salvarPerfil(any())),
    );

    for (final (String descricao, Object erro, String mensagem) in [
      (
        'perfis corrompidos',
        const PerfisSalvosInvalidos(detalhe: 'x'),
        'Os perfis salvos no aparelho estão corrompidos; não foi possível salvar.',
      ),
      ('erro inesperado', Exception('x'), 'Erro inesperado ao salvar o perfil.'),
    ]) {
      blocTest<EdicaoPerfilCubit, EdicaoPerfilState>(
        'avisa $descricao',
        setUp: () => when(() => mockPerfilRepository.salvarPerfil(any())).thenThrow(erro),
        build: criarCubit,
        seed: () => completo,
        act: (cubit) => cubit.salvar(),
        expect: () => [
          completo.copyWith(status: EdicaoPerfilStatus.salvando),
          completo.copyWith(status: EdicaoPerfilStatus.falha, mensagem: () => mensagem),
        ],
      );
    }
  });
}
