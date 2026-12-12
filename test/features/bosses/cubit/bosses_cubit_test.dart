import 'package:bloc_test/bloc_test.dart';
import 'package:elsword_classico_app/app_exceptions.dart';
import 'package:elsword_classico_app/data/repository/boss_repository.dart';
import 'package:elsword_classico_app/features/bosses/cubit/bosses_cubit.dart';
import 'package:elsword_classico_app/features/bosses/cubit/bosses_state.dart';
import 'package:elsword_classico_app/models/boss.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockBossRepository extends Mock implements BossRepository {}

void main() {
  late MockBossRepository mockBossRepository;

  setUp(() {
    mockBossRepository = MockBossRepository();
  });

  BossesCubit criarCubit() => BossesCubit(bossRepository: mockBossRepository);

  test('começa no estado inicial, sem regiões', () {
    expect(criarCubit().state, const BossesState());
  });

  group('carregarBosses', () {
    const Boss finalR1D1 = Boss(id: 'f1', nome: 'Final 1-1', regiao: 'R1', dungeon: '1-1');
    const Boss subR1D1 = Boss(id: 's1', nome: 'Sub 1-1', regiao: 'R1', dungeon: '1-1', subBoss: true);
    const Boss secretaR1 = Boss(id: 'x1', nome: 'Secreta 1', regiao: 'R1', dungeon: '1-X', secreta: true);
    const Boss finalR1D2 = Boss(id: 'f2', nome: 'Final 1-2', regiao: 'R1', dungeon: '1-2');
    const Boss finalR2D1 = Boss(id: 'f3', nome: 'Final 2-1', regiao: 'R2', dungeon: '2-1');

    blocTest<BossesCubit, BossesState>(
      'agrupa por região e dungeon: sub-boss antes do final e secretas no fim da região',
      setUp: () {
        when(() => mockBossRepository.buscarBosses())
            .thenAnswer((_) async => [finalR1D1, subR1D1, secretaR1, finalR1D2, finalR2D1]);
      },
      build: criarCubit,
      act: (cubit) => cubit.carregarBosses(),
      expect: () => const [
        BossesState(status: BossesStatus.carregando),
        BossesState(
          status: BossesStatus.sucesso,
          regioes: [
            RegiaoBosses(
              nome: 'R1',
              dungeons: [
                DungeonBosses(nome: '1-1', secreta: false, bosses: [subR1D1, finalR1D1]),
                DungeonBosses(nome: '1-2', secreta: false, bosses: [finalR1D2]),
                DungeonBosses(nome: '1-X', secreta: true, bosses: [secretaR1]),
              ],
            ),
            RegiaoBosses(
              nome: 'R2',
              dungeons: [
                DungeonBosses(nome: '2-1', secreta: false, bosses: [finalR2D1]),
              ],
            ),
          ],
        ),
      ],
    );

    blocTest<BossesCubit, BossesState>(
      'emite sucesso sem regiões quando o arquivo não tem bosses',
      setUp: () {
        when(() => mockBossRepository.buscarBosses()).thenAnswer((_) async => []);
      },
      build: criarCubit,
      act: (cubit) => cubit.carregarBosses(),
      expect: () => const [
        BossesState(status: BossesStatus.carregando),
        BossesState(status: BossesStatus.sucesso),
      ],
    );

    blocTest<BossesCubit, BossesState>(
      'emite erro quando o arquivo de bosses não existe',
      setUp: () {
        when(() => mockBossRepository.buscarBosses())
            .thenThrow(const ConteudoArquivoNaoEncontrado(arquivo: 'bosses.json'));
      },
      build: criarCubit,
      act: (cubit) => cubit.carregarBosses(),
      expect: () => const [
        BossesState(status: BossesStatus.carregando),
        BossesState(status: BossesStatus.erro, mensagemErro: 'Não foi possível encontrar a lista de bosses.'),
      ],
    );

    blocTest<BossesCubit, BossesState>(
      'emite erro com o detalhe quando um boss do arquivo está inválido',
      setUp: () {
        when(() => mockBossRepository.buscarBosses()).thenThrow(
          const ConteudoFormatoInvalido(arquivo: 'bosses.json', detalhe: 'boss "a", campo "nome"'),
        );
      },
      build: criarCubit,
      act: (cubit) => cubit.carregarBosses(),
      expect: () => const [
        BossesState(status: BossesStatus.carregando),
        BossesState(
          status: BossesStatus.erro,
          mensagemErro: 'A lista de bosses tem um erro: boss "a", campo "nome".',
        ),
      ],
    );

    blocTest<BossesCubit, BossesState>(
      'emite erro quando o arquivo não é um JSON válido',
      setUp: () {
        when(() => mockBossRepository.buscarBosses()).thenThrow(const FormatException('vírgula sobrando'));
      },
      build: criarCubit,
      act: (cubit) => cubit.carregarBosses(),
      expect: () => const [
        BossesState(status: BossesStatus.carregando),
        BossesState(status: BossesStatus.erro, mensagemErro: 'A lista de bosses não é um JSON válido.'),
      ],
    );

    blocTest<BossesCubit, BossesState>(
      'emite erro genérico para falhas inesperadas',
      setUp: () {
        when(() => mockBossRepository.buscarBosses()).thenThrow(Exception('falha'));
      },
      build: criarCubit,
      act: (cubit) => cubit.carregarBosses(),
      expect: () => const [
        BossesState(status: BossesStatus.carregando),
        BossesState(status: BossesStatus.erro, mensagemErro: 'Erro inesperado ao carregar os bosses.'),
      ],
    );

    blocTest<BossesCubit, BossesState>(
      'ao recarregar depois de um erro, limpa a mensagem antiga',
      setUp: () {
        when(() => mockBossRepository.buscarBosses()).thenAnswer((_) async => [finalR2D1]);
      },
      build: criarCubit,
      seed: () => const BossesState(status: BossesStatus.erro, mensagemErro: 'Erro anterior'),
      act: (cubit) => cubit.carregarBosses(),
      expect: () => const [
        BossesState(status: BossesStatus.carregando),
        BossesState(
          status: BossesStatus.sucesso,
          regioes: [
            RegiaoBosses(
              nome: 'R2',
              dungeons: [
                DungeonBosses(nome: '2-1', secreta: false, bosses: [finalR2D1]),
              ],
            ),
          ],
        ),
      ],
    );
  });
}
