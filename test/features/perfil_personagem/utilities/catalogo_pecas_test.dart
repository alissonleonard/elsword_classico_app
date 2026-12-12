import 'package:elsword_classico_app/features/perfil_personagem/utilities/catalogo_pecas.dart';
import 'package:elsword_classico_app/models/conjunto.dart';
import 'package:elsword_classico_app/models/perfil_personagem.dart';
import 'package:flutter_test/flutter_test.dart';

import '../catalogo_de_teste.dart';

void main() {
  final CatalogoPecas catalogo = CatalogoPecas(conjuntosDeTeste);

  group('PecaCatalogo', () {
    const PecaCatalogo bracadeira = PecaCatalogo(conjunto: conjuntoA, peca: acessorioA);

    test('o encaixe é o tipo sem espaços nas pontas', () {
      expect(bracadeira.encaixe, 'Acessório (braço)');
    });

    test('corresponde à peça equipada do mesmo set e nome', () {
      expect(bracadeira.corresponde(const PecaEquipada(conjuntoId: 'a', nomePeca: 'Braçadeira A')), isTrue);
      expect(bracadeira.corresponde(const PecaEquipada(conjuntoId: 'b', nomePeca: 'Braçadeira A')), isFalse);
      expect(bracadeira.corresponde(const PecaEquipada(conjuntoId: 'a', nomePeca: 'Arma A')), isFalse);
    });

    test('equipar cria a peça sem extras, no nível pedido', () {
      expect(bracadeira.equipar(), const PecaEquipada(conjuntoId: 'a', nomePeca: 'Braçadeira A'));
      expect(
        bracadeira.equipar(nivelAprimoramento: 7),
        const PecaEquipada(conjuntoId: 'a', nomePeca: 'Braçadeira A', nivelAprimoramento: 7),
      );
    });
  });

  group('CatalogoPecas', () {
    test('lista as peças de todos os sets, na ordem do arquivo', () {
      expect(catalogo.pecas.map((p) => p.peca), [armaA, acessorioA, cimaA, cimaB, luvasB]);
      expect(catalogo.pecas.first.conjunto, conjuntoA);
    });

    test('encaixes vêm na ordem armadura, arma e acessórios, sem repetir', () {
      expect(catalogo.encaixes, ['Parte de Cima', 'Luvas', 'Arma', 'Acessório (braço)']);
    });

    test('tipoDoEncaixe devolve o tipo da peça, ou outro para encaixe desconhecido', () {
      expect(catalogo.tipoDoEncaixe('Acessório (braço)'), TipoPeca.acessorio);
      expect(catalogo.tipoDoEncaixe('Capa'), TipoPeca.outro);
    });

    test('pecasDoEncaixe e pecasDoConjunto filtram as peças', () {
      expect(catalogo.pecasDoEncaixe('Parte de Cima').map((p) => p.peca), [cimaA, cimaB]);
      expect(catalogo.pecasDoConjunto('b').map((p) => p.peca), [cimaB, luvasB]);
    });

    test('buscar acha a peça equipada ou devolve null', () {
      expect(
        catalogo.buscar(const PecaEquipada(conjuntoId: 'b', nomePeca: 'Luvas B')),
        const PecaCatalogo(conjunto: conjuntoB, peca: luvasB),
      );
      expect(catalogo.buscar(const PecaEquipada(conjuntoId: 'x', nomePeca: 'Luvas B')), isNull);
    });

    test('porEncaixe ignora peça fora do catálogo e, no mesmo encaixe, fica com a última', () {
      const PecaEquipada cimaDeA = PecaEquipada(conjuntoId: 'a', nomePeca: 'Cima A');
      const PecaEquipada cimaDeB = PecaEquipada(conjuntoId: 'b', nomePeca: 'Cima B', nivelAprimoramento: 3);
      const PecaEquipada armaA = PecaEquipada(conjuntoId: 'a', nomePeca: 'Arma A');

      expect(
        catalogo.porEncaixe(const [
          cimaDeA,
          PecaEquipada(conjuntoId: 'x', nomePeca: 'Sumiu'),
          armaA,
          cimaDeB,
        ]),
        {'Parte de Cima': cimaDeB, 'Arma': armaA},
      );
    });

    test('emLista devolve as peças na ordem dos encaixes', () {
      const PecaEquipada armaA = PecaEquipada(conjuntoId: 'a', nomePeca: 'Arma A');
      const PecaEquipada luvasB = PecaEquipada(conjuntoId: 'b', nomePeca: 'Luvas B');

      expect(catalogo.emLista({'Arma': armaA, 'Luvas': luvasB}), [luvasB, armaA]);
    });

    test('catálogos com os mesmos sets são iguais', () {
      expect(CatalogoPecas(conjuntosDeTeste), catalogo);
      expect(CatalogoPecas(const [conjuntoB]), isNot(catalogo));
    });
  });
}
