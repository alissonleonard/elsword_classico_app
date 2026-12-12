import 'dart:io';

import 'package:elsword_classico_app/app_exceptions.dart';
import 'package:elsword_classico_app/models/origem_imagem.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class ImagemProvider {
  static const String pastaFotos = 'fotos_perfil';

  final ImagePicker _imagePicker;
  final Future<Directory> Function() _diretorioBase;
  final int Function() _agoraEmMicrossegundos;

  // coverage:ignore-start
  ImagemProvider({
    ImagePicker? imagePicker,
    Future<Directory> Function()? diretorioBase,
    int Function()? agoraEmMicrossegundos,
  })  : _imagePicker = imagePicker ?? ImagePicker(),
        _diretorioBase = diretorioBase ?? getApplicationDocumentsDirectory,
        _agoraEmMicrossegundos = agoraEmMicrossegundos ?? (() => DateTime.now().microsecondsSinceEpoch);

  Future<String?> escolher(OrigemImagem origem, {double? larguraMaxima}) async {
    try {
      final XFile? arquivo = await _imagePicker.pickImage(
        source: origem == OrigemImagem.camera ? ImageSource.camera : ImageSource.gallery,
        maxWidth: larguraMaxima,
        maxHeight: larguraMaxima,
      );
      return arquivo?.path;
    } on PlatformException catch (e) {
      throw ImagemFalhaNaPlataforma(codigo: e.code);
    }
  }
  // coverage:ignore-end

  Future<Directory> _pastaFotos() async {
    final Directory base = await _diretorioBase();
    return Directory(p.join(base.path, pastaFotos)).create(recursive: true);
  }

  Future<bool> estaGuardada(String caminho) async {
    final Directory pasta = await _pastaFotos();
    return p.isWithin(pasta.path, caminho);
  }

  Future<String> guardar(String caminhoOrigem) async {
    final Directory pasta = await _pastaFotos();
    final String extensao = p.extension(caminhoOrigem);
    int marca = _agoraEmMicrossegundos();
    File destino = File(p.join(pasta.path, '$marca$extensao'));
    while (await destino.exists()) {
      marca++;
      destino = File(p.join(pasta.path, '$marca$extensao'));
    }
    final File copia = await File(caminhoOrigem).copy(destino.path);
    return copia.path;
  }

  Future<void> excluir(String caminho) async {
    if (!await estaGuardada(caminho)) return;
    final File arquivo = File(caminho);
    if (await arquivo.exists()) await arquivo.delete();
  }
}
