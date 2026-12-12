import 'package:elsword_classico_app/features/aprimoramento/cubit/aprimoramento_cubit.dart';
import 'package:elsword_classico_app/themes/app_spacing.dart';
import 'package:elsword_classico_app/themes/theme_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SeletorNivelAprimoramento extends StatelessWidget {
  const SeletorNivelAprimoramento({
    super.key,
    required this.nivel,
    required this.nivelMaximo,
    required this.percentual,
    required this.podeDiminuir,
    required this.podeAumentar,
  });

  final int nivel;
  final int nivelMaximo;
  final int percentual;
  final bool podeDiminuir;
  final bool podeAumentar;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final AprimoramentoCubit cubit = context.read<AprimoramentoCubit>();

    return Card(
      color: ThemeColor.superficie,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.sm, AppSpacing.sm, AppSpacing.sm, AppSpacing.xs),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'NÍVEL DE APRIMORAMENTO',
              style: textTheme.labelLarge?.copyWith(color: ThemeColor.textoSecundario),
            ),
            const SizedBox(height: AppSpacing.xs),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton.filledTonal(
                  onPressed: podeDiminuir ? cubit.diminuirNivel : null,
                  icon: const Icon(Icons.remove),
                  tooltip: 'Diminuir nível',
                ),
                Text(
                  '+$nivel',
                  style: textTheme.displayMedium?.copyWith(color: ThemeColor.dourado, fontWeight: FontWeight.bold),
                ),
                IconButton.filledTonal(
                  onPressed: podeAumentar ? cubit.aumentarNivel : null,
                  icon: const Icon(Icons.add),
                  tooltip: 'Aumentar nível',
                ),
              ],
            ),
            Text(
              '$percentual% do status do +0',
              style: textTheme.bodyMedium?.copyWith(color: ThemeColor.textoSecundario),
            ),
            Slider(
              value: nivel.toDouble(),
              max: nivelMaximo.toDouble(),
              divisions: nivelMaximo,
              label: '+$nivel',
              onChanged: (valor) => cubit.selecionarNivel(valor.round()),
            ),
          ],
        ),
      ),
    );
  }
}
