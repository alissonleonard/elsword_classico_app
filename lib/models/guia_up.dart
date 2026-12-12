import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'guia_up.g.dart';

enum TipoMarcoGuia { classe, pet, missao, grupo }

@JsonSerializable()
class MarcoGuia extends Equatable {
  final TipoMarcoGuia tipo;
  final String texto;

  const MarcoGuia({required this.tipo, required this.texto});

  factory MarcoGuia.fromJson(Map<String, dynamic> json) => _$MarcoGuiaFromJson(json);

  @override
  List<Object?> get props => [tipo, texto];
}

@JsonSerializable()
class EtapaGuia extends Equatable {
  final int nivelMinimo;
  final int nivelMaximo;
  final String onde;
  final String local;
  @JsonKey(defaultValue: <MarcoGuia>[])
  final List<MarcoGuia> marcos;

  const EtapaGuia({
    required this.nivelMinimo,
    required this.nivelMaximo,
    required this.onde,
    required this.local,
    this.marcos = const [],
  });

  factory EtapaGuia.fromJson(Map<String, dynamic> json) => _$EtapaGuiaFromJson(json);

  @override
  List<Object?> get props => [nivelMinimo, nivelMaximo, onde, local, marcos];
}

@JsonSerializable()
class RegiaoGuia extends Equatable {
  final String id;
  final String nome;
  final List<EtapaGuia> etapas;

  const RegiaoGuia({required this.id, required this.nome, required this.etapas});

  factory RegiaoGuia.fromJson(Map<String, dynamic> json) => _$RegiaoGuiaFromJson(json);

  @override
  List<Object?> get props => [id, nome, etapas];
}

@JsonSerializable()
class ParteGuia extends Equatable {
  final String nome;
  final List<RegiaoGuia> regioes;

  const ParteGuia({required this.nome, required this.regioes});

  factory ParteGuia.fromJson(Map<String, dynamic> json) => _$ParteGuiaFromJson(json);

  @override
  List<Object?> get props => [nome, regioes];
}

@JsonSerializable()
class TempoGuia extends Equatable {
  final String grupo;
  final String tempo;

  const TempoGuia({required this.grupo, required this.tempo});

  factory TempoGuia.fromJson(Map<String, dynamic> json) => _$TempoGuiaFromJson(json);

  @override
  List<Object?> get props => [grupo, tempo];
}

class PassoGuia extends Equatable {
  final int indice;
  final ParteGuia parte;
  final RegiaoGuia regiao;
  final EtapaGuia etapa;

  const PassoGuia({required this.indice, required this.parte, required this.regiao, required this.etapa});

  @override
  List<Object?> get props => [indice, parte.nome, regiao.id, etapa];
}

@JsonSerializable()
class GuiaUp extends Equatable {
  final List<ParteGuia> partes;
  @JsonKey(defaultValue: <TempoGuia>[])
  final List<TempoGuia> temposAteNivelMaximo;
  final String? dicaGrupo;

  const GuiaUp({required this.partes, this.temposAteNivelMaximo = const [], this.dicaGrupo});

  factory GuiaUp.fromJson(Map<String, dynamic> json) => _$GuiaUpFromJson(json);

  List<PassoGuia> get passos {
    final List<PassoGuia> passos = [];
    for (final ParteGuia parte in partes) {
      for (final RegiaoGuia regiao in parte.regioes) {
        for (final EtapaGuia etapa in regiao.etapas) {
          passos.add(PassoGuia(indice: passos.length, parte: parte, regiao: regiao, etapa: etapa));
        }
      }
    }
    return passos;
  }

  int get nivelMaximo {
    final List<PassoGuia> todos = passos;
    return todos.isEmpty ? 1 : todos.last.etapa.nivelMaximo;
  }

  int indicePassoDoNivel(int nivel) {
    final List<PassoGuia> todos = passos;
    int indice = 0;
    for (final PassoGuia passo in todos) {
      if (passo.etapa.nivelMinimo <= nivel) indice = passo.indice;
    }
    return indice;
  }

  @override
  List<Object?> get props => [partes, temposAteNivelMaximo, dicaGrupo];
}
