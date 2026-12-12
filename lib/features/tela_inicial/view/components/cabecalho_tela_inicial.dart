import 'package:elsword_classico_app/shared_view/marca_app.dart';
import 'package:elsword_classico_app/themes/app_spacing.dart';
import 'package:elsword_classico_app/themes/theme_color.dart';
import 'package:flutter/material.dart';

class CabecalhoTelaInicial extends StatelessWidget {
  const CabecalhoTelaInicial({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const EmblemaApp(tamanho: 104),
        const SizedBox(height: AppSpacing.xs),
        const TituloMarca(tamanho: 32, espacamento: 6),
        const SizedBox(height: AppSpacing.ss),
        const SubtituloMarca(tamanho: 14),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Guia do servidor',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: ThemeColor.textoSecundario),
        ),
      ],
    );
  }
}
