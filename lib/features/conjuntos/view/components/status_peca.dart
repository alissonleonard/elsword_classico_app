import 'package:elsword_classico_app/models/conjunto.dart';
import 'package:elsword_classico_app/shared_view/atributo_item_visual.dart';
import 'package:elsword_classico_app/themes/app_radius.dart';
import 'package:elsword_classico_app/themes/app_spacing.dart';
import 'package:elsword_classico_app/themes/theme_color.dart';
import 'package:flutter/material.dart';

class StatusPeca extends StatelessWidget {
  const StatusPeca({super.key, required this.status});

  final StatusItem status;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: [
        for (final AtributoItem atributo in status.atributosPresentes)
          EtiquetaStatusPeca(rotulo: atributo.rotuloCurto, valor: status.valorDe(atributo)),
      ],
    );
  }
}

class EtiquetaStatusPeca extends StatelessWidget {
  const EtiquetaStatusPeca({super.key, required this.rotulo, required this.valor});

  final String rotulo;
  final int valor;

  @override
  Widget build(BuildContext context) {
    final TextStyle? estilo = Theme.of(context).textTheme.bodyMedium;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: AppSpacing.ss),
      decoration: BoxDecoration(
        color: Colors.black26,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(text: '$rotulo ', style: estilo?.copyWith(color: ThemeColor.textoSecundario)),
            TextSpan(
              text: '+$valor',
              style: estilo?.copyWith(color: ThemeColor.texto, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}
