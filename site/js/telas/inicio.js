'use strict';

Telas.inicio = () => {
  const OPCOES = [
    {
      titulo: 'Bosses',
      descricao: 'Mecânicas, padrões de ataque, drops e dicas de cada boss.',
      icone: 'local_fire_department',
      claro: '#8E1B2E',
      escuro: '#4A0D18',
      rota: '/bosses',
    },
    {
      titulo: 'Itens e Sets',
      descricao: 'Status das peças, bônus de set e simulador de aprimoramento.',
      icone: 'shield',
      claro: '#3B3F9E',
      escuro: '#1E2059',
      rota: '/conjuntos',
    },
    {
      titulo: 'Meu Personagem',
      descricao: 'Guarde os status do seu personagem e teste outras peças e sets.',
      icone: 'person_search',
      claro: '#12706B',
      escuro: '#093B38',
      rota: '/perfis',
    },
    {
      titulo: 'Guias de Up',
      descricao: 'Mapa interativo de onde upar, do nível 1 ao 80.',
      icone: 'trending_up',
      claro: '#2F7A2F',
      escuro: '#173D17',
      rota: '/guia-up',
    },
  ];

  const card = (opcao) => {
    const filhos = [
      h('span.icone-opcao', UI.icone(opcao.icone, 32)),
      h('span.card-textos', h('span.card-titulo', opcao.titulo), h('span.card-descricao', opcao.descricao)),
      opcao.rota ? UI.icone('chevron_right', 24) : UI.selo('Em breve', UI.CORES.dourado),
    ];
    const estilo = { background: `linear-gradient(to bottom right, ${opcao.claro}, ${opcao.escuro})` };
    return opcao.rota
      ? h('a.card.card-linha.card-opcao', { href: `#${opcao.rota}`, style: estilo }, filhos)
      : h('div.card.card-linha.card-opcao', { style: estilo }, filhos);
  };

  return {
    titulo: null,
    elemento: UI.pagina(
      h('main.conteudo.inicio',
        h('header.cabecalho-inicio',
          UI.emblema(104).elemento,
          UI.tituloMarca(32, 6),
          UI.subtituloMarca(14),
          h('p.lema', 'Guia do servidor')),
        h('h2.rotulo-secao', 'O QUE VOCÊ PROCURA?'),
        h('nav.grade-opcoes', { 'aria-label': 'Seções do guia' }, OPCOES.map(card)))),
  };
};
