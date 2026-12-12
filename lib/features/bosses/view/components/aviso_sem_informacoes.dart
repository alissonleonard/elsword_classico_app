import 'package:elsword_classico_app/themes/app_radius.dart';
import 'package:elsword_classico_app/themes/app_spacing.dart';
import 'package:elsword_classico_app/themes/theme_color.dart';
import 'package:flutter/material.dart';

class AvisoSemInformacoes extends StatelessWidget {
  const AvisoSemInformacoes({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          color: ThemeColor.superficie,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: Colors.white12),
        ),
        child: Row(
          children: [
            const Icon(Icons.hourglass_empty, color: ThemeColor.textoSecundario),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                'Ainda não temos as mecânicas e dicas deste boss.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: ThemeColor.textoSecundario),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
