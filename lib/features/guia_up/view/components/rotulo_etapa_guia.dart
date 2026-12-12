import 'package:elsword_classico_app/features/guia_up/view/guia_up_visual.dart';
import 'package:elsword_classico_app/models/guia_up.dart';
import 'package:elsword_classico_app/themes/theme_color.dart';
import 'package:flutter/material.dart';

class RotuloEtapaGuia extends StatelessWidget {
  const RotuloEtapaGuia({super.key, required this.etapa, required this.cor, required this.alinharNoFim});

  final EtapaGuia etapa;
  final Color cor;

  final bool alinharNoFim;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final TextAlign alinhamento = alinharNoFim ? TextAlign.end : TextAlign.start;
    final MarcoGuia? marco = etapa.marcos.isEmpty ? null : etapa.marcos.first;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: alinharNoFim ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
          decoration: BoxDecoration(
            color: cor.withOpacity(0.18),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: cor.withOpacity(0.55)),
          ),
          child: Text(
            'Nv. ${etapa.nivelMinimo}–${etapa.nivelMaximo}',
            style: textTheme.labelMedium?.copyWith(color: cor, fontWeight: FontWeight.w800),
          ),
        ),
        const SizedBox(height: 3),
        Text(
          etapa.local,
          textAlign: alinhamento,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: textTheme.titleSmall?.copyWith(color: ThemeColor.texto, fontWeight: FontWeight.w700, height: 1.15),
        ),
        Text(
          etapa.onde,
          textAlign: alinhamento,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: textTheme.bodySmall?.copyWith(color: ThemeColor.textoSecundario),
        ),
        if (marco != null)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(marco.tipo.icone, size: 14, color: marco.tipo.cor),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  marco.texto,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.labelSmall?.copyWith(color: marco.tipo.cor, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
      ],
    );
  }
}
