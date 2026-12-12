import 'dart:convert';

import 'package:elsword_classico_app/app_exceptions.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class ConjuntoAssetProvider {
  static const String arquivo = 'assets/conteudo/conjuntos.json';

  final AssetBundle _assetBundle;

  // coverage:ignore-start
  ConjuntoAssetProvider({AssetBundle? assetBundle}) : _assetBundle = assetBundle ?? rootBundle;
  // coverage:ignore-end

  Future<List<Map<String, dynamic>>> buscarConjuntos() async {
    final String conteudo;
    try {
      conteudo = await _assetBundle.loadString(arquivo);
    } on FlutterError {
      throw const ConteudoArquivoNaoEncontrado(arquivo: arquivo);
    }

    final Object? json = jsonDecode(conteudo);
    if (json is! List || json.any((item) => item is! Map<String, dynamic>)) {
      throw const ConteudoFormatoInvalido(
        arquivo: arquivo,
        detalhe: 'a raiz do arquivo precisa ser uma lista de objetos',
      );
    }

    return List<Map<String, dynamic>>.from(json);
  }
}
