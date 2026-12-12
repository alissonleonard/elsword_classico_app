import 'package:bloc_test/bloc_test.dart';
import 'package:elsword_classico_app/app_exceptions.dart';
import 'package:elsword_classico_app/data/repository/perfil_repository.dart';
import 'package:elsword_classico_app/features/perfil_personagem/cubit/perfis_cubit.dart';
import 'package:elsword_classico_app/features/perfil_personagem/cubit/perfis_state.dart';
import 'package:elsword_classico_app/models/perfil_personagem.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockPerfilRepository extends Mock implements PerfilRepository {}

void main() {
  late MockPerfilRepository mockPerfilRepository;

  const PerfilPersonagem perfilA = PerfilPersonagem(id: 'a', nick: 'A', classe: 'X', status: StatusPersonagem());
  const PerfilPersonagem perfilB = PerfilPersonagem(id: 'b', nick: 'B', classe: 'Y', status: StatusPersonagem());

  setUp(() {
    mockPerfilRepository = MockPerfilRepository();
  });

  PerfisCubit criarCubit() => PerfisCubit(perfilRepository: mockPerfilRepository);

  test('começa no estado inicial, sem perfis', () {
    expect(criarCubit().state, const PerfisState());
  });

  test('cada getter de status só é verdadeiro para o próprio status', () {
    for (final PerfisStatus status in PerfisStatus.values) {
      expect(status.isInicial, status == PerfisStatus.inicial);
      expect(status.isCarregando, status == PerfisStatus.carregando);
      expect(status.isSucesso, status == PerfisStatus.sucesso);
      expect(status.isErro, status == PerfisStatus.erro);
    }
  });

  group('carregarPerfis', () {
    blocTest<PerfisCubit, PerfisState>(
      'emite os perfis na ordem do repository',
      setUp: () => when(() => mockPerfilRepository.buscarPerfis()).thenAnswer((_) async => [perfilB, perfilA]),
      build: criarCubit,
      act: (cubit) => cubit.carregarPerfis(),
      expect: () => const [
        PerfisState(status: PerfisStatus.carregando),
        PerfisState(status: PerfisStatus.sucesso, perfis: [perfilB, perfilA]),
      ],
    );

    blocTest<PerfisCubit, PerfisState>(
      'emite erro quando os perfis salvos estão corrompidos',
      setUp: () =>
          when(() => mockPerfilRepository.buscarPerfis()).thenThrow(const PerfisSalvosInvalidos(detalhe: 'x')),
      build: criarCubit,
      act: (cubit) => cubit.carregarPerfis(),
      expect: () => const [
        PerfisState(status: PerfisStatus.carregando),
        PerfisState(
          status: PerfisStatus.erro,
          mensagemErro: 'Os perfis salvos no aparelho estão corrompidos e não puderam ser lidos.',
        ),
      ],
    );

    blocTest<PerfisCubit, PerfisState>(
      'emite erro genérico para falha inesperada',
      setUp: () => when(() => mockPerfilRepository.buscarPerfis()).thenThrow(Exception('x')),
      build: criarCubit,
      act: (cubit) => cubit.carregarPerfis(),
      expect: () => const [
        PerfisState(status: PerfisStatus.carregando),
        PerfisState(status: PerfisStatus.erro, mensagemErro: 'Erro inesperado ao carregar os perfis.'),
      ],
    );
  });

  group('excluirPerfil', () {
    blocTest<PerfisCubit, PerfisState>(
      'exclui e mostra a lista atualizada, sem esvaziar a lista no meio',
      setUp: () {
        when(() => mockPerfilRepository.excluirPerfil('a')).thenAnswer((_) async {});
        when(() => mockPerfilRepository.buscarPerfis()).thenAnswer((_) async => [perfilB]);
      },
      build: criarCubit,
      seed: () => const PerfisState(status: PerfisStatus.sucesso, perfis: [perfilA, perfilB]),
      act: (cubit) => cubit.excluirPerfil('a'),
      expect: () => const [
        PerfisState(status: PerfisStatus.carregando, perfis: [perfilA, perfilB]),
        PerfisState(status: PerfisStatus.sucesso, perfis: [perfilB]),
      ],
      verify: (_) => verify(() => mockPerfilRepository.excluirPerfil('a')).called(1),
    );

    blocTest<PerfisCubit, PerfisState>(
      'emite erro quando os perfis salvos estão corrompidos',
      setUp: () => when(() => mockPerfilRepository.excluirPerfil(any()))
          .thenThrow(const PerfisSalvosInvalidos(detalhe: 'x')),
      build: criarCubit,
      seed: () => const PerfisState(status: PerfisStatus.sucesso, perfis: [perfilA]),
      act: (cubit) => cubit.excluirPerfil('a'),
      expect: () => const [
        PerfisState(status: PerfisStatus.carregando, perfis: [perfilA]),
        PerfisState(
          status: PerfisStatus.erro,
          mensagemErro: 'Os perfis salvos no aparelho estão corrompidos e não puderam ser lidos.',
        ),
      ],
    );

    blocTest<PerfisCubit, PerfisState>(
      'emite erro genérico de exclusão para falha inesperada',
      setUp: () => when(() => mockPerfilRepository.excluirPerfil(any())).thenThrow(Exception('x')),
      build: criarCubit,
      seed: () => const PerfisState(status: PerfisStatus.sucesso, perfis: [perfilA]),
      act: (cubit) => cubit.excluirPerfil('a'),
      expect: () => const [
        PerfisState(status: PerfisStatus.carregando, perfis: [perfilA]),
        PerfisState(status: PerfisStatus.erro, mensagemErro: 'Erro inesperado ao excluir o perfil.'),
      ],
    );
  });
}
