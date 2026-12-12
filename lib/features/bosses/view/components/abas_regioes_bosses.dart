import 'package:elsword_classico_app/features/bosses/cubit/bosses_state.dart';
import 'package:elsword_classico_app/features/bosses/view/components/lista_bosses_regiao.dart';
import 'package:flutter/material.dart';

class AbasRegioesBosses extends StatelessWidget {
  const AbasRegioesBosses({super.key, required this.regioes});

  final List<RegiaoBosses> regioes;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      key: ValueKey(regioes.length),
      length: regioes.length,
      child: Column(
        children: [
          TabBar(
            isScrollable: true,
            tabs: [
              for (final RegiaoBosses regiao in regioes) Tab(text: '${regiao.nome} (${regiao.totalBosses})'),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                for (final RegiaoBosses regiao in regioes) ListaBossesRegiao(regiao: regiao),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
