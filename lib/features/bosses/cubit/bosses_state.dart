import 'package:elsword_classico_app/models/boss.dart';
import 'package:equatable/equatable.dart';

enum BossesStatus { inicial, carregando, sucesso, erro }

extension BossesStatusX on BossesStatus {
  bool get isInicial => this == BossesStatus.inicial;
  bool get isCarregando => this == BossesStatus.carregando;
  bool get isSucesso => this == BossesStatus.sucesso;
  bool get isErro => this == BossesStatus.erro;
}

class DungeonBosses extends Equatable {
  const DungeonBosses({
    required this.nome,
    required this.secreta,
    required this.bosses,
  });

  final String nome;
  final bool secreta;
  final List<Boss> bosses;

  @override
  List<Object?> get props => [nome, secreta, bosses];
}

class RegiaoBosses extends Equatable {
  const RegiaoBosses({
    required this.nome,
    required this.dungeons,
  });

  final String nome;
  final List<DungeonBosses> dungeons;

  int get totalBosses => dungeons.fold(0, (total, dungeon) => total + dungeon.bosses.length);

  @override
  List<Object?> get props => [nome, dungeons];
}

class BossesState extends Equatable {
  const BossesState({
    this.status = BossesStatus.inicial,
    this.regioes = const [],
    this.mensagemErro,
  });

  final BossesStatus status;
  final List<RegiaoBosses> regioes;
  final String? mensagemErro;

  @override
  List<Object?> get props => [status, regioes, mensagemErro];
}
