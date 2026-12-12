import 'package:elsword_classico_app/models/conjunto.dart';
import 'package:elsword_classico_app/themes/theme_color.dart';
import 'package:flutter/material.dart';

extension CategoriaConjuntoVisual on CategoriaConjunto {
  String get titulo => switch (this) {
        CategoriaConjunto.secreta => 'Dungeons secretas',
        CategoriaConjunto.henir => 'Henir',
        CategoriaConjunto.raid => 'Raids',
      };

  String get rotulo => switch (this) {
        CategoriaConjunto.secreta => 'Secreta',
        CategoriaConjunto.henir => 'Henir',
        CategoriaConjunto.raid => 'Raid',
      };

  IconData get icone => switch (this) {
        CategoriaConjunto.secreta => Icons.lock_outline,
        CategoriaConjunto.henir => Icons.hourglass_bottom,
        CategoriaConjunto.raid => Icons.groups,
      };

  Color get cor => switch (this) {
        CategoriaConjunto.secreta => ThemeColor.secreta,
        CategoriaConjunto.henir => ThemeColor.henir,
        CategoriaConjunto.raid => ThemeColor.bossFinal,
      };
}
