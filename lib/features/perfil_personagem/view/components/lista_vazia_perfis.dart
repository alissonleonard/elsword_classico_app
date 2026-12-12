import 'package:elsword_classico_app/features/perfil_personagem/view/perfis_page.dart';
import 'package:elsword_classico_app/themes/app_icon_size.dart';
import 'package:elsword_classico_app/themes/app_spacing.dart';
import 'package:elsword_classico_app/themes/theme_color.dart';
import 'package:flutter/material.dart';

class ListaVaziaPerfis extends StatelessWidget {
  const ListaVaziaPerfis({super.key});

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.person_search, color: ThemeColor.dourado, size: AppIconSize.xl),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Monte o perfil do seu personagem',
              textAlign: TextAlign.center,
              style: textTheme.titleMedium?.copyWith(color: ThemeColor.texto),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Mande um print do painel de status do jogo: o app lê os números, '
              'guarda o perfil e deixa você testar outras peças e sets para ver '
              'como os status ficariam.',
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(color: ThemeColor.textoSecundario),
            ),
            const SizedBox(height: AppSpacing.md),
            FilledButton.icon(
              onPressed: () => AcoesPerfis.criar(context),
              icon: const Icon(Icons.person_add_alt_1),
              label: const Text('Criar meu primeiro perfil'),
            ),
          ],
        ),
      ),
    );
  }
}
