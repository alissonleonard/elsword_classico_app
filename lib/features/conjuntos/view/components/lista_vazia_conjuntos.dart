import 'package:elsword_classico_app/themes/app_icon_size.dart';
import 'package:elsword_classico_app/themes/app_spacing.dart';
import 'package:elsword_classico_app/themes/theme_color.dart';
import 'package:flutter/material.dart';

class ListaVaziaConjuntos extends StatelessWidget {
  const ListaVaziaConjuntos({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.search_off, color: ThemeColor.textoSecundario, size: AppIconSize.xl),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Nenhum set cadastrado ainda.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: ThemeColor.textoSecundario),
            ),
          ],
        ),
      ),
    );
  }
}
