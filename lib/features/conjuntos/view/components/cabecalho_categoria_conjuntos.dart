import 'package:elsword_classico_app/features/conjuntos/view/categoria_conjunto_visual.dart';
import 'package:elsword_classico_app/models/conjunto.dart';
import 'package:elsword_classico_app/themes/app_icon_size.dart';
import 'package:elsword_classico_app/themes/app_spacing.dart';
import 'package:flutter/material.dart';

class CabecalhoCategoriaConjuntos extends StatelessWidget {
  const CabecalhoCategoriaConjuntos({super.key, required this.categoria});

  final CategoriaConjunto categoria;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md, bottom: AppSpacing.xs),
      child: Row(
        children: [
          Icon(categoria.icone, color: categoria.cor, size: AppIconSize.sm),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(
              categoria.titulo.toUpperCase(),
              style: Theme.of(context).textTheme.labelLarge?.copyWith(color: categoria.cor),
            ),
          ),
        ],
      ),
    );
  }
}
