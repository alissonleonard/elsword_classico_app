import 'package:elsword_classico_app/themes/theme_color.dart';
import 'package:flutter/material.dart';

class IconeBoss extends StatelessWidget {
  const IconeBoss({super.key, required this.subBoss, required this.tamanho});

  final bool subBoss;
  final double tamanho;

  @override
  Widget build(BuildContext context) {
    final Color cor = subBoss ? ThemeColor.subBoss : ThemeColor.bossFinal;

    return Container(
      width: tamanho,
      height: tamanho,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: cor.withOpacity(0.15),
        border: Border.all(color: cor.withOpacity(0.6)),
      ),
      child: Icon(
        subBoss ? Icons.flash_on : Icons.local_fire_department,
        color: cor,
        size: tamanho * 0.55,
      ),
    );
  }
}
