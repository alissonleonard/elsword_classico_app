'use strict';

const Rotas = (() => {
  const TABELA = [
    [/^\/inicio$/, () => Telas.inicio()],
    [/^\/bosses(?:\/([^/]+))?$/, (regiao) => Telas.bosses(regiao ? decodeURIComponent(regiao) : null)],
    [/^\/boss\/([^/]+)$/, (id) => Telas.boss(decodeURIComponent(id))],
    [/^\/conjuntos$/, () => Telas.conjuntos()],
    [/^\/conjunto\/([^/]+)$/, (id) => Telas.conjunto(decodeURIComponent(id))],
    [/^\/aprimoramento\/([^/]+)\/(\d+)$/, (id, indice) => Telas.aprimoramento(decodeURIComponent(id), Number(indice))],
    [/^\/guia-up$/, () => Telas.guiaUp()],
    [/^\/perfis$/, () => Telas.perfis()],
    [/^\/perfil\/novo$/, () => Telas.edicaoPerfil(null)],
    [/^\/perfil\/([^/]+)\/editar$/, (id) => Telas.edicaoPerfil(decodeURIComponent(id))],
    [/^\/perfil\/([^/]+)$/, (id) => Telas.simulador(decodeURIComponent(id))],
  ];

  const raiz = document.getElementById('app');

  /** Endereços visitados nesta aba, para saber se dá para voltar com o histórico. */
  const pilha = [];
  const rolagens = new Map();
  let telaAtual = null;

  /** Tela que não deixa sair sem confirmar (edição de perfil com alterações). */
  let guarda = null;

  const caminhoAtual = () => location.hash.replace(/^#/, '') || '/inicio';

  function renderizar(caminho, voltando) {
    telaAtual?.aoSair?.();
    guarda = null;

    const rota = TABELA.find(([padrao]) => padrao.test(caminho));
    if (!rota) {
      substituir('/inicio');
      return;
    }
    const tela = rota[1](...caminho.match(rota[0]).slice(1));
    document.title = tela.titulo ? `${tela.titulo} · Elsword Clássico` : 'Elsword Clássico · Guia do servidor';
    raiz.replaceChildren(tela.elemento);
    telaAtual = tela;
    window.scrollTo(0, voltando ? rolagens.get(caminho) ?? 0 : 0);
    tela.aoMontar?.();
  }

  window.addEventListener('hashchange', () => {
    const caminho = caminhoAtual();
    if (guarda?.bloquear()) {
      history.pushState(null, '', `#${pilha[pilha.length - 1]}`);
      guarda.confirmar().then((sair) => {
        if (!sair) return;
        guarda = null;
        history.back();
      });
      return;
    }

    if (pilha.length) rolagens.set(pilha[pilha.length - 1], window.scrollY);
    const voltando = pilha.length > 1 && pilha[pilha.length - 2] === caminho;
    if (voltando) pilha.pop();
    else pilha.push(caminho);
    renderizar(caminho, voltando);
  });

  window.addEventListener('beforeunload', (evento) => {
    if (guarda?.bloquear()) evento.preventDefault();
  });

  /** Abre outra tela, com entrada no histórico. */
  function navegar(caminho) {
    location.hash = caminho;
  }

  /** Troca a tela sem entrada no histórico. */
  function substituir(caminho) {
    history.replaceState(history.state, '', `#${caminho}`);
    pilha[Math.max(pilha.length - 1, 0)] = caminho;
    renderizar(caminho, false);
  }

  /** Só troca o endereço, sem montar a tela de novo (ex.: aba escolhida). */
  function marcarEndereco(caminho) {
    history.replaceState(history.state, '', `#${caminho}`);
    pilha[Math.max(pilha.length - 1, 0)] = caminho;
  }

  /** Volta para a tela anterior; aberta direto pelo endereço, vai para `pai`. */
  async function voltar(pai) {
    if (guarda?.bloquear()) {
      if (!(await guarda.confirmar())) return;
    }
    guarda = null;
    if (pilha.length > 1) history.back();
    else substituir(pai);
  }

  /**
   * `bloquear()` diz se há algo a perder; `confirmar()` pergunta e resolve com
   * true para sair. Vale até a próxima troca de tela.
   */
  function definirGuarda(novaGuarda) {
    guarda = novaGuarda;
  }

  function iniciar() {
    const semCaminho = ['', '#', '#/'].includes(location.hash);
    if (semCaminho) history.replaceState(null, '', '#/inicio');
    pilha.push(caminhoAtual());
    renderizar(caminhoAtual(), false);

    const reduzirMovimento = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
    if (semCaminho && !reduzirMovimento) Telas.abertura();
  }

  return { navegar, substituir, marcarEndereco, voltar, definirGuarda, iniciar };
})();

document.head.append(h('link', {
  rel: 'icon',
  type: 'image/svg+xml',
  href: `data:image/svg+xml,${encodeURIComponent(DADOS.svgEmblema)}`,
}));
Rotas.iniciar();
