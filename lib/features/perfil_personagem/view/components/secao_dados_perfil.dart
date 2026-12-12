import 'package:elsword_classico_app/features/perfil_personagem/cubit/edicao_perfil_cubit.dart';
import 'package:elsword_classico_app/features/perfil_personagem/cubit/edicao_perfil_state.dart';
import 'package:elsword_classico_app/features/perfil_personagem/view/components/avatar_perfil.dart';
import 'package:elsword_classico_app/features/perfil_personagem/view/components/estados_perfil.dart';
import 'package:elsword_classico_app/models/origem_imagem.dart';
import 'package:elsword_classico_app/models/personagem.dart';
import 'package:elsword_classico_app/themes/app_icon_size.dart';
import 'package:elsword_classico_app/themes/app_spacing.dart';
import 'package:elsword_classico_app/themes/theme_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SecaoDadosPerfil extends StatelessWidget {
  const SecaoDadosPerfil({super.key});

  @override
  Widget build(BuildContext context) {
    final EdicaoPerfilCubit cubit = context.read<EdicaoPerfilCubit>();

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Center(child: FotoEditavelPerfil()),
        const SizedBox(height: AppSpacing.sm),
        TextFormField(
          initialValue: cubit.state.nick,
          onChanged: cubit.alterarNick,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          maxLength: 30,
          decoration: const InputDecoration(
            labelText: 'Nick',
            hintText: 'O nome do personagem no jogo',
            prefixIcon: Icon(Icons.badge_outlined),
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        const SeletoresClassePerfil(),
      ],
    );
  }
}

class SeletoresClassePerfil extends StatelessWidget {
  const SeletoresClassePerfil({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<EdicaoPerfilCubit, EdicaoPerfilState>(
      buildWhen: (_, atual) => atual.status.isDadosAlterados,
      builder: (context, state) {
        final String? erro = state.erroPersonagens;

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (erro != null)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: AvisoPerfil(texto: erro, icone: Icons.error_outline, cor: ThemeColor.bossFinal),
              ),
            SeletorPersonagem(state: state),
            const SizedBox(height: AppSpacing.sm),
            SeletorClasse(
              key: ValueKey('classe-${state.personagem}'),
              state: state,
            ),
          ],
        );
      },
    );
  }
}

class SeletorPersonagem extends StatelessWidget {
  const SeletorPersonagem({super.key, required this.state});

  final EdicaoPerfilState state;

  @override
  Widget build(BuildContext context) {
    final EdicaoPerfilCubit cubit = context.read<EdicaoPerfilCubit>();

    return DropdownButtonFormField<String>(
      value: state.personagemEscolhido?.nome,
      isExpanded: true,
      style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: ThemeColor.texto),
      decoration: const InputDecoration(
        labelText: 'Personagem',
        prefixIcon: Icon(Icons.person_outline),
        border: OutlineInputBorder(),
      ),
      hint: const Text('Escolha o personagem'),
      items: [
        for (final Personagem personagem in state.personagens)
          DropdownMenuItem(value: personagem.nome, child: Text(personagem.nome)),
      ],
      onChanged: state.personagens.isEmpty
          ? null
          : (nome) {
              if (nome != null) cubit.escolherPersonagem(nome);
            },
    );
  }
}

class SeletorClasse extends StatelessWidget {
  const SeletorClasse({super.key, required this.state});

  final EdicaoPerfilState state;

  String? get _ajuda {
    final ClassePersonagem? escolhida = state.classeEscolhida;
    if (escolhida != null) return '1ª classe: ${escolhida.primeira}';
    if (state.classe.isNotEmpty) return 'Classe salva antes: ${state.classe}. Escolha de novo na lista.';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final EdicaoPerfilCubit cubit = context.read<EdicaoPerfilCubit>();
    final List<ClassePersonagem> classes = state.classesDisponiveis;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final Text dica = Text(state.personagemEscolhido == null ? 'Escolha o personagem primeiro' : 'Escolha a classe');

    return DropdownButtonFormField<String>(
      value: state.classeEscolhida?.segunda,
      isExpanded: true,
      itemHeight: null,
      style: textTheme.bodyLarge?.copyWith(color: ThemeColor.texto),
      decoration: InputDecoration(
        labelText: 'Classe',
        prefixIcon: const Icon(Icons.shield_moon_outlined),
        border: const OutlineInputBorder(),
        helperText: _ajuda,
      ),
      hint: dica,
      disabledHint: dica,
      selectedItemBuilder: (_) => [
        for (final ClassePersonagem classe in classes) Text(classe.segunda, overflow: TextOverflow.ellipsis),
      ],
      items: [
        for (final ClassePersonagem classe in classes)
          DropdownMenuItem(
            value: classe.segunda,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(classe.segunda, style: textTheme.bodyLarge?.copyWith(color: ThemeColor.texto)),
                  Text(
                    '1ª classe: ${classe.primeira}',
                    style: textTheme.bodySmall?.copyWith(color: ThemeColor.textoSecundario),
                  ),
                ],
              ),
            ),
          ),
      ],
      onChanged: classes.isEmpty
          ? null
          : (classe) {
              if (classe != null) cubit.escolherClasse(classe);
            },
    );
  }
}

enum AcaoFotoPerfil { galeria, camera, remover }

class FotoEditavelPerfil extends StatelessWidget {
  const FotoEditavelPerfil({super.key});

  Future<void> _escolher(BuildContext context, bool temFoto) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final EdicaoPerfilCubit cubit = context.read<EdicaoPerfilCubit>();
    final AcaoFotoPerfil? acao = await showModalBottomSheet<AcaoFotoPerfil>(
      context: context,
      builder: (_) => MenuFotoPerfil(temFoto: temFoto),
    );
    switch (acao) {
      case AcaoFotoPerfil.galeria:
        await cubit.escolherFoto(OrigemImagem.galeria);
      case AcaoFotoPerfil.camera:
        await cubit.escolherFoto(OrigemImagem.camera);
      case AcaoFotoPerfil.remover:
        cubit.removerFoto();
      case null:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<EdicaoPerfilCubit, EdicaoPerfilState>(
      buildWhen: (_, atual) => atual.status.isFotoAlterada || atual.status.isDadosAlterados,
      builder: (context, state) => InkWell(
        customBorder: const CircleBorder(),
        onTap: () => _escolher(context, state.caminhoFoto != null),
        child: Stack(
          children: [
            AvatarPerfil(caminhoFoto: state.caminhoFoto, nick: state.nick, tamanho: AppIconSize.xl * 2),
            Positioned(
              right: 0,
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.ss),
                decoration: const BoxDecoration(color: ThemeColor.dourado, shape: BoxShape.circle),
                child: const Icon(Icons.photo_camera, color: ThemeColor.fundo, size: AppIconSize.sm),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class MenuFotoPerfil extends StatelessWidget {
  const MenuFotoPerfil({super.key, required this.temFoto});

  final bool temFoto;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.photo_library_outlined),
            title: const Text('Escolher da galeria'),
            onTap: () => Navigator.of(context).pop(AcaoFotoPerfil.galeria),
          ),
          ListTile(
            leading: const Icon(Icons.photo_camera_outlined),
            title: const Text('Tirar foto'),
            onTap: () => Navigator.of(context).pop(AcaoFotoPerfil.camera),
          ),
          if (temFoto)
            ListTile(
              leading: const Icon(Icons.delete_outline),
              title: const Text('Remover foto'),
              onTap: () => Navigator.of(context).pop(AcaoFotoPerfil.remover),
            ),
        ],
      ),
    );
  }
}
