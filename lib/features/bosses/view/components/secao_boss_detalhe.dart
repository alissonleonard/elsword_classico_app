import 'package:elsword_classico_app/themes/app_icon_size.dart';
import 'package:elsword_classico_app/themes/app_spacing.dart';
import 'package:elsword_classico_app/themes/theme_color.dart';
import 'package:flutter/material.dart';

class SecaoBossDetalhe extends StatelessWidget {
  const SecaoBossDetalhe({
    super.key,
    required this.titulo,
    required this.icone,
    this.paragrafo,
    this.itens = const [],
  });

  final String titulo;
  final IconData icone;
  final String? paragrafo;
  final List<String> itens;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final String? paragrafo = this.paragrafo;

    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icone, color: ThemeColor.dourado, size: AppIconSize.md),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  titulo,
                  style: textTheme.titleMedium?.copyWith(color: ThemeColor.dourado),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          if (paragrafo != null)
            Text(
              paragrafo,
              style: textTheme.bodyLarge?.copyWith(color: ThemeColor.texto),
            ),
          for (final String item in itens) TopicoBossDetalhe(texto: item),
        ],
      ),
    );
  }
}

class TopicoBossDetalhe extends StatelessWidget {
  const TopicoBossDetalhe({super.key, required this.texto});

  final String texto;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: AppSpacing.xs, right: AppSpacing.xs),
            child: Icon(Icons.circle, color: ThemeColor.dourado, size: 6),
          ),
          Expanded(
            child: Text(
              texto,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: ThemeColor.texto),
            ),
          ),
        ],
      ),
    );
  }
}
