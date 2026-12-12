import 'package:elsword_classico_app/features/bosses/view/components/icone_boss.dart';
import 'package:elsword_classico_app/models/boss.dart';
import 'package:elsword_classico_app/shared_view/selo.dart';
import 'package:elsword_classico_app/themes/app_spacing.dart';
import 'package:elsword_classico_app/themes/theme_color.dart';
import 'package:flutter/material.dart';

class CabecalhoBossDetalhe extends StatelessWidget {
  const CabecalhoBossDetalhe({super.key, required this.boss});

  final Boss boss;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Card(
      child: Ink(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: boss.subBoss
                ? const [ThemeColor.statusClaro, ThemeColor.statusEscuro]
                : const [ThemeColor.bossesClaro, ThemeColor.bossesEscuro],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconeBoss(subBoss: boss.subBoss, tamanho: 72),
              const SizedBox(height: AppSpacing.sm),
              Text(
                boss.nome,
                textAlign: TextAlign.center,
                style: textTheme.headlineSmall?.copyWith(color: ThemeColor.texto, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: AppSpacing.ss),
              Text(
                '${boss.regiao} · ${boss.dungeon}',
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium?.copyWith(color: ThemeColor.textoSecundario),
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  boss.subBoss
                      ? const Selo(texto: 'Sub-boss', cor: ThemeColor.subBoss)
                      : const Selo(texto: 'Boss final', cor: ThemeColor.bossFinal),
                  if (boss.secreta) const Selo(texto: 'Dungeon secreta', cor: ThemeColor.secreta),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
