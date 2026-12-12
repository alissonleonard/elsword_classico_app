import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class AssetBundleFake extends CachingAssetBundle {
  AssetBundleFake(this.arquivos);

  final Map<String, String> arquivos;

  @override
  Future<ByteData> load(String key) async {
    final String? conteudo = arquivos[key];
    if (conteudo == null) {
      throw FlutterError('Unable to load asset: "$key".');
    }
    return ByteData.sublistView(Uint8List.fromList(utf8.encode(conteudo)));
  }
}
