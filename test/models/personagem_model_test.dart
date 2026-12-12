import 'package:elsword_classico_app/models/personagem.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const Personagem raven = Personagem(
    id: 'raven',
    nome: 'Raven',
    classes: [
      ClassePersonagem(primeira: 'Sword Taker', segunda: 'Blade Master'),
      ClassePersonagem(primeira: 'Over Taker', segunda: 'Reckless Fist'),
    ],
  );

  test('lê o personagem do JSON com as classes', () {
    expect(
      Personagem.fromJson(const {
        'id': 'raven',
        'nome': 'Raven',
        'classes': [
          {'primeira': 'Sword Taker', 'segunda': 'Blade Master'},
          {'primeira': 'Over Taker', 'segunda': 'Reckless Fist'},
        ],
      }),
      raven,
    );
  });

  test('classeChamada acha o caminho pelo nome da 2ª classe', () {
    expect(raven.classeChamada('Reckless Fist'), raven.classes[1]);
    expect(raven.classeChamada('Sword Taker'), isNull);
    expect(raven.classeChamada(''), isNull);
  });
}
