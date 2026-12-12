import 'package:elsword_classico_app/models/guia_up.dart';
import 'package:elsword_classico_app/themes/theme_color.dart';
import 'package:flutter/material.dart';

extension RegiaoGuiaVisual on RegiaoGuia {
  Color get cor => switch (id) {
        'ruben' => const Color(0xFF7BC67E),
        'elder' => const Color(0xFF4FC3A1),
        'besma' => const Color(0xFFEF8A4C),
        'altera' => const Color(0xFF5EC8E5),
        'peyita' => const Color(0xFFB39DDB),
        'velder' => const Color(0xFFF2C14E),
        'hamel' => const Color(0xFF4F8EF7),
        'sander' => const Color(0xFFD8B46A),
        'ranox' => const Color(0xFFE5544B),
        _ => ThemeColor.ganho,
      };

  IconData get icone => switch (id) {
        'ruben' => Icons.forest,
        'elder' => Icons.cottage,
        'besma' => Icons.terrain,
        'altera' => Icons.precision_manufacturing,
        'peyita' => Icons.temple_buddhist,
        'velder' => Icons.castle,
        'hamel' => Icons.water,
        'sander' => Icons.wb_sunny,
        'ranox' => Icons.volcano,
        _ => Icons.place,
      };
}

extension TipoMarcoGuiaVisual on TipoMarcoGuia {
  IconData get icone => switch (this) {
        TipoMarcoGuia.classe => Icons.military_tech,
        TipoMarcoGuia.pet => Icons.pets,
        TipoMarcoGuia.missao => Icons.assignment_turned_in,
        TipoMarcoGuia.grupo => Icons.groups,
      };

  Color get cor => switch (this) {
        TipoMarcoGuia.classe => ThemeColor.dourado,
        TipoMarcoGuia.pet => const Color(0xFFFF8FB1),
        TipoMarcoGuia.missao => ThemeColor.henir,
        TipoMarcoGuia.grupo => ThemeColor.ganho,
      };

  String get rotulo => switch (this) {
        TipoMarcoGuia.classe => 'Classe',
        TipoMarcoGuia.pet => 'Pet',
        TipoMarcoGuia.missao => 'Missão',
        TipoMarcoGuia.grupo => 'Grupo',
      };
}
