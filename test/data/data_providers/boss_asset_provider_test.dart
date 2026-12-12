import 'package:elsword_classico_app/app_exceptions.dart';
import 'package:elsword_classico_app/data/data_providers/boss_asset_provider.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test_utils.dart';

void main() {
  BossAssetProvider providerCom(String? conteudo) => BossAssetProvider(
        assetBundle: AssetBundleFake({
          if (conteudo != null) BossAssetProvider.arquivo: conteudo,
        }),
      );

  group('buscarBosses', () {
    test('devolve cada objeto da lista como mapa cru', () async {
      final List<Map<String, dynamic>> bosses = await providerCom(
        '[{"id": "a", "nome": "A"}, {"id": "b"}]',
      ).buscarBosses();

      expect(bosses, [
        {'id': 'a', 'nome': 'A'},
        {'id': 'b'},
      ]);
    });

    test('devolve lista vazia quando o arquivo tem uma lista vazia', () async {
      expect(await providerCom('[]').buscarBosses(), isEmpty);
    });

    test('lança ConteudoArquivoNaoEncontrado quando o asset não existe', () {
      expect(
        providerCom(null).buscarBosses(),
        throwsA(isA<ConteudoArquivoNaoEncontrado>().having((e) => e.arquivo, 'arquivo', BossAssetProvider.arquivo)),
      );
    });

    test('deixa passar FormatException quando o texto não é JSON válido', () {
      expect(
        providerCom('[{"id": "a",}]').buscarBosses(),
        throwsA(isA<FormatException>()),
      );
    });

    test('lança ConteudoFormatoInvalido quando a raiz não é uma lista', () {
      expect(
        providerCom('{"id": "a"}').buscarBosses(),
        throwsA(isA<ConteudoFormatoInvalido>()),
      );
    });

    test('lança ConteudoFormatoInvalido quando algum item da lista não é objeto', () {
      expect(
        providerCom('[{"id": "a"}, "b"]').buscarBosses(),
        throwsA(isA<ConteudoFormatoInvalido>()),
      );
    });
  });
}
