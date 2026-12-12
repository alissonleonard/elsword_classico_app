import 'package:elsword_classico_app/features/abertura/view/components/cena_abertura.dart';
import 'package:elsword_classico_app/features/tela_inicial/view/tela_inicial_page.dart';
import 'package:elsword_classico_app/themes/theme_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AberturaPage extends StatelessWidget {
  const AberturaPage({super.key});

  static const Duration duracao = Duration(milliseconds: 3600);

  static void irParaTelaInicial(BuildContext context) {
    final ModalRoute<Object?>? rota = ModalRoute.of(context);
    if (rota == null || !rota.isCurrent) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 700),
        pageBuilder: (_, __, ___) => const TelaInicialPage(),
        transitionsBuilder: (_, animacao, __, child) => FadeTransition(
          opacity: CurvedAnimation(parent: animacao, curve: Curves.easeOut),
          child: child,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: ThemeColor.fundo,
        body: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => irParaTelaInicial(context),
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: duracao,
            onEnd: () => irParaTelaInicial(context),
            builder: (context, progresso, _) => CenaAbertura(progresso: progresso),
          ),
        ),
      ),
    );
  }
}
