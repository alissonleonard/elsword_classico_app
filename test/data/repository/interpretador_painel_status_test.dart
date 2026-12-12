import 'package:elsword_classico_app/data/repository/interpretador_painel_status.dart';
import 'package:elsword_classico_app/models/fragmento_texto.dart';
import 'package:elsword_classico_app/models/perfil_personagem.dart';
import 'package:flutter_test/flutter_test.dart';

import 'leituras_reais_painel.dart';

List<FragmentoTexto> linha(
  double topo,
  List<(String, double, double)> palavras, {
  double altura = 18,
  double inclinacao = 0,
}) {
  return [
    for (final (String texto, double esquerda, double direita) in palavras)
      FragmentoTexto(
        texto: texto,
        esquerda: esquerda,
        topo: topo + esquerda * inclinacao,
        direita: direita,
        base: topo + esquerda * inclinacao + altura,
      ),
  ];
}

List<FragmentoTexto> painelDoExemplo({double inclinacao = 0}) => [
      ...linha(8, [('Dungeon', 255, 305), ('Stat.', 307, 345), ('Arena', 372, 410), ('Stat.', 412, 447)],
          inclinacao: inclinacao),
      ...linha(35, [
        ('H', 20, 31),
        ('P', 44, 57),
        ('258805', 168, 222),
        ('Critical', 262, 318),
        ('10688', 429, 475),
        ('Evasion', 510, 568),
        ('256', 658, 686),
      ], inclinacao: inclinacao),
      ...linha(64, [
        ('Physical', 18, 80),
        ('Attack', 84, 138),
        ('22938', 168, 222),
        ('Add.', 262, 292),
        ('Damage', 296, 358),
        ('16000', 429, 478),
        ('Red.', 510, 540),
        ('Damage', 544, 602),
        ('5440', 643, 686),
      ], inclinacao: inclinacao),
      ...linha(98, [
        ('Magical', 18, 74),
        ('Attack', 78, 132),
        ('23102', 168, 222),
        ('Accuracy', 262, 332),
        ('768', 448, 476),
        ('Attack', 510, 556),
        ('Speed', 560, 602),
        ('4352', 643, 686),
      ], inclinacao: inclinacao),
      ...linha(133, [
        ('Physical', 18, 80),
        ('Defense', 84, 148),
        ('2891', 186, 222),
        ('Awk.', 262, 294),
        ('Charge', 298, 350),
        ('2560', 440, 476),
        ('Movement', 510, 582),
        ('3200', 643, 686),
      ], inclinacao: inclinacao),
      ...linha(168, [
        ('Magical', 18, 74),
        ('Defense', 78, 142),
        ('2548', 186, 222),
        ('Awk.', 262, 294),
        ('Time', 298, 336),
        ('0%', 450, 470),
        ('Jump', 510, 548),
        ('Speed', 552, 596),
        ('2688', 643, 686),
      ], inclinacao: inclinacao),
      ...linhaResistencias(212, ['210', '260', '210', '100', '100', '210'], inclinacao: inclinacao),
    ];

List<FragmentoTexto> linhaResistencias(double topo, List<String> numeros, {double inclinacao = 0}) {
  const List<double> posicoes = [68, 185, 320, 430, 552, 672, 720];
  return linha(
    topo,
    [for (int i = 0; i < numeros.length; i++) (numeros[i], posicoes[i], posicoes[i] + 24)],
    inclinacao: inclinacao,
  );
}

const Map<AtributoPersonagem, int> valoresDoExemplo = {
  AtributoPersonagem.hp: 258805,
  AtributoPersonagem.ataqueFisico: 22938,
  AtributoPersonagem.ataqueMagico: 23102,
  AtributoPersonagem.defesaFisica: 2891,
  AtributoPersonagem.defesaMagica: 2548,
  AtributoPersonagem.critico: 10688,
  AtributoPersonagem.danoAdicional: 16000,
  AtributoPersonagem.precisao: 768,
  AtributoPersonagem.cargaDespertar: 2560,
  AtributoPersonagem.tempoDespertar: 0,
  AtributoPersonagem.evasao: 256,
  AtributoPersonagem.reducaoDano: 5440,
  AtributoPersonagem.velocidadeAtaque: 4352,
  AtributoPersonagem.movimento: 3200,
  AtributoPersonagem.velocidadePulo: 2688,
  AtributoPersonagem.resistenciaFogo: 210,
  AtributoPersonagem.resistenciaAgua: 260,
  AtributoPersonagem.resistenciaNatureza: 210,
  AtributoPersonagem.resistenciaVento: 100,
  AtributoPersonagem.resistenciaLuz: 100,
  AtributoPersonagem.resistenciaTrevas: 210,
};

