import 'package:bloc/bloc.dart';
import 'package:elsword_classico_app/app_exceptions.dart';
import 'package:elsword_classico_app/data/repository/guia_up_repository.dart';
import 'package:elsword_classico_app/features/guia_up/cubit/guia_up_state.dart';
import 'package:elsword_classico_app/models/guia_up.dart';

class GuiaUpCubit extends Cubit<GuiaUpState> {
  GuiaUpCubit({required GuiaUpRepository guiaUpRepository})
      : _guiaUpRepository = guiaUpRepository,
        super(const GuiaUpState());

  final GuiaUpRepository _guiaUpRepository;

  Future<void> carregarGuia() async {
    emit(const GuiaUpState(status: GuiaUpStatus.carregando));
    try {
      final GuiaUp guia = await _guiaUpRepository.buscarGuia();
      emit(GuiaUpState(status: GuiaUpStatus.sucesso, guia: guia, passos: guia.passos));
    } on ConteudoArquivoNaoEncontrado {
      _emitirErro('Não foi possível encontrar o guia de up.');
    } on ConteudoFormatoInvalido catch (e) {
      _emitirErro('O guia de up tem um erro: ${e.detalhe}.');
    } on FormatException {
      _emitirErro('O guia de up não é um JSON válido.');
    } catch (_) {
      _emitirErro('Erro inesperado ao carregar o guia de up.');
    }
  }

  void _emitirErro(String mensagem) {
    emit(GuiaUpState(status: GuiaUpStatus.erro, mensagemErro: mensagem));
  }

  void aumentarNivel() => selecionarNivel(state.nivel + 1);

  void diminuirNivel() => selecionarNivel(state.nivel - 1);

  void selecionarNivel(int nivel) {
    if (state.guia == null || nivel < GuiaUpState.nivelMinimo || nivel > state.nivelMaximo) return;
    emit(state.copyWith(status: GuiaUpStatus.nivelAlterado, nivel: nivel));
  }

  void irParaPasso(int indice) {
    if (indice < 0 || indice >= state.passos.length) return;
    selecionarNivel(state.passos[indice].etapa.nivelMinimo);
  }

  void selecionarGrupo(int indice) {
    if (indice < 0 || indice >= state.tempos.length) return;
    emit(state.copyWith(status: GuiaUpStatus.grupoAlterado, indiceGrupo: indice));
  }
}
