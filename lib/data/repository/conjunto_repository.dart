import 'package:elsword_classico_app/app_exceptions.dart';
import 'package:elsword_classico_app/data/data_providers/conjunto_asset_provider.dart';
import 'package:elsword_classico_app/models/conjunto.dart';
import 'package:json_annotation/json_annotation.dart';

class ConjuntoRepository {
  final ConjuntoAssetProvider _conjuntoAssetProvider;

  // coverage:ignore-start
  ConjuntoRepository({ConjuntoAssetProvider? conjuntoAssetProvider})
      : _conjuntoAssetProvider = conjuntoAssetProvider ?? ConjuntoAssetProvider();
  // coverage:ignore-end

  Future<List<Conjunto>> buscarConjuntos() async {
    final List<Map<String, dynamic>> conjuntosJson = await _conjuntoAssetProvider.buscarConjuntos();

    final List<Conjunto> conjuntos = [];
    for (int posicao = 0; posicao < conjuntosJson.length; posicao++) {
      try {
        conjuntos.add(Conjunto.fromJson(conjuntosJson[posicao]));
      } on CheckedFromJsonException catch (e) {
        final Object identificacao = conjuntosJson[posicao]['id'] ?? 'posição $posicao';
        throw ConteudoFormatoInvalido(
          arquivo: ConjuntoAssetProvider.arquivo,
          detalhe: 'set "$identificacao", campo "${e.key}": ${e.message ?? e.innerError}',
        );
      }
    }
    return conjuntos;
  }
}