void main() {
  const InterpretadorPainelStatus interpretador = InterpretadorPainelStatus();

  Map<AtributoPersonagem, int> interpretar(List<FragmentoTexto> fragmentos) =>
      interpretador.interpretar(fragmentos).valores;

  group('interpretar', () {
    test('lê todos os números do painel do exemplo', () {
      final StatusPersonagem status = interpretador.interpretar(painelDoExemplo());

      expect(status.valores, valoresDoExemplo);
      expect(status.atributosFaltando, isEmpty);
    });

    test('não depende da ordem em que as palavras chegam', () {
      expect(interpretar(painelDoExemplo().reversed.toList()), valoresDoExemplo);
    });

    test('tolera print um pouco torto', () {
      expect(interpretar(painelDoExemplo(inclinacao: 0.02)), valoresDoExemplo);
    });

    test('aceita rótulo e número na mesma palavra ou no mesmo fragmento', () {
      final Map<AtributoPersonagem, int> valores = interpretar([
        ...linha(0, [('HP258805', 20, 222), ('Critical 10688', 262, 475), ('Awk.Time0%', 510, 686)]),
      ]);

      expect(valores, {
        AtributoPersonagem.hp: 258805,
        AtributoPersonagem.critico: 10688,
        AtributoPersonagem.tempoDespertar: 0,
      });
    });

    test('corrige letras lidas no lugar de dígitos e ignora separador de milhar', () {
      final Map<AtributoPersonagem, int> valores = interpretar([
        ...linha(0, [
          ('Critical', 262, 318),
          ('1O688', 429, 475),
          ('Evasion', 510, 568),
          ('2S6', 658, 686),
        ]),
        ...linha(30, [
          ('Awk.', 262, 294),
          ('Time', 298, 336),
          ('O%', 450, 470),
          ('Movement', 510, 582),
          ('l00', 643, 686),
        ]),
        ...linha(60, [
          ('H', 20, 31),
          ('P', 44, 57),
          ('258.805', 168, 222),
          ('Accuracy', 262, 332),
          ('B0', 448, 476),
        ]),
      ]);

      expect(valores, {
        AtributoPersonagem.critico: 10688,
        AtributoPersonagem.evasao: 256,
        AtributoPersonagem.tempoDespertar: 0,
        AtributoPersonagem.movimento: 100,
        AtributoPersonagem.hp: 258805,
        AtributoPersonagem.precisao: 80,
      });
    });

    test('reconhece rótulo com poucas letras trocadas', () {
      final Map<AtributoPersonagem, int> valores = interpretar([
        ...linha(0, [('Physlcal', 18, 80), ('Atack', 84, 138), ('22938', 168, 222), ('Critlcal', 262, 318), ('10688', 429, 475)]),
      ]);

      expect(valores, {AtributoPersonagem.ataqueFisico: 22938, AtributoPersonagem.critico: 10688});
    });

    test('a tolerância cresce com o rótulo: "ritial" vale, "Evaxxxx" não', () {
      final Map<AtributoPersonagem, int> valores = interpretar([
        ...linha(0, [('ritial', 262, 318), ('10688', 429, 475), ('Evaxxxx', 510, 568), ('256', 658, 686)]),
        ...linha(30, [('PhyslcalAtads', 18, 138), ('22938', 168, 222), ('Accuray', 262, 332), ('768', 448, 476)]),
      ]);

      expect(valores, {
        AtributoPersonagem.critico: 10688,
        AtributoPersonagem.ataqueFisico: 22938,
        AtributoPersonagem.precisao: 768,
      });
    });

    test('não descola um só dígito grudado no rótulo: é letra mal lida', () {
      final Map<AtributoPersonagem, int> valores = interpretar([
        ...linha(0, [('MaglcalAttad3', 18, 132), ('23102', 168, 222), ('Accuracy', 262, 332), ('768', 448, 476)]),
      ]);

      expect(valores, {AtributoPersonagem.ataqueMagico: 23102, AtributoPersonagem.precisao: 768});
    });

    test('ignora palavras soltas antes do rótulo', () {
      final Map<AtributoPersonagem, int> valores = interpretar([
        ...linha(0, [('xyz', 0, 10), ('Critical', 262, 318), ('10688', 429, 475), ('Evasion', 510, 568), ('256', 658, 686)]),
      ]);

      expect(valores, {AtributoPersonagem.critico: 10688, AtributoPersonagem.evasao: 256});
    });

    test('número com rótulo desconhecido ou ambíguo fica de fora', () {
      final Map<AtributoPersonagem, int> valores = interpretar([
        ...linha(0, [
          ('Critical', 262, 318),
          ('10688', 429, 475),
          ('Banana', 480, 500),
          ('123', 505, 520),
          ('Xddamage', 530, 600),
          ('456', 610, 640),
          ('Evasion', 650, 690),
          ('256', 700, 720),
        ]),
      ]);

      expect(valores, {AtributoPersonagem.critico: 10688, AtributoPersonagem.evasao: 256});
    });

    test('número que faltou não leva o rótulo para o atributo seguinte', () {
      final Map<AtributoPersonagem, int> valores = interpretar([
        ...linha(0, [('Physical', 18, 80), ('Attack', 84, 138), ('Add.', 262, 292), ('Damage', 296, 358), ('16000', 429, 478)]),
        ...linha(30, [('Critical', 262, 318), ('10688', 429, 475), ('Evasion', 510, 568), ('256', 658, 686)]),
      ]);

      expect(valores, {
        AtributoPersonagem.danoAdicional: 16000,
        AtributoPersonagem.critico: 10688,
        AtributoPersonagem.evasao: 256,
      });
    });

    test('ignora rótulo solto fora da grade do painel', () {
      final Map<AtributoPersonagem, int> valores = interpretar([
        ...linha(-300, [('HP', 20, 40), ('999', 50, 80)]),
        ...painelDoExemplo(),
        ...linha(600, [('Movement', 20, 80), ('1', 90, 100)]),
      ]);

      expect(valores, valoresDoExemplo);
    });

    test('aceita linha da grade com um só rótulo reconhecido', () {
      final Map<AtributoPersonagem, int> valores = interpretar([
        ...linha(0, [('H', 20, 31), ('P', 44, 57), ('258805', 168, 222), ('Critical', 262, 318), ('10688', 429, 475)]),
        ...linha(30, [('Physical', 18, 80), ('Attack', 84, 138), ('22938', 168, 222)]),
        ...linha(60, [('Magical', 18, 74), ('Attack', 78, 132), ('23102', 168, 222), ('Accuracy', 262, 332), ('768', 448, 476)]),
      ]);

      expect(valores[AtributoPersonagem.ataqueFisico], 22938);
    });

    test('sem nenhuma linha com dois rótulos, aceita os rótulos que houver', () {
      expect(interpretar(linha(0, [('Critical', 262, 318), ('10688', 429, 475)])), {AtributoPersonagem.critico: 10688});
    });

    test('mantém o primeiro valor quando o rótulo aparece de novo na grade', () {
      final Map<AtributoPersonagem, int> valores = interpretar([
        ...linha(0, [('Critical', 262, 318), ('10688', 429, 475), ('Evasion', 510, 568), ('256', 658, 686)]),
        ...linha(30, [('Critical', 262, 318), ('1', 429, 475), ('Evasion', 510, 568), ('2', 658, 686)]),
      ]);

      expect(valores, {AtributoPersonagem.critico: 10688, AtributoPersonagem.evasao: 256});
    });

    test('deixa as resistências de fora quando a linha não tem seis números', () {
      final List<FragmentoTexto> fragmentos = [
        ...painelDoExemplo().where((f) => f.topo < 200),
        ...linhaResistencias(212, ['210', '260', '210', '100', '100']),
      ];

      expect(interpretar(fragmentos).keys, isNot(contains(AtributoPersonagem.resistenciaFogo)));
    });

    test('procura as resistências na primeira linha de seis números logo abaixo da grade', () {
      final List<FragmentoTexto> fragmentos = [
        ...painelDoExemplo().where((f) => f.topo < 200),
        ...linhaResistencias(205, ['1', '2', '3', '4', '5', '6', '7']),
        ...linhaResistencias(235, ['210', '260', '210', '100', '100', '210']),
      ];

      expect(interpretar(fragmentos), valoresDoExemplo);
    });

    test('ignora seis números longe da grade', () {
      final List<FragmentoTexto> fragmentos = [
        ...painelDoExemplo().where((f) => f.topo < 200),
        ...linhaResistencias(500, ['210', '260', '210', '100', '100', '210']),
      ];

      expect(interpretar(fragmentos).keys, isNot(contains(AtributoPersonagem.resistenciaFogo)));
    });

    test('ignora linha de seis números que tenha rótulo', () {
      final List<FragmentoTexto> fragmentos = [
        ...painelDoExemplo().where((f) => f.topo < 200),
        ...linha(212, [
          ('210', 68, 92),
          ('260', 185, 209),
          ('Critical', 250, 300),
          ('210', 320, 344),
          ('100', 430, 454),
          ('100', 552, 576),
          ('210', 672, 696),
        ]),
      ];

      expect(interpretar(fragmentos).keys, isNot(contains(AtributoPersonagem.resistenciaFogo)));
    });

    group('número sem rótulo', () {
      test('fica com o lugar dele na grade', () {
        final List<FragmentoTexto> fragmentos = painelDoExemplo()
            .where((f) => !const ['H', 'P'].contains(f.texto) && !(f.topo == 98 && f.esquerda < 150))
            .toList();

        expect(interpretar(fragmentos), valoresDoExemplo);
      });

      test('fica de fora quando não está alinhado a nenhuma coluna', () {
        final Map<AtributoPersonagem, int> valores = interpretar([
          ...linha(0, [('999', 100, 130), ('Critical', 262, 318), ('10688', 429, 475), ('Evasion', 510, 568), ('256', 658, 686)]),
          ...linha(30, [('Physical', 18, 80), ('Attack', 84, 138), ('22938', 168, 222)]),
        ]);

        expect(valores, {
          AtributoPersonagem.critico: 10688,
          AtributoPersonagem.evasao: 256,
          AtributoPersonagem.ataqueFisico: 22938,
        });
      });

      test('fica de fora quando a linha não tem nenhum rótulo reconhecido', () {
        final Map<AtributoPersonagem, int> valores = interpretar([
          ...linha(0, [('Critical', 262, 318), ('10688', 429, 475), ('Evasion', 510, 568), ('256', 658, 686)]),
          ...linha(30, [('xx', 262, 318), ('16000', 429, 475), ('yy', 510, 568), ('5440', 658, 686)]),
          ...linha(60, [('Accuracy', 262, 332), ('768', 429, 475), ('Attack', 510, 556), ('Speed', 560, 602), ('4352', 658, 686)]),
        ]);

        expect(valores.keys, isNot(contains(AtributoPersonagem.danoAdicional)));
        expect(valores.keys, isNot(contains(AtributoPersonagem.reducaoDano)));
      });

      test('não substitui o valor de um rótulo lido', () {
        final Map<AtributoPersonagem, int> valores = interpretar([
          ...linha(0, [('Critical', 262, 318), ('10688', 429, 475), ('Evasion', 510, 568), ('256', 658, 686)]),
          ...linha(30, [('Critical', 262, 318), ('1', 429, 475), ('2', 658, 686)]),
        ]);

        expect(valores, {AtributoPersonagem.critico: 10688, AtributoPersonagem.evasao: 256});
      });
    });

    group('leituras reais do ML Kit', () {
      test('no tamanho original, só o tempo do despertar fica faltando', () {
        final StatusPersonagem status = interpretador.interpretar(leituraRealTamanhoOriginal());

        expect(status.valores, {
          ...valoresDoExemplo,
          AtributoPersonagem.ataqueFisico: 22988,
          AtributoPersonagem.danoAdicional: 6000,
          AtributoPersonagem.precisao: 76,
        }..remove(AtributoPersonagem.tempoDespertar));
        expect(status.atributosFaltando, [AtributoPersonagem.tempoDespertar]);
      });

      test('ampliado, lê os 21 números', () {
        expect(interpretar(leituraRealAmpliada()), {
          ...valoresDoExemplo,
          AtributoPersonagem.hp: 258305,
          AtributoPersonagem.critico: 10588,
        });
      });
    });

    test('devolve status vazio quando nenhum rótulo é reconhecido', () {
      expect(interpretar(linhaResistencias(0, ['210', '260', '210', '100', '100', '210'])), isEmpty);
    });

    test('devolve status vazio sem texto', () {
      expect(interpretar([]), isEmpty);
      expect(interpretar(linha(0, [(' ', 0, 10)])), isEmpty);
    });
  });
}
