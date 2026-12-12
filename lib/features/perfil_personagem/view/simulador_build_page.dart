import 'package:elsword_classico_app/data/repository/conjunto_repository.dart';
import 'package:elsword_classico_app/features/perfil_personagem/cubit/simulador_build_cubit.dart';
import 'package:elsword_classico_app/features/perfil_personagem/cubit/simulador_build_state.dart';
import 'package:elsword_classico_app/features/perfil_personagem/view/components/aba_bonus_simulador.dart';
import 'package:elsword_classico_app/features/perfil_personagem/view/components/aba_pecas_simulador.dart';
import 'package:elsword_classico_app/features/perfil_personagem/view/components/aba_status_simulador.dart';
import 'package:elsword_classico_app/features/perfil_personagem/view/components/avatar_perfil.dart';
import 'package:elsword_classico_app/features/perfil_personagem/view/components/estados_perfil.dart';
import 'package:elsword_classico_app/features/perfil_personagem/view/edicao_perfil_page.dart';
import 'package:elsword_classico_app/models/perfil_personagem.dart';
import 'package:elsword_classico_app/themes/app_icon_size.dart';
import 'package:elsword_classico_app/themes/app_spacing.dart';
import 'package:elsword_classico_app/themes/theme_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SimuladorBuildPage extends StatelessWidget {
  const SimuladorBuildPage({super.key, required this.perfil});

  final PerfilPersonagem perfil;

  static Route<void> route(PerfilPersonagem perfil) {
    return MaterialPageRoute<void>(builder: (_) => SimuladorBuildPage(perfil: perfil));
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => SimuladorBuildCubit(
        conjuntoRepository: context.read<ConjuntoRepository>(),
        perfil: perfil,
      )..carregar(),
      child: const SimuladorBuildView(),
    );
  }
}

class SimuladorBuildView extends StatelessWidget {
  const SimuladorBuildView({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const TituloSimulador(),
          actions: const [BotaoRestaurarSimulacao(), BotaoEditarPerfilSimulador()],
          bottom: const TabBar(
            tabAlignment: TabAlignment.fill,
            tabs: [
              Tab(text: 'Peças'),
              Tab(text: 'Status'),
              Tab(text: 'Bônus de set'),
            ],
          ),
        ),
        body: BlocBuilder<SimuladorBuildCubit, SimuladorBuildState>(
          buildWhen: (anterior, atual) =>
              anterior.status.isMontado != atual.status.isMontado || anterior.status.isErro != atual.status.isErro,
          builder: (context, state) {
            if (state.status.isErro) {
              return ErroPerfil(
                mensagem: state.mensagemErro ?? '',
                aoTentarDeNovo: () => context.read<SimuladorBuildCubit>().carregar(),
              );
            }
            if (!state.status.isMontado) return const CarregandoPerfil();
            return const TabBarView(
              children: [AbaPecasSimulador(), AbaStatusSimulador(), AbaBonusSimulador()],
            );
          },
        ),
      ),
    );
  }
}

class TituloSimulador extends StatelessWidget {
  const TituloSimulador({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SimuladorBuildCubit, SimuladorBuildState>(
      buildWhen: (_, atual) => atual.status.isPerfilAlterado,
      builder: (context, state) {
        final PerfilPersonagem perfil = state.perfil;
        final TextTheme textTheme = Theme.of(context).textTheme;

        return Row(
          children: [
            AvatarPerfil(caminhoFoto: perfil.caminhoFoto, nick: perfil.nick, tamanho: AppIconSize.lg + AppSpacing.ss),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(perfil.nick, maxLines: 1, overflow: TextOverflow.ellipsis),
                  Text(
                    perfil.classeEPersonagem,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall?.copyWith(color: ThemeColor.textoSecundario),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class BotaoRestaurarSimulacao extends StatelessWidget {
  const BotaoRestaurarSimulacao({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SimuladorBuildCubit, SimuladorBuildState>(
      buildWhen: (anterior, atual) => anterior.status != atual.status || atual.status.isEquipamentoAlterado,
      builder: (context, state) => IconButton(
        onPressed: state.simulacaoMudou ? () => context.read<SimuladorBuildCubit>().restaurar() : null,
        icon: const Icon(Icons.restart_alt),
        tooltip: 'Voltar ao equipamento do print',
      ),
    );
  }
}

class BotaoEditarPerfilSimulador extends StatelessWidget {
  const BotaoEditarPerfilSimulador({super.key});

  Future<void> _editar(BuildContext context) async {
    final SimuladorBuildCubit cubit = context.read<SimuladorBuildCubit>();
    final PerfilPersonagem? salvo = await Navigator.of(context).push(EdicaoPerfilPage.route(perfil: cubit.state.perfil));
    if (salvo != null) cubit.trocarPerfil(salvo);
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: () => _editar(context),
      icon: const Icon(Icons.edit_outlined),
      tooltip: 'Editar perfil',
    );
  }
}
