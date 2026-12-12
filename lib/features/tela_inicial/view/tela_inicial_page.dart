import 'package:elsword_classico_app/features/tela_inicial/view/components/cabecalho_tela_inicial.dart';
import 'package:elsword_classico_app/features/tela_inicial/view/components/card_opcao_tela_inicial.dart';
import 'package:elsword_classico_app/features/tela_inicial/view/opcao_tela_inicial.dart';
import 'package:elsword_classico_app/themes/app_spacing.dart';
import 'package:elsword_classico_app/themes/theme_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class TelaInicialPage extends StatelessWidget {
  const TelaInicialPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.sm, AppSpacing.lg, AppSpacing.sm, AppSpacing.md),
            children: [
              const CabecalhoTelaInicial(),
              const SizedBox(height: AppSpacing.lg),
              Text(
                'O QUE VOCÊ PROCURA?',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(color: ThemeColor.textoSecundario),
              ),
              const SizedBox(height: AppSpacing.sm),
              for (final OpcaoTelaInicial opcao in opcoesTelaInicial)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: CardOpcaoTelaInicial(opcao: opcao),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
