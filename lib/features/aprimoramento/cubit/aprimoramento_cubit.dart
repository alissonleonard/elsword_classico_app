import 'package:bloc/bloc.dart';
import 'package:elsword_classico_app/features/aprimoramento/cubit/aprimoramento_state.dart';
import 'package:elsword_classico_app/features/aprimoramento/utilities/calculadora_aprimoramento.dart';
import 'package:elsword_classico_app/models/conjunto.dart';

class AprimoramentoCubit extends Cubit<AprimoramentoState> {
  AprimoramentoCubit({required PecaConjunto peca})
      : super(AprimoramentoState(
          peca: peca,
          niveis: CalculadoraAprimoramento.calcularTodosOsNiveis(base: peca.status),
        ));

  void aumentarNivel() => selecionarNivel(state.nivel + 1);

  void diminuirNivel() => selecionarNivel(state.nivel - 1);

  void selecionarNivel(int nivel) {
    if (nivel < 0 || nivel > state.nivelMaximo) return;
    emit(state.copyWith(status: AprimoramentoStatus.nivelAlterado, nivel: nivel));
  }
}
