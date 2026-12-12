import 'package:elsword_classico_app/features/aprimoramento/utilities/calculadora_aprimoramento.dart';
import 'package:elsword_classico_app/models/conjunto.dart';
import 'package:elsword_classico_app/shared_view/atributo_item_visual.dart';
import 'package:elsword_classico_app/shared_view/titulo_secao.dart';
import 'package:elsword_classico_app/themes/app_spacing.dart';
import 'package:elsword_classico_app/themes/theme_color.dart';
import 'package:flutter/material.dart';

class QuadroStatusAprimorado extends StatelessWidget {
  const QuadroStatusAprimorado({
    super.key,
    required this.atributos,
    required this.base,
    required this.resultado,
  });

  final List<AtributoItem> atributos;
  final StatusItem base;
  final ResultadoAprimoramento resultado;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TituloSecao(titulo: 'Status no +${resultado.nivel}', icone: Icons.bar_chart),
        Card(
          color: ThemeColor.superficie,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final AtributoItem atributo in atributos)
                  LinhaStatusAprimorado(
                    rotulo: atributo.rotulo,
                    base: base.valorDe(atributo),
                    valor: resultado.status.valorDe(atributo),
                    ganho: resultado.ganho.valorDe(atributo),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class LinhaStatusAprimorado extends StatelessWidget {
  const LinhaStatusAprimorado({
    super.key,
    required this.rotulo,
    required this.base,
    required this.valor,
    required this.ganho,
  });

  final String rotulo;
  final int base;
  final int valor;
  final int ganho;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          Expanded(
            flex: 5,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(rotulo, style: textTheme.bodyLarge?.copyWith(color: ThemeColor.texto)),
                Text(
                  'no +0: $base',
                  style: textTheme.bodyMedium?.copyWith(color: ThemeColor.textoSecundario),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              '$valor',
              textAlign: TextAlign.end,
              style: textTheme.titleLarge?.copyWith(color: ThemeColor.texto, fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              '+$ganho',
              textAlign: TextAlign.end,
              style: textTheme.titleMedium?.copyWith(
                color: ganho > 0 ? ThemeColor.ganho : ThemeColor.textoSecundario,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
