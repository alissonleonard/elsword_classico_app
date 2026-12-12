import 'package:elsword_classico_app/features/conjuntos/cubit/conjuntos_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ConjuntosStatusX', () {
    test('cada getter só é verdadeiro para o próprio status', () {
      for (final ConjuntosStatus status in ConjuntosStatus.values) {
        expect(status.isInicial, status == ConjuntosStatus.inicial);
        expect(status.isCarregando, status == ConjuntosStatus.carregando);
        expect(status.isSucesso, status == ConjuntosStatus.sucesso);
        expect(status.isErro, status == ConjuntosStatus.erro);
      }
    });
  });

  test('ConjuntosState começa inicial, sem grupos e sem mensagem de erro', () {
    const ConjuntosState state = ConjuntosState();

    expect(state.status, ConjuntosStatus.inicial);
    expect(state.grupos, isEmpty);
    expect(state.mensagemErro, isNull);
  });
}
