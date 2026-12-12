//coverage:ignore-start

abstract class AppException implements Exception {
  const AppException({required this.mensagem});

  final String mensagem;

  @override
  String toString() => '$runtimeType: $mensagem';
}

class ConteudoArquivoNaoEncontrado extends AppException {
  const ConteudoArquivoNaoEncontrado({
    required this.arquivo,
    String mensagem = 'Arquivo de conteúdo não encontrado.',
  }) : super(mensagem: mensagem);

  final String arquivo;

  @override
  String toString() => '$runtimeType: $mensagem ($arquivo)';
}

class ConteudoFormatoInvalido extends AppException {
  const ConteudoFormatoInvalido({
    required this.arquivo,
    required this.detalhe,
    String mensagem = 'Arquivo de conteúdo com formato inválido.',
  }) : super(mensagem: mensagem);

  final String arquivo;
  final String detalhe;

  @override
  String toString() => '$runtimeType: $mensagem ($arquivo: $detalhe)';
}

class ImagemFalhaNaPlataforma extends AppException {
  const ImagemFalhaNaPlataforma({
    required this.codigo,
    String mensagem = 'Não foi possível abrir a imagem.',
  }) : super(mensagem: mensagem);

  final String codigo;

  @override
  String toString() => '$runtimeType: $mensagem ($codigo)';
}

class LeituraImagemFalhou extends AppException {
  const LeituraImagemFalhou({
    required this.codigo,
    String mensagem = 'Não foi possível ler o texto da imagem.',
  }) : super(mensagem: mensagem);

  final String codigo;

  @override
  String toString() => '$runtimeType: $mensagem ($codigo)';
}

class PainelStatusNaoReconhecido extends AppException {
  const PainelStatusNaoReconhecido({
    String mensagem = 'Nenhum status reconhecido na imagem.',
  }) : super(mensagem: mensagem);
}

class PerfisSalvosInvalidos extends AppException {
  const PerfisSalvosInvalidos({
    required this.detalhe,
    String mensagem = 'Os perfis salvos estão corrompidos.',
  }) : super(mensagem: mensagem);

  final String detalhe;

  @override
  String toString() => '$runtimeType: $mensagem ($detalhe)';
}
//coverage:ignore-end
