import 'package:elsword_classico_app/features/guia_up/cubit/guia_up_cubit.dart';
import 'package:elsword_classico_app/features/guia_up/cubit/guia_up_state.dart';
import 'package:elsword_classico_app/models/guia_up.dart';
import 'package:elsword_classico_app/themes/app_spacing.dart';
import 'package:elsword_classico_app/themes/theme_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CardTempoGuia extends StatelessWidget {
  const CardTempoGuia({super.key});

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return BlocBuilder<GuiaUpCubit, GuiaUpState>(
      buildWhen: (_, atual) => atual.status.isGrupoAlterado,
      builder: (context, state) {
        final TempoGuia? tempo = state.tempoSelecionado;
        final String? dica = state.guia?.dicaGrupo;

        return Card(
          color: ThemeColor.superficie,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Icon(Icons.timer_outlined, color: ThemeColor.dourado),
                    const SizedBox(width: AppSpacing.xs),
                    Text(
                      'Tempo até o nível ${state.nivelMaximo}',
                      style: textTheme.titleMedium?.copyWith(color: ThemeColor.texto),
                    ),
                  ],
                ),
                if (state.tempos.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.sm),
                  SegmentedButton<int>(
                    showSelectedIcon: false,
                    segments: [
                      for (int i = 0; i < state.tempos.length; i++)
                        ButtonSegment(value: i, label: Text(state.tempos[i].grupo)),
                    ],
                    selected: {state.indiceGrupo},
                    onSelectionChanged: (selecao) => context.read<GuiaUpCubit>().selecionarGrupo(selecao.first),
                  ),
                ],
                if (tempo != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    transitionBuilder: (child, animacao) => FadeTransition(
                      opacity: animacao,
                      child: ScaleTransition(scale: Tween(begin: 0.85, end: 1.0).animate(animacao), child: child),
                    ),
                    child: Column(
                      key: ValueKey(tempo),
                      children: [
                        Text(
                          '≈ ${tempo.tempo}',
                          style: textTheme.displaySmall?.copyWith(
                            color: ThemeColor.dourado,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          'upando ${tempo.grupo.toLowerCase()}, do começo ao nível ${state.nivelMaximo}',
                          textAlign: TextAlign.center,
                          style: textTheme.bodySmall?.copyWith(color: ThemeColor.textoSecundario),
                        ),
                      ],
                    ),
                  ),
                ],
                if (dica != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.groups, color: ThemeColor.ganho, size: 20),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: Text(dica, style: textTheme.bodyMedium?.copyWith(color: ThemeColor.textoSecundario)),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
