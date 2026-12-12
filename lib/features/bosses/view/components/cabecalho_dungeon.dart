import 'package:elsword_classico_app/features/bosses/cubit/bosses_state.dart';
import 'package:elsword_classico_app/shared_view/selo.dart';
import 'package:elsword_classico_app/themes/app_spacing.dart';
import 'package:elsword_classico_app/themes/theme_color.dart';
import 'package:flutter/material.dart';

class CabecalhoDungeon extends StatelessWidget {
  const CabecalhoDungeon({super.key, required this.dungeon});

  final DungeonBosses dungeon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm, bottom: AppSpacing.xs),
      child: Row(
        children: [
          Expanded(
            child: Text(
              dungeon.nome,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: dungeon.secreta ? ThemeColor.secreta : ThemeColor.dourado,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
          if (dungeon.secreta) ...[
            const SizedBox(width: AppSpacing.xs),
            const Selo(texto: 'Secreta', cor: ThemeColor.secreta),
          ],
        ],
      ),
    );
  }
}
