import 'package:bloc/bloc.dart';
import 'package:elsword_classico_app/app_exceptions.dart';
import 'package:elsword_classico_app/data/repository/conjunto_repository.dart';
import 'package:elsword_classico_app/features/conjuntos/cubit/conjuntos_state.dart';
import 'package:elsword_classico_app/models/conjunto.dart';

class ConjuntosCubit extends Cubit<ConjuntosState> {
  ConjuntosCubit({required ConjuntoRepository conjuntoRepository})
      : _conjuntoRepository = conjuntoRepository,
        super(const ConjuntosState());

  final ConjuntoRepository _conjuntoRepository;

  Future<void> carregarConjuntos() async {
    emit(const ConjuntosState(status: ConjuntosStatus.carregando));
    try {
      final List<Conjunto> conjuntos = await _conjuntoRepository.buscarConjuntos();
      emit(ConjuntosState(status: ConjuntosStatus.sucesso, grupos: _agruparPorCategoria(conjuntos)));
    } on ConteudoArquivoNaoEncontrado {
      _emitirErro('Não foi possível encontrar a lista de sets.');
    } on ConteudoFormatoInvalido catch (e) {
      _emitirErro('A lista de sets tem um erro: ${e.detalhe}.');
    } on FormatException {
      _emitirErro('A lista de sets não é um JSON válido.');
    } catch (_) {
      _emitirErro('Erro inesperado ao carregar os sets.');
    }
  }

  void _emitirErro(String mensagem) {
    emit(ConjuntosState(status: ConjuntosStatus.erro, mensagemErro: mensagem));
  }

  static List<GrupoConjuntos> _agruparPorCategoria(List<Conjunto> conjuntos) {
    return [
      for (final CategoriaConjunto categoria in CategoriaConjunto.values)
        if (conjuntos.any((conjunto) => conjunto.categoria == categoria))
          GrupoConjuntos(
            categoria: categoria,
            conjuntos: conjuntos.where((conjunto) => conjunto.categoria == categoria).toList(),
          ),
    ];
  }
}
