import 'package:elsword_classico_app/app_exceptions.dart';
import 'package:elsword_classico_app/data/data_providers/imagem_provider.dart';
import 'package:elsword_classico_app/data/data_providers/leitor_texto_provider.dart';
import 'package:elsword_classico_app/data/data_providers/perfil_local_provider.dart';
import 'package:elsword_classico_app/data/repository/interpretador_painel_status.dart';
import 'package:elsword_classico_app/models/fragmento_texto.dart';
import 'package:elsword_classico_app/models/origem_imagem.dart';
import 'package:elsword_classico_app/models/perfil_personagem.dart';
import 'package:json_annotation/json_annotation.dart';

class PerfilRepository {
  static const double tamanhoFotoPerfil = 512;

  final PerfilLocalProvider _perfilLocalProvider;
  final ImagemProvider _imagemProvider;
  final LeitorTextoProvider _leitorTextoProvider;
  final InterpretadorPainelStatus _interpretador = const InterpretadorPainelStatus();
  final String Function() _gerarId;

  // coverage:ignore-start
  PerfilRepository({
    PerfilLocalProvider? perfilLocalProvider,
    ImagemProvider? imagemProvider,
    LeitorTextoProvider? leitorTextoProvider,
    String Function()? gerarId,
  })  : _perfilLocalProvider = perfilLocalProvider ?? PerfilLocalProvider(),
        _imagemProvider = imagemProvider ?? ImagemProvider(),
        _leitorTextoProvider = leitorTextoProvider ?? LeitorTextoProvider(),
        _gerarId = gerarId ?? (() => DateTime.now().microsecondsSinceEpoch.toString());
  // coverage:ignore-end

  Future<List<PerfilPersonagem>> buscarPerfis() async {
    final List<Map<String, dynamic>> perfisJson;
    try {
      perfisJson = await _perfilLocalProvider.buscarPerfis();
    } on FormatException catch (e) {
      throw PerfisSalvosInvalidos(detalhe: 'JSON inválido: ${e.message}');
    }

    final List<PerfilPersonagem> perfis = [];
    for (int posicao = 0; posicao < perfisJson.length; posicao++) {
      try {
        perfis.add(PerfilPersonagem.fromJson(perfisJson[posicao]));
      } on CheckedFromJsonException catch (e) {
        final Object identificacao = perfisJson[posicao]['id'] ?? 'posição $posicao';
        throw PerfisSalvosInvalidos(
          detalhe: 'perfil "$identificacao", campo "${e.key}": ${e.message ?? e.innerError}',
        );
      }
    }
    return perfis;
  }

  Future<PerfilPersonagem> salvarPerfil(PerfilPersonagem perfil) async {
    final List<PerfilPersonagem> perfis = await buscarPerfis();

    PerfilPersonagem salvo = perfil.id.isEmpty ? perfil.copyWith(id: _gerarId()) : perfil;
    final String? foto = salvo.caminhoFoto;
    if (foto != null && !await _imagemProvider.estaGuardada(foto)) {
      final String fotoGuardada = await _imagemProvider.guardar(foto);
      salvo = salvo.copyWith(caminhoFoto: () => fotoGuardada);
    }

    final int posicao = perfis.indexWhere((p) => p.id == salvo.id);
    final String? fotoAnterior = posicao >= 0 ? perfis[posicao].caminhoFoto : null;
    if (posicao >= 0) {
      perfis[posicao] = salvo;
    } else {
      perfis.add(salvo);
    }
    await _gravar(perfis);

    if (fotoAnterior != null && fotoAnterior != salvo.caminhoFoto) {
      await _imagemProvider.excluir(fotoAnterior);
    }
    return salvo;
  }

  Future<void> excluirPerfil(String id) async {
    final List<PerfilPersonagem> perfis = await buscarPerfis();
    final int posicao = perfis.indexWhere((p) => p.id == id);
    if (posicao < 0) return;

    final PerfilPersonagem removido = perfis.removeAt(posicao);
    await _gravar(perfis);

    final String? foto = removido.caminhoFoto;
    if (foto != null) await _imagemProvider.excluir(foto);
  }

  Future<String?> escolherPrintStatus(OrigemImagem origem) => _imagemProvider.escolher(origem);

  Future<String?> escolherFotoPerfil(OrigemImagem origem) {
    return _imagemProvider.escolher(origem, larguraMaxima: tamanhoFotoPerfil);
  }

  Future<StatusPersonagem> lerStatus(String caminhoImagem) async {
    final List<FragmentoTexto> fragmentos = await _leitorTextoProvider.lerTexto(caminhoImagem);
    final StatusPersonagem status = _interpretador.interpretar(fragmentos);
    if (status.valores.isEmpty) throw const PainelStatusNaoReconhecido();
    return status;
  }

  Future<void> _gravar(List<PerfilPersonagem> perfis) {
    return _perfilLocalProvider.salvarPerfis([for (final PerfilPersonagem perfil in perfis) perfil.toJson()]);
  }
}
