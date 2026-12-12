import 'package:elsword_classico_app/features/bosses/cubit/bosses_state.dart';
import 'package:elsword_classico_app/features/bosses/view/components/cabecalho_dungeon.dart';
import 'package:elsword_classico_app/features/bosses/view/components/card_boss.dart';
import 'package:elsword_classico_app/models/boss.dart';
import 'package:elsword_classico_app/themes/app_spacing.dart';
import 'package:flutter/material.dart';

class ListaBossesRegiao extends StatelessWidget {
  const ListaBossesRegiao({super.key, required this.regiao});

  final RegiaoBosses regiao;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.sm, AppSpacing.xs, AppSpacing.sm, AppSpacing.md),
      children: [
        for (final DungeonBosses dungeon in regiao.dungeons) ...[
          CabecalhoDungeon(dungeon: dungeon),
          for (final Boss boss in dungeon.bosses)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: CardBoss(boss: boss),
            ),
        ],
      ],
    );
  }
}
