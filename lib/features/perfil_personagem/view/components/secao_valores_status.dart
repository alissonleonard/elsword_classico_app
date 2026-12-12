import 'package:elsword_classico_app/features/perfil_personagem/cubit/edicao_perfil_cubit.dart';
import 'package:elsword_classico_app/features/perfil_personagem/cubit/edicao_perfil_state.dart';
import 'package:elsword_classico_app/features/perfil_personagem/view/atributo_personagem_visual.dart';
import 'package:elsword_classico_app/features/perfil_personagem/view/components/estados_perfil.dart';
import 'package:elsword_classico_app/models/perfil_personagem.dart';
import 'package:elsword_classico_app/themes/app_icon_size.dart';
import 'package:elsword_classico_app/themes/app_spacing.dart';
import 'package:elsword_classico_app/themes/theme_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SecaoValoresStatus extends StatelessWidget {
  const SecaoValoresStatus({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpacing.sm),
        const ResumoValoresStatus(),
        BlocBuilder<EdicaoPerfilCubit, EdicaoPerfilState>(
          buildWhen: (_, atual) => atual.status.isPrintLido,
          builder: (context, state) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final GrupoAtributos grupo in GrupoAtributos.values)
                GrupoCamposStatus(grupo: grupo, valores: state.valores, leitura: state.leituras),
            ],
          ),
        ),
      ],
    );
  }
}

class ResumoValoresStatus extends StatelessWidget {
  const ResumoValoresStatus({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<EdicaoPerfilCubit, EdicaoPerfilState>(
      buildWhen: (_, atual) => atual.status.isValorAlterado || atual.status.isPrintLido,
      builder: (context, state) {
        final int faltando = state.atributosFaltando.length;
        if (faltando == 0) {
          return const AvisoPerfil(
            texto: 'Todos os status estão preenchidos.',
            icone: Icons.check_circle_outline,
            cor: ThemeColor.ganho,
          );
        }
        return AvisoPerfil(
          texto: faltando == 1
              ? 'Falta 1 status para poder salvar. O campo vazio está marcado em vermelho.'
              : 'Faltam $faltando status para poder salvar. Os campos vazios estão marcados em vermelho.',
          icone: Icons.edit_note,
          cor: ThemeColor.bossFinal,
        );
      },
    );
  }
}

class GrupoCamposStatus extends StatelessWidget {
  const GrupoCamposStatus({super.key, required this.grupo, required this.valores, required this.leitura});

  final GrupoAtributos grupo;
  final StatusPersonagem valores;

  final int leitura;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: Card(
        color: ThemeColor.superficie,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.sm, AppSpacing.xs, AppSpacing.sm, AppSpacing.xs),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(grupo.icone, color: ThemeColor.dourado, size: AppIconSize.sm),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    grupo.titulo.toUpperCase(),
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(color: ThemeColor.dourado),
                  ),
                ],
              ),
              for (final AtributoPersonagem atributo in grupo.atributos)
                CampoStatus(
                  key: ValueKey('${atributo.name}-$leitura'),
                  atributo: atributo,
                  valorInicial: valores.valores[atributo],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class CampoStatus extends StatelessWidget {
  const CampoStatus({super.key, required this.atributo, required this.valorInicial});

  static const double larguraCampo = 120;

  final AtributoPersonagem atributo;
  final int? valorInicial;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.ss),
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(atributo.rotulo, style: textTheme.bodyLarge?.copyWith(color: ThemeColor.texto)),
                Text(
                  'No jogo: ${atributo.rotuloNoJogo}',
                  style: textTheme.labelSmall?.copyWith(color: ThemeColor.textoSecundario),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          SizedBox(
            width: larguraCampo,
            child: TextFormField(
              initialValue: valorInicial?.toString(),
              onChanged: (texto) => context.read<EdicaoPerfilCubit>().alterarValor(atributo, texto),
              keyboardType: TextInputType.number,
              textAlign: TextAlign.end,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(9)],
              autovalidateMode: AutovalidateMode.always,
              validator: (texto) => (texto == null || texto.isEmpty) ? '' : null,
              decoration: const InputDecoration(
                isDense: true,
                border: OutlineInputBorder(),
                hintText: '—',
                errorStyle: TextStyle(height: 0, fontSize: 0),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
