import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'perfil_personagem.g.dart';

@JsonEnum(fieldRename: FieldRename.snake)
enum AtributoPersonagem {
  hp,
  ataqueFisico,
  ataqueMagico,
  defesaFisica,
  defesaMagica,
  critico,
  danoAdicional,
  precisao,
  cargaDespertar,
  tempoDespertar,
  evasao,
  reducaoDano,
  velocidadeAtaque,
  movimento,
  velocidadePulo,
  resistenciaFogo,
  resistenciaAgua,
  resistenciaNatureza,
  resistenciaVento,
  resistenciaLuz,
  resistenciaTrevas,
}

@JsonSerializable(createToJson: true)
class StatusPersonagem extends Equatable {
  @JsonKey(defaultValue: <AtributoPersonagem, int>{})
  final Map<AtributoPersonagem, int> valores;

  const StatusPersonagem({this.valores = const {}});

  factory StatusPersonagem.fromJson(Map<String, dynamic> json) => _$StatusPersonagemFromJson(json);

  Map<String, dynamic> toJson() => _$StatusPersonagemToJson(this);

  int valorDe(AtributoPersonagem atributo) => valores[atributo] ?? 0;

  bool temValor(AtributoPersonagem atributo) => valores.containsKey(atributo);

  List<AtributoPersonagem> get atributosFaltando => [
        for (final AtributoPersonagem atributo in AtributoPersonagem.values)
          if (!temValor(atributo)) atributo,
      ];

  StatusPersonagem comValor(AtributoPersonagem atributo, int valor) {
    return StatusPersonagem(valores: {...valores, atributo: valor});
  }

  @override
  List<Object?> get props => [valores];
}

@JsonSerializable(createToJson: true, explicitToJson: true)
class PecaEquipada extends Equatable {
  final String conjuntoId;
  final String nomePeca;
  @JsonKey(defaultValue: 0)
  final int nivelAprimoramento;
  @JsonKey(fromJson: _extrasFromJson)
  final StatusPersonagem extras;

  const PecaEquipada({
    required this.conjuntoId,
    required this.nomePeca,
    this.nivelAprimoramento = 0,
    this.extras = const StatusPersonagem(),
  });

  factory PecaEquipada.fromJson(Map<String, dynamic> json) => _$PecaEquipadaFromJson(json);

  Map<String, dynamic> toJson() => _$PecaEquipadaToJson(this);

  static StatusPersonagem _extrasFromJson(Map<String, dynamic>? json) {
    return json == null ? const StatusPersonagem() : StatusPersonagem.fromJson(json);
  }

  PecaEquipada copyWith({int? nivelAprimoramento, StatusPersonagem? extras}) {
    return PecaEquipada(
      conjuntoId: conjuntoId,
      nomePeca: nomePeca,
      nivelAprimoramento: nivelAprimoramento ?? this.nivelAprimoramento,
      extras: extras ?? this.extras,
    );
  }

  @override
  List<Object?> get props => [conjuntoId, nomePeca, nivelAprimoramento, extras];
}

@JsonSerializable(createToJson: true, explicitToJson: true)
class PerfilPersonagem extends Equatable {
  final String id;
  final String nick;

  @JsonKey(defaultValue: '')
  final String personagem;

  final String classe;
  final String? caminhoFoto;
  final StatusPersonagem status;
  @JsonKey(defaultValue: <PecaEquipada>[])
  final List<PecaEquipada> equipamento;

  const PerfilPersonagem({
    required this.id,
    required this.nick,
    required this.classe,
    required this.status,
    this.personagem = '',
    this.caminhoFoto,
    this.equipamento = const [],
  });

  factory PerfilPersonagem.fromJson(Map<String, dynamic> json) => _$PerfilPersonagemFromJson(json);

  Map<String, dynamic> toJson() => _$PerfilPersonagemToJson(this);

  PerfilPersonagem copyWith({
    String? id,
    String? nick,
    String? personagem,
    String? classe,
    String? Function()? caminhoFoto,
    StatusPersonagem? status,
    List<PecaEquipada>? equipamento,
  }) {
    return PerfilPersonagem(
      id: id ?? this.id,
      nick: nick ?? this.nick,
      personagem: personagem ?? this.personagem,
      classe: classe ?? this.classe,
      caminhoFoto: caminhoFoto != null ? caminhoFoto() : this.caminhoFoto,
      status: status ?? this.status,
      equipamento: equipamento ?? this.equipamento,
    );
  }

  String get classeEPersonagem => [classe, personagem].where((texto) => texto.isNotEmpty).join(' · ');

  @override
  List<Object?> get props => [id, nick, personagem, classe, caminhoFoto, status, equipamento];
}
