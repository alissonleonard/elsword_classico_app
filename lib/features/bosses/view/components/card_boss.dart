import 'package:elsword_classico_app/features/bosses/view/boss_detalhe_page.dart';
import 'package:elsword_classico_app/features/bosses/view/components/icone_boss.dart';
import 'package:elsword_classico_app/models/boss.dart';
import 'package:elsword_classico_app/shared_view/selo.dart';
import 'package:elsword_classico_app/themes/app_icon_size.dart';
import 'package:elsword_classico_app/themes/app_spacing.dart';
import 'package:elsword_classico_app/themes/theme_color.dart';
import 'package:flutter/material.dart';

class CardBoss extends StatelessWidget {
  const CardBoss({super.key, required this.boss});

  final Boss boss;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final String? descricao = boss.descricao;

    return Card(
      color: ThemeColor.superficie,
      child: InkWell(
        onTap: () => Navigator.of(context).push(BossDetalhePage.route(boss)),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Row(
            children: [
              IconeBoss(subBoss: boss.subBoss, tamanho: AppIconSize.xl),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      boss.nome,
                      style: textTheme.titleMedium?.copyWith(color: ThemeColor.texto),
                    ),
                    const SizedBox(height: AppSpacing.ss),
                    boss.subBoss
                        ? const Selo(texto: 'Sub-boss', cor: ThemeColor.subBoss)
                        : const Selo(texto: 'Boss final', cor: ThemeColor.bossFinal),
                    if (descricao != null) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        descricao,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodyMedium?.copyWith(color: ThemeColor.textoSecundario),
                      ),
                    ],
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
