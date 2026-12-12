import 'package:elsword_classico_app/features/perfil_personagem/cubit/edicao_perfil_cubit.dart';
import 'package:elsword_classico_app/features/perfil_personagem/cubit/edicao_perfil_state.dart';
import 'package:elsword_classico_app/features/perfil_personagem/view/components/estados_perfil.dart';
import 'package:elsword_classico_app/models/origem_imagem.dart';
import 'package:elsword_classico_app/shared_view/titulo_secao.dart';
import 'package:elsword_classico_app/themes/app_spacing.dart';
import 'package:elsword_classico_app/themes/theme_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SecaoPrintStatus extends StatelessWidget {
  const SecaoPrintStatus({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const TituloSecao(titulo: 'Status do personagem', icone: Icons.insights),
        const AvisoPerfil(
          texto: 'No jogo, abra o painel de status na aba "Dungeon Stat." e tire um print ou uma foto '
              'da tela. O app lê os números; depois é só conferir e corrigir o que precisar.',
        ),
        const SizedBox(height: AppSpacing.sm),
        BlocBuilder<EdicaoPerfilCubit, EdicaoPerfilState>(
          buildWhen: (anterior, atual) => anterior.status.isLendoPrint != atual.status.isLendoPrint,
          builder: (context, state) =>
              state.status.isLendoPrint ? const LendoPrintStatus() : const BotoesPrintStatus(),
        ),
      ],
    );
  }
}

class BotoesPrintStatus extends StatelessWidget {
  const BotoesPrintStatus({super.key});

  void _ler(BuildContext context, OrigemImagem origem) {
    FocusManager.instance.primaryFocus?.unfocus();
    context.read<EdicaoPerfilCubit>().lerPrint(origem);
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: FilledButton.icon(
            onPressed: () => _ler(context, OrigemImagem.galeria),
            icon: const Icon(Icons.photo_library_outlined),
            label: const Text('Galeria'),
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => _ler(context, OrigemImagem.camera),
            icon: const Icon(Icons.photo_camera_outlined),
            label: const Text('Câmera'),
          ),
        ),
      ],
    );
  }
}

class LendoPrintStatus extends StatelessWidget {
  const LendoPrintStatus({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const LinearProgressIndicator(color: ThemeColor.dourado),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Lendo os números do print...',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: ThemeColor.textoSecundario),
        ),
      ],
    );
  }
}
