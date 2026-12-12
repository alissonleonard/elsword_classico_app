//coverage:ignore-start
import 'package:elsword_classico_app/features/abertura/view/abertura_page.dart';
import 'package:elsword_classico_app/features/bosses/view/bosses_page.dart';
import 'package:elsword_classico_app/features/conjuntos/view/conjuntos_page.dart';
import 'package:elsword_classico_app/features/guia_up/view/guia_up_page.dart';
import 'package:elsword_classico_app/features/perfil_personagem/view/perfis_page.dart';
import 'package:elsword_classico_app/features/tela_inicial/view/tela_inicial_page.dart';
import 'package:flutter/material.dart';

var rotas = <String, WidgetBuilder>{
  '/': (context) => const AberturaPage(),
  '/inicio': (context) => const TelaInicialPage(),
  '/bosses': (context) => const BossesPage(),
  '/conjuntos': (context) => const ConjuntosPage(),
  '/guia-up': (context) => const GuiaUpPage(),
  '/perfis': (context) => const PerfisPage(),
};
//coverage:ignore-end
