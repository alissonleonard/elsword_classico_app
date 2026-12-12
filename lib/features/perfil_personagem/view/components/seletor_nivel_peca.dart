import 'package:elsword_classico_app/features/aprimoramento/utilities/calculadora_aprimoramento.dart';
import 'package:elsword_classico_app/themes/app_spacing.dart';
import 'package:elsword_classico_app/themes/theme_color.dart';
import 'package:flutter/material.dart';

class SeletorNivelPeca extends StatelessWidget {
  const SeletorNivelPeca({
    super.key,
    required this.nivel,
    required this.aoAlterar,
  });

  final int nivel;
  final ValueChanged<int> aoAlterar;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('Aprimoramento', style: textTheme.bodyMedium?.copyWith(color: ThemeColor.textoSecundario)),
        const SizedBox(width: AppSpacing.xs),
        IconButton(
          visualDensity: VisualDensity.compact,
          onPressed: nivel > 0 ? () => aoAlterar(nivel - 1) : null,
          icon: const Icon(Icons.remove_circle_outline),
          tooltip: 'Diminuir nível',
        ),
        SizedBox(
          width: AppSpacing.lg + AppSpacing.xs,
          child: Text(
            '+$nivel',
            textAlign: TextAlign.center,
            style: textTheme.titleMedium?.copyWith(color: ThemeColor.dourado, fontWeight: FontWeight.bold),
          ),
        ),
        IconButton(
          visualDensity: VisualDensity.compact,
          onPressed: nivel < CalculadoraAprimoramento.nivelMaximo ? () => aoAlterar(nivel + 1) : null,
          icon: const Icon(Icons.add_circle_outline),
          tooltip: 'Aumentar nível',
        ),
      ],
    );
  }
}
