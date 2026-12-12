'use strict';

/** Cada arquivo de js/telas/ registra aqui as telas dele. */
const Telas = {};

const UI = (() => {
  const CORES = {
    fundo: '#0F1020',
    superficie: '#1A1B33',
    dourado: '#E6B450',
    texto: '#FFFFFF',
    textoSecundario: 'rgba(255, 255, 255, 0.7)',
    bossFinal: '#FF6B6B',
    subBoss: '#4DD0C4',
    secreta: '#B388FF',
    henir: '#64B5F6',
    ganho: '#7CD992',
  };

  function adicionarFilhos(elemento, filhos) {
    for (const filho of filhos) {
      if (filho === null || filho === undefined || filho === false) continue;
      if (Array.isArray(filho)) adicionarFilhos(elemento, filho);
      else elemento.append(filho instanceof Node ? filho : String(filho));
    }
  }

  function aplicarPropriedades(elemento, props) {
    for (const [chave, valor] of Object.entries(props)) {
      if (valor === null || valor === undefined || valor === false) continue;
      if (chave === 'class') elemento.classList.add(...String(valor).split(' ').filter(Boolean));
      else if (chave === 'style') {
        for (const [propriedade, valorEstilo] of Object.entries(valor)) {
          if (valorEstilo !== null && valorEstilo !== undefined) elemento.style.setProperty(propriedade, valorEstilo);
        }
      } else if (chave.startsWith('on') && typeof valor === 'function') {
        elemento.addEventListener(chave.slice(2).toLowerCase(), valor);
      } else if (chave === 'value' || chave === 'checked') elemento[chave] = valor;
      else elemento.setAttribute(chave, valor === true ? '' : valor);
    }
  }

  /**
   * Cria um elemento. `seletor` é a tag com classes ("div.card.toque"); `props`
   * é opcional e aceita class, style (propriedades CSS), on<evento> e atributos.
   * Texto vira nó de texto, nunca HTML.
   */
  function h(seletor, props, ...filhos) {
    const [tag, ...classes] = seletor.split('.');
    const elemento = document.createElement(tag || 'div');
    if (classes.length) elemento.classList.add(...classes);
    if (props && typeof props === 'object' && !(props instanceof Node) && !Array.isArray(props)) {
      aplicarPropriedades(elemento, props);
    } else {
      filhos.unshift(props);
    }
    adicionarFilhos(elemento, filhos);
    return elemento;
  }

  const NS_SVG = 'http://www.w3.org/2000/svg';

  /** Como h(), para elementos SVG (atributos sem tratamento especial). */
  function s(tag, atributos = {}, ...filhos) {
    const elemento = document.createElementNS(NS_SVG, tag);
    for (const [chave, valor] of Object.entries(atributos)) {
      if (valor !== null && valor !== undefined) elemento.setAttribute(chave, valor);
    }
    adicionarFilhos(elemento, filhos);
    return elemento;
  }

  /** Lê um SVG do conteúdo gerado (confiável), trocando os ids por ids únicos. */
  let contadorIds = 0;
  function svgDeTexto(texto) {
    const prefixo = `svg${++contadorIds}`;
    const comIdsUnicos = texto
      .replace(/id="([^"]+)"/g, `id="${prefixo}-$1"`)
      .replace(/url\(#([^)]+)\)/g, `url(#${prefixo}-$1)`);
    const svg = new DOMParser().parseFromString(comIdsUnicos, 'image/svg+xml').documentElement;
    return { svg: document.importNode(svg, true), prefixo };
  }

  function rgb(cor) {
    const hex = cor.replace('#', '');
    return [0, 2, 4].map((i) => parseInt(hex.slice(i, i + 2), 16));
  }

  /** A cor #RRGGBB com transparência (Color.withOpacity). */
  const rgba = (cor, alfa) => `rgba(${rgb(cor).join(', ')}, ${alfa})`;

  /** Mistura a cor com outra (Color.lerp). */
  function misturar(cor, outra, quanto) {
    const a = rgb(cor);
    const b = rgb(outra);
    return `rgb(${a.map((valor, i) => Math.round(valor + (b[i] - valor) * quanto)).join(', ')})`;
  }

  /** Ícone do Material Icons (os mesmos do app), na cor do texto em volta. */
  function icone(nome, tamanho = 24, props = {}) {
    const svg = s('svg', {
      class: `icone ${props.class ?? ''}`.trim(),
      viewBox: '0 0 24 24',
      width: tamanho,
      height: tamanho,
      fill: 'currentColor',
      'aria-hidden': 'true',
      focusable: 'false',
      style: props.cor ? `color: ${props.cor}` : null,
    });
    svg.append(s('path', { d: ICONES[nome] }));
    return svg;
  }

  const ARQUIVO_PECA = {
    parteDeCima: 'camisa',
    parteDeBaixo: 'calca',
    luvas: 'luvas',
    sapatos: 'bota',
    acessorio: 'colar',
    arma: 'espada',
    outro: 'escudo',
  };

  /** Desenho do tipo de peça num círculo dourado (IconePeca). */
  function iconePeca(tipo, tamanho) {
    const texto = DADOS.svgPecas[ARQUIVO_PECA[tipo]].replace(/fill="#FFFFFF"/gi, 'fill="currentColor"');
    const { svg } = svgDeTexto(texto);
    svg.setAttribute('aria-hidden', 'true');
    return h('span.icone-peca', { style: { width: `${tamanho}px`, height: `${tamanho}px`, padding: `${tamanho * 0.22}px` } }, svg);
  }

  /**
   * Emblema do app. Com `reflexo`, devolve também uma função que passa uma
   * faixa de luz na diagonal só por cima do desenho (posição de 0 a 1), como o
   * ShaderMask da vinheta.
   */
  function emblema(tamanho, { reflexo = false } = {}) {
    const { svg, prefixo } = svgDeTexto(DADOS.svgEmblema);
    svg.setAttribute('width', tamanho);
    svg.setAttribute('height', tamanho);
    svg.setAttribute('role', 'img');
    svg.setAttribute('aria-label', 'Emblema do Elsword Clássico');
    if (!reflexo) return { elemento: svg, definirReflexo: () => {} };

    const defs = svg.querySelector('defs');
    const corpo = s('g', { id: `${prefixo}-corpo` });
    for (const filho of [...svg.childNodes]) if (filho !== defs) corpo.append(filho);
    const paradas = [0, 0, 0].map((_, i) =>
      s('stop', { offset: 0, 'stop-color': '#FFFFFF', 'stop-opacity': i === 1 ? 0.7 : 0 }),
    );
    defs.append(
      s('mask', { id: `${prefixo}-mascara`, style: 'mask-type: alpha', maskUnits: 'userSpaceOnUse', x: 0, y: 0, width: 512, height: 512 },
        s('use', { href: `#${prefixo}-corpo` })),
      s('linearGradient', { id: `${prefixo}-reflexo`, x1: 0, y1: 0, x2: 1, y2: 1 }, paradas),
    );
    svg.append(corpo, s('rect', { width: 512, height: 512, fill: `url(#${prefixo}-reflexo)`, mask: `url(#${prefixo}-mascara)` }));

    const limitar = (valor) => Math.min(Math.max(valor, 0), 1);
    return {
      elemento: svg,
      definirReflexo(posicao) {
        const meio = -0.3 + 1.6 * posicao;
        [meio - 0.12, meio, meio + 0.12].forEach((offset, i) => paradas[i].setAttribute('offset', limitar(offset)));
      },
    };
  }

  /** "ELSWORD" em dourado e "CLÁSSICO" embaixo (marca_app.dart). */
  const tituloMarca = (tamanho, espacamento) =>
    h('div.titulo-marca', { style: { 'font-size': `${tamanho}px`, 'letter-spacing': `${espacamento}px`, 'padding-left': `${espacamento}px` } }, 'ELSWORD');

  const subtituloMarca = (tamanho) =>
    h('div.subtitulo-marca', { style: { 'font-size': `${tamanho}px`, 'letter-spacing': `${tamanho * 0.75}px`, 'padding-left': `${tamanho * 0.75}px` } }, 'CLÁSSICO');

  /** Etiqueta curta com borda colorida ("Em breve", "Secreta", "Sub-boss"). */
  const selo = (texto, cor) => h('span.selo', { style: { color: cor, 'border-color': cor } }, texto);

  /** Título dourado com ícone que abre uma seção das telas de detalhe. */
  const tituloSecao = (titulo, nomeIcone) => h('h2.titulo-secao', icone(nomeIcone), h('span', titulo));

  /** Item de lista com o pontinho dourado. */
  const topico = (texto) => h('div.topico', h('span.ponto'), h('span', texto));

  /** Caixa de aviso com ícone (AvisoPerfil). */
  const aviso = (texto, { icone: nomeIcone = 'info_outline', cor = CORES.dourado } = {}) =>
    h('div.aviso', { style: { '--cor': cor, '--cor-fundo': rgba(cor, 0.1), '--cor-borda': rgba(cor, 0.5) } },
      icone(nomeIcone, 20, { cor }), h('div', texto));

  /** Ícone e texto no meio da tela, para lista vazia ou erro. */
  const estadoVazio = ({ icone: nomeIcone, texto, cor = CORES.textoSecundario, acao = null }) =>
    h('div.estado-vazio', icone(nomeIcone, 48, { cor }), h('p', texto), acao);

  /** Botão com texto. `variante`: cheio (padrão), contorno ou texto. */
  function botao({ texto, icone: nomeIcone, variante = 'cheio', aoClicar, desabilitado = false, classe = '' }) {
    return h(`button.botao.botao-${variante}${classe ? `.${classe}` : ''}`,
      { type: 'button', disabled: desabilitado, onClick: aoClicar },
      nomeIcone ? icone(nomeIcone, 18) : null, h('span', texto));
  }

  /** Botão redondo só com ícone. `tonal` dá o fundo dourado fraco do filledTonal. */
  function botaoIcone({ icone: nomeIcone, titulo, aoClicar, desabilitado = false, tonal = false, tamanhoIcone = 24 }) {
    return h(`button.botao-icone${tonal ? '.tonal' : ''}`,
      { type: 'button', title: titulo, 'aria-label': titulo, disabled: desabilitado, onClick: aoClicar },
      icone(nomeIcone, tamanhoIcone));
  }

  /**
   * Barra do topo (AppBar): seta de voltar para a tela anterior (ou para
   * `pai`, se a página foi aberta direto), título e ações à direita.
   */
  function barraTopo({ titulo, pai = '/inicio', acoes = [], abaixo = null }) {
    return h('header.barra-topo',
      h('div.barra-topo-linha',
        botaoIcone({ icone: 'arrow_back', titulo: 'Voltar', aoClicar: () => Rotas.voltar(pai) }),
        h('div.barra-topo-titulo', typeof titulo === 'string' ? h('h1', titulo) : titulo),
        acoes),
      abaixo);
  }

  /** Conteúdo da página, centralizado e com a largura máxima. */
  const conteudo = (...filhos) => h('main.conteudo', filhos);

  /** Página inteira: barra do topo e o resto. */
  const pagina = (...filhos) => h('div.pagina', filhos);

  const abertas = [];

  window.addEventListener('popstate', () => {
    const topo = abertas.pop();
    if (!topo) return;
    topo.elemento.classList.add('saindo');
    setTimeout(() => topo.elemento.remove(), 180);
    if (!abertas.length) document.body.classList.remove('travado');
    topo.focoAnterior?.focus?.({ preventScroll: true });
    topo.resolver(topo.resultado ?? null);
  });

  window.addEventListener('keydown', (evento) => {
    if (evento.key === 'Escape' && abertas.length) history.back();
  });

  /**
   * Mostra `elemento` por cima da página. A promessa resolve com o valor
   * passado para `fechar`, ou null se a pessoa fechou de outro jeito.
   */
  function abrirSobreposicao(montar) {
    let item;
    const fechar = (resultado = null) => {
      if (abertas[abertas.length - 1] !== item) return;
      item.resultado = resultado;
      history.back();
    };
    const promessa = new Promise((resolver) => {
      item = { resolver, resultado: null, focoAnterior: document.activeElement };
    });
    item.elemento = montar(fechar);
    abertas.push(item);
    history.pushState({ sobreposicao: abertas.length }, '');
    document.body.classList.add('travado');
    document.body.append(item.elemento);
    requestAnimationFrame(() => {
      const focavel = item.elemento.querySelector('[autofocus], button, a, input, select, textarea');
      focavel?.focus({ preventScroll: true });
    });
    return promessa;
  }

  /** Folha que sobe de baixo (showModalBottomSheet). */
  function folha(montarConteudo) {
    return abrirSobreposicao((fechar) =>
      h('div.sobreposicao.fundo-escuro', { onClick: (evento) => evento.target === evento.currentTarget && fechar() },
        h('div.folha', { role: 'dialog', 'aria-modal': 'true' }, h('div.folha-alca'), montarConteudo(fechar))));
  }

  /** Diálogo de confirmação. Resolve com o `valor` da ação escolhida. */
  function dialogo({ titulo, texto, acoes }) {
    return abrirSobreposicao((fechar) =>
      h('div.sobreposicao.fundo-escuro.centro', { onClick: (evento) => evento.target === evento.currentTarget && fechar() },
        h('div.dialogo', { role: 'alertdialog', 'aria-modal': 'true' },
          h('h2', titulo),
          h('p', texto),
          h('div.dialogo-acoes',
            acoes.map((acao) => botao({ texto: acao.texto, variante: acao.variante ?? 'texto', aoClicar: () => fechar(acao.valor) }))))));
  }

  /** Página inteira por cima da atual, com a própria barra do topo. */
  function paginaSobreposta({ titulo, montarConteudo }) {
    return abrirSobreposicao((fechar) =>
      h('div.sobreposicao.pagina-sobreposta', { role: 'dialog', 'aria-modal': 'true' },
        h('header.barra-topo',
          h('div.barra-topo-linha',
            botaoIcone({ icone: 'arrow_back', titulo: 'Voltar', aoClicar: () => fechar() }),
            h('div.barra-topo-titulo', h('h1', titulo)))),
        h('main.conteudo', montarConteudo(fechar))));
  }

  /** Menu pequeno ao lado de `ancora` (PopupMenuButton). Resolve com o `valor` escolhido. */
  function menu(ancora, itens) {
    const caixa = ancora.getBoundingClientRect();
    return abrirSobreposicao((fechar) =>
      h('div.sobreposicao', { onClick: (evento) => evento.target === evento.currentTarget && fechar() },
        h('div.menu', {
          role: 'menu',
          style: { top: `${caixa.bottom + 4}px`, right: `${Math.max(document.documentElement.clientWidth - caixa.right, 8)}px` },
        }, itens.map((item) =>
          h('button.menu-item', { type: 'button', role: 'menuitem', onClick: () => fechar(item.valor) }, item.texto)))));
  }

  /** Aviso rápido no rodapé (SnackBar). */
  let avisoAtual = null;
  function avisoRapido(texto) {
    avisoAtual?.remove();
    const elemento = h('div.aviso-rapido', { role: 'status' }, texto);
    document.body.append(elemento);
    avisoAtual = elemento;
    setTimeout(() => {
      elemento.classList.add('saindo');
      setTimeout(() => elemento.remove(), 250);
    }, 4000);
  }

  return {
    CORES,
    h,
    s,
    rgba,
    misturar,
    icone,
    iconePeca,
    emblema,
    tituloMarca,
    subtituloMarca,
    selo,
    tituloSecao,
    topico,
    aviso,
    estadoVazio,
    botao,
    botaoIcone,
    barraTopo,
    conteudo,
    pagina,
    folha,
    dialogo,
    paginaSobreposta,
    menu,
    avisoRapido,
  };
})();

/** Curvas do Flutter (Curves.*), para as animações andarem igual às do app (guia e vinheta). */
const Curvas = (() => {
  function cubica(x1, y1, x2, y2) {
    const ponto = (a, b, t) => 3 * a * (1 - t) * (1 - t) * t + 3 * b * (1 - t) * t * t + t * t * t;
    return (t) => {
      if (t <= 0) return 0;
      if (t >= 1) return 1;
      let inicio = 0;
      let fim = 1;
      for (let i = 0; i < 30; i++) {
        const meio = (inicio + fim) / 2;
        if (ponto(x1, x2, meio) < t) inicio = meio;
        else fim = meio;
      }
      return ponto(y1, y2, (inicio + fim) / 2);
    };
  }
  return {
    linear: (t) => t,
    easeOut: cubica(0, 0, 0.58, 1),
    easeInOut: cubica(0.42, 0, 0.58, 1),
    easeOutCubic: cubica(0.215, 0.61, 0.355, 1),
    easeOutBack: cubica(0.175, 0.885, 0.32, 1.275),
    easeInOutCubic: cubica(0.645, 0.045, 0.355, 1),
  };
})();

/** Atalho para UI.h, usado em todas as telas. */
const h = UI.h;
