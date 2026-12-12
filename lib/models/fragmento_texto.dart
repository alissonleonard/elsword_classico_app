import 'package:equatable/equatable.dart';

class FragmentoTexto extends Equatable {
  const FragmentoTexto({
    required this.texto,
    required this.esquerda,
    required this.topo,
    required this.direita,
    required this.base,
  });

  final String texto;
  final double esquerda;
  final double topo;
  final double direita;
  final double base;

  double get altura => base - topo;

  double get centroVertical => (topo + base) / 2;

  @override
  List<Object?> get props => [texto, esquerda, topo, direita, base];
}
