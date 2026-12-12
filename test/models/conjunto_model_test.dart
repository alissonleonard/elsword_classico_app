import 'package:elsword_classico_app/models/conjunto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:json_annotation/json_annotation.dart';

void main() {
  group('Conjunto.fromJson', () {
    test('lê o set completo, com peças, variantes e bônus', () {
      final Conjunto conjunto = Conjunto.fromJson(const {
        'id': 'set_1',
        'nome': 'Set 1',
        'categoria': 'secreta',
        'regiao': 'Elder',
        'como_obter': 'Forja',
        'nivel_item': 98,
        'nivel_necessario': 80,
        'pecas': [
          {
            'nome': 'Arma 1',
            'tipo': 'Arma',
            'status': {'ataque_fisico': 100, 'ataque_magico': 90, 'defesa_fisica': 5, 'defesa_magica': 6, 'hp': 50},
            'variantes': ['Espada 1 (Elsword)'],
          },
        ],
        'bonus': [
          {
            'pecas': 2,
            'efeitos': ['Crítico +10'],
          },
        ],
      });

      expect(
        conjunto,
        const Conjunto(
          id: 'set_1',
          nome: 'Set 1',
          categoria: CategoriaConjunto.secreta,
          regiao: 'Elder',
          comoObter: 'Forja',
          nivelItem: 98,
          nivelNecessario: 80,
          pecas: [
            PecaConjunto(
              nome: 'Arma 1',
              tipo: 'Arma',
              status: StatusItem(ataqueFisico: 100, ataqueMagico: 90, defesaFisica: 5, defesaMagica: 6, hp: 50),
              variantes: ['Espada 1 (Elsword)'],
            ),
          ],
          bonus: [
            BonusConjunto(pecas: 2, efeitos: ['Crítico +10']),
          ],
        ),
      );
    });

    test('usa nulo nos opcionais, zero nos status ausentes e listas vazias', () {
      final Conjunto conjunto = Conjunto.fromJson(const {
        'id': 'set_2',
        'nome': 'Set 2',
        'categoria': 'raid',
        'pecas': [
          {
            'nome': 'Luvas 2',
            'tipo': 'Luvas',
            'status': {'hp': 10},
          },
        ],
      });

      expect(conjunto.regiao, isNull);
      expect(conjunto.comoObter, isNull);
      expect(conjunto.nivelItem, isNull);
      expect(conjunto.nivelNecessario, isNull);
      expect(conjunto.bonus, isEmpty);
      expect(conjunto.pecas.single.variantes, isEmpty);
      expect(conjunto.pecas.single.status, const StatusItem(hp: 10));
    });

    test('lê as três categorias', () {
      for (final CategoriaConjunto categoria in CategoriaConjunto.values) {
        final Conjunto conjunto = Conjunto.fromJson({
          'id': 'x',
          'nome': 'X',
          'categoria': categoria.name,
          'pecas': const <Object>[],
        });

        expect(conjunto.categoria, categoria);
      }
    });

    test('lança CheckedFromJsonException para categoria desconhecida', () {
      expect(
        () => Conjunto.fromJson(const {'id': 'x', 'nome': 'X', 'categoria': 'evento', 'pecas': []}),
        throwsA(isA<CheckedFromJsonException>().having((e) => e.key, 'key', 'categoria')),
      );
    });

    test('lança CheckedFromJsonException quando faltam as peças', () {
      expect(
        () => Conjunto.fromJson(const {'id': 'x', 'nome': 'X', 'categoria': 'henir'}),
        throwsA(isA<CheckedFromJsonException>().having((e) => e.key, 'key', 'pecas')),
      );
    });
  });

  group('PecaConjunto.tipoPeca', () {
    PecaConjunto pecaDoTipo(String tipo) => PecaConjunto(nome: 'Peça', tipo: tipo, status: const StatusItem());

    test('reconhece cada tipo usado no jogo', () {
      const Map<String, TipoPeca> esperado = {
        'Parte de Cima': TipoPeca.parteDeCima,
        'Parte de Baixo': TipoPeca.parteDeBaixo,
        'Luvas': TipoPeca.luvas,
        'Sapatos': TipoPeca.sapatos,
        'Arma': TipoPeca.arma,
      };

      esperado.forEach((tipo, tipoPeca) => expect(pecaDoTipo(tipo).tipoPeca, tipoPeca, reason: tipo));
    });

    test('todo acessório é acessório, mesmo o de peça de baixo', () {
      for (final String tipo in ['Acessório de rosto (meio)', 'Acessório (braço)', 'Acessório (peça de baixo)']) {
        expect(pecaDoTipo(tipo).tipoPeca, TipoPeca.acessorio, reason: tipo);
      }
    });

    test('ignora maiúsculas e espaços nas pontas', () {
      expect(pecaDoTipo('  parte de CIMA ').tipoPeca, TipoPeca.parteDeCima);
    });

    test('tipo desconhecido vira outro', () {
      expect(pecaDoTipo('Asa').tipoPeca, TipoPeca.outro);
      expect(pecaDoTipo('').tipoPeca, TipoPeca.outro);
    });
  });

  group('StatusItem', () {
    const StatusItem completo = StatusItem(ataqueFisico: 1, ataqueMagico: 2, defesaFisica: 3, defesaMagica: 4, hp: 5);

    test('valorDe devolve o campo de cada atributo', () {
      expect(AtributoItem.values.map(completo.valorDe), [1, 2, 3, 4, 5]);
    });

    test('atributosPresentes lista só os maiores que zero, na ordem do enum', () {
      expect(completo.atributosPresentes, AtributoItem.values);
      expect(
        const StatusItem(hp: 10, ataqueFisico: 5).atributosPresentes,
        [AtributoItem.ataqueFisico, AtributoItem.hp],
      );
      expect(const StatusItem().atributosPresentes, isEmpty);
    });

    test('mapear aplica a função a todos os atributos', () {
      expect(
        completo.mapear((valor) => valor * 10),
        const StatusItem(ataqueFisico: 10, ataqueMagico: 20, defesaFisica: 30, defesaMagica: 40, hp: 50),
      );
    });

    test('subtração é feita atributo a atributo', () {
      expect(
        const StatusItem(ataqueFisico: 10, ataqueMagico: 10, defesaFisica: 10, defesaMagica: 10, hp: 10) - completo,
        const StatusItem(ataqueFisico: 9, ataqueMagico: 8, defesaFisica: 7, defesaMagica: 6, hp: 5),
      );
    });
  });
}
