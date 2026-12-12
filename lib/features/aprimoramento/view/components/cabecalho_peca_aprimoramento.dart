import 'package:elsword_classico_app/models/conjunto.dart';
import 'package:elsword_classico_app/shared_view/icone_peca.dart';
import 'package:elsword_classico_app/themes/app_icon_size.dart';
import 'package:elsword_classico_app/themes/app_spacing.dart';
import 'package:elsword_classico_app/themes/theme_color.dart';
import 'package:flutter/material.dart';

class CabecalhoPecaAprimoramento extends StatelessWidget {
  const CabecalhoPecaAprimoramento({super.key, required this.peca});

  final PecaConjunto peca;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Card(
      child: Ink(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [ThemeColor.itensClaro, ThemeColor.itensEscuro],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconePeca(tipo: peca.tipoPeca, tamanho: AppIconSize.xl * 1.5),
              const SizedBox(height: AppSpacing.xs),
              Text(
                peca.nome,
                textAlign: TextAlign.center,
                style: textTheme.titleLarge?.copyWith(color: ThemeColor.texto, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: AppSpacing.ss),
              Text(
                peca.tipo,
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium?.copyWith(color: ThemeColor.textoSecundario),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
