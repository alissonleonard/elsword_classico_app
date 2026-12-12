import 'package:elsword_classico_app/data/repository/guia_up_repository.dart';
import 'package:elsword_classico_app/features/guia_up/cubit/guia_up_cubit.dart';
import 'package:elsword_classico_app/features/guia_up/cubit/guia_up_state.dart';
import 'package:elsword_classico_app/features/guia_up/view/components/card_tempo_guia.dart';
import 'package:elsword_classico_app/features/guia_up/view/components/estados_guia_up.dart';
import 'package:elsword_classico_app/features/guia_up/view/components/mapa_guia_up.dart';
import 'package:elsword_classico_app/features/guia_up/view/components/painel_nivel_guia.dart';
import 'package:elsword_classico_app/themes/app_spacing.dart';
import 'package:elsword_classico_app/themes/theme_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class GuiaUpPage extends StatelessWidget {
  const GuiaUpPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => GuiaUpCubit(guiaUpRepository: context.read<GuiaUpRepository>())..carregarGuia(),
      child: const GuiaUpView(),
    );
  }
}

class GuiaUpView extends StatelessWidget {
  const GuiaUpView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Guia de Up')),
      body: BlocBuilder<GuiaUpCubit, GuiaUpState>(
        buildWhen: (anterior, atual) =>
            anterior.status != atual.status &&
            (atual.status.isCarregando || atual.status.isSucesso || atual.status.isErro),
        builder: (context, state) => switch (state.status) {
          GuiaUpStatus.inicial || GuiaUpStatus.carregando => const CarregandoGuiaUp(),
          GuiaUpStatus.erro => ErroGuiaUp(mensagem: state.mensagemErro ?? ''),
          GuiaUpStatus.sucesso ||
          GuiaUpStatus.nivelAlterado ||
          GuiaUpStatus.grupoAlterado =>
            state.passos.isEmpty ? const GuiaUpVazio() : const ConteudoGuiaUp(),
        },
      ),
    );
  }
}

class ConteudoGuiaUp extends StatelessWidget {
  const ConteudoGuiaUp({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.sm, AppSpacing.xs, AppSpacing.sm, AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const CardTempoGuia(),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                  child: Text(
                    'Marque seu nível no painel de baixo: a trilha dourada mostra até onde você chegou. '
                    'Toque numa etapa para ver os detalhes.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: ThemeColor.textoSecundario),
                  ),
                ),
                const MapaGuiaUp(),
              ],
            ),
          ),
        ),
        const PainelNivelGuia(),
      ],
    );
  }
}
