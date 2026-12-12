import 'package:bloc_test/bloc_test.dart';
import 'package:elsword_classico_app/app_exceptions.dart';
import 'package:elsword_classico_app/data/repository/conjunto_repository.dart';
import 'package:elsword_classico_app/features/conjuntos/cubit/conjuntos_cubit.dart';
import 'package:elsword_classico_app/features/conjuntos/cubit/conjuntos_state.dart';
import 'package:elsword_classico_app/models/conjunto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockConjuntoRepository extends Mock implements ConjuntoRepository {}

void main() {
  late MockConjuntoRepository mockConjuntoRepository;

  setUp(() {
    mockConjuntoRepository = MockConjuntoRepository();
  });

  ConjuntosCubit criarCubit() => ConjuntosCubit(conjuntoRepository: mockConjuntoRepository);

  test('começa no estado inicial, sem grupos', () {
    expect(criarCubit().state, const ConjuntosState());
  });

  group('carregarConjuntos', () {
    const Conjunto raid1 = Conjunto(id: 'r1', nome: 'Raid 1', categoria: CategoriaConjunto.raid, pecas: []);
    const Conjunto secreta1 = Conjunto(id: 's1', nome: 'Secreta 1', categoria: CategoriaConjunto.secreta, pecas: []);
    const Conjunto secreta2 = Conjunto(id: 's2', nome: 'Secreta 2', categoria: CategoriaConjunto.secreta, pecas: []);

    blocTest<ConjuntosCubit, ConjuntosState>(
      'agrupa por categoria na ordem do enum, mantém a ordem do arquivo e omite categorias vazias',
      setUp: () {
        when(() => mockConjuntoRepository.buscarConjuntos()).thenAnswer((_) async => [raid1, secreta1, secreta2]);
      },
      build: criarCubit,
      act: (cubit) => cubit.carregarConjuntos(),
      expect: () => const [
        ConjuntosState(status: ConjuntosStatus.carregando),
        ConjuntosState(
          status: ConjuntosStatus.sucesso,
          grupos: [
            GrupoConjuntos(categoria: CategoriaConjunto.secreta, conjuntos: [secreta1, secreta2]),
            GrupoConjuntos(categoria: CategoriaConjunto.raid, conjuntos: [raid1]),
          ],
        ),
      ],
    );

    blocTest<ConjuntosCubit, ConjuntosState>(
      'emite sucesso sem grupos quando o arquivo não tem sets',
      setUp: () {
        when(() => mockConjuntoRepository.buscarConjuntos()).thenAnswer((_) async => []);
      },
      build: criarCubit,
      act: (cubit) => cubit.carregarConjuntos(),
      expect: () => const [
        ConjuntosState(status: ConjuntosStatus.carregando),
        ConjuntosState(status: ConjuntosStatus.sucesso),
      ],
    );

    blocTest<ConjuntosCubit, ConjuntosState>(
      'emite erro quando o arquivo de sets não existe',
      setUp: () {
        when(() => mockConjuntoRepository.buscarConjuntos())
            .thenThrow(const ConteudoArquivoNaoEncontrado(arquivo: 'conjuntos.json'));
      },
      build: criarCubit,
      act: (cubit) => cubit.carregarConjuntos(),
      expect: () => const [
        ConjuntosState(status: ConjuntosStatus.carregando),
        ConjuntosState(status: ConjuntosStatus.erro, mensagemErro: 'Não foi possível encontrar a lista de sets.'),
      ],
    );

    blocTest<ConjuntosCubit, ConjuntosState>(
      'emite erro com o detalhe quando um set do arquivo está inválido',
      setUp: () {
        when(() => mockConjuntoRepository.buscarConjuntos()).thenThrow(
          const ConteudoFormatoInvalido(arquivo: 'conjuntos.json', detalhe: 'set "a", campo "pecas"'),
        );
      },
      build: criarCubit,
      act: (cubit) => cubit.carregarConjuntos(),
      expect: () => const [
        ConjuntosState(status: ConjuntosStatus.carregando),
        ConjuntosState(
          status: ConjuntosStatus.erro,
          mensagemErro: 'A lista de sets tem um erro: set "a", campo "pecas".',
        ),
      ],
    );

    blocTest<ConjuntosCubit, ConjuntosState>(
      'emite erro quando o arquivo não é um JSON válido',
      setUp: () {
        when(() => mockConjuntoRepository.buscarConjuntos()).thenThrow(const FormatException('vírgula sobrando'));
      },
      build: criarCubit,
      act: (cubit) => cubit.carregarConjuntos(),
      expect: () => const [
        ConjuntosState(status: ConjuntosStatus.carregando),
        ConjuntosState(status: ConjuntosStatus.erro, mensagemErro: 'A lista de sets não é um JSON válido.'),
      ],
    );

    blocTest<ConjuntosCubit, ConjuntosState>(
      'emite erro genérico para falhas inesperadas',
      setUp: () {
        when(() => mockConjuntoRepository.buscarConjuntos()).thenThrow(Exception('falha'));
      },
      build: criarCubit,
      act: (cubit) => cubit.carregarConjuntos(),
      expect: () => const [
        ConjuntosState(status: ConjuntosStatus.carregando),
        ConjuntosState(status: ConjuntosStatus.erro, mensagemErro: 'Erro inesperado ao carregar os sets.'),
      ],
    );

    blocTest<ConjuntosCubit, ConjuntosState>(
      'ao recarregar depois de um erro, limpa a mensagem antiga',
      setUp: () {
        when(() => mockConjuntoRepository.buscarConjuntos()).thenAnswer((_) async => [raid1]);
      },
      build: criarCubit,
      seed: () => const ConjuntosState(status: ConjuntosStatus.erro, mensagemErro: 'Erro anterior'),
      act: (cubit) => cubit.carregarConjuntos(),
      expect: () => const [
        ConjuntosState(status: ConjuntosStatus.carregando),
        ConjuntosState(
          status: ConjuntosStatus.sucesso,
          grupos: [
            GrupoConjuntos(categoria: CategoriaConjunto.raid, conjuntos: [raid1]),
          ],
        ),
      ],
    );
  });
}
