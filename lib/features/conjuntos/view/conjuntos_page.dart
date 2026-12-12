import 'package:elsword_classico_app/data/repository/conjunto_repository.dart';
import 'package:elsword_classico_app/features/conjuntos/cubit/conjuntos_cubit.dart';
import 'package:elsword_classico_app/features/conjuntos/cubit/conjuntos_state.dart';
import 'package:elsword_classico_app/features/conjuntos/view/components/carregando_conjuntos.dart';
import 'package:elsword_classico_app/features/conjuntos/view/components/erro_conjuntos.dart';
import 'package:elsword_classico_app/features/conjuntos/view/components/lista_conjuntos.dart';
import 'package:elsword_classico_app/features/conjuntos/view/components/lista_vazia_conjuntos.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ConjuntosPage extends StatelessWidget {
  const ConjuntosPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ConjuntosCubit(conjuntoRepository: context.read<ConjuntoRepository>())..carregarConjuntos(),
      child: const ConjuntosView(),
    );
  }
}

class ConjuntosView extends StatelessWidget {
  const ConjuntosView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Itens e Sets')),
      body: BlocBuilder<ConjuntosCubit, ConjuntosState>(
        buildWhen: (anterior, atual) => anterior.status != atual.status,
        builder: (context, state) => switch (state.status) {
          ConjuntosStatus.inicial || ConjuntosStatus.carregando => const CarregandoConjuntos(),
          ConjuntosStatus.erro => ErroConjuntos(mensagem: state.mensagemErro ?? ''),
          ConjuntosStatus.sucesso =>
            state.grupos.isEmpty ? const ListaVaziaConjuntos() : ListaConjuntos(grupos: state.grupos),
        },
      ),
    );
  }
}
