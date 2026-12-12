import 'package:elsword_classico_app/features/aprimoramento/cubit/aprimoramento_state.dart';
import 'package:elsword_classico_app/features/aprimoramento/utilities/calculadora_aprimoramento.dart';
import 'package:elsword_classico_app/models/conjunto.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  AprimoramentoState estadoCom(StatusItem status, {int nivel = 0}) => AprimoramentoState(
        peca: PecaConjunto(nome: 'Peça', tipo: 'Arma', status: status),
        niveis: CalculadoraAprimoramento.calcularTodosOsNiveis(base: status),
        nivel: nivel,
      );

  group('AprimoramentoStatusX', () {
    test('cada getter só é verdadeiro para o próprio status', () {
      for (final AprimoramentoStatus status in AprimoramentoStatus.values) {
        expect(status.isInicial, status == AprimoramentoStatus.inicial);
        expect(status.isNivelAlterado, status == AprimoramentoStatus.nivelAlterado);
      }
    });
  });

  group('limites de nível', () {
    const StatusItem status = StatusItem(ataqueFisico: 100);

    test('no +0 só pode aumentar', () {
      final AprimoramentoState state = estadoCom(status);

      expect(state.podeDiminuir, isFalse);
      expect(state.podeAumentar, isTrue);
    });

    test('no nível máximo só pode diminuir', () {
      final AprimoramentoState state = estadoCom(status, nivel: CalculadoraAprimoramento.nivelMaximo);

      expect(state.podeDiminuir, isTrue);
      expect(state.podeAumentar, isFalse);
    });

    test('resultado é o do nível atual', () {
      final AprimoramentoState state = estadoCom(status, nivel: 4);

      expect(state.resultado.nivel, 4);
      expect(state.resultado.status.ataqueFisico, 116);
    });
  });

  test('atributos são os status que a peça tem no +0', () {
    final AprimoramentoState state = estadoCom(const StatusItem(defesaFisica: 30, defesaMagica: 30));

    expect(state.atributos, [AtributoItem.defesaFisica, AtributoItem.defesaMagica]);
  });

  test('copyWith troca só status e nível', () {
    final AprimoramentoState original = estadoCom(const StatusItem(ataqueFisico: 100));
    final AprimoramentoState copia = original.copyWith(status: AprimoramentoStatus.nivelAlterado, nivel: 3);

    expect(copia.status, AprimoramentoStatus.nivelAlterado);
    expect(copia.nivel, 3);
    expect(copia.peca, original.peca);
    expect(copia.niveis, original.niveis);
    expect(original.copyWith(), original);
  });
}
