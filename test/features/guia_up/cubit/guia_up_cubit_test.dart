import 'package:bloc_test/bloc_test.dart';
import 'package:elsword_classico_app/app_exceptions.dart';
import 'package:elsword_classico_app/data/repository/guia_up_repository.dart';
import 'package:elsword_classico_app/features/guia_up/cubit/guia_up_cubit.dart';
import 'package:elsword_classico_app/features/guia_up/cubit/guia_up_state.dart';
import 'package:elsword_classico_app/models/guia_up.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockGuiaUpRepository extends Mock implements GuiaUpRepository {}

void main() {
  late MockGuiaUpRepository mockGuiaUpRepository;

  const GuiaUp guia = GuiaUp(
    temposAteNivelMaximo: [TempoGuia(grupo: 'Solo', tempo: '4h00'), TempoGuia(grupo: 'Duo', tempo: '3h00')],
    partes: [
      ParteGuia(nome: 'Lurensia', regioes: [
        RegiaoGuia(id: 'ruben', nome: 'Ruben', etapas: [
          EtapaGuia(nivelMinimo: 2, nivelMaximo: 9, onde: 'Field de Ruben', local: 'Lago de Noah'),
        ]),
        RegiaoGuia(id: 'elder', nome: 'Elder', etapas: [
          EtapaGuia(nivelMinimo: 9, nivelMaximo: 15, onde: '1º Field de Elder', local: 'Ponte'),
        ]),
      ]),
    ],
  );

  final GuiaUpState carregado = GuiaUpState(status: GuiaUpStatus.sucesso, guia: guia, passos: guia.passos);

  setUp(() {
    mockGuiaUpRepository = MockGuiaUpRepository();
  });

  GuiaUpCubit criarCubit() => GuiaUpCubit(guiaUpRepository: mockGuiaUpRepository);

  test('começa no estado inicial, no nível 1, sem guia', () {
    expect(criarCubit().state, const GuiaUpState());
  });

  group('carregarGuia', () {
    blocTest<GuiaUpCubit, GuiaUpState>(
      'emite carregando e depois sucesso com o guia e os passos, no nível 1',
      setUp: () => when(() => mockGuiaUpRepository.buscarGuia()).thenAnswer((_) async => guia),
      build: criarCubit,
      act: (cubit) => cubit.carregarGuia(),
      expect: () => [const GuiaUpState(status: GuiaUpStatus.carregando), carregado],
    );

    final Map<String, Exception> erros = {
      'Não foi possível encontrar o guia de up.':
          const ConteudoArquivoNaoEncontrado(arquivo: 'assets/conteudo/guia_up.json'),
      'O guia de up tem um erro: campo "x".':
          const ConteudoFormatoInvalido(arquivo: 'assets/conteudo/guia_up.json', detalhe: 'campo "x"'),
      'O guia de up não é um JSON válido.': const FormatException('json'),
      'Erro inesperado ao carregar o guia de up.': Exception('outro'),
    };

    erros.forEach((mensagem, excecao) {
      blocTest<GuiaUpCubit, GuiaUpState>(
        'traduz ${excecao.runtimeType} em "$mensagem"',
        setUp: () => when(() => mockGuiaUpRepository.buscarGuia()).thenThrow(excecao),
        build: criarCubit,
        act: (cubit) => cubit.carregarGuia(),
        expect: () => [
          const GuiaUpState(status: GuiaUpStatus.carregando),
          GuiaUpState(status: GuiaUpStatus.erro, mensagemErro: mensagem),
        ],
      );
    });
  });

  group('nível', () {
    blocTest<GuiaUpCubit, GuiaUpState>(
      'selecionarNivel troca o nível dentro do guia',
      build: criarCubit,
      seed: () => carregado,
      act: (cubit) => cubit.selecionarNivel(10),
      expect: () => [carregado.copyWith(status: GuiaUpStatus.nivelAlterado, nivel: 10)],
    );

    blocTest<GuiaUpCubit, GuiaUpState>(
      'aumentarNivel e diminuirNivel andam de um em um',
      build: criarCubit,
      seed: () => carregado.copyWith(nivel: 5),
      act: (cubit) => cubit
        ..aumentarNivel()
        ..diminuirNivel()
        ..diminuirNivel(),
      expect: () => [
        carregado.copyWith(status: GuiaUpStatus.nivelAlterado, nivel: 6),
        carregado.copyWith(status: GuiaUpStatus.nivelAlterado, nivel: 5),
        carregado.copyWith(status: GuiaUpStatus.nivelAlterado, nivel: 4),
      ],
    );

    blocTest<GuiaUpCubit, GuiaUpState>(
      'ignora níveis abaixo de 1 e acima do fim do guia',
      build: criarCubit,
      seed: () => carregado,
      act: (cubit) => cubit
        ..diminuirNivel()
        ..selecionarNivel(16),
      expect: () => const <GuiaUpState>[],
    );

    blocTest<GuiaUpCubit, GuiaUpState>(
      'ignora troca de nível antes de o guia carregar',
      build: criarCubit,
      act: (cubit) => cubit.selecionarNivel(1),
      expect: () => const <GuiaUpState>[],
    );

    blocTest<GuiaUpCubit, GuiaUpState>(
      'irParaPasso leva ao nível em que a etapa começa',
      build: criarCubit,
      seed: () => carregado,
      act: (cubit) => cubit.irParaPasso(1),
      expect: () => [carregado.copyWith(status: GuiaUpStatus.nivelAlterado, nivel: 9)],
    );

    blocTest<GuiaUpCubit, GuiaUpState>(
      'irParaPasso ignora índice fora da lista',
      build: criarCubit,
      seed: () => carregado,
      act: (cubit) => cubit
        ..irParaPasso(-1)
        ..irParaPasso(2),
      expect: () => const <GuiaUpState>[],
    );
  });

  group('selecionarGrupo', () {
    blocTest<GuiaUpCubit, GuiaUpState>(
      'troca o tamanho de grupo',
      build: criarCubit,
      seed: () => carregado,
      act: (cubit) => cubit.selecionarGrupo(1),
      expect: () => [carregado.copyWith(status: GuiaUpStatus.grupoAlterado, indiceGrupo: 1)],
    );

    blocTest<GuiaUpCubit, GuiaUpState>(
      'ignora índice fora da lista de tempos',
      build: criarCubit,
      seed: () => carregado,
      act: (cubit) => cubit
        ..selecionarGrupo(-1)
        ..selecionarGrupo(2),
      expect: () => const <GuiaUpState>[],
    );
  });
}
