import 'package:elsword_classico_app/data/data_providers/personagem_asset_provider.dart';
import 'package:elsword_classico_app/data/repository/personagem_repository.dart';
import 'package:elsword_classico_app/models/personagem.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<Personagem> personagens;

  setUpAll(() async {
    personagens = await PersonagemRepository(personagemAssetProvider: PersonagemAssetProvider()).buscarPersonagens();
  });

  test('tem os 10 personagens da versão do servidor, na ordem do jogo', () {
    expect(personagens.map((personagem) => personagem.nome), [
      'Elsword',
      'Aisha',
      'Rena',
      'Raven',
      'Eve',
      'Chung',
      'Ara',
      'Elesis',
      'Add',
      'Lu/Ciel',
    ]);
  });

  test('os ids não se repetem', () {
    final List<String> ids = [for (final Personagem personagem in personagens) personagem.id];

    expect(ids.toSet().length, ids.length, reason: 'ids: $ids');
  });

  test('cada personagem tem 3 caminhos, sem texto em branco', () {
    final List<String> problemas = [
      for (final Personagem personagem in personagens) ...[
        if (personagem.id.trim().isEmpty || personagem.id.contains(' ')) '${personagem.nome}: id inválido',
        if (personagem.classes.length != 3) '${personagem.nome}: ${personagem.classes.length} caminhos',
        for (final ClassePersonagem classe in personagem.classes)
          if (classe.primeira.trim().isEmpty || classe.segunda.trim().isEmpty) '${personagem.nome}: classe em branco',
      ],
    ];

    expect(problemas, isEmpty, reason: '$problemas');
  });

  test('o nome da 2ª classe não se repete, porque é ele que vai para o perfil', () {
    final List<String> nomes = [
      for (final Personagem personagem in personagens)
        for (final ClassePersonagem classe in personagem.classes) classe.segunda,
    ];

    expect(nomes.toSet().length, nomes.length, reason: 'nomes: $nomes');
  });
}
