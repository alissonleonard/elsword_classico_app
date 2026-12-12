import 'package:elsword_classico_app/app_exceptions.dart';
import 'package:elsword_classico_app/data/data_providers/boss_asset_provider.dart';
import 'package:elsword_classico_app/models/boss.dart';
import 'package:json_annotation/json_annotation.dart';

class BossRepository {
  final BossAssetProvider _bossAssetProvider;

  // coverage:ignore-start
  BossRepository({BossAssetProvider? bossAssetProvider})
      : _bossAssetProvider = bossAssetProvider ?? BossAssetProvider();
  // coverage:ignore-end

  Future<List<Boss>> buscarBosses() async {
    final List<Map<String, dynamic>> bossesJson = await _bossAssetProvider.buscarBosses();

    final List<Boss> bosses = [];
    for (int posicao = 0; posicao < bossesJson.length; posicao++) {
      try {
        bosses.add(Boss.fromJson(bossesJson[posicao]));
      } on CheckedFromJsonException catch (e) {
        final Object identificacao = bossesJson[posicao]['id'] ?? 'posição $posicao';
        throw ConteudoFormatoInvalido(
          arquivo: BossAssetProvider.arquivo,
          detalhe: 'boss "$identificacao", campo "${e.key}": ${e.message ?? e.innerError}',
        );
      }
    }
    return bosses;
  }
}
