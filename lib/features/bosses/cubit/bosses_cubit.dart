import 'package:bloc/bloc.dart';
import 'package:elsword_classico_app/app_exceptions.dart';
import 'package:elsword_classico_app/data/repository/boss_repository.dart';
import 'package:elsword_classico_app/features/bosses/cubit/bosses_state.dart';
import 'package:elsword_classico_app/models/boss.dart';

class BossesCubit extends Cubit<BossesState> {
  BossesCubit({required BossRepository bossRepository})
      : _bossRepository = bossRepository,
        super(const BossesState());

  final BossRepository _bossRepository;

  Future<void> carregarBosses() async {
    emit(const BossesState(status: BossesStatus.carregando));
    try {
      final List<Boss> bosses = await _bossRepository.buscarBosses();
      emit(BossesState(status: BossesStatus.sucesso, regioes: _agruparPorRegiao(bosses)));
    } on ConteudoArquivoNaoEncontrado {
      _emitirErro('Não foi possível encontrar a lista de bosses.');
    } on ConteudoFormatoInvalido catch (e) {
      _emitirErro('A lista de bosses tem um erro: ${e.detalhe}.');
    } on FormatException {
      _emitirErro('A lista de bosses não é um JSON válido.');
    } catch (_) {
      _emitirErro('Erro inesperado ao carregar os bosses.');
    }
  }

  void _emitirErro(String mensagem) {
    emit(BossesState(status: BossesStatus.erro, mensagemErro: mensagem));
  }

  static List<RegiaoBosses> _agruparPorRegiao(List<Boss> bosses) {
    final Map<String, Map<String, List<Boss>>> regioes = {};
    for (final Boss boss in bosses) {
      regioes.putIfAbsent(boss.regiao, () => {}).putIfAbsent(boss.dungeon, () => []).add(boss);
    }

    return [
      for (final MapEntry<String, Map<String, List<Boss>>> regiao in regioes.entries)
        RegiaoBosses(
          nome: regiao.key,
          dungeons: _secretasPorUltimo([
            for (final MapEntry<String, List<Boss>> dungeon in regiao.value.entries)
              DungeonBosses(
                nome: dungeon.key,
                secreta: dungeon.value.any((boss) => boss.secreta),
                bosses: [
                  ...dungeon.value.where((boss) => boss.subBoss),
                  ...dungeon.value.where((boss) => !boss.subBoss),
                ],
              ),
          ]),
        ),
    ];
  }

  static List<DungeonBosses> _secretasPorUltimo(List<DungeonBosses> dungeons) {
    return [
      ...dungeons.where((dungeon) => !dungeon.secreta),
      ...dungeons.where((dungeon) => dungeon.secreta),
    ];
  }
}
