import 'dart:convert';

import 'package:elsword_classico_app/app_exceptions.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class PersonagemAssetProvider {
  static const String arquivo = 'assets/conteudo/personagens.json';

  final AssetBundle _assetBundle;

  // coverage:ignore-start
  PersonagemAssetProvider({AssetBundle? assetBundle}) : _assetBundle = assetBundle ?? rootBundle;
  // coverage:ignore-end

  Future<List<Map<String, dynamic>>> buscarPersonagens() async {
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
