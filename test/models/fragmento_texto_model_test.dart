import 'package:elsword_classico_app/models/fragmento_texto.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const FragmentoTexto fragmento = FragmentoTexto(texto: 'HP', esquerda: 10, topo: 20, direita: 40, base: 38);

  test('calcula altura e centro vertical', () {
    expect(fragmento.altura, 18);
    expect(fragmento.centroVertical, 29);
  });

  test('fragmentos com mesmo texto e posição são iguais', () {
    expect(fragmento, const FragmentoTexto(texto: 'HP', esquerda: 10, topo: 20, direita: 40, base: 38));
    expect(fragmento, isNot(const FragmentoTexto(texto: 'HP', esquerda: 11, topo: 20, direita: 40, base: 38)));
  });
}
