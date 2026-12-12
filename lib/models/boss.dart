import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'boss.g.dart';

@JsonSerializable()
class Boss extends Equatable {
  final String id;
  final String nome;
  final String regiao;
  final String dungeon;
  @JsonKey(defaultValue: false)
  final bool subBoss;
  @JsonKey(defaultValue: false)
  final bool secreta;
  final int? nivel;
  final String? descricao;
  @JsonKey(defaultValue: <String>[])
  final List<String> mecanicas;
  @JsonKey(defaultValue: <String>[])
  final List<String> dicas;
  @JsonKey(defaultValue: <String>[])
  final List<String> drops;

  const Boss({
    required this.id,
    required this.nome,
    required this.regiao,
    required this.dungeon,
    this.subBoss = false,
    this.secreta = false,
    this.nivel,
    this.descricao,
    this.mecanicas = const [],
    this.dicas = const [],
    this.drops = const [],
  });

  factory Boss.fromJson(Map<String, dynamic> json) => _$BossFromJson(json);

  @override
  List<Object?> get props => [
        id,
        nome,
        regiao,
        dungeon,
        subBoss,
        secreta,
        nivel,
        descricao,
        mecanicas,
        dicas,
        drops,
      ];
}
