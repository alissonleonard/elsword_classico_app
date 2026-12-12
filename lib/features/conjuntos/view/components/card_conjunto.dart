import 'package:elsword_classico_app/features/conjuntos/view/categoria_conjunto_visual.dart';
import 'package:elsword_classico_app/features/conjuntos/view/conjunto_detalhe_page.dart';
import 'package:elsword_classico_app/models/conjunto.dart';
import 'package:elsword_classico_app/themes/app_icon_size.dart';
import 'package:elsword_classico_app/themes/app_spacing.dart';
import 'package:elsword_classico_app/themes/theme_color.dart';
import 'package:flutter/material.dart';

class CardConjunto extends StatelessWidget {
  const CardConjunto({super.key, required this.conjunto});

  final Conjunto conjunto;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final String? regiao = conjunto.regiao;
    final int? nivelNecessario = conjunto.nivelNecessario;
    final String resumo = [
      if (regiao != null) regiao,
      if (nivelNecessario != null) 'Nível $nivelNecessario',
      '${conjunto.pecas.length} peças',
    ].join(' · ');

    return Card(
      color: ThemeColor.superficie,
      child: InkWell(
        onTap: () => Navigator.of(context).push(ConjuntoDetalhePage.route(conjunto)),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Row(
            children: [
              Container(
                width: AppIconSize.xl,
                height: AppIconSize.xl,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: conjunto.categoria.cor.withOpacity(0.15),
                  border: Border.all(color: conjunto.categoria.cor.withOpacity(0.6)),
                ),
                child: Icon(Icons.shield, color: conjunto.categoria.cor, size: AppIconSize.md),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      conjunto.nome,
                      style: textTheme.titleMedium?.copyWith(color: ThemeColor.texto),
                    ),
                    const SizedBox(height: AppSpacing.ss),
                    Text(
                      resumo,
                      style: textTheme.bodyMedium?.copyWith(color: ThemeColor.textoSecundario),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              const Icon(Icons.chevron_right, color: ThemeColor.textoSecundario, size: AppIconSize.md),
            ],
          ),
        ),
      ),
    );
  }
}
