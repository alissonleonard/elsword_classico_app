import 'package:elsword_classico_app/data/repository/boss_repository.dart';
import 'package:elsword_classico_app/features/bosses/cubit/bosses_cubit.dart';
import 'package:elsword_classico_app/features/bosses/cubit/bosses_state.dart';
import 'package:elsword_classico_app/features/bosses/view/components/abas_regioes_bosses.dart';
import 'package:elsword_classico_app/features/bosses/view/components/carregando_bosses.dart';
import 'package:elsword_classico_app/features/bosses/view/components/erro_bosses.dart';
import 'package:elsword_classico_app/features/bosses/view/components/lista_vazia_bosses.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class BossesPage extends StatelessWidget {
  const BossesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => BossesCubit(bossRepository: context.read<BossRepository>())..carregarBosses(),
      child: const BossesView(),
    );
  }
}

class BossesView extends StatelessWidget {
  const BossesView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Bosses')),
      body: BlocBuilder<BossesCubit, BossesState>(
        buildWhen: (anterior, atual) =>
            anterior.status != atual.status ||
            anterior.regioes != atual.regioes ||
            anterior.mensagemErro != atual.mensagemErro,
        builder: (context, state) => switch (state.status) {
          BossesStatus.inicial || BossesStatus.carregando => const CarregandoBosses(),
          BossesStatus.erro => ErroBosses(mensagem: state.mensagemErro ?? ''),
          BossesStatus.sucesso =>
            state.regioes.isEmpty ? const ListaVaziaBosses() : AbasRegioesBosses(regioes: state.regioes),
        },
      ),
    );
  }
}
