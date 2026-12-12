import 'package:elsword_classico_app/app_exceptions.dart';
import 'package:elsword_classico_app/data/data_providers/guia_up_asset_provider.dart';
import 'package:elsword_classico_app/models/guia_up.dart';
import 'package:json_annotation/json_annotation.dart';

class GuiaUpRepository {
  final GuiaUpAssetProvider _guiaUpAssetProvider;

  // coverage:ignore-start
  GuiaUpRepository({GuiaUpAssetProvider? guiaUpAssetProvider})
      : _guiaUpAssetProvider = guiaUpAssetProvider ?? GuiaUpAssetProvider();
  // coverage:ignore-end

  Future<GuiaUp> buscarGuia() async {
    final Map<String, dynamic> guiaJson = await _guiaUpAssetProvider.buscarGuia();
    try {
      return GuiaUp.fromJson(guiaJson);
    } on CheckedFromJsonException catch (e) {
      throw ConteudoFormatoInvalido(
        arquivo: GuiaUpAssetProvider.arquivo,
        detalhe: '${e.className}, campo "${e.key}": ${e.message ?? e.innerError}',
      );
    }
  }
}
