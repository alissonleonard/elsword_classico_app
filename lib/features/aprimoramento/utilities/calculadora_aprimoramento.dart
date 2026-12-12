import 'package:elsword_classico_app/models/conjunto.dart';
import 'package:equatable/equatable.dart';

class ResultadoAprimoramento extends Equatable {
  const ResultadoAprimoramento({
    required this.nivel,
    required this.percentual,
    required this.status,
    required this.ganho,
  });

  final int nivel;

  final int percentual;

  final StatusItem status;

  final StatusItem ganho;

  @override
  List<Object?> get props => [nivel, percentual, status, ganho];
}

class CalculadoraAprimoramento {
  static const List<int> percentuaisPorNivel = [100, 103, 106, 109, 116, 123, 130, 145, 160, 175, 215, 255, 295];

  static int get nivelMaximo => percentuaisPorNivel.length - 1;

  static ResultadoAprimoramento calcular({
    required StatusItem base,
    required int nivel,
  }) {
    RangeError.checkValueInInterval(nivel, 0, nivelMaximo, 'nivel');
    for (final AtributoItem atributo in AtributoItem.values) {
      RangeError.checkNotNegative(base.valorDe(atributo), atributo.name);
    }

    final int percentual = percentuaisPorNivel[nivel];
    final StatusItem status = base.mapear((valor) => valor * percentual ~/ 100);

    return ResultadoAprimoramento(
      nivel: nivel,
      percentual: percentual,
      status: status,
      ganho: status - base,
    );
  }

  static List<ResultadoAprimoramento> calcularTodosOsNiveis({required StatusItem base}) {
    return [
      for (int nivel = 0; nivel <= nivelMaximo; nivel++) calcular(base: base, nivel: nivel),
    ];
  }
}
