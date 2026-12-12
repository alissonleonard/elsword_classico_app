import 'package:elsword_classico_app/models/boss.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:json_annotation/json_annotation.dart';

void main() {
  group('Boss.fromJson', () {
    test('lê todos os campos do JSON', () {
      final Boss boss = Boss.fromJson(const {
        'id': 'boss_1',
        'nome': 'Boss 1',
        'regiao': 'Região 1',
        'dungeon': 'Dungeon 1-1',
        'sub_boss': true,
        'secreta': true,
        'nivel': 10,
        'descricao': 'Descrição do boss',
        'mecanicas': ['Ataque giratório'],
        'dicas': ['Fique atrás dele'],
        'drops': ['Espada'],
      });

      expect(
        boss,
        const Boss(
          id: 'boss_1',
          nome: 'Boss 1',
          regiao: 'Região 1',
          dungeon: 'Dungeon 1-1',
          subBoss: true,
          secreta: true,
          nivel: 10,
          descricao: 'Descrição do boss',
          mecanicas: ['Ataque giratório'],
          dicas: ['Fique atrás dele'],
          drops: ['Espada'],
        ),
      );
    });

    test('usa falso nas flags, nulo nos campos opcionais e lista vazia nas listas ausentes', () {
      final Boss boss = Boss.fromJson(const {
        'id': 'boss_2',
        'nome': 'Boss 2',
        'regiao': 'Região 1',
        'dungeon': 'Dungeon 1-2',
      });

      expect(boss.subBoss, isFalse);
      expect(boss.secreta, isFalse);
      expect(boss.nivel, isNull);
      expect(boss.descricao, isNull);
      expect(boss.mecanicas, isEmpty);
      expect(boss.dicas, isEmpty);
      expect(boss.drops, isEmpty);
    });

    test('lança CheckedFromJsonException apontando o campo obrigatório ausente', () {
      expect(
        () => Boss.fromJson(const {
          'id': 'boss_3',
          'regiao': 'Região 1',
          'dungeon': 'Dungeon 1-3',
        }),
        throwsA(isA<CheckedFromJsonException>().having((e) => e.key, 'key', 'nome')),
      );
    });

    test('lança CheckedFromJsonException quando o nível não é um número inteiro', () {
      expect(
        () => Boss.fromJson(const {
          'id': 'boss_4',
          'nome': 'Boss 4',
          'regiao': 'Região 1',
          'dungeon': 'Dungeon 1-4',
          'nivel': '10',
        }),
        throwsA(isA<CheckedFromJsonException>().having((e) => e.key, 'key', 'nivel')),
      );
    });
  });

  test('dois bosses com os mesmos dados são iguais', () {
    const Boss boss = Boss(id: 'a', nome: 'A', regiao: 'R', dungeon: 'D', drops: ['X']);
    const Boss outro = Boss(id: 'a', nome: 'A', regiao: 'R', dungeon: 'D', drops: ['X']);

    expect(boss, outro);
  });
}
