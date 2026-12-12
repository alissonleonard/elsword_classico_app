import 'package:elsword_classico_app/app_exceptions.dart';
import 'package:elsword_classico_app/data/data_providers/boss_asset_provider.dart';
import 'package:elsword_classico_app/data/repository/boss_repository.dart';
import 'package:elsword_classico_app/models/boss.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockBossAssetProvider extends Mock implements BossAssetProvider {}

void main() {
  late MockBossAssetProvider mockBossAssetProvider;
  late BossRepository bossRepository;

  setUp(() {
    mockBossAssetProvider = MockBossAssetProvider();
    bossRepository = BossRepository(bossAssetProvider: mockBossAssetProvider);
  });

  group('buscarBosses', () {
    test('converte os mapas do provider em Boss mantendo a ordem do arquivo', () async {
      when(() => mockBossAssetProvider.buscarBosses()).thenAnswer((_) async => [
            {'id': 'b', 'nome': 'B', 'regiao': 'R', 'dungeon': 'D2', 'nivel': 20},
            {'id': 'a', 'nome': 'A', 'regiao': 'R', 'dungeon': 'D1', 'nivel': 10},
          ]);

      final List<Boss> bosses = await bossRepository.buscarBosses();

      expect(bosses, const [
        Boss(id: 'b', nome: 'B', regiao: 'R', dungeon: 'D2', nivel: 20),
        Boss(id: 'a', nome: 'A', regiao: 'R', dungeon: 'D1', nivel: 10),
      ]);
    });

    test('lança ConteudoFormatoInvalido com o id do boss e o campo inválido', () {
      when(() => mockBossAssetProvider.buscarBosses()).thenAnswer((_) async => [
            {'id': 'a', 'nome': 'A', 'regiao': 'R', 'dungeon': 'D1'},
            {'id': 'b', 'regiao': 'R', 'dungeon': 'D2'},
          ]);

      expect(
        bossRepository.buscarBosses(),
        throwsA(isA<ConteudoFormatoInvalido>()
            .having((e) => e.arquivo, 'arquivo', BossAssetProvider.arquivo)
            .having((e) => e.detalhe, 'detalhe', contains('boss "b", campo "nome"'))),
      );
    });

    test('usa a posição na lista quando o boss inválido não tem id', () {
      when(() => mockBossAssetProvider.buscarBosses()).thenAnswer((_) async => [
            {'nome': 'Sem id', 'regiao': 'R', 'dungeon': 'D1'},
          ]);

      expect(
        bossRepository.buscarBosses(),
        throwsA(isA<ConteudoFormatoInvalido>()
            .having((e) => e.detalhe, 'detalhe', contains('boss "posição 0", campo "id"'))),
      );
    });

    test('repassa as exceptions do provider sem alterar', () {
      when(() => mockBossAssetProvider.buscarBosses())
          .thenThrow(const ConteudoArquivoNaoEncontrado(arquivo: BossAssetProvider.arquivo));

      expect(bossRepository.buscarBosses(), throwsA(isA<ConteudoArquivoNaoEncontrado>()));
    });
  });
}
