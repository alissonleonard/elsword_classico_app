import 'dart:math' as math;

import 'package:elsword_classico_app/features/guia_up/cubit/guia_up_cubit.dart';
import 'package:elsword_classico_app/features/guia_up/cubit/guia_up_state.dart';
import 'package:elsword_classico_app/features/guia_up/view/components/detalhe_etapa_guia.dart';
import 'package:elsword_classico_app/features/guia_up/view/components/marcador_etapa_guia.dart';
import 'package:elsword_classico_app/features/guia_up/view/components/rotulo_etapa_guia.dart';
import 'package:elsword_classico_app/features/guia_up/view/guia_up_visual.dart';
import 'package:elsword_classico_app/features/guia_up/view/mapa/layout_mapa_guia.dart';
import 'package:elsword_classico_app/themes/app_spacing.dart';
import 'package:elsword_classico_app/themes/theme_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class EtapaMapaGuia extends StatelessWidget {
  const EtapaMapaGuia({super.key, required this.etapa, required this.largura, required this.situacao});

  final EtapaNoMapa etapa;
  final double largura;
  final SituacaoEtapa situacao;

  static const double _raio = LayoutMapaGuia.diametroMarcador / 2;

  @override
  Widget build(BuildContext context) {
    final Color cor = etapa.passo.regiao.cor;
    final bool marcadorNaEsquerda = etapa.lado == LadoRotulo.direita;
    final double inicioAnimacao = math.min(etapa.passo.indice * 0.05, 0.55);
    final MarcadorEtapaGuia marcador = MarcadorEtapaGuia(etapa: etapa.passo.etapa, cor: cor, situacao: situacao);
    final Widget rotulo = Expanded(
      child: AnimatedOpacity(
        opacity: situacao == SituacaoEtapa.futura ? 0.72 : 1,
        duration: const Duration(milliseconds: 350),
        child: RotuloEtapaGuia(etapa: etapa.passo.etapa, cor: cor, alinharNoFim: !marcadorNaEsquerda),
      ),
    );

    return BlocListener<GuiaUpCubit, GuiaUpState>(
      listenWhen: (anterior, atual) =>
          atual.status.isNivelAlterado &&
          anterior.indicePassoAtual != atual.indicePassoAtual &&
          atual.indicePassoAtual == etapa.passo.indice,
      listener: (context, _) => Scrollable.ensureVisible(
        context,
        alignment: 0.5,
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeInOutCubic,
      ),
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 1100),
        curve: Interval(inicioAnimacao, inicioAnimacao + 0.45, curve: Curves.easeOutBack),
        builder: (context, progresso, child) => Opacity(
          opacity: progresso.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset((1 - progresso) * 48 * (marcadorNaEsquerda ? -1 : 1), 0),
            child: child,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(28),
            splashColor: cor.withOpacity(0.15),
            highlightColor: cor.withOpacity(0.08),
            onTap: () => showModalBottomSheet<void>(
              context: context,
              backgroundColor: ThemeColor.superficie,
              showDragHandle: true,
              builder: (_) => BlocProvider.value(
                value: context.read<GuiaUpCubit>(),
                child: DetalheEtapaGuia(passo: etapa.passo, atual: situacao == SituacaoEtapa.atual),
              ),
            ),
            child: Row(
              children: marcadorNaEsquerda
                  ? [
                      SizedBox(width: etapa.centro.dx - _raio),
                      marcador,
                      const SizedBox(width: AppSpacing.sm),
                      rotulo,
                      const SizedBox(width: AppSpacing.xs),
                    ]
                  : [
                      const SizedBox(width: AppSpacing.xs),
                      rotulo,
                      const SizedBox(width: AppSpacing.sm),
                      marcador,
                      SizedBox(width: largura - etapa.centro.dx - _raio),
                    ],
            ),
          ),
        ),
      ),
    );
  }
}
