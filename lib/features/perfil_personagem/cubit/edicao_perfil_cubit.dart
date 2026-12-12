import 'package:bloc/bloc.dart';
import 'package:elsword_classico_app/app_exceptions.dart';
import 'package:elsword_classico_app/data/repository/conjunto_repository.dart';
import 'package:elsword_classico_app/data/repository/perfil_repository.dart';
import 'package:elsword_classico_app/data/repository/personagem_repository.dart';
import 'package:elsword_classico_app/features/aprimoramento/utilities/calculadora_aprimoramento.dart';
import 'package:elsword_classico_app/features/perfil_personagem/cubit/edicao_perfil_state.dart';
import 'package:elsword_classico_app/features/perfil_personagem/utilities/catalogo_pecas.dart';
import 'package:elsword_classico_app/models/origem_imagem.dart';
import 'package:elsword_classico_app/models/perfil_personagem.dart';
import 'package:elsword_classico_app/models/personagem.dart';

class EdicaoPerfilCubit extends Cubit<EdicaoPerfilState> {
  EdicaoPerfilCubit({
    required PerfilRepository perfilRepository,
    required ConjuntoRepository conjuntoRepository,
    required PersonagemRepository personagemRepository,
    PerfilPersonagem? perfil,
  })  : _perfilRepository = perfilRepository,
        _conjuntoRepository = conjuntoRepository,
        _personagemRepository = personagemRepository,
        super(EdicaoPerfilState.de(perfil));

  final PerfilRepository _perfilRepository;
  final ConjuntoRepository _conjuntoRepository;
  final PersonagemRepository _personagemRepository;

  Future<void> carregarCatalogo() async {
    final (CatalogoPecas?, String?) sets = await _buscarSets();
    final (List<Personagem>?, String?) personagens = await _buscarPersonagens();
    final CatalogoPecas? catalogo = sets.$1;
    emit(state.copyWith(
      status: EdicaoPerfilStatus.pronto,
      catalogo: catalogo,
      erroCatalogo: sets.$2,
      equipamento: catalogo?.porEncaixe(state.perfilOriginal?.equipamento ?? const []),
      personagens: personagens.$1,
      erroPersonagens: personagens.$2,
    ));
  }

  Future<(CatalogoPecas?, String?)> _buscarSets() async {
    try {
      return (CatalogoPecas(await _conjuntoRepository.buscarConjuntos()), null);
    } catch (_) {
      return (null, 'Não foi possível carregar os sets, então as peças não podem ser escolhidas agora.');
    }
  }

  Future<(List<Personagem>?, String?)> _buscarPersonagens() async {
    try {
      return (await _personagemRepository.buscarPersonagens(), null);
    } catch (_) {
      return (null, 'Não foi possível carregar a lista de personagens, então a classe não pode ser trocada agora.');
    }
  }

  void alterarNick(String nick) => emit(state.copyWith(status: EdicaoPerfilStatus.dadosAlterados, nick: nick));

  void escolherPersonagem(String nome) {
    if (nome == state.personagem) return;
    final bool classeServe = state.personagens.any((p) => p.nome == nome && p.classeChamada(state.classe) != null);
    emit(state.copyWith(
      status: EdicaoPerfilStatus.dadosAlterados,
      personagem: nome,
      classe: classeServe ? state.classe : '',
    ));
  }

  void escolherClasse(String classe) {
    emit(state.copyWith(status: EdicaoPerfilStatus.dadosAlterados, classe: classe));
  }

  Future<void> escolherFoto(OrigemImagem origem) async {
    try {
      final String? caminho = await _perfilRepository.escolherFotoPerfil(origem);
      if (caminho == null) return;
      emit(state.copyWith(status: EdicaoPerfilStatus.fotoAlterada, caminhoFoto: () => caminho));
    } on ImagemFalhaNaPlataforma {
      _falhar(_mensagemFalhaImagem(origem));
    } catch (_) {
      _falhar('Erro inesperado ao escolher a foto.');
    }
  }

  void removerFoto() => emit(state.copyWith(status: EdicaoPerfilStatus.fotoAlterada, caminhoFoto: () => null));

  Future<void> lerPrint(OrigemImagem origem) async {
    final String? caminho;
    try {
      caminho = await _perfilRepository.escolherPrintStatus(origem);
    } on ImagemFalhaNaPlataforma {
      _falhar(_mensagemFalhaImagem(origem));
      return;
    } catch (_) {
      _falhar('Erro inesperado ao escolher o print.');
      return;
    }
    if (caminho == null) return;

    emit(state.copyWith(status: EdicaoPerfilStatus.lendoPrint));
    try {
      final StatusPersonagem lidos = await _perfilRepository.lerStatus(caminho);
      final int total = AtributoPersonagem.values.length;
      final int faltando = lidos.atributosFaltando.length;
      emit(state.copyWith(
        status: EdicaoPerfilStatus.printLido,
        valores: lidos,
        leituras: state.leituras + 1,
        mensagem: () => faltando == 0
            ? 'Os $total status foram lidos. Confira os valores antes de salvar.'
            : '${total - faltando} de $total status lidos. Preencha os que ficaram em branco.',
      ));
    } on PainelStatusNaoReconhecido {
      _falhar('Não encontrei o painel de status nessa imagem. Use um print da aba "Dungeon Stat.".');
    } on LeituraImagemFalhou {
      _falhar('Não foi possível ler a imagem. Tente outro print.');
    } catch (_) {
      _falhar('Erro inesperado ao ler o print.');
    }
  }

