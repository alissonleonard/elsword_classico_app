import 'package:elsword_classico_app/features/aprimoramento/cubit/aprimoramento_cubit.dart';
import 'package:elsword_classico_app/features/aprimoramento/cubit/aprimoramento_state.dart';
import 'package:elsword_classico_app/features/aprimoramento/view/components/cabecalho_peca_aprimoramento.dart';
import 'package:elsword_classico_app/features/aprimoramento/view/components/quadro_status_aprimorado.dart';
import 'package:elsword_classico_app/features/aprimoramento/view/components/seletor_nivel_aprimoramento.dart';
import 'package:elsword_classico_app/features/aprimoramento/view/components/tabela_niveis_aprimoramento.dart';
import 'package:elsword_classico_app/models/conjunto.dart';
import 'package:elsword_classico_app/themes/app_spacing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AprimoramentoPage extends StatelessWidget {
  const AprimoramentoPage({super.key, required this.peca});

  final PecaConjunto peca;

  static Route<void> route(PecaConjunto peca) {
    return MaterialPageRoute<void>(builder: (_) => AprimoramentoPage(peca: peca));
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AprimoramentoCubit(peca: peca),
      child: const AprimoramentoView(),
    );
  }
}

class AprimoramentoView extends StatelessWidget {
  const AprimoramentoView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Simulador de aprimoramento')),
      body: BlocBuilder<AprimoramentoCubit, AprimoramentoState>(
        buildWhen: (_, atual) => atual.status.isNivelAlterado,
        builder: (context, state) => ListView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.sm, AppSpacing.xs, AppSpacing.sm, AppSpacing.lg),
          children: [
            CabecalhoPecaAprimoramento(peca: state.peca),
            const SizedBox(height: AppSpacing.sm),
            SeletorNivelAprimoramento(
              nivel: state.nivel,
              nivelMaximo: state.nivelMaximo,
              percentual: state.resultado.percentual,
              podeDiminuir: state.podeDiminuir,
              podeAumentar: state.podeAumentar,
            ),
            QuadroStatusAprimorado(
              atributos: state.atributos,
              base: state.peca.status,
              resultado: state.resultado,
            ),
            TabelaNiveisAprimoramento(
              niveis: state.niveis,
              nivelAtual: state.nivel,
              atributos: state.atributos,
            ),
          ],
        ),
      ),
    );
  }
}
