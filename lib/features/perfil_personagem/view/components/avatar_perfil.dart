import 'dart:io';

import 'package:elsword_classico_app/themes/theme_color.dart';
import 'package:flutter/material.dart';

class AvatarPerfil extends StatelessWidget {
  const AvatarPerfil({super.key, required this.caminhoFoto, required this.nick, required this.tamanho});

  final String? caminhoFoto;
  final String nick;

  final double tamanho;

  @override
  Widget build(BuildContext context) {
    final String? caminho = caminhoFoto;
    final Widget inicial = InicialAvatarPerfil(nick: nick, tamanho: tamanho);

    return Container(
      width: tamanho,
      height: tamanho,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: ThemeColor.dourado, width: 2),
      ),
      child: ClipOval(
        child: caminho == null
            ? inicial
            : Image.file(
                File(caminho),
                fit: BoxFit.cover,
                cacheWidth: (tamanho * MediaQuery.devicePixelRatioOf(context)).round(),
                errorBuilder: (_, __, ___) => inicial,
              ),
      ),
    );
  }
}

class InicialAvatarPerfil extends StatelessWidget {
  const InicialAvatarPerfil({super.key, required this.nick, required this.tamanho});

  final String nick;
  final double tamanho;

  @override
  Widget build(BuildContext context) {
    final String texto = nick.trim();

    return Container(
      color: ThemeColor.dourado.withOpacity(0.15),
      alignment: Alignment.center,
      child: texto.isEmpty
          ? Icon(Icons.person, color: ThemeColor.dourado, size: tamanho * 0.55)
          : Text(
              texto.characters.first.toUpperCase(),
              style: TextStyle(color: ThemeColor.dourado, fontSize: tamanho * 0.42, fontWeight: FontWeight.bold),
            ),
    );
  }
}
