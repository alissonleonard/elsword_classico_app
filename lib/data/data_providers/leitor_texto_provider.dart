import 'package:elsword_classico_app/app_exceptions.dart';
import 'package:elsword_classico_app/models/fragmento_texto.dart';
import 'package:flutter/services.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

// coverage:ignore-start
class LeitorTextoProvider {
  Future<List<FragmentoTexto>> lerTexto(String caminhoImagem) async {
    final TextRecognizer leitor = TextRecognizer();
    try {
      final RecognizedText texto = await leitor.processImage(InputImage.fromFilePath(caminhoImagem));
      return [
        for (final TextBlock bloco in texto.blocks)
          for (final TextLine linha in bloco.lines)
            for (final TextElement palavra in linha.elements)
              FragmentoTexto(
                texto: palavra.text,
                esquerda: palavra.boundingBox.left,
                topo: palavra.boundingBox.top,
                direita: palavra.boundingBox.right,
                base: palavra.boundingBox.bottom,
              ),
      ];
    } on PlatformException catch (e) {
      throw LeituraImagemFalhou(codigo: e.code);
    } finally {
      await leitor.close();
    }
  }
}
// coverage:ignore-end
