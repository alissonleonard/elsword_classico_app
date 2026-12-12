import 'package:elsword_classico_app/features/conjuntos/cubit/conjuntos_state.dart';
import 'package:elsword_classico_app/features/conjuntos/view/components/cabecalho_categoria_conjuntos.dart';
import 'package:elsword_classico_app/features/conjuntos/view/components/card_conjunto.dart';
import 'package:elsword_classico_app/models/conjunto.dart';
import 'package:elsword_classico_app/themes/app_spacing.dart';
import 'package:elsword_classico_app/themes/theme_color.dart';
import 'package:flutter/material.dart';

class ListaConjuntos extends StatelessWidget {
  const ListaConjuntos({super.key, required this.grupos});

  final List<GrupoConjuntos> grupos;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.sm, AppSpacing.xs, AppSpacing.sm, AppSpacing.md),
      children: [
        Text(
          'Toque num set para ver as peças, o bônus e simular o aprimoramento.',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: ThemeColor.textoSecundario),
        ),
        for (final GrupoConjuntos grupo in grupos) ...[
          CabecalhoCategoriaConjuntos(categoria: grupo.categoria),
          for (final Conjunto conjunto in grupo.conjuntos)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: CardConjunto(conjunto: conjunto),
            ),
        ],
      ],
    );
  }
}
