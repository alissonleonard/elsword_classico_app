import 'package:elsword_classico_app/features/conjuntos/view/categoria_conjunto_visual.dart';
import 'package:elsword_classico_app/models/conjunto.dart';
import 'package:elsword_classico_app/shared_view/selo.dart';
import 'package:elsword_classico_app/themes/app_spacing.dart';
import 'package:elsword_classico_app/themes/theme_color.dart';
import 'package:flutter/material.dart';

class CabecalhoConjuntoDetalhe extends StatelessWidget {
  const CabecalhoConjuntoDetalhe({super.key, required this.conjunto});

  final Conjunto conjunto;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final String? regiao = conjunto.regiao;
    final int? nivelItem = conjunto.nivelItem;
    final int? nivelNecessario = conjunto.nivelNecessario;
    final String niveis = [
      if (nivelItem != null) 'Item nível $nivelItem',
      if (nivelNecessario != null) 'Requer nível $nivelNecessario',
    ].join(' · ');

    return Card(
      child: Ink(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [ThemeColor.itensClaro, ThemeColor.itensEscuro],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.shield, color: conjunto.categoria.cor, size: 64),
              const SizedBox(height: AppSpacing.sm),
              Text(
                conjunto.nome,
                textAlign: TextAlign.center,
                style: textTheme.headlineSmall?.copyWith(color: ThemeColor.texto, fontWeight: FontWeight.bold),
              ),
              if (regiao != null) ...[
                const SizedBox(height: AppSpacing.ss),
                Text(
                  regiao,
                  textAlign: TextAlign.center,
                  style: textTheme.bodyMedium?.copyWith(color: ThemeColor.textoSecundario),
                ),
              ],
              if (niveis.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.ss),
                Text(
                  niveis,
                  textAlign: TextAlign.center,
                  style: textTheme.bodyMedium?.copyWith(color: ThemeColor.textoSecundario),
                ),
              ],
              const SizedBox(height: AppSpacing.sm),
              Selo(texto: conjunto.categoria.rotulo, cor: conjunto.categoria.cor),
            ],
          ),
        ),
      ),
    );
  }
}
