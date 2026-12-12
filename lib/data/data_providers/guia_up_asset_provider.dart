import 'dart:convert';

import 'package:elsword_classico_app/app_exceptions.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class GuiaUpAssetProvider {
  static const String arquivo = 'assets/conteudo/guia_up.json';

  final AssetBundle _assetBundle;

  // coverage:ignore-start
  GuiaUpAssetProvider({AssetBundle? assetBundle}) : _assetBundle = assetBundle ?? rootBundle;
  // coverage:ignore-end

  Future<Map<String, dynamic>> buscarGuia() async {
    final String conteudo;
    try {
      conteudo = await _assetBundle.loadString(arquivo);
    } on FlutterError {
      throw const ConteudoArquivoNaoEncontrado(arquivo: arquivo);
    }

    final Object? json = jsonDecode(conteudo);
    if (json is! Map<String, dynamic>) {
      throw const ConteudoFormatoInvalido(arquivo: arquivo, detalhe: 'a raiz do arquivo precisa ser um objeto');
    }
    return json;
  }
}
