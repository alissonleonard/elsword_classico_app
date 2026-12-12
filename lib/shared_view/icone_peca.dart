import 'package:elsword_classico_app/models/conjunto.dart';
import 'package:elsword_classico_app/themes/theme_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

extension TipoPecaVisual on TipoPeca {
  String get icone => switch (this) {
        TipoPeca.parteDeCima => 'assets/icones/pecas/camisa.svg',
        TipoPeca.parteDeBaixo => 'assets/icones/pecas/calca.svg',
        TipoPeca.luvas => 'assets/icones/pecas/luvas.svg',
        TipoPeca.sapatos => 'assets/icones/pecas/bota.svg',
        TipoPeca.acessorio => 'assets/icones/pecas/colar.svg',
        TipoPeca.arma => 'assets/icones/pecas/espada.svg',
        TipoPeca.outro => 'assets/icones/pecas/escudo.svg',
      };
}

class IconePeca extends StatelessWidget {
  const IconePeca({super.key, required this.tipo, required this.tamanho});

  final TipoPeca tipo;
  final double tamanho;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: tamanho,
      height: tamanho,
      padding: EdgeInsets.all(tamanho * 0.22),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: ThemeColor.dourado.withOpacity(0.15),
        border: Border.all(color: ThemeColor.dourado.withOpacity(0.6)),
      ),
      child: SvgPicture.asset(
        tipo.icone,
        colorFilter: const ColorFilter.mode(ThemeColor.dourado, BlendMode.srcIn),
      ),
    );
  }
}
