import 'package:elsword_classico_app/features/guia_up/cubit/guia_up_cubit.dart';
import 'package:elsword_classico_app/themes/app_icon_size.dart';
import 'package:elsword_classico_app/themes/app_spacing.dart';
import 'package:elsword_classico_app/themes/theme_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CarregandoGuiaUp extends StatelessWidget {
  const CarregandoGuiaUp({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: CircularProgressIndicator(color: ThemeColor.dourado));
  }
}

class ErroGuiaUp extends StatelessWidget {
  const ErroGuiaUp({super.key, required this.mensagem});

  final String mensagem;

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
              onPressed: () => context.read<GuiaUpCubit>().carregarGuia(),
              icon: const Icon(Icons.refresh),
              label: const Text('Tentar novamente'),
            ),
          ],
        ),
      ),
    );
  }
}

class GuiaUpVazio extends StatelessWidget {
  const GuiaUpVazio({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        'O guia de up ainda não tem etapas.',
        style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: ThemeColor.textoSecundario),
      ),
    );
  }
}
