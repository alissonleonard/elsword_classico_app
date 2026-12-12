import 'package:elsword_classico_app/features/guia_up/cubit/guia_up_cubit.dart';
import 'package:elsword_classico_app/features/guia_up/view/guia_up_visual.dart';
import 'package:elsword_classico_app/models/guia_up.dart';
import 'package:elsword_classico_app/themes/app_radius.dart';
import 'package:elsword_classico_app/themes/app_spacing.dart';
import 'package:elsword_classico_app/themes/theme_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class DetalheEtapaGuia extends StatelessWidget {
  const DetalheEtapaGuia({super.key, required this.passo, required this.atual});

  final PassoGuia passo;

  final bool atual;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final EtapaGuia etapa = passo.etapa;
    final Color cor = passo.regiao.cor;

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: cor.withOpacity(0.18),
                    border: Border.all(color: cor, width: 2),
                  ),
                  child: Icon(passo.regiao.icone, color: cor),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${passo.regiao.nome.toUpperCase()} · ${passo.parte.nome.toUpperCase()}',
                        style: textTheme.labelLarge?.copyWith(color: cor, letterSpacing: 1.5),
                      ),
                      Text(
                        etapa.local,
                        style: textTheme.titleLarge?.copyWith(color: ThemeColor.texto, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                EtiquetaDetalheGuia(
                  icone: Icons.trending_up,
                  texto: 'Nível ${etapa.nivelMinimo} a ${etapa.nivelMaximo}',
                  cor: cor,
                ),
                EtiquetaDetalheGuia(icone: Icons.place, texto: etapa.onde, cor: cor),
              ],
            ),
            for (final MarcoGuia marco in etapa.marcos) ...[
              const SizedBox(height: AppSpacing.xs),
              LinhaMarcoGuia(marco: marco),
            ],
            const SizedBox(height: AppSpacing.md),
            if (atual)
              const AvisoEtapaAtualGuia()
            else
              FilledButton.icon(
                onPressed: () {
                  context.read<GuiaUpCubit>().irParaPasso(passo.indice);
                  Navigator.of(context).pop();
                },
                icon: const Icon(Icons.my_location),
                label: Text('Estou nesta etapa (Nv. ${etapa.nivelMinimo})'),
              ),
          ],
        ),
      ),
    );
  }
}

class EtiquetaDetalheGuia extends StatelessWidget {
  const EtiquetaDetalheGuia({super.key, required this.icone, required this.texto, required this.cor});

  final IconData icone;
  final String texto;
  final Color cor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: cor.withOpacity(0.12),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: cor.withOpacity(0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icone, size: 16, color: cor),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              texto,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: ThemeColor.texto),
            ),
          ),
        ],
      ),
    );
  }
}

class LinhaMarcoGuia extends StatelessWidget {
  const LinhaMarcoGuia({super.key, required this.marco});

  final MarcoGuia marco;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final Color cor = marco.tipo.cor;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.xs),
      decoration: BoxDecoration(
        color: cor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: cor.withOpacity(0.45)),
      ),
      child: Row(
        children: [
          Icon(marco.tipo.icone, color: cor),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  marco.tipo.rotulo.toUpperCase(),
                  style: textTheme.labelSmall?.copyWith(color: cor, letterSpacing: 1.5),
                ),
                Text(marco.texto, style: textTheme.bodyLarge?.copyWith(color: ThemeColor.texto)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class AvisoEtapaAtualGuia extends StatelessWidget {
  const AvisoEtapaAtualGuia({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.flag, color: ThemeColor.dourado),
        const SizedBox(width: AppSpacing.xs),
        Text(
          'Você está nesta etapa',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(color: ThemeColor.dourado),
        ),
      ],
    );
  }
}
