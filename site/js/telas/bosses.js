'use strict';

/** Ícone redondo do boss: chama vermelha para boss final, raio para sub-boss. */
function iconeBoss(subBoss, tamanho) {
  const cor = subBoss ? UI.CORES.subBoss : UI.CORES.bossFinal;
  return h('span.icone-redondo', {
    style: { width: `${tamanho}px`, height: `${tamanho}px`, color: cor, background: UI.rgba(cor, 0.15), 'border-color': UI.rgba(cor, 0.6) },
  }, UI.icone(subBoss ? 'flash_on' : 'local_fire_department', Math.round(tamanho * 0.55)));
}

const seloBoss = (boss) =>
  boss.subBoss ? UI.selo('Sub-boss', UI.CORES.subBoss) : UI.selo('Boss final', UI.CORES.bossFinal);

Telas.bosses = (regiaoEscolhida) => {
  const regioes = Regras.agruparBosses(Regras.bosses);
  if (!regioes.length) {
    return {
      titulo: 'Bosses',
      elemento: UI.pagina(UI.barraTopo({ titulo: 'Bosses' }),
        UI.conteudo(UI.estadoVazio({ icone: 'search_off', texto: 'Nenhum boss cadastrado ainda.' }))),
    };
  }

  let indice = Math.max(0, regioes.findIndex((regiao) => regiao.nome === regiaoEscolhida));

  const cardBoss = (boss) =>
    h('a.card.card-linha', { href: `#/boss/${encodeURIComponent(boss.id)}` },
      iconeBoss(boss.subBoss, 48),
      h('span.card-textos',
        h('span.card-titulo', boss.nome),
        h('span.card-selos', seloBoss(boss)),
        boss.descricao ? h('span.card-descricao.duas-linhas', boss.descricao) : null),
      UI.icone('chevron_right', 24, { class: 'seta' }));

  const listaRegiao = (regiao) =>
    regiao.dungeons.map((dungeon) => [
      h('h3.cabecalho-dungeon', { style: { color: dungeon.secreta ? UI.CORES.secreta : UI.CORES.dourado } },
        h('span', dungeon.nome),
        dungeon.secreta ? UI.selo('Secreta', UI.CORES.secreta) : null),
      h('div.lista-cards', dungeon.bosses.map(cardBoss)),
    ]);

  const lista = h('div', { role: 'tabpanel' });
  const abas = regioes.map((regiao, i) =>
    h('button.aba', { type: 'button', role: 'tab', onClick: () => escolher(i) }, `${regiao.nome} (${regiao.totalBosses})`));

  function escolher(novo) {
    indice = novo;
    Rotas.marcarEndereco(`/bosses/${encodeURIComponent(regioes[indice].nome)}`);
    atualizar();
    window.scrollTo(0, 0);
  }

  function atualizar() {
    abas.forEach((aba, i) => {
      aba.classList.toggle('ativa', i === indice);
      aba.setAttribute('aria-selected', String(i === indice));
    });
    lista.replaceChildren(...listaRegiao(regioes[indice]).flat());
  }
  atualizar();

  return {
    titulo: 'Bosses',
    elemento: UI.pagina(
      UI.barraTopo({ titulo: 'Bosses', abaixo: h('nav.abas', { role: 'tablist', 'aria-label': 'Regiões' }, abas) }),
      UI.conteudo(lista)),
    aoMontar: () => abas[indice].scrollIntoView({ block: 'nearest', inline: 'center' }),
  };
};

Telas.boss = (id) => {
  const boss = Regras.bosses.find((b) => b.id === id);
  if (!boss) {
    return {
      titulo: 'Bosses',
      elemento: UI.pagina(UI.barraTopo({ titulo: 'Bosses', pai: '/bosses' }),
        UI.conteudo(UI.estadoVazio({ icone: 'search_off', texto: 'Esse boss não está no guia.' }))),
    };
  }

  const cores = boss.subBoss ? ['#12706B', '#093B38'] : ['#8E1B2E', '#4A0D18'];
  const secao = (titulo, icone, itens) =>
    itens.length ? [UI.tituloSecao(titulo, icone), itens.map(UI.topico)] : null;

  return {
    titulo: boss.nome,
    elemento: UI.pagina(
      UI.barraTopo({ titulo: boss.nome, pai: `/bosses/${encodeURIComponent(boss.regiao)}` }),
      UI.conteudo(
        h('section.card.cabecalho-detalhe', { style: { background: `linear-gradient(to bottom right, ${cores[0]}, ${cores[1]})` } },
          iconeBoss(boss.subBoss, 72),
          h('h2.detalhe-nome', boss.nome),
          h('p.detalhe-info', `${boss.regiao} · ${boss.dungeon}`),
          h('div.detalhe-selos', seloBoss(boss), boss.secreta ? UI.selo('Dungeon secreta', UI.CORES.secreta) : null)),
        boss.descricao ? [UI.tituloSecao('Sobre', 'info_outline'), h('p.paragrafo', boss.descricao)] : null,
        secao('Mecânicas', 'bolt', boss.mecanicas),
        secao('Dicas', 'lightbulb_outline', boss.dicas),
        secao('Drops', 'inventory_2_outlined', boss.drops),
        !boss.mecanicas.length && !boss.dicas.length
          ? h('div.aviso-neutro', UI.icone('hourglass_empty'), h('span', 'Ainda não temos as mecânicas e dicas deste boss.'))
          : null)),
  };
};
