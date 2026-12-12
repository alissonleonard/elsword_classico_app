import 'package:elsword_classico_app/features/bosses/cubit/bosses_state.dart';
import 'package:elsword_classico_app/models/boss.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('BossesStatusX', () {
    test('cada getter só é verdadeiro para o próprio status', () {
      for (final BossesStatus status in BossesStatus.values) {
        expect(status.isInicial, status == BossesStatus.inicial);
        expect(status.isCarregando, status == BossesStatus.carregando);
        expect(status.isSucesso, status == BossesStatus.sucesso);
        expect(status.isErro, status == BossesStatus.erro);
      }
    });
  });

  group('RegiaoBosses.totalBosses', () {
    test('soma os bosses de todas as dungeons da região', () {
      const RegiaoBosses regiao = RegiaoBosses(
        nome: 'R1',
        dungeons: [
          DungeonBosses(
            nome: '1-1',
            secreta: false,
            bosses: [
              Boss(id: 'a', nome: 'A', regiao: 'R1', dungeon: '1-1', subBoss: true),
              Boss(id: 'b', nome: 'B', regiao: 'R1', dungeon: '1-1'),
            ],
          ),
          DungeonBosses(
            nome: '1-X',
            secreta: true,
            bosses: [Boss(id: 'c', nome: 'C', regiao: 'R1', dungeon: '1-X', secreta: true)],
          ),
        ],
      );

      expect(regiao.totalBosses, 3);
    });

    test('é zero para uma região sem dungeons', () {
      expect(const RegiaoBosses(nome: 'R1', dungeons: []).totalBosses, 0);
    });
  });

  test('BossesState começa inicial, sem regiões e sem mensagem de erro', () {
    const BossesState state = BossesState();

    expect(state.status, BossesStatus.inicial);
    expect(state.regioes, isEmpty);
    expect(state.mensagemErro, isNull);
  });
}
