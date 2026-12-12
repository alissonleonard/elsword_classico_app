import 'dart:convert';

import 'package:elsword_classico_app/app_exceptions.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PerfilLocalProvider {
  static const String chave = 'perfis_personagem';

  Future<List<Map<String, dynamic>>> buscarPerfis() async {
    final SharedPreferences preferencias = await SharedPreferences.getInstance();
    final String? conteudo = preferencias.getString(chave);
    if (conteudo == null) return [];

    final Object? json = jsonDecode(conteudo);
    if (json is! List || json.any((item) => item is! Map<String, dynamic>)) {
      throw const PerfisSalvosInvalidos(detalhe: 'a raiz precisa ser uma lista de objetos');
    }
    return List<Map<String, dynamic>>.from(json);
  }

  Future<void> salvarPerfis(List<Map<String, dynamic>> perfis) async {
    final SharedPreferences preferencias = await SharedPreferences.getInstance();
    await preferencias.setString(chave, jsonEncode(perfis));
  }
}
