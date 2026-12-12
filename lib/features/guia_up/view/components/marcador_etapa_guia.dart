import 'package:elsword_classico_app/features/guia_up/view/guia_up_visual.dart';
import 'package:elsword_classico_app/features/guia_up/view/mapa/layout_mapa_guia.dart';
import 'package:elsword_classico_app/models/guia_up.dart';
import 'package:elsword_classico_app/themes/theme_color.dart';
import 'package:flutter/material.dart';

enum SituacaoEtapa { concluida, atual, futura }

class MarcadorEtapaGuia extends StatelessWidget {
  const MarcadorEtapaGuia({super.key, required this.etapa, required this.cor, required this.situacao});

  final EtapaGuia etapa;
  final Color cor;
  final SituacaoEtapa situacao;

  static const Duration _duracao = Duration(milliseconds: 350);

  @override
  Widget build(BuildContext context) {
    final bool atual = situacao == SituacaoEtapa.atual;
    final Color corConteudo = switch (situacao) {
      SituacaoEtapa.concluida || SituacaoEtapa.atual => ThemeColor.fundo,
      SituacaoEtapa.futura => cor,
    };

    return SizedBox.square(
      dimension: LayoutMapaGuia.diametroMarcador,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          AnimatedScale(
            scale: atual ? 1.18 : 1,
            duration: _duracao,
            curve: Curves.easeOutBack,
            child: AnimatedContainer(
              duration: _duracao,
              width: LayoutMapaGuia.diametroMarcador,
              height: LayoutMapaGuia.diametroMarcador,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: switch (situacao) {
                  SituacaoEtapa.concluida => cor,
                  SituacaoEtapa.atual => null,
                  SituacaoEtapa.futura => ThemeColor.superficie,
                },
                gradient:
                    atual ? const RadialGradient(colors: [Color(0xFFFFF0C2), ThemeColor.dourado], radius: 0.75) : null,
                border: Border.all(color: atual ? Colors.white : cor, width: atual ? 3 : 2.5),
                boxShadow: [
                  BoxShadow(
                    color: (atual ? ThemeColor.dourado : Colors.black).withOpacity(atual ? 0.7 : 0.35),
                    blurRadius: atual ? 22 : 8,
                    spreadRadius: atual ? 2 : 0,
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: etapa.marcos.isEmpty
                  ? Text(
                      '${etapa.nivelMinimo}',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: corConteudo,
                            fontWeight: FontWeight.w800,
                          ),
                    )
                  : Icon(etapa.marcos.first.tipo.icone, color: corConteudo, size: 26),
            ),
          ),
          if (situacao == SituacaoEtapa.concluida) const Positioned(right: -2, bottom: -2, child: SeloConcluidaGuia()),
          Positioned(
            top: -30,
            left: -40,
            right: -40,
            child: AnimatedOpacity(
              opacity: atual ? 1 : 0,
              duration: _duracao,
              child: const Center(child: PlaquinhaVoceGuia()),
            ),
          ),
        ],
      ),
    );
  }
}

class SeloConcluidaGuia extends StatelessWidget {
  const SeloConcluidaGuia({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: ThemeColor.ganho,
        border: Border.all(color: ThemeColor.fundo, width: 2),
      ),
      child: const Icon(Icons.check, size: 12, color: ThemeColor.fundo),
    );
  }
}

class PlaquinhaVoceGuia extends StatelessWidget {
  const PlaquinhaVoceGuia({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(999),
        boxShadow: [BoxShadow(color: ThemeColor.dourado.withOpacity(0.6), blurRadius: 10)],
      ),
      child: Text(
        'VOCÊ',
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: ThemeColor.fundo,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.5,
            ),
      ),
    );
  }
}
