import 'package:elsword_classico_app/models/guia_up.dart';
import 'package:elsword_classico_app/themes/app_radius.dart';
import 'package:elsword_classico_app/themes/app_spacing.dart';
import 'package:elsword_classico_app/themes/theme_color.dart';
import 'package:flutter/material.dart';

class FaixaParteGuia extends StatelessWidget {
  const FaixaParteGuia({super.key, required this.parte});

  final ParteGuia parte;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final List<EtapaGuia> etapas = [for (final RegiaoGuia regiao in parte.regioes) ...regiao.etapas];
    final String trajeto = parte.regioes.isEmpty
        ? ''
        : [
            '${parte.regioes.first.nome} a ${parte.regioes.last.nome}',
            if (etapas.isNotEmpty) 'Nv. ${etapas.first.nivelMinimo}–${etapas.last.nivelMaximo}',
          ].join(' · ');

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      child: Row(
        children: [
          const Expanded(child: LinhaFaixaParteGuia(paraDireita: true)),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
            decoration: BoxDecoration(
              color: ThemeColor.fundo,
              borderRadius: BorderRadius.circular(AppRadius.xl),
              border: Border.all(color: ThemeColor.dourado.withOpacity(0.55), width: 1.5),
              boxShadow: [BoxShadow(color: ThemeColor.dourado.withOpacity(0.18), blurRadius: 18)],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  parte.nome.toUpperCase(),
                  style: textTheme.titleLarge?.copyWith(
                    color: ThemeColor.dourado,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 4,
                  ),
                ),
                if (trajeto.isNotEmpty)
                  Text(trajeto, style: textTheme.bodySmall?.copyWith(color: ThemeColor.textoSecundario)),
              ],
            ),
          ),
          const Expanded(child: LinhaFaixaParteGuia(paraDireita: false)),
        ],
      ),
    );
  }
}

class LinhaFaixaParteGuia extends StatelessWidget {
  const LinhaFaixaParteGuia({super.key, required this.paraDireita});

  final bool paraDireita;

  @override
  Widget build(BuildContext context) {
    final List<Color> cores = [ThemeColor.dourado.withOpacity(0), ThemeColor.dourado.withOpacity(0.6)];
    return Container(
      height: 1.5,
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: paraDireita ? cores : cores.reversed.toList()),
      ),
    );
  }
}
