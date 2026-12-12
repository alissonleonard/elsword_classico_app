import 'package:elsword_classico_app/features/guia_up/cubit/guia_up_cubit.dart';
import 'package:elsword_classico_app/features/guia_up/cubit/guia_up_state.dart';
import 'package:elsword_classico_app/features/guia_up/view/guia_up_visual.dart';
import 'package:elsword_classico_app/models/guia_up.dart';
import 'package:elsword_classico_app/themes/app_radius.dart';
import 'package:elsword_classico_app/themes/app_spacing.dart';
import 'package:elsword_classico_app/themes/theme_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class PainelNivelGuia extends StatelessWidget {
  const PainelNivelGuia({super.key});

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return BlocBuilder<GuiaUpCubit, GuiaUpState>(
      buildWhen: (_, atual) => atual.status.isNivelAlterado,
      builder: (context, state) {
        final GuiaUpCubit cubit = context.read<GuiaUpCubit>();
        final PassoGuia? passo = state.passoAtual;

        return Material(
          color: ThemeColor.superficie,
          elevation: 16,
          shadowColor: Colors.black,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.sm, AppSpacing.sm, AppSpacing.sm, AppSpacing.xs),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      IconButton.filledTonal(
                        onPressed: state.podeDiminuir ? cubit.diminuirNivel : null,
                        icon: const Icon(Icons.remove),
                      ),
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'SEU NÍVEL',
                              style: textTheme.labelSmall?.copyWith(
                                color: ThemeColor.textoSecundario,
                                letterSpacing: 2,
                              ),
                            ),
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 220),
                              transitionBuilder: (child, animacao) => ScaleTransition(
                                scale: Tween(begin: 0.6, end: 1.0).animate(animacao),
                                child: FadeTransition(opacity: animacao, child: child),
                              ),
                              child: Text(
                                '${state.nivel}',
                                key: ValueKey(state.nivel),
                                style: textTheme.headlineMedium?.copyWith(
                                  color: ThemeColor.dourado,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton.filledTonal(
                        onPressed: state.podeAumentar ? cubit.aumentarNivel : null,
                        icon: const Icon(Icons.add),
                      ),
                    ],
                  ),
                  if (state.nivelMaximo > GuiaUpState.nivelMinimo)
                    Slider(
                      value: state.nivel.toDouble(),
                      min: GuiaUpState.nivelMinimo.toDouble(),
                      max: state.nivelMaximo.toDouble(),
                      divisions: state.nivelMaximo - GuiaUpState.nivelMinimo,
                      label: 'Nv. ${state.nivel}',
                      activeColor: ThemeColor.dourado,
                      onChanged: (valor) => cubit.selecionarNivel(valor.round()),
                    ),
                  if (passo != null)
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 350),
                      transitionBuilder: (child, animacao) => FadeTransition(
                        opacity: animacao,
                        child: SlideTransition(
                          position: Tween(begin: const Offset(0, 0.25), end: Offset.zero).animate(animacao),
                          child: child,
                        ),
                      ),
                      child: ResumoPassoGuia(
                        key: ValueKey(state.chegouAoNivelMaximo ? -1 : passo.indice),
                        passo: passo,
                        proximo: state.proximoPassoComMarco,
                        chegouAoFim: state.chegouAoNivelMaximo,
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class ResumoPassoGuia extends StatelessWidget {
  const ResumoPassoGuia({super.key, required this.passo, required this.proximo, required this.chegouAoFim});

  final PassoGuia passo;
  final PassoGuia? proximo;
  final bool chegouAoFim;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final Color cor = chegouAoFim ? ThemeColor.dourado : passo.regiao.cor;
    final PassoGuia? proximoPasso = proximo;
    final MarcoGuia? proximoMarco = proximoPasso?.etapa.marcos.first;

    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: cor.withOpacity(0.18),
            border: Border.all(color: cor, width: 2),
          ),
          child: Icon(chegouAoFim ? Icons.emoji_events : passo.regiao.icone, color: cor, size: 22),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                chegouAoFim
                    ? 'NÍVEL MÁXIMO'
                    : '${passo.regiao.nome.toUpperCase()} · NV. ${passo.etapa.nivelMinimo}–${passo.etapa.nivelMaximo}',
                style: textTheme.labelMedium?.copyWith(color: cor, letterSpacing: 1.2, fontWeight: FontWeight.w800),
              ),
              Text(
                chegouAoFim ? 'Você completou o guia de up!' : passo.etapa.local,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.titleMedium?.copyWith(color: ThemeColor.texto, fontWeight: FontWeight.w700),
              ),
              if (!chegouAoFim)
                Text(
                  passo.etapa.onde,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall?.copyWith(color: ThemeColor.textoSecundario),
                ),
              if (!chegouAoFim && proximoPasso != null && proximoMarco != null)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Row(
                    children: [
                      Icon(proximoMarco.tipo.icone, size: 14, color: proximoMarco.tipo.cor),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          'Próximo: ${proximoMarco.texto} (Nv. ${proximoPasso.etapa.nivelMinimo})',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.labelSmall?.copyWith(color: proximoMarco.tipo.cor),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
