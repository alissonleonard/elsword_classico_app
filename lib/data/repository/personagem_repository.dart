import 'package:elsword_classico_app/app_exceptions.dart';
import 'package:elsword_classico_app/data/data_providers/personagem_asset_provider.dart';
import 'package:elsword_classico_app/models/personagem.dart';
import 'package:json_annotation/json_annotation.dart';

class PersonagemRepository {
  final PersonagemAssetProvider _personagemAssetProvider;

  // coverage:ignore-start
  PersonagemRepository({PersonagemAssetProvider? personagemAssetProvider})
      : _personagemAssetProvider = personagemAssetProvider ?? PersonagemAssetProvider();
  // coverage:ignore-end

  Future<List<Personagem>> buscarPersonagens() async {
    final List<Map<String, dynamic>> personagensJson = await _personagemAssetProvider.buscarPersonagens();

    final List<Personagem> personagens = [];
    for (int posicao = 0; posicao < personagensJson.length; posicao++) {
      try {
        personagens.add(Personagem.fromJson(personagensJson[posicao]));
      } on CheckedFromJsonException catch (e) {
        final Object identificacao = personagensJson[posicao]['id'] ?? 'posição $posicao';
        throw ConteudoFormatoInvalido(
          arquivo: PersonagemAssetProvider.arquivo,
          detalhe: 'personagem "$identificacao", campo "${e.key}": ${e.message ?? e.innerError}',
        );
      }
    }
    return personagens;
  }
}
