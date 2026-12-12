import 'package:elsword_classico_app/features/guia_up/cubit/guia_up_cubit.dart';
import 'package:elsword_classico_app/features/guia_up/cubit/guia_up_state.dart';
import 'package:elsword_classico_app/features/guia_up/view/components/chegada_mapa_guia.dart';
import 'package:elsword_classico_app/features/guia_up/view/components/emblema_regiao_guia.dart';
import 'package:elsword_classico_app/features/guia_up/view/components/etapa_mapa_guia.dart';
import 'package:elsword_classico_app/features/guia_up/view/components/faixa_parte_guia.dart';
import 'package:elsword_classico_app/features/guia_up/view/components/marcador_etapa_guia.dart';
import 'package:elsword_classico_app/features/guia_up/view/guia_up_visual.dart';
import 'package:elsword_classico_app/features/guia_up/view/mapa/layout_mapa_guia.dart';
import 'package:elsword_classico_app/features/guia_up/view/mapa/pintores_mapa_guia.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MapaGuiaUp extends StatelessWidget {
  const MapaGuiaUp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GuiaUpCubit, GuiaUpState>(
      buildWhen: (_, atual) => atual.status.isNivelAlterado,
      builder: (context, state) => LayoutBuilder(
        builder: (context, restricoes) {
          final LayoutMapaGuia layout = LayoutMapaGuia.calcular(
            partes: state.guia?.partes ?? const [],
            largura: restricoes.maxWidth,
          );
          final int indiceAtual = state.indicePassoAtual;

          return SizedBox(
            height: layout.altura,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: RepaintBoundary(
                    child: CustomPaint(
                      painter: FundoMapaPainter(
                        layout: layout,
                        coresRegioes: [for (final RegiaoNoMapa regiao in layout.regioes) regiao.regiao.cor],
                      ),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(
                      begin: 0,
                      end: layout.pontoDoProgresso(
                        indicePasso: indiceAtual,
                        chegouAoFim: state.chegouAoNivelMaximo,
                      ),
                    ),
                    duration: const Duration(milliseconds: 900),
                    curve: Curves.easeInOutCubic,
                    builder: (context, ponto, _) => CustomPaint(
                      painter: TrilhaPercorridaPainter(layout: layout, ponto: ponto),
                    ),
                  ),
                ),
                for (final ParteNoMapa parte in layout.partes)
                  Positioned(
                    top: parte.topo,
                    left: 0,
                    right: 0,
                    height: LayoutMapaGuia.alturaFaixaParte,
                    child: FaixaParteGuia(parte: parte.parte),
                  ),
                for (final RegiaoNoMapa regiao in layout.regioes)
                  Positioned(
                    top: regiao.centroEmblema.dy - LayoutMapaGuia.alturaEmblema / 2,
                    left: 0,
                    right: 0,
                    height: LayoutMapaGuia.alturaEmblema,
                    child: Center(
                      child: EmblemaRegiaoGuia(
                        regiao: regiao.regiao,
                        alcancada: indiceAtual >= regiao.indicePrimeiroPasso,
                      ),
                    ),
                  ),
                for (final EtapaNoMapa etapa in layout.etapas)
                  Positioned(
                    top: etapa.centro.dy - LayoutMapaGuia.alturaEtapa / 2,
                    left: 0,
                    right: 0,
                    height: LayoutMapaGuia.alturaEtapa,
                    child: EtapaMapaGuia(
                      etapa: etapa,
                      largura: layout.largura,
                      situacao: etapa.passo.indice < indiceAtual
                          ? SituacaoEtapa.concluida
                          : etapa.passo.indice == indiceAtual
                              ? SituacaoEtapa.atual
                              : SituacaoEtapa.futura,
                    ),
                  ),
                Positioned(
                  top: layout.chegada.dy - LayoutMapaGuia.alturaChegada / 2,
                  left: 0,
                  right: 0,
                  height: LayoutMapaGuia.alturaChegada,
                  child: Center(
                    child: ChegadaMapaGuia(nivelMaximo: state.nivelMaximo, alcancada: state.chegouAoNivelMaximo),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
