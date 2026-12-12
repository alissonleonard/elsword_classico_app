import 'package:elsword_classico_app/app_exceptions.dart';
import 'package:elsword_classico_app/data/data_providers/conjunto_asset_provider.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test_utils.dart';

void main() {
  ConjuntoAssetProvider providerCom(String? conteudo) => ConjuntoAssetProvider(
        assetBundle: AssetBundleFake({
          if (conteudo != null) ConjuntoAssetProvider.arquivo: conteudo,
        }),
      );

  group('buscarConjuntos', () {
    test('devolve cada objeto da lista como mapa cru', () async {
      final List<Map<String, dynamic>> conjuntos = await providerCom(
        '[{"id": "a", "pecas": []}, {"id": "b"}]',
      ).buscarConjuntos();

      expect(conjuntos, [
        {'id': 'a', 'pecas': []},
        {'id': 'b'},
      ]);
    });

    test('lança ConteudoArquivoNaoEncontrado quando o asset não existe', () {
      expect(
        providerCom(null).buscarConjuntos(),
        throwsA(isA<ConteudoArquivoNaoEncontrado>().having((e) => e.arquivo, 'arquivo', ConjuntoAssetProvider.arquivo)),
      );
    });

    test('deixa passar FormatException quando o texto não é JSON válido', () {
      expect(providerCom('[{"id": "a",}]').buscarConjuntos(), throwsA(isA<FormatException>()));
    });

    test('lança ConteudoFormatoInvalido quando a raiz não é uma lista de objetos', () {
      expect(providerCom('{"id": "a"}').buscarConjuntos(), throwsA(isA<ConteudoFormatoInvalido>()));
      expect(providerCom('[{"id": "a"}, 1]').buscarConjuntos(), throwsA(isA<ConteudoFormatoInvalido>()));
    });
  });
}
