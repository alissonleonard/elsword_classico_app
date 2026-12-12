import 'package:elsword_classico_app/app_exceptions.dart';
import 'package:elsword_classico_app/data/data_providers/guia_up_asset_provider.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test_utils.dart';

void main() {
  GuiaUpAssetProvider providerCom(String? conteudo) => GuiaUpAssetProvider(
        assetBundle: AssetBundleFake({
          if (conteudo != null) GuiaUpAssetProvider.arquivo: conteudo,
        }),
      );

  group('buscarGuia', () {
    test('devolve o objeto cru do JSON', () async {
      expect(await providerCom('{"partes": [], "dica_grupo": "x"}').buscarGuia(), {'partes': [], 'dica_grupo': 'x'});
    });

    test('lança ConteudoArquivoNaoEncontrado quando o asset não existe', () {
      expect(
        providerCom(null).buscarGuia(),
        throwsA(isA<ConteudoArquivoNaoEncontrado>().having((e) => e.arquivo, 'arquivo', GuiaUpAssetProvider.arquivo)),
      );
    });

    test('deixa passar FormatException quando o texto não é JSON válido', () {
      expect(providerCom('{"partes": [],}').buscarGuia(), throwsA(isA<FormatException>()));
    });

    test('lança ConteudoFormatoInvalido quando a raiz não é um objeto', () {
      expect(providerCom('[]').buscarGuia(), throwsA(isA<ConteudoFormatoInvalido>()));
      expect(providerCom('"guia"').buscarGuia(), throwsA(isA<ConteudoFormatoInvalido>()));
    });
  });
}
