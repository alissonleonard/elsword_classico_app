import 'package:bloc/bloc.dart';
import 'package:elsword_classico_app/app_exceptions.dart';
import 'package:elsword_classico_app/data/repository/conjunto_repository.dart';
import 'package:elsword_classico_app/features/aprimoramento/utilities/calculadora_aprimoramento.dart';
import 'package:elsword_classico_app/features/perfil_personagem/cubit/simulador_build_state.dart';
import 'package:elsword_classico_app/features/perfil_personagem/utilities/calculadora_build.dart';
import 'package:elsword_classico_app/features/perfil_personagem/utilities/catalogo_pecas.dart';
import 'package:elsword_classico_app/models/perfil_personagem.dart';

class SimuladorBuildCubit extends Cubit<SimuladorBuildState> {
  SimuladorBuildCubit({
    required ConjuntoRepository conjuntoRepository,
    required PerfilPersonagem perfil,
  })  : _conjuntoRepository = conjuntoRepository,
        super(SimuladorBuildState(perfil: perfil));

  final ConjuntoRepository _conjuntoRepository;

  Future<void> carregar() async {
    emit(SimuladorBuildState(perfil: state.perfil));
    try {
      final CatalogoPecas catalogo = CatalogoPecas(await _conjuntoRepository.buscarConjuntos());
      emit(_montar(SimuladorBuildStatus.sucesso, state.perfil, catalogo));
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

  void trocarPerfil(PerfilPersonagem perfil) {
    final CatalogoPecas? catalogo = state.catalogo;
    if (catalogo == null) {
      emit(state.copyWith(perfil: perfil));
      return;
    }
    emit(_montar(SimuladorBuildStatus.perfilAlterado, perfil, catalogo));
  }

  void definirPeca(String encaixe, PecaCatalogo? peca) {
    final Map<String, PecaEquipada> simulado = {...state.equipamentoSimulado};
    if (peca == null) {
      simulado.remove(encaixe);
    } else {
      simulado[encaixe] = _equipar(encaixe, peca);
    }
    _simular(simulado);
  }

  void alterarNivel(String encaixe, int nivel) {
    final PecaEquipada? peca = state.equipamentoSimulado[encaixe];
    if (peca == null || nivel < 0 || nivel > CalculadoraAprimoramento.nivelMaximo) return;
    _simular({...state.equipamentoSimulado, encaixe: peca.copyWith(nivelAprimoramento: nivel)});
  }

  void equiparConjunto(String conjuntoId) {
    final CatalogoPecas? catalogo = state.catalogo;
    if (catalogo == null) return;
    final Map<String, PecaEquipada> simulado = {...state.equipamentoSimulado};
    for (final PecaCatalogo peca in catalogo.pecasDoConjunto(conjuntoId)) {
      simulado[peca.encaixe] = _equipar(peca.encaixe, peca);
    }
    _simular(simulado);
  }

  void restaurar() => _simular(state.equipamentoAtual);

  PecaEquipada _equipar(String encaixe, PecaCatalogo peca) {
    final PecaEquipada? doPrint = state.equipamentoAtual[encaixe];
    if (doPrint != null && peca.corresponde(doPrint)) return doPrint;
    final PecaEquipada? simulada = state.equipamentoSimulado[encaixe];
    if (simulada != null && peca.corresponde(simulada)) return simulada;
    return peca.equipar(nivelAprimoramento: simulada?.nivelAprimoramento ?? 0);
  }

  void _simular(Map<String, PecaEquipada> simulado) {
    final CatalogoPecas? catalogo = state.catalogo;
    if (catalogo == null) return;
    final ResumoBuild resumoSimulado = CalculadoraBuild.resumir(simulado, catalogo);
    emit(state.copyWith(
      status: SimuladorBuildStatus.equipamentoAlterado,
      equipamentoSimulado: simulado,
      resumoSimulado: resumoSimulado,
      statusSimulado: CalculadoraBuild.simular(
        print: state.perfil.status,
        atual: state.resumoAtual,
        simulado: resumoSimulado,
      ),
    ));
  }

  static SimuladorBuildState _montar(SimuladorBuildStatus status, PerfilPersonagem perfil, CatalogoPecas catalogo) {
    final Map<String, PecaEquipada> equipamento = catalogo.porEncaixe(perfil.equipamento);
    final ResumoBuild resumo = CalculadoraBuild.resumir(equipamento, catalogo);
    return SimuladorBuildState(
      status: status,
      perfil: perfil,
      catalogo: catalogo,
      equipamentoAtual: equipamento,
      equipamentoSimulado: equipamento,
      resumoAtual: resumo,
      resumoSimulado: resumo,
      statusSimulado: CalculadoraBuild.simular(print: perfil.status, atual: resumo, simulado: resumo),
    );
  }

  void _emitirErro(String mensagem) {
    emit(SimuladorBuildState(status: SimuladorBuildStatus.erro, perfil: state.perfil, mensagemErro: mensagem));
  }
}
