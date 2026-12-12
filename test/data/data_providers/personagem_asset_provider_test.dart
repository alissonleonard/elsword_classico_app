import 'package:elsword_classico_app/app_exceptions.dart';
import 'package:elsword_classico_app/data/data_providers/personagem_asset_provider.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test_utils.dart';

void main() {
  PersonagemAssetProvider providerCom(String? conteudo) => PersonagemAssetProvider(
        assetBundle: AssetBundleFake({
          if (conteudo != null) PersonagemAssetProvider.arquivo: conteudo,
        }),
      );

  group('buscarPersonagens', () {
    test('devolve cada objeto da lista como mapa cru', () async {
      final List<Map<String, dynamic>> personagens = await providerCom(
        '[{"id": "raven", "classes": []}, {"id": "eve"}]',
      ).buscarPersonagens();

      expect(personagens, [
        {'id': 'raven', 'classes': []},
        {'id': 'eve'},
      ]);
    });

    test('lança ConteudoArquivoNaoEncontrado quando o asset não existe', () {
      expect(
        providerCom(null).buscarPersonagens(),
        throwsA(
          isA<ConteudoArquivoNaoEncontrado>().having((e) => e.arquivo, 'arquivo', PersonagemAssetProvider.arquivo),
        ),
      );
    });

    test('deixa passar FormatException quando o texto não é JSON válido', () {
      expect(providerCom('[{"id": "a",}]').buscarPersonagens(), throwsA(isA<FormatException>()));
    });

    test('lança ConteudoFormatoInvalido quando a raiz não é uma lista de objetos', () {
      expect(providerCom('{"id": "a"}').buscarPersonagens(), throwsA(isA<ConteudoFormatoInvalido>()));
      expect(providerCom('[{"id": "a"}, 1]').buscarPersonagens(), throwsA(isA<ConteudoFormatoInvalido>()));
    });
  });
}
