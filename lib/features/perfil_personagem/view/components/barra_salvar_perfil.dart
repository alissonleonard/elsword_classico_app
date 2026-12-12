import 'package:elsword_classico_app/features/perfil_personagem/cubit/edicao_perfil_cubit.dart';
import 'package:elsword_classico_app/features/perfil_personagem/cubit/edicao_perfil_state.dart';
import 'package:elsword_classico_app/themes/app_spacing.dart';
import 'package:elsword_classico_app/themes/theme_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class BarraSalvarPerfil extends StatelessWidget {
  const BarraSalvarPerfil({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<EdicaoPerfilCubit, EdicaoPerfilState>(
      buildWhen: (anterior, atual) => anterior.status != atual.status || anterior.podeSalvar != atual.podeSalvar,
      builder: (context, state) {
        final bool ocupado = state.status.isCarregando || state.status.isLendoPrint || state.status.isSalvando;

        return Material(
          color: ThemeColor.superficie,
          elevation: 8,
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.sm, AppSpacing.xs, AppSpacing.sm, AppSpacing.xs),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (!state.podeSalvar && !state.status.isCarregando)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.ss),
                      child: Text(
                        'Preencha nick, personagem, classe e todos os status para salvar.',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(color: ThemeColor.textoSecundario),
                      ),
                    ),
                  FilledButton.icon(
                    onPressed: state.podeSalvar && !ocupado ? () => context.read<EdicaoPerfilCubit>().salvar() : null,
                    icon: state.status.isSalvando
                        ? const SizedBox.square(
                            dimension: AppSpacing.sm,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.save_outlined),
                    label: const Text('Salvar perfil'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
