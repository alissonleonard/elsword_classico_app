import 'package:elsword_classico_app/features/perfil_personagem/cubit/perfis_cubit.dart';
import 'package:elsword_classico_app/features/perfil_personagem/view/atributo_personagem_visual.dart';
import 'package:elsword_classico_app/features/perfil_personagem/view/components/avatar_perfil.dart';
import 'package:elsword_classico_app/features/perfil_personagem/view/perfis_page.dart';
import 'package:elsword_classico_app/features/perfil_personagem/view/simulador_build_page.dart';
import 'package:elsword_classico_app/models/perfil_personagem.dart';
import 'package:elsword_classico_app/themes/app_icon_size.dart';
import 'package:elsword_classico_app/themes/app_radius.dart';
import 'package:elsword_classico_app/themes/app_spacing.dart';
import 'package:elsword_classico_app/themes/theme_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum AcaoCardPerfil { editar, excluir }

class CardPerfil extends StatelessWidget {
  const CardPerfil({super.key, required this.perfil});

  final PerfilPersonagem perfil;

  Future<void> _abrirSimulador(BuildContext context) async {
    final PerfisCubit cubit = context.read<PerfisCubit>();
    await Navigator.of(context).push(SimuladorBuildPage.route(perfil));
    await cubit.carregarPerfis();
  }

  Future<void> _executar(BuildContext context, AcaoCardPerfil acao) async {
    switch (acao) {
      case AcaoCardPerfil.editar:
        await AcoesPerfis.editar(context, perfil);
      case AcaoCardPerfil.excluir:
        final PerfisCubit cubit = context.read<PerfisCubit>();
        final bool? confirmou = await showDialog<bool>(
          context: context,
          builder: (_) => DialogoExcluirPerfil(nick: perfil.nick),
        );
        if (confirmou == true) await cubit.excluirPerfil(perfil.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Card(
      color: ThemeColor.superficie,
      child: InkWell(
        onTap: () => _abrirSimulador(context),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.sm, AppSpacing.sm, AppSpacing.xs, AppSpacing.sm),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  AvatarPerfil(caminhoFoto: perfil.caminhoFoto, nick: perfil.nick, tamanho: AppIconSize.xl + AppSpacing.xs),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          perfil.nick,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.titleMedium?.copyWith(color: ThemeColor.texto),
                        ),
                        Text(
                          perfil.classeEPersonagem,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodyMedium?.copyWith(color: ThemeColor.textoSecundario),
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton<AcaoCardPerfil>(
                    tooltip: 'Opções do perfil',
                    icon: const Icon(Icons.more_vert, color: ThemeColor.textoSecundario),
                    onSelected: (acao) => _executar(context, acao),
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: AcaoCardPerfil.editar, child: Text('Editar')),
                      PopupMenuItem(value: AcaoCardPerfil.excluir, child: Text('Excluir')),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  for (final AtributoPersonagem atributo in const [
                    AtributoPersonagem.hp,
                    AtributoPersonagem.ataqueFisico,
                    AtributoPersonagem.ataqueMagico,
                  ])
                    EtiquetaResumoPerfil(rotulo: atributo.rotulo, valor: perfil.status.valorDe(atributo)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class EtiquetaResumoPerfil extends StatelessWidget {
  const EtiquetaResumoPerfil({super.key, required this.rotulo, required this.valor});

  final String rotulo;
  final int valor;

  @override
  Widget build(BuildContext context) {
    final TextStyle? estilo = Theme.of(context).textTheme.bodyMedium;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: AppSpacing.ss),
      decoration: BoxDecoration(color: Colors.black26, borderRadius: BorderRadius.circular(AppRadius.sm)),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(text: '$rotulo ', style: estilo?.copyWith(color: ThemeColor.textoSecundario)),
            TextSpan(
              text: formatarNumero(valor),
              style: estilo?.copyWith(color: ThemeColor.texto, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

class DialogoExcluirPerfil extends StatelessWidget {
  const DialogoExcluirPerfil({super.key, required this.nick});

  final String nick;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Excluir perfil?'),
      content: Text('O perfil "$nick" será apagado do aparelho.'),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancelar')),
        FilledButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Excluir')),
      ],
    );
  }
}
