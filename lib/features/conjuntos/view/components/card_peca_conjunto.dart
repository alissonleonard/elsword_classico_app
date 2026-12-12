import 'package:elsword_classico_app/features/aprimoramento/view/aprimoramento_page.dart';
import 'package:elsword_classico_app/features/conjuntos/view/components/status_peca.dart';
import 'package:elsword_classico_app/models/conjunto.dart';
import 'package:elsword_classico_app/shared_view/icone_peca.dart';
import 'package:elsword_classico_app/themes/app_icon_size.dart';
import 'package:elsword_classico_app/themes/app_spacing.dart';
import 'package:elsword_classico_app/themes/theme_color.dart';
import 'package:flutter/material.dart';

class CardPecaConjunto extends StatelessWidget {
  const CardPecaConjunto({super.key, required this.peca});

  final PecaConjunto peca;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Card(
      color: ThemeColor.superficie,
      child: InkWell(
        onTap: () => Navigator.of(context).push(AprimoramentoPage.route(peca)),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  IconePeca(tipo: peca.tipoPeca, tamanho: AppIconSize.xl),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          peca.nome,
                          style: textTheme.titleMedium?.copyWith(color: ThemeColor.texto),
                        ),
                        Text(
                          peca.tipo,
                          style: textTheme.bodyMedium?.copyWith(color: ThemeColor.textoSecundario),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  const Icon(Icons.trending_up, color: ThemeColor.dourado, size: AppIconSize.md),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              StatusPeca(status: peca.status),
            ],
          ),
        ),
      ),
    );
  }
}
