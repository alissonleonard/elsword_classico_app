import 'package:elsword_classico_app/features/perfil_personagem/utilities/catalogo_pecas.dart';
import 'package:elsword_classico_app/models/conjunto.dart';
import 'package:elsword_classico_app/models/perfil_personagem.dart';
import 'package:elsword_classico_app/models/personagem.dart';
import 'package:equatable/equatable.dart';

enum EdicaoPerfilStatus {
  carregando,

  pronto,
  dadosAlterados,
  fotoAlterada,
  lendoPrint,

  printLido,
  valorAlterado,
  equipamentoAlterado,

  falha,
  salvando,
  salvo,
}

extension EdicaoPerfilStatusX on EdicaoPerfilStatus {
  bool get isCarregando => this == EdicaoPerfilStatus.carregando;
  bool get isPronto => this == EdicaoPerfilStatus.pronto;
  bool get isDadosAlterados => this == EdicaoPerfilStatus.dadosAlterados;
  bool get isFotoAlterada => this == EdicaoPerfilStatus.fotoAlterada;
  bool get isLendoPrint => this == EdicaoPerfilStatus.lendoPrint;
  bool get isPrintLido => this == EdicaoPerfilStatus.printLido;
  bool get isValorAlterado => this == EdicaoPerfilStatus.valorAlterado;
  bool get isEquipamentoAlterado => this == EdicaoPerfilStatus.equipamentoAlterado;
  bool get isFalha => this == EdicaoPerfilStatus.falha;
  bool get isSalvando => this == EdicaoPerfilStatus.salvando;
  bool get isSalvo => this == EdicaoPerfilStatus.salvo;
}

class EdicaoPerfilState extends Equatable {
  const EdicaoPerfilState({
    this.status = EdicaoPerfilStatus.carregando,
    this.perfilOriginal,
    this.nick = '',
    this.personagem = '',
    this.classe = '',
    this.caminhoFoto,
    this.valores = const StatusPersonagem(),
    this.equipamento = const {},
    this.catalogo,
    this.erroCatalogo,
    this.personagens = const [],
    this.erroPersonagens,
    this.leituras = 0,
    this.mensagem,
    this.perfilSalvo,
  });

  factory EdicaoPerfilState.de(PerfilPersonagem? perfil) {
    return EdicaoPerfilState(
      perfilOriginal: perfil,
      nick: perfil?.nick ?? '',
      personagem: perfil?.personagem ?? '',
      classe: perfil?.classe ?? '',
      caminhoFoto: perfil?.caminhoFoto,
      valores: perfil?.status ?? const StatusPersonagem(),
    );
  }

  final EdicaoPerfilStatus status;

  final PerfilPersonagem? perfilOriginal;
  final String nick;

  final String personagem;

  final String classe;
  final String? caminhoFoto;

  final StatusPersonagem valores;

  final Map<String, PecaEquipada> equipamento;
  final CatalogoPecas? catalogo;

  final String? erroCatalogo;

  final List<Personagem> personagens;

  final String? erroPersonagens;

  final int leituras;
  final String? mensagem;
  final PerfilPersonagem? perfilSalvo;

  bool get editando => perfilOriginal != null;

  List<AtributoPersonagem> get atributosFaltando => valores.atributosFaltando;

  bool get podeSalvar =>
      nick.trim().isNotEmpty && personagem.isNotEmpty && classe.isNotEmpty && atributosFaltando.isEmpty;

  Personagem? get personagemEscolhido {
    for (final Personagem opcao in personagens) {
      if (opcao.nome == personagem) return opcao;
    }
    return null;
  }

  List<ClassePersonagem> get classesDisponiveis => personagemEscolhido?.classes ?? const [];

  ClassePersonagem? get classeEscolhida => personagemEscolhido?.classeChamada(classe);

  bool get alterado {
    final PerfilPersonagem? original = perfilOriginal;
    if (original == null) {
      return nick.trim().isNotEmpty ||
          personagem.isNotEmpty ||
          classe.isNotEmpty ||
          caminhoFoto != null ||
          valores.valores.isNotEmpty ||
          equipamento.isNotEmpty;
    }
    return nick != original.nick ||
        personagem != original.personagem ||
        classe != original.classe ||
        caminhoFoto != original.caminhoFoto ||
        valores != original.status ||
        _equipamentoAlterado(original);
  }

  bool _equipamentoAlterado(PerfilPersonagem original) {
    final CatalogoPecas? catalogo = this.catalogo;
    if (catalogo == null) return false;
    final Map<String, PecaEquipada> inicial = catalogo.porEncaixe(original.equipamento);
    return inicial.length != equipamento.length ||
        inicial.entries.any((entrada) => equipamento[entrada.key] != entrada.value);
  }

  List<String> get encaixes => catalogo?.encaixes ?? const [];

  TipoPeca tipoDoEncaixe(String encaixe) => catalogo?.tipoDoEncaixe(encaixe) ?? TipoPeca.outro;

  PecaCatalogo? pecaNoEncaixe(String encaixe) {
    final PecaEquipada? equipada = equipamento[encaixe];
    return equipada == null ? null : catalogo?.buscar(equipada);
  }

  EdicaoPerfilState copyWith({
    EdicaoPerfilStatus? status,
    String? nick,
    String? personagem,
    String? classe,
    String? Function()? caminhoFoto,
    StatusPersonagem? valores,
    Map<String, PecaEquipada>? equipamento,
    CatalogoPecas? catalogo,
    String? erroCatalogo,
    List<Personagem>? personagens,
    String? erroPersonagens,
    int? leituras,
    String? Function()? mensagem,
    PerfilPersonagem? perfilSalvo,
  }) {
    return EdicaoPerfilState(
      status: status ?? this.status,
      perfilOriginal: perfilOriginal,
      nick: nick ?? this.nick,
      personagem: personagem ?? this.personagem,
      classe: classe ?? this.classe,
      caminhoFoto: caminhoFoto != null ? caminhoFoto() : this.caminhoFoto,
      valores: valores ?? this.valores,
      equipamento: equipamento ?? this.equipamento,
      catalogo: catalogo ?? this.catalogo,
      erroCatalogo: erroCatalogo ?? this.erroCatalogo,
      personagens: personagens ?? this.personagens,
      erroPersonagens: erroPersonagens ?? this.erroPersonagens,
      leituras: leituras ?? this.leituras,
      mensagem: mensagem != null ? mensagem() : this.mensagem,
      perfilSalvo: perfilSalvo ?? this.perfilSalvo,
    );
  }

  @override
  List<Object?> get props => [
        status,
        perfilOriginal,
        nick,
        personagem,
        classe,
        caminhoFoto,
        valores,
        equipamento,
        catalogo,
        erroCatalogo,
        personagens,
        erroPersonagens,
        leituras,
        mensagem,
        perfilSalvo,
      ];
}
