import 'package:elsword_classico_app/models/perfil_personagem.dart';
import 'package:equatable/equatable.dart';

enum PerfisStatus { inicial, carregando, sucesso, erro }

extension PerfisStatusX on PerfisStatus {
  bool get isInicial => this == PerfisStatus.inicial;
  bool get isCarregando => this == PerfisStatus.carregando;
  bool get isSucesso => this == PerfisStatus.sucesso;
  bool get isErro => this == PerfisStatus.erro;
}

class PerfisState extends Equatable {
  const PerfisState({
    this.status = PerfisStatus.inicial,
    this.perfis = const [],
    this.mensagemErro,
  });

  final PerfisStatus status;

  final List<PerfilPersonagem> perfis;
  final String? mensagemErro;

  @override
  List<Object?> get props => [status, perfis, mensagemErro];
}
