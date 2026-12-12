import 'package:elsword_classico_app/data/repository/conjunto_repository.dart';
import 'package:elsword_classico_app/data/repository/perfil_repository.dart';
import 'package:elsword_classico_app/data/repository/personagem_repository.dart';
import 'package:elsword_classico_app/features/perfil_personagem/cubit/edicao_perfil_cubit.dart';
import 'package:elsword_classico_app/features/perfil_personagem/cubit/edicao_perfil_state.dart';
import 'package:elsword_classico_app/features/perfil_personagem/view/components/barra_salvar_perfil.dart';
import 'package:elsword_classico_app/features/perfil_personagem/view/components/estados_perfil.dart';
import 'package:elsword_classico_app/features/perfil_personagem/view/components/secao_dados_perfil.dart';
import 'package:elsword_classico_app/features/perfil_personagem/view/components/secao_equipamento_print.dart';
import 'package:elsword_classico_app/features/perfil_personagem/view/components/secao_print_status.dart';
import 'package:elsword_classico_app/features/perfil_personagem/view/components/secao_valores_status.dart';
import 'package:elsword_classico_app/models/perfil_personagem.dart';
import 'package:elsword_classico_app/themes/app_spacing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class EdicaoPerfilPage extends StatelessWidget {
  const EdicaoPerfilPage({super.key, this.perfil});

  final PerfilPersonagem? perfil;

  static Route<PerfilPersonagem> route({PerfilPersonagem? perfil}) {
    return MaterialPageRoute<PerfilPersonagem>(builder: (_) => EdicaoPerfilPage(perfil: perfil));
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => EdicaoPerfilCubit(
        perfilRepository: context.read<PerfilRepository>(),
        conjuntoRepository: context.read<ConjuntoRepository>(),
        personagemRepository: context.read<PersonagemRepository>(),
        perfil: perfil,
      )..carregarCatalogo(),
      child: EdicaoPerfilView(editando: perfil != null),
    );
  }
}

class EdicaoPerfilView extends StatelessWidget {
  const EdicaoPerfilView({super.key, required this.editando});

  final bool editando;

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<EdicaoPerfilCubit, EdicaoPerfilState>(
          listenWhen: (_, atual) => atual.status.isFalha || atual.status.isPrintLido,
          listener: (context, state) => ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(state.mensagem ?? ''))),
        ),
        BlocListener<EdicaoPerfilCubit, EdicaoPerfilState>(
          listenWhen: (_, atual) => atual.status.isSalvo,
          listener: (context, state) => Navigator.of(context).pop(state.perfilSalvo),
        ),
      ],
      child: ProtecaoSaidaEdicao(
        child: Scaffold(
          appBar: AppBar(title: Text(editando ? 'Editar perfil' : 'Novo perfil')),
          bottomNavigationBar: const BarraSalvarPerfil(),
          body: BlocBuilder<EdicaoPerfilCubit, EdicaoPerfilState>(
            buildWhen: (anterior, atual) => anterior.status.isCarregando != atual.status.isCarregando,
            builder: (context, state) =>
                state.status.isCarregando ? const CarregandoPerfil() : const FormularioPerfil(),
          ),
        ),
      ),
    );
  }
}

class ProtecaoSaidaEdicao extends StatelessWidget {
  const ProtecaoSaidaEdicao({super.key, required this.child});

  final Widget child;

  Future<void> _confirmarSaida(BuildContext context) async {
    final NavigatorState navegador = Navigator.of(context);
    final bool? descartar = await showDialog<bool>(
      context: context,
      builder: (_) => const DialogoDescartarAlteracoes(),
    );
    if (descartar == true) navegador.pop();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<EdicaoPerfilCubit, EdicaoPerfilState>(
      buildWhen: (anterior, atual) => anterior.status != atual.status || anterior.alterado != atual.alterado,
      builder: (context, state) => PopScope<Object?>(
        canPop: !state.alterado || state.status.isSalvo,
        onPopInvokedWithResult: (saiu, _) {
          if (!saiu) _confirmarSaida(context);
        },
        child: child,
      ),
    );
  }
}

class DialogoDescartarAlteracoes extends StatelessWidget {
  const DialogoDescartarAlteracoes({super.key});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Sair sem salvar?'),
      content: const Text('As alterações deste perfil serão perdidas.'),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Continuar')),
        FilledButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Sair')),
      ],
    );
  }
}

class FormularioPerfil extends StatelessWidget {
  const FormularioPerfil({super.key});

  @override
  Widget build(BuildContext context) {
    return const SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(AppSpacing.sm, AppSpacing.xs, AppSpacing.sm, AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SecaoDadosPerfil(),
          SecaoPrintStatus(),
          SecaoValoresStatus(),
          SecaoEquipamentoPrint(),
        ],
      ),
    );
  }
}
