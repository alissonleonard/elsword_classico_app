import 'package:elsword_classico_app/features/conjuntos/view/components/topico_conjunto.dart';
import 'package:elsword_classico_app/models/conjunto.dart';
import 'package:elsword_classico_app/shared_view/selo.dart';
import 'package:elsword_classico_app/themes/app_spacing.dart';
import 'package:elsword_classico_app/themes/theme_color.dart';
import 'package:flutter/material.dart';

class BlocoBonusConjunto extends StatelessWidget {
  const BlocoBonusConjunto({super.key, required this.bonus});

  final BonusConjunto bonus;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Selo(texto: '${bonus.pecas} peças', cor: ThemeColor.dourado),
          const SizedBox(height: AppSpacing.xs),
          for (final String efeito in bonus.efeitos) TopicoConjunto(texto: efeito),
        ],
      ),
    );
  }
}
