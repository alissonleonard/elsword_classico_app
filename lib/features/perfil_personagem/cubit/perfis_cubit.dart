import 'package:bloc/bloc.dart';
import 'package:elsword_classico_app/app_exceptions.dart';
import 'package:elsword_classico_app/data/repository/perfil_repository.dart';
import 'package:elsword_classico_app/features/perfil_personagem/cubit/perfis_state.dart';
import 'package:elsword_classico_app/models/perfil_personagem.dart';

class PerfisCubit extends Cubit<PerfisState> {
  PerfisCubit({required PerfilRepository perfilRepository})
      : _perfilRepository = perfilRepository,
        super(const PerfisState());

  final PerfilRepository _perfilRepository;

  Future<void> carregarPerfis() async {
    emit(const PerfisState(status: PerfisStatus.carregando));
    await _buscar(_perfilRepository.buscarPerfis, erroInesperado: 'Erro inesperado ao carregar os perfis.');
  }

  Future<void> excluirPerfil(String id) async {
    emit(PerfisState(status: PerfisStatus.carregando, perfis: state.perfis));
    await _buscar(
      () async {
        await _perfilRepository.excluirPerfil(id);
        return _perfilRepository.buscarPerfis();
      },
      erroInesperado: 'Erro inesperado ao excluir o perfil.',
    );
  }

  Future<void> _buscar(
    Future<List<PerfilPersonagem>> Function() buscar, {
    required String erroInesperado,
  }) async {
    try {
      emit(PerfisState(status: PerfisStatus.sucesso, perfis: await buscar()));
    } on PerfisSalvosInvalidos {
      _emitirErro('Os perfis salvos no aparelho estão corrompidos e não puderam ser lidos.');
    } catch (_) {
      _emitirErro(erroInesperado);
    }
  }

  void _emitirErro(String mensagem) {
    emit(PerfisState(status: PerfisStatus.erro, mensagemErro: mensagem));
  }
}
