import 'package:elsword_classico_app/features/bosses/view/components/aviso_sem_informacoes.dart';
import 'package:elsword_classico_app/features/bosses/view/components/cabecalho_boss_detalhe.dart';
import 'package:elsword_classico_app/features/bosses/view/components/secao_boss_detalhe.dart';
import 'package:elsword_classico_app/models/boss.dart';
import 'package:elsword_classico_app/themes/app_spacing.dart';
import 'package:flutter/material.dart';

class BossDetalhePage extends StatelessWidget {
  const BossDetalhePage({super.key, required this.boss});

  final Boss boss;

  static Route<void> route(Boss boss) {
    return MaterialPageRoute<void>(builder: (_) => BossDetalhePage(boss: boss));
  }

  @override
  Widget build(BuildContext context) {
    final String? descricao = boss.descricao;

    return Scaffold(
      appBar: AppBar(title: Text(boss.nome)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.sm, AppSpacing.xs, AppSpacing.sm, AppSpacing.lg),
        children: [
          CabecalhoBossDetalhe(boss: boss),
          if (descricao != null) SecaoBossDetalhe(titulo: 'Sobre', icone: Icons.info_outline, paragrafo: descricao),
          if (boss.mecanicas.isNotEmpty)
            SecaoBossDetalhe(titulo: 'Mecânicas', icone: Icons.bolt, itens: boss.mecanicas),
          if (boss.dicas.isNotEmpty)
            SecaoBossDetalhe(titulo: 'Dicas', icone: Icons.lightbulb_outline, itens: boss.dicas),
          if (boss.drops.isNotEmpty)
            SecaoBossDetalhe(titulo: 'Drops', icone: Icons.inventory_2_outlined, itens: boss.drops),
          if (boss.mecanicas.isEmpty && boss.dicas.isEmpty) const AvisoSemInformacoes(),
        ],
      ),
    );
  }
}
