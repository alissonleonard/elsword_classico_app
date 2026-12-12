import 'package:elsword_classico_app/data/repository/perfil_repository.dart';
import 'package:elsword_classico_app/features/perfil_personagem/cubit/perfis_cubit.dart';
import 'package:elsword_classico_app/features/perfil_personagem/cubit/perfis_state.dart';
import 'package:elsword_classico_app/features/perfil_personagem/view/components/card_perfil.dart';
import 'package:elsword_classico_app/features/perfil_personagem/view/components/estados_perfil.dart';
import 'package:elsword_classico_app/features/perfil_personagem/view/components/lista_vazia_perfis.dart';
import 'package:elsword_classico_app/features/perfil_personagem/view/edicao_perfil_page.dart';
import 'package:elsword_classico_app/models/perfil_personagem.dart';
import 'package:elsword_classico_app/themes/app_spacing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class PerfisPage extends StatelessWidget {
  const PerfisPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => PerfisCubit(perfilRepository: context.read<PerfilRepository>())..carregarPerfis(),
      child: const PerfisView(),
    );
  }
}

class PerfisView extends StatelessWidget {
  const PerfisView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Meu Personagem')),
      floatingActionButton: const BotaoNovoPerfil(),
      body: BlocBuilder<PerfisCubit, PerfisState>(
        buildWhen: (anterior, atual) => anterior.status != atual.status,
        builder: (context, state) => switch (state.status) {
          PerfisStatus.inicial || PerfisStatus.carregando => const CarregandoPerfil(),
          PerfisStatus.erro => ErroPerfil(
              mensagem: state.mensagemErro ?? '',
              aoTentarDeNovo: () => context.read<PerfisCubit>().carregarPerfis(),
            ),
          PerfisStatus.sucesso => state.perfis.isEmpty ? const ListaVaziaPerfis() : ListaPerfis(perfis: state.perfis),
        },
      ),
    );
  }
}

class ListaPerfis extends StatelessWidget {
  const ListaPerfis({super.key, required this.perfis});

  final List<PerfilPersonagem> perfis;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(AppSpacing.sm, AppSpacing.xs, AppSpacing.sm, AppSpacing.xl * 2),
      itemCount: perfis.length,
      separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.xs),
      itemBuilder: (_, indice) => CardPerfil(perfil: perfis[indice]),
    );
  }
}

class BotaoNovoPerfil extends StatelessWidget {
  const BotaoNovoPerfil({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PerfisCubit, PerfisState>(
      buildWhen: (anterior, atual) => anterior.status != atual.status,
      builder: (context, state) {
        if (!state.status.isSucesso || state.perfis.isEmpty) return const SizedBox.shrink();
        return FloatingActionButton.extended(
          onPressed: () => AcoesPerfis.criar(context),
          icon: const Icon(Icons.person_add_alt_1),
          label: const Text('Novo perfil'),
        );
      },
    );
  }
}

class AcoesPerfis {
  static Future<void> criar(BuildContext context) async {
    final PerfisCubit cubit = context.read<PerfisCubit>();
    final PerfilPersonagem? salvo = await Navigator.of(context).push(EdicaoPerfilPage.route());
    if (salvo != null) await cubit.carregarPerfis();
  }

  static Future<void> editar(BuildContext context, PerfilPersonagem perfil) async {
    final PerfisCubit cubit = context.read<PerfisCubit>();
    final PerfilPersonagem? salvo = await Navigator.of(context).push(EdicaoPerfilPage.route(perfil: perfil));
    if (salvo != null) await cubit.carregarPerfis();
  }
}
