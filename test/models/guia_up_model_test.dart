import 'package:elsword_classico_app/models/guia_up.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:json_annotation/json_annotation.dart';

void main() {
  const EtapaGuia ruben = EtapaGuia(nivelMinimo: 2, nivelMaximo: 9, onde: 'Field de Ruben', local: 'Lago de Noah');
  const EtapaGuia elder1 = EtapaGuia(nivelMinimo: 9, nivelMaximo: 12, onde: '1º Field', local: 'Ponte');
  const EtapaGuia elder2 = EtapaGuia(nivelMinimo: 12, nivelMaximo: 13, onde: 'Missão', local: 'Floresta');
  const EtapaGuia hamel = EtapaGuia(nivelMinimo: 52, nivelMaximo: 55, onde: '1º Field de Hamel', local: 'Onda');

  const RegiaoGuia regiaoRuben = RegiaoGuia(id: 'ruben', nome: 'Ruben', etapas: [ruben]);
  const RegiaoGuia regiaoElder = RegiaoGuia(id: 'elder', nome: 'Elder', etapas: [elder1, elder2]);
  const RegiaoGuia regiaoHamel = RegiaoGuia(id: 'hamel', nome: 'Hamel', etapas: [hamel]);
  const ParteGuia lurensia = ParteGuia(nome: 'Lurensia', regioes: [regiaoRuben, regiaoElder]);
  const ParteGuia fluone = ParteGuia(nome: 'Fluone', regioes: [regiaoHamel]);
  const GuiaUp guia = GuiaUp(partes: [lurensia, fluone]);

  group('GuiaUp.fromJson', () {
    test('lê partes, regiões, etapas, marcos, tempos e a dica de grupo', () {
      final GuiaUp lido = GuiaUp.fromJson(const {
        'dica_grupo': 'Formem PT no 9.',
        'tempos_ate_nivel_maximo': [
          {'grupo': 'Solo', 'tempo': '4h00'},
        ],
        'partes': [
          {
            'nome': 'Lurensia',
            'regioes': [
              {
                'id': 'elder',
                'nome': 'Elder',
                'etapas': [
                  {
                    'nivel_minimo': 15,
                    'nivel_maximo': 19,
                    'onde': '2º Field de Elder',
                    'local': 'Torre de Guarda Gêmea',
                    'marcos': [
                      {'tipo': 'pet', 'texto': 'Alimentar o pet'},
                    ],
                  },
                ],
              },
            ],
          },
        ],
      });

      expect(
        lido,
        const GuiaUp(
          dicaGrupo: 'Formem PT no 9.',
          temposAteNivelMaximo: [TempoGuia(grupo: 'Solo', tempo: '4h00')],
          partes: [
            ParteGuia(nome: 'Lurensia', regioes: [
              RegiaoGuia(id: 'elder', nome: 'Elder', etapas: [
                EtapaGuia(
                  nivelMinimo: 15,
                  nivelMaximo: 19,
                  onde: '2º Field de Elder',
                  local: 'Torre de Guarda Gêmea',
                  marcos: [MarcoGuia(tipo: TipoMarcoGuia.pet, texto: 'Alimentar o pet')],
                ),
              ]),
            ]),
          ],
        ),
      );
    });

    test('marcos, tempos e dica são opcionais', () {
      final GuiaUp lido = GuiaUp.fromJson(const {
        'partes': [
          {
            'nome': 'P',
            'regioes': [
              {
                'id': 'r',
                'nome': 'R',
                'etapas': [
                  {'nivel_minimo': 1, 'nivel_maximo': 2, 'onde': 'O', 'local': 'L'},
                ],
              },
            ],
          },
        ],
      });

      expect(lido.temposAteNivelMaximo, isEmpty);
      expect(lido.dicaGrupo, isNull);
      expect(lido.partes.single.regioes.single.etapas.single.marcos, isEmpty);
    });

    test('lança CheckedFromJsonException para tipo de marco desconhecido', () {
      expect(
        () => MarcoGuia.fromJson(const {'tipo': 'evento', 'texto': 'X'}),
        throwsA(isA<CheckedFromJsonException>().having((e) => e.key, 'key', 'tipo')),
      );
    });

    test('lança CheckedFromJsonException quando faltam as partes', () {
      expect(
        () => GuiaUp.fromJson(const {}),
        throwsA(isA<CheckedFromJsonException>().having((e) => e.key, 'key', 'partes')),
      );
    });
  });

  group('passos', () {
    test('lista as etapas em ordem, com índice, região e parte', () {
      expect(guia.passos, const [
        PassoGuia(indice: 0, parte: lurensia, regiao: regiaoRuben, etapa: ruben),
        PassoGuia(indice: 1, parte: lurensia, regiao: regiaoElder, etapa: elder1),
        PassoGuia(indice: 2, parte: lurensia, regiao: regiaoElder, etapa: elder2),
        PassoGuia(indice: 3, parte: fluone, regiao: regiaoHamel, etapa: hamel),
      ]);
    });

    test('é vazio num guia sem etapas', () {
      expect(const GuiaUp(partes: []).passos, isEmpty);
    });
  });

  group('nivelMaximo', () {
    test('é o nível em que a última etapa termina', () {
      expect(guia.nivelMaximo, 55);
    });

    test('é 1 num guia sem etapas', () {
      expect(const GuiaUp(partes: []).nivelMaximo, 1);
    });
  });

  group('indicePassoDoNivel', () {
    test('abaixo da primeira etapa fica na primeira', () {
      expect(guia.indicePassoDoNivel(1), 0);
    });

    test('dentro de uma faixa fica nela', () {
      expect(guia.indicePassoDoNivel(5), 0);
      expect(guia.indicePassoDoNivel(10), 1);
    });

    test('no nível em que duas faixas se encostam, já vale a seguinte', () {
      expect(guia.indicePassoDoNivel(9), 1);
      expect(guia.indicePassoDoNivel(12), 2);
    });

    test('num buraco entre faixas fica na última que começou', () {
      expect(guia.indicePassoDoNivel(30), 2);
    });

    test('no fim e acima do fim fica na última', () {
      expect(guia.indicePassoDoNivel(55), 3);
      expect(guia.indicePassoDoNivel(99), 3);
    });
  });
}
