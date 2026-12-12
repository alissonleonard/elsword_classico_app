import 'package:elsword_classico_app/features/tela_inicial/view/opcao_tela_inicial.dart';
import 'package:elsword_classico_app/shared_view/selo.dart';
import 'package:elsword_classico_app/themes/app_icon_size.dart';
import 'package:elsword_classico_app/themes/app_spacing.dart';
import 'package:elsword_classico_app/themes/theme_color.dart';
import 'package:flutter/material.dart';

class CardOpcaoTelaInicial extends StatelessWidget {
  const CardOpcaoTelaInicial({super.key, required this.opcao});

  final OpcaoTelaInicial opcao;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final String? rota = opcao.rota;

    return Card(
      child: Ink(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [opcao.corClara, opcao.corEscura],
          ),
        ),
        child: InkWell(
          onTap: rota == null ? null : () => Navigator.of(context).pushNamed(rota),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Row(
              children: [
                IconeOpcaoTelaInicial(icone: opcao.icone),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        opcao.titulo,
                        style: textTheme.titleMedium?.copyWith(color: ThemeColor.texto),
                      ),
                      const SizedBox(height: AppSpacing.ss),
                      Text(
                        opcao.descricao,
                        style: textTheme.bodyMedium?.copyWith(color: ThemeColor.textoSecundario),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                rota == null
                    ? const Selo(texto: 'Em breve', cor: ThemeColor.dourado)
                    : const Icon(Icons.chevron_right, color: ThemeColor.texto, size: AppIconSize.md),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class IconeOpcaoTelaInicial extends StatelessWidget {
  const IconeOpcaoTelaInicial({super.key, required this.icone});

  final IconData icone;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppIconSize.xl + AppSpacing.sm,
      height: AppIconSize.xl + AppSpacing.sm,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.black26,
        border: Border.all(color: Colors.white24),
      ),
      child: Icon(icone, color: ThemeColor.texto, size: AppIconSize.lg),
    );
  }
}
