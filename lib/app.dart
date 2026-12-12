// coverage:ignore-start
import 'package:elsword_classico_app/data/repository/boss_repository.dart';
import 'package:elsword_classico_app/data/repository/conjunto_repository.dart';
import 'package:elsword_classico_app/data/repository/guia_up_repository.dart';
import 'package:elsword_classico_app/data/repository/perfil_repository.dart';
import 'package:elsword_classico_app/data/repository/personagem_repository.dart';
import 'package:elsword_classico_app/routes.dart';
import 'package:elsword_classico_app/themes/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

class ElswordClassicoApp extends StatelessWidget {
  const ElswordClassicoApp({
    super.key,
    required BossRepository bossRepository,
    required ConjuntoRepository conjuntoRepository,
    required GuiaUpRepository guiaUpRepository,
    required PerfilRepository perfilRepository,
    required PersonagemRepository personagemRepository,
  })  : _bossRepository = bossRepository,
        _conjuntoRepository = conjuntoRepository,
        _guiaUpRepository = guiaUpRepository,
        _perfilRepository = perfilRepository,
        _personagemRepository = personagemRepository;

  final BossRepository _bossRepository;
  final ConjuntoRepository _conjuntoRepository;
  final GuiaUpRepository _guiaUpRepository;
  final PerfilRepository _perfilRepository;
  final PersonagemRepository _personagemRepository;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<BossRepository>.value(
          value: _bossRepository,
        ),
        RepositoryProvider<ConjuntoRepository>.value(
          value: _conjuntoRepository,
        ),
        RepositoryProvider<GuiaUpRepository>.value(
          value: _guiaUpRepository,
        ),
        RepositoryProvider<PerfilRepository>.value(
          value: _perfilRepository,
        ),
        RepositoryProvider<PersonagemRepository>.value(
          value: _personagemRepository,
        ),
      ],
      child: const ElswordClassicoAppView(),
    );
  }
}

class ElswordClassicoAppView extends StatelessWidget {
  const ElswordClassicoAppView({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Elsword Clássico',
      theme: defaultTheme,
      routes: rotas,
      locale: const Locale('pt', 'BR'),
      supportedLocales: const [
        Locale('pt', 'BR'),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      debugShowCheckedModeBanner: false,
    );
  }
}
// coverage:ignore-end
