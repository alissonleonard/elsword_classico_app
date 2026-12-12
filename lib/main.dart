// coverage:ignore-start
import 'package:elsword_classico_app/app.dart';
import 'package:elsword_classico_app/data/repository/boss_repository.dart';
import 'package:elsword_classico_app/data/repository/conjunto_repository.dart';
import 'package:elsword_classico_app/data/repository/guia_up_repository.dart';
import 'package:elsword_classico_app/data/repository/perfil_repository.dart';
import 'package:elsword_classico_app/data/repository/personagem_repository.dart';
import 'package:elsword_classico_app/services/init_services.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initServices();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  runApp(ElswordClassicoApp(
    bossRepository: BossRepository(),
    conjuntoRepository: ConjuntoRepository(),
    guiaUpRepository: GuiaUpRepository(),
    perfilRepository: PerfilRepository(),
    personagemRepository: PersonagemRepository(),
  ));
}
// coverage:ignore-end
