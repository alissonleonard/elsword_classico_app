import 'package:elsword_classico_app/app_exceptions.dart';
import 'package:elsword_classico_app/data/data_providers/personagem_asset_provider.dart';
import 'package:elsword_classico_app/data/repository/personagem_repository.dart';
import 'package:elsword_classico_app/models/personagem.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockPersonagemAssetProvider extends Mock implements PersonagemAssetProvider {}

void main() {
  late MockPersonagemAssetProvider mockPersonagemAssetProvider;
  late PersonagemRepository personagemRepository;

  setUp(() {
    mockPersonagemAssetProvider = MockPersonagemAssetProvider();
    personagemRepository = PersonagemRepository(personagemAssetProvider: mockPersonagemAssetProvider);
  });

  group('buscarPersonagens', () {
    test('converte os mapas do provider em Personagem mantendo a ordem do arquivo', () async {
      when(() => mockPersonagemAssetProvider.buscarPersonagens()).thenAnswer((_) async => [
            {
              'id': 'raven',
              'nome': 'Raven',
              'classes': [
                {'primeira': 'Sword Taker', 'segunda': 'Blade Master'},
              ],
            },
            {'id': 'eve', 'nome': 'Eve', 'classes': []},
          ]);

      expect(await personagemRepository.buscarPersonagens(), const [
        Personagem(
          id: 'raven',
          nome: 'Raven',
          classes: [ClassePersonagem(primeira: 'Sword Taker', segunda: 'Blade Master')],
        ),
        Personagem(id: 'eve', nome: 'Eve', classes: []),
      ]);
    });

    test('lança ConteudoFormatoInvalido com o id do personagem e o campo inválido', () {
      when(() => mockPersonagemAssetProvider.buscarPersonagens()).thenAnswer((_) async => [
            {
              'id': 'raven',
              'nome': 'Raven',
              'classes': [
                {'primeira': 'Sword Taker'},
              ],
            },
          ]);

      expect(
        personagemRepository.buscarPersonagens(),
        throwsA(isA<ConteudoFormatoInvalido>()
            .having((e) => e.arquivo, 'arquivo', PersonagemAssetProvider.arquivo)
            .having((e) => e.detalhe, 'detalhe', contains('personagem "raven", campo "segunda"'))),
      );
    });

    test('usa a posição na lista quando o personagem inválido não tem id', () {
      when(() => mockPersonagemAssetProvider.buscarPersonagens()).thenAnswer((_) async => [
            {'nome': 'Sem id', 'classes': []},
          ]);

      expect(
        personagemRepository.buscarPersonagens(),
        throwsA(isA<ConteudoFormatoInvalido>()
            .having((e) => e.detalhe, 'detalhe', contains('personagem "posição 0", campo "id"'))),
      );
    });

    test('repassa as exceptions do provider sem alterar', () {
      when(() => mockPersonagemAssetProvider.buscarPersonagens())
          .thenThrow(const ConteudoArquivoNaoEncontrado(arquivo: PersonagemAssetProvider.arquivo));

      expect(personagemRepository.buscarPersonagens(), throwsA(isA<ConteudoArquivoNaoEncontrado>()));
    });
  });
}
