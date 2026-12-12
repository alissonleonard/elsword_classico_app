import 'package:elsword_classico_app/data/data_providers/boss_asset_provider.dart';
import 'package:elsword_classico_app/data/repository/boss_repository.dart';
import 'package:elsword_classico_app/models/boss.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<Boss> bosses;

  setUpAll(() async {
    bosses = await BossRepository(bossAssetProvider: BossAssetProvider()).buscarBosses();
  });

  test('o arquivo tem pelo menos um boss', () {
    expect(bosses, isNotEmpty);
  });

  test('os ids não se repetem', () {
    final List<String> ids = bosses.map((boss) => boss.id).toList();
    final List<String> repetidos = ids.where((id) => ids.indexOf(id) != ids.lastIndexOf(id)).toSet().toList();

    expect(repetidos, isEmpty, reason: 'ids repetidos: $repetidos');
  });

  test('id, nome, região e dungeon não ficam em branco', () {
    final List<String> emBranco = [
      for (final Boss boss in bosses)
        if ([boss.id, boss.nome, boss.regiao, boss.dungeon].any((campo) => campo.trim().isEmpty)) boss.id,
    ];

    expect(emBranco, isEmpty, reason: 'bosses com campo obrigatório em branco: $emBranco');
  });

  test('o nível, quando informado, é positivo', () {
    final List<String> invalidos = [
      for (final Boss boss in bosses)
        if (boss.nivel != null && boss.nivel! < 1) boss.id,
    ];

    expect(invalidos, isEmpty, reason: 'bosses com nível menor que 1: $invalidos');
  });
}
