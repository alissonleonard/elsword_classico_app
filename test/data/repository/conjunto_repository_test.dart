import 'package:elsword_classico_app/app_exceptions.dart';
import 'package:elsword_classico_app/data/data_providers/conjunto_asset_provider.dart';
import 'package:elsword_classico_app/data/repository/conjunto_repository.dart';
import 'package:elsword_classico_app/models/conjunto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockConjuntoAssetProvider extends Mock implements ConjuntoAssetProvider {}

void main() {
  late MockConjuntoAssetProvider mockConjuntoAssetProvider;
  late ConjuntoRepository conjuntoRepository;

  setUp(() {
    mockConjuntoAssetProvider = MockConjuntoAssetProvider();
    conjuntoRepository = ConjuntoRepository(conjuntoAssetProvider: mockConjuntoAssetProvider);
  });

  group('buscarConjuntos', () {
    test('converte os mapas do provider em Conjunto mantendo a ordem do arquivo', () async {
      when(() => mockConjuntoAssetProvider.buscarConjuntos()).thenAnswer((_) async => [
            {'id': 'b', 'nome': 'B', 'categoria': 'raid', 'pecas': []},
            {'id': 'a', 'nome': 'A', 'categoria': 'secreta', 'pecas': []},
          ]);

      expect(await conjuntoRepository.buscarConjuntos(), const [
        Conjunto(id: 'b', nome: 'B', categoria: CategoriaConjunto.raid, pecas: []),
        Conjunto(id: 'a', nome: 'A', categoria: CategoriaConjunto.secreta, pecas: []),
      ]);
    });

    test('lança ConteudoFormatoInvalido com o id do set e o campo inválido', () {
      when(() => mockConjuntoAssetProvider.buscarConjuntos()).thenAnswer((_) async => [
            {'id': 'a', 'nome': 'A', 'categoria': 'secreta', 'pecas': []},
            {'id': 'b', 'nome': 'B', 'categoria': 'evento', 'pecas': []},
          ]);

      expect(
        conjuntoRepository.buscarConjuntos(),
        throwsA(isA<ConteudoFormatoInvalido>()
            .having((e) => e.arquivo, 'arquivo', ConjuntoAssetProvider.arquivo)
            .having((e) => e.detalhe, 'detalhe', contains('set "b", campo "categoria"'))),
      );
    });

    test('usa a posição na lista quando o set inválido não tem id', () {
      when(() => mockConjuntoAssetProvider.buscarConjuntos()).thenAnswer((_) async => [
            {'nome': 'Sem id', 'categoria': 'secreta', 'pecas': []},
          ]);

      expect(
        conjuntoRepository.buscarConjuntos(),
        throwsA(isA<ConteudoFormatoInvalido>()
            .having((e) => e.detalhe, 'detalhe', contains('set "posição 0", campo "id"'))),
      );
    });

    test('repassa as exceptions do provider sem alterar', () {
      when(() => mockConjuntoAssetProvider.buscarConjuntos())
          .thenThrow(const ConteudoArquivoNaoEncontrado(arquivo: ConjuntoAssetProvider.arquivo));

      expect(conjuntoRepository.buscarConjuntos(), throwsA(isA<ConteudoArquivoNaoEncontrado>()));
    });
  });
}
