import 'package:elsword_classico_app/themes/theme_color.dart';
import 'package:flutter/material.dart';

class OpcaoTelaInicial {
  const OpcaoTelaInicial({
    required this.titulo,
    required this.descricao,
    required this.icone,
    required this.corClara,
    required this.corEscura,
    this.rota,
  });

  final String titulo;
  final String descricao;
  final IconData icone;
  final Color corClara;
  final Color corEscura;
  final String? rota;
}

const List<OpcaoTelaInicial> opcoesTelaInicial = [
  OpcaoTelaInicial(
    titulo: 'Bosses',
    descricao: 'Mecânicas, padrões de ataque, drops e dicas de cada boss.',
    icone: Icons.local_fire_department,
    corClara: ThemeColor.bossesClaro,
    corEscura: ThemeColor.bossesEscuro,
    rota: '/bosses',
  ),
  OpcaoTelaInicial(
    titulo: 'Itens e Sets',
    descricao: 'Status das peças, bônus de set e simulador de aprimoramento.',
    icone: Icons.shield,
    corClara: ThemeColor.itensClaro,
    corEscura: ThemeColor.itensEscuro,
    rota: '/conjuntos',
  ),
  OpcaoTelaInicial(
    titulo: 'Meu Personagem',
    descricao: 'Mande o print dos status e teste outras peças e sets.',
    icone: Icons.person_search,
    corClara: ThemeColor.statusClaro,
    corEscura: ThemeColor.statusEscuro,
    rota: '/perfis',
  ),
  OpcaoTelaInicial(
    titulo: 'Guias de Up',
    descricao: 'Mapa interativo de onde upar, do nível 1 ao 80.',
    icone: Icons.trending_up,
    corClara: ThemeColor.guiasClaro,
    corEscura: ThemeColor.guiasEscuro,
    rota: '/guia-up',
  ),
];
