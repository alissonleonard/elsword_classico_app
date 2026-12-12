import 'package:elsword_classico_app/models/conjunto.dart';

extension AtributoItemVisual on AtributoItem {
  String get rotulo => switch (this) {
        AtributoItem.ataqueFisico => 'Ataque Físico',
        AtributoItem.ataqueMagico => 'Ataque Mágico',
        AtributoItem.defesaFisica => 'Defesa Física',
        AtributoItem.defesaMagica => 'Defesa Mágica',
        AtributoItem.hp => 'HP',
      };

  String get rotuloCurto => switch (this) {
        AtributoItem.ataqueFisico => 'Atq. Físico',
        AtributoItem.ataqueMagico => 'Atq. Mágico',
        AtributoItem.defesaFisica => 'Def. Física',
        AtributoItem.defesaMagica => 'Def. Mágica',
        AtributoItem.hp => 'HP',
      };

  String get sigla => switch (this) {
        AtributoItem.ataqueFisico => 'ATQ FÍS',
        AtributoItem.ataqueMagico => 'ATQ MÁG',
        AtributoItem.defesaFisica => 'DEF FÍS',
        AtributoItem.defesaMagica => 'DEF MÁG',
        AtributoItem.hp => 'HP',
      };
}
