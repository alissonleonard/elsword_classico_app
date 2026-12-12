import 'package:elsword_classico_app/app_exceptions.dart';
import 'package:elsword_classico_app/data/data_providers/guia_up_asset_provider.dart';
import 'package:elsword_classico_app/data/repository/guia_up_repository.dart';
import 'package:elsword_classico_app/models/guia_up.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockGuiaUpAssetProvider extends Mock implements GuiaUpAssetProvider {}

void main() {
  late MockGuiaUpAssetProvider mockGuiaUpAssetProvider;
  late GuiaUpRepository guiaUpRepository;

  setUp(() {
    mockGuiaUpAssetProvider = MockGuiaUpAssetProvider();
    guiaUpRepository = GuiaUpRepository(guiaUpAssetProvider: mockGuiaUpAssetProvider);
  });

  group('buscarGuia', () {
    test('converte o mapa do provider em GuiaUp', () async {
      when(() => mockGuiaUpAssetProvider.buscarGuia()).thenAnswer((_) async => {
            'partes': [
              {'nome': 'Lurensia', 'regioes': []},
            ],
          });

      expect(
        await guiaUpRepository.buscarGuia(),
        const GuiaUp(partes: [ParteGuia(nome: 'Lurensia', regioes: [])]),
      );
    });

    test('lança ConteudoFormatoInvalido apontando o campo inválido', () {
      when(() => mockGuiaUpAssetProvider.buscarGuia()).thenAnswer((_) async => {
            'partes': [
              {
                'nome': 'Lurensia',
                'regioes': [
                  {
                    'id': 'elder',
                    'nome': 'Elder',
                    'etapas': [
                      {'nivel_minimo': 'nove', 'nivel_maximo': 12, 'onde': 'O', 'local': 'L'},
                    ],
                  },
                ],
              },
            ],
          });

      expect(
        guiaUpRepository.buscarGuia(),
        throwsA(isA<ConteudoFormatoInvalido>()
            .having((e) => e.arquivo, 'arquivo', GuiaUpAssetProvider.arquivo)
            .having((e) => e.detalhe, 'detalhe', contains('campo "nivel_minimo"'))),
      );
    });

    test('repassa as exceptions do provider sem alterar', () {
      when(() => mockGuiaUpAssetProvider.buscarGuia())
          .thenThrow(const ConteudoArquivoNaoEncontrado(arquivo: GuiaUpAssetProvider.arquivo));

      expect(guiaUpRepository.buscarGuia(), throwsA(isA<ConteudoArquivoNaoEncontrado>()));
    });
  });
}
