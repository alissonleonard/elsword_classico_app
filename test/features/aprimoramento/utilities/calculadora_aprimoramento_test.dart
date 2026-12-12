import 'package:elsword_classico_app/features/aprimoramento/utilities/calculadora_aprimoramento.dart';
import 'package:elsword_classico_app/models/conjunto.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const StatusItem base1000 = StatusItem(
    ataqueFisico: 1000,
    ataqueMagico: 1000,
    defesaFisica: 1000,
    defesaMagica: 1000,
    hp: 1000,
  );

  group('CalculadoraAprimoramento.calcular', () {
    test('no +0 mantém o status base, sem ganho, com 100%', () {
      const StatusItem base = StatusItem(ataqueFisico: 1000, ataqueMagico: 800, defesaFisica: 50, hp: 300);

      expect(
        CalculadoraAprimoramento.calcular(base: base, nivel: 0),
        const ResultadoAprimoramento(nivel: 0, percentual: 100, status: base, ganho: StatusItem()),
      );
    });

    test('aplica o multiplicador de cada nível da tabela do servidor aos cinco status', () {
      const Map<int, int> esperadoPorNivel = {
        0: 1000,
        1: 1030,
        2: 1060,
        3: 1090,
        4: 1160,
        5: 1230,
        6: 1300,
        7: 1450,
        8: 1600,
        9: 1750,
        10: 2150,
        11: 2550,
        12: 2950,
      };

      esperadoPorNivel.forEach((nivel, esperado) {
        final ResultadoAprimoramento resultado = CalculadoraAprimoramento.calcular(base: base1000, nivel: nivel);

        for (final AtributoItem atributo in AtributoItem.values) {
          expect(resultado.status.valorDe(atributo), esperado, reason: '+$nivel, ${atributo.name}');
          expect(resultado.ganho.valorDe(atributo), esperado - 1000, reason: '+$nivel, ${atributo.name}');
        }
      });
    });

    test('arredonda para baixo quando o resultado tem casas decimais', () {
      expect(CalculadoraAprimoramento.calcular(base: const StatusItem(hp: 333), nivel: 1).status.hp, 342);
      expect(CalculadoraAprimoramento.calcular(base: const StatusItem(hp: 333), nivel: 11).status.hp, 849);
    });

    test('não perde 1 ponto por erro de ponto flutuante (100 × 1,16 = 116, não 115)', () {
      final ResultadoAprimoramento resultado = CalculadoraAprimoramento.calcular(
        base: const StatusItem(ataqueFisico: 100, ataqueMagico: 100, defesaFisica: 100, defesaMagica: 100, hp: 100),
        nivel: 4,
      );

      expect(
          resultado.status,
          const StatusItem(
            ataqueFisico: 116,
            ataqueMagico: 116,
            defesaFisica: 116,
            defesaMagica: 116,
            hp: 116,
          ));
    });

    test('calcula cada status de forma independente e deixa zero como zero', () {
      final ResultadoAprimoramento resultado = CalculadoraAprimoramento.calcular(
        base: const StatusItem(ataqueFisico: 179, defesaFisica: 417, defesaMagica: 293, hp: 7646),
        nivel: 7,
      );

      expect(resultado.percentual, 145);
      expect(
        resultado.status,
        const StatusItem(ataqueFisico: 259, defesaFisica: 604, defesaMagica: 424, hp: 11086),
      );
      expect(
        resultado.ganho,
        const StatusItem(ataqueFisico: 80, defesaFisica: 187, defesaMagica: 131, hp: 3440),
      );
    });

    test('lança RangeError para nível fora de 0 a 12', () {
      expect(() => CalculadoraAprimoramento.calcular(base: base1000, nivel: -1), throwsRangeError);
      expect(() => CalculadoraAprimoramento.calcular(base: base1000, nivel: 13), throwsRangeError);
    });

    test('lança RangeError para qualquer status base negativo', () {
      for (final StatusItem base in const [
        StatusItem(ataqueFisico: -1),
        StatusItem(ataqueMagico: -1),
        StatusItem(defesaFisica: -1),
        StatusItem(defesaMagica: -1),
        StatusItem(hp: -1),
      ]) {
        expect(() => CalculadoraAprimoramento.calcular(base: base, nivel: 1), throwsRangeError, reason: '$base');
      }
    });
  });

  test('nivelMaximo é 12, o último nível da tabela', () {
    expect(CalculadoraAprimoramento.nivelMaximo, 12);
  });

  test('calcularTodosOsNiveis devolve do +0 ao +12, em ordem', () {
    final List<ResultadoAprimoramento> tabela =
        CalculadoraAprimoramento.calcularTodosOsNiveis(base: const StatusItem(ataqueFisico: 1000, hp: 500));

    expect(tabela.map((resultado) => resultado.nivel), List.generate(13, (nivel) => nivel));
    expect(tabela.first.status, const StatusItem(ataqueFisico: 1000, hp: 500));
    expect(tabela.last.status, const StatusItem(ataqueFisico: 2950, hp: 1475));
  });
}
