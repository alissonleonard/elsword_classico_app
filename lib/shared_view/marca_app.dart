import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class EmblemaApp extends StatelessWidget {
  const EmblemaApp({super.key, required this.tamanho});

  static const String arquivo = 'assets/marca/emblema.svg';

  final double tamanho;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(arquivo, width: tamanho, height: tamanho);
  }
}

class TituloMarca extends StatelessWidget {
  const TituloMarca({super.key, this.tamanho = 34, this.espacamento = 6});

  final double tamanho;
  final double espacamento;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(left: espacamento),
      child: ShaderMask(
        blendMode: BlendMode.srcIn,
        shaderCallback: (area) => const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFF0C2), Color(0xFFE6B450), Color(0xFFB07A26)],
        ).createShader(area),
        child: Text(
          'ELSWORD',
          style: TextStyle(
            fontSize: tamanho,
            height: 1,
            fontWeight: FontWeight.w900,
            letterSpacing: espacamento,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}

class SubtituloMarca extends StatelessWidget {
  const SubtituloMarca({super.key, this.tamanho = 15});

  final double tamanho;

  @override
  Widget build(BuildContext context) {
    final double espacamento = tamanho * 0.75;
    return Padding(
      padding: EdgeInsets.only(left: espacamento),
      child: Text(
        'CLÁSSICO',
        style: TextStyle(
          fontSize: tamanho,
          fontWeight: FontWeight.w600,
          letterSpacing: espacamento,
          color: Colors.white,
        ),
      ),
    );
  }
}
