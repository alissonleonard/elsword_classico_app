import 'package:elsword_classico_app/models/conjunto.dart';

const PecaConjunto armaA = PecaConjunto(
  nome: 'Arma A',
  tipo: 'Arma',
  status: StatusItem(ataqueFisico: 200, ataqueMagico: 200),
);
const PecaConjunto acessorioA = PecaConjunto(
  nome: 'Braçadeira A',
  tipo: ' Acessório (braço) ',
  status: StatusItem(hp: 30),
);
const PecaConjunto cimaA = PecaConjunto(
  nome: 'Cima A',
  tipo: 'Parte de Cima',
  status: StatusItem(ataqueFisico: 100, defesaFisica: 50, hp: 10),
);
const PecaConjunto cimaB = PecaConjunto(nome: 'Cima B', tipo: 'Parte de Cima', status: StatusItem(ataqueFisico: 120));
const PecaConjunto luvasB = PecaConjunto(nome: 'Luvas B', tipo: 'Luvas', status: StatusItem(defesaFisica: 10));

const Conjunto conjuntoA = Conjunto(
  id: 'a',
  nome: 'Set A',
  categoria: CategoriaConjunto.secreta,
  pecas: [armaA, acessorioA, cimaA],
  bonus: [
    BonusConjunto(pecas: 2, efeitos: ['Crítico +384']),
    BonusConjunto(pecas: 3, efeitos: ['+2% de Poder de Ataque Físico']),
  ],
);

const Conjunto conjuntoB = Conjunto(
  id: 'b',
  nome: 'Set B',
  categoria: CategoriaConjunto.henir,
  pecas: [cimaB, luvasB],
  bonus: [
    BonusConjunto(pecas: 2, efeitos: ['+100 pontos de resistência a todos os atributos', 'HP +7710']),
  ],
);

const List<Conjunto> conjuntosDeTeste = [conjuntoA, conjuntoB];