  void alterarValor(AtributoPersonagem atributo, String texto) {
    final int? valor = int.tryParse(texto.trim());
    final Map<AtributoPersonagem, int> valores = {...state.valores.valores};
    if (valor == null) {
      valores.remove(atributo);
    } else {
      valores[atributo] = valor;
    }
    emit(state.copyWith(status: EdicaoPerfilStatus.valorAlterado, valores: StatusPersonagem(valores: valores)));
  }

  void definirPeca(String encaixe, PecaCatalogo? peca) {
    final Map<String, PecaEquipada> equipamento = {...state.equipamento};
    final PecaEquipada? anterior = equipamento[encaixe];
    if (peca == null) {
      equipamento.remove(encaixe);
    } else if (anterior == null || !peca.corresponde(anterior)) {
      equipamento[encaixe] = peca.equipar(nivelAprimoramento: anterior?.nivelAprimoramento ?? 0);
    }
    _emitirEquipamento(equipamento);
  }

  void alterarNivelPeca(String encaixe, int nivel) {
    final PecaEquipada? peca = state.equipamento[encaixe];
    if (peca == null || nivel < 0 || nivel > CalculadoraAprimoramento.nivelMaximo) return;
    _trocarPeca(encaixe, peca.copyWith(nivelAprimoramento: nivel));
  }

  void adicionarExtra(String encaixe, AtributoPersonagem atributo) {
    final PecaEquipada? peca = state.equipamento[encaixe];
    if (peca == null || peca.extras.temValor(atributo)) return;
    _trocarPeca(encaixe, peca.copyWith(extras: peca.extras.comValor(atributo, 0)));
  }

  void alterarExtra(String encaixe, AtributoPersonagem atributo, String texto) {
    final PecaEquipada? peca = state.equipamento[encaixe];
    if (peca == null) return;
    _trocarPeca(encaixe, peca.copyWith(extras: peca.extras.comValor(atributo, int.tryParse(texto.trim()) ?? 0)));
  }

  void removerExtra(String encaixe, AtributoPersonagem atributo) {
    final PecaEquipada? peca = state.equipamento[encaixe];
    if (peca == null) return;
    final Map<AtributoPersonagem, int> extras = {...peca.extras.valores}..remove(atributo);
    _trocarPeca(encaixe, peca.copyWith(extras: StatusPersonagem(valores: extras)));
  }

  Future<void> salvar() async {
    if (!state.podeSalvar || state.status.isSalvando) return;
    final CatalogoPecas? catalogo = state.catalogo;
    final PerfilPersonagem perfil = PerfilPersonagem(
      id: state.perfilOriginal?.id ?? '',
      nick: state.nick.trim(),
      personagem: state.personagem,
      classe: state.classe,
      caminhoFoto: state.caminhoFoto,
      status: state.valores,
      equipamento: catalogo == null ? state.perfilOriginal?.equipamento ?? const [] : catalogo.emLista(state.equipamento),
    );

    emit(state.copyWith(status: EdicaoPerfilStatus.salvando));
    try {
      final PerfilPersonagem salvo = await _perfilRepository.salvarPerfil(perfil);
      emit(state.copyWith(status: EdicaoPerfilStatus.salvo, perfilSalvo: salvo));
    } on PerfisSalvosInvalidos {
      _falhar('Os perfis salvos no aparelho estão corrompidos; não foi possível salvar.');
    } catch (_) {
      _falhar('Erro inesperado ao salvar o perfil.');
    }
  }

  void _trocarPeca(String encaixe, PecaEquipada peca) {
    _emitirEquipamento({...state.equipamento, encaixe: peca});
  }

  void _emitirEquipamento(Map<String, PecaEquipada> equipamento) {
    emit(state.copyWith(status: EdicaoPerfilStatus.equipamentoAlterado, equipamento: equipamento));
  }

  void _falhar(String mensagem) {
    emit(state.copyWith(status: EdicaoPerfilStatus.falha, mensagem: () => mensagem));
  }

  static String _mensagemFalhaImagem(OrigemImagem origem) {
    return origem == OrigemImagem.camera ? 'Não foi possível abrir a câmera.' : 'Não foi possível abrir a galeria.';
  }
}
