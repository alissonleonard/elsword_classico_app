'use strict';

Telas.perfis = () => {
  const TITULO = 'Meu Personagem';
  let perfis;
  try {
    perfis = ArmazemPerfis.listar();
  } catch {
    return erroPerfil(TITULO, '/inicio', MENSAGEM_PERFIS_INVALIDOS);
  }

  const novoPerfil = () => Rotas.navegar('/perfil/novo');

  async function abrirMenu(botao, perfil) {
    const acao = await UI.menu(botao, [
      { texto: 'Editar', valor: 'editar' },
      { texto: 'Excluir', valor: 'excluir' },
    ]);
    if (acao === 'editar') Rotas.navegar(`/perfil/${encodeURIComponent(perfil.id)}/editar`);
    if (acao === 'excluir') {
      const confirmou = await UI.dialogo({
        titulo: 'Excluir perfil?',
        texto: `O perfil "${perfil.nick}" será apagado deste navegador.`,
        acoes: [
          { texto: 'Cancelar', valor: false },
          { texto: 'Excluir', valor: true, variante: 'cheio' },
        ],
      });
      if (!confirmou) return;
      try {
        ArmazemPerfis.excluir(perfil.id);
      } catch {
        UI.avisoRapido('Erro inesperado ao excluir o perfil.');
      }
      Rotas.substituir('/perfis');
    }
  }

  const etiqueta = (atributo, valor) =>
    h('span.etiqueta', h('span.etiqueta-rotulo', `${Regras.atributo(atributo).rotulo} `), h('strong', Regras.formatarNumero(valor)));

  const card = (perfil) => {
    const botaoMenu = UI.botaoIcone({ icone: 'more_vert', titulo: 'Opções do perfil', aoClicar: () => abrirMenu(botaoMenu, perfil) });
    return h('div.card.card-perfil',
      h('a.card-perfil-link', { href: `#/perfil/${encodeURIComponent(perfil.id)}` },
        h('span.card-linha-interna',
          avatarPerfil(perfil, 56),
          h('span.card-textos', h('span.card-titulo.uma-linha', perfil.nick), h('span.card-descricao.uma-linha', classeEPersonagem(perfil)))),
        h('span.etiquetas', ['hp', 'ataque_fisico', 'ataque_magico'].map((id) => etiqueta(id, perfil.status[id] ?? 0)))),
      h('span.card-perfil-menu', botaoMenu));
  };

  const listaVazia = h('div.estado-vazio',
    UI.icone('person_search', 48, { cor: UI.CORES.dourado }),
    h('h2.card-titulo', 'Monte o perfil do seu personagem'),
    h('p', 'Copie os números do painel de status do jogo: o guia guarda o perfil neste navegador e deixa você '
      + 'testar outras peças e sets para ver como os status ficariam.'),
    UI.botao({ texto: 'Criar meu primeiro perfil', icone: 'person_add_alt_1', aoClicar: novoPerfil }));

  return {
    titulo: TITULO,
    elemento: UI.pagina(
      UI.barraTopo({ titulo: TITULO }),
      UI.conteudo(
        ArmazemPerfis.disponivel() ? null : [UI.aviso(MENSAGEM_SEM_ARMAZENAMENTO, { icone: 'error_outline', cor: UI.CORES.bossFinal }), h('div.espaco')],
        perfis.length ? h('div.lista-cards.com-botao-flutuante', perfis.map(card)) : listaVazia),
      perfis.length
        ? h('div.area-botao-flutuante', UI.botao({ texto: 'Novo perfil', icone: 'person_add_alt_1', classe: 'flutuante', aoClicar: novoPerfil }))
        : null),
  };
};
