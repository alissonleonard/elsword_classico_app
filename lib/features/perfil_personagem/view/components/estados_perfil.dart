import 'package:elsword_classico_app/themes/app_icon_size.dart';
import 'package:elsword_classico_app/themes/app_radius.dart';
import 'package:elsword_classico_app/themes/app_spacing.dart';
import 'package:elsword_classico_app/themes/theme_color.dart';
import 'package:flutter/material.dart';

class CarregandoPerfil extends StatelessWidget {
  const CarregandoPerfil({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: CircularProgressIndicator(color: ThemeColor.dourado));
  }
}

class ErroPerfil extends StatelessWidget {
  const ErroPerfil({super.key, required this.mensagem, required this.aoTentarDeNovo});

  final String mensagem;
  final VoidCallback aoTentarDeNovo;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, color: ThemeColor.bossFinal, size: AppIconSize.xl),
            const SizedBox(height: AppSpacing.sm),
            Text(
              mensagem,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: ThemeColor.texto),
            ),
            const SizedBox(height: AppSpacing.md),
            FilledButton.icon(
              onPressed: aoTentarDeNovo,
              icon: const Icon(Icons.refresh),
              label: const Text('Tentar novamente'),
            ),
          ],
        ),
      ),
    );
  }
}

class AvisoPerfil extends StatelessWidget {
  const AvisoPerfil({super.key, required this.texto, this.icone = Icons.info_outline, this.cor = ThemeColor.dourado});

  final String texto;
  final IconData icone;
  final Color cor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: cor.withOpacity(0.1),
        border: Border.all(color: cor.withOpacity(0.5)),
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icone, color: cor, size: AppIconSize.sm),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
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
