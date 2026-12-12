'use strict';

/**
 * Perfis salvos neste navegador (localStorage), como o PerfilRepository do app.
 * O JSON gravado segue o formato do app (snake_case, status em "valores"); a
 * foto vai junto, reduzida, como data URL.
 * Na memória, um perfil é { id, nick, personagem, classe, foto, status, equipamento },
 * com status { atributo: valor } e equipamento [{ conjuntoId, nomePeca, nivel, extras }].
 */
const ArmazemPerfis = (() => {
  const CHAVE = 'elsword-classico:perfis';

  const numeros = (objeto) =>
    Object.fromEntries(Object.entries(objeto ?? {}).filter(([, valor]) => Number.isInteger(valor)));

  function deJson(j) {
    if (typeof j?.id !== 'string' || typeof j.nick !== 'string') throw new Error('perfil sem id ou nick');
    return {
      id: j.id,
      nick: j.nick,
      personagem: j.personagem ?? '',
      classe: j.classe ?? '',
      foto: j.foto ?? null,
      status: numeros(j.status?.valores),
      equipamento: (j.equipamento ?? []).map((peca) => ({
        conjuntoId: peca.conjunto_id,
        nomePeca: peca.nome_peca,
        nivel: peca.nivel_aprimoramento ?? 0,
        extras: numeros(peca.extras?.valores),
      })),
    };
  }

  const paraJson = (perfil) => ({
    id: perfil.id,
    nick: perfil.nick,
    personagem: perfil.personagem,
    classe: perfil.classe,
    foto: perfil.foto,
    status: { valores: perfil.status },
    equipamento: perfil.equipamento.map((peca) => ({
      conjunto_id: peca.conjuntoId,
      nome_peca: peca.nomePeca,
      nivel_aprimoramento: peca.nivel,
      extras: { valores: peca.extras },
    })),
  });

  /** O localStorage, ou null se o navegador não deixa usar (aba anônima, página embutida). */
  function armazenamento() {
    try {
      return window.localStorage ?? null;
    } catch {
      return null;
    }
  }

  /** Se dá para guardar perfis neste navegador. */
  function disponivel() {
    try {
      const local = armazenamento();
      if (!local) return false;
      local.setItem(`${CHAVE}:teste`, '1');
      local.removeItem(`${CHAVE}:teste`);
      return true;
    } catch {
      return false;
    }
  }

  /**
   * Os perfis na ordem em que foram criados. Lança um erro de nome
   * "PerfisSalvosInvalidos" se o que está salvo não puder ser lido. Sem
   * armazenamento, a lista é vazia.
   */
  function listar() {
    let texto = null;
    try {
      texto = armazenamento()?.getItem(CHAVE) ?? null;
    } catch {
      return [];
    }
    if (!texto) return [];
    try {
      const lista = JSON.parse(texto);
      if (!Array.isArray(lista)) throw new Error('a lista de perfis não é uma lista');
      return lista.map(deJson);
    } catch (erro) {
      const invalidos = new Error(`Perfis salvos inválidos: ${erro.message}`);
      invalidos.name = 'PerfisSalvosInvalidos';
      throw invalidos;
    }
  }

  /** Lança "ArmazenamentoIndisponivel" sem localStorage e "QuotaExceededError" se não couber. */
  function gravar(perfis) {
    const local = armazenamento();
    if (!local) {
      const erro = new Error('O navegador não deixa guardar dados nesta página.');
      erro.name = 'ArmazenamentoIndisponivel';
      throw erro;
    }
    local.setItem(CHAVE, JSON.stringify(perfis.map(paraJson)));
  }

  const buscar = (id) => listar().find((perfil) => perfil.id === id) ?? null;

  /** Perfil com id vazio é novo: ganha um id e vai para o fim da lista. */
  function salvar(perfil) {
    const perfis = listar();
    const salvo = perfil.id ? perfil : { ...perfil, id: `${Date.now().toString(36)}${Math.random().toString(36).slice(2, 6)}` };
    const posicao = perfis.findIndex((p) => p.id === salvo.id);
    if (posicao >= 0) perfis[posicao] = salvo;
    else perfis.push(salvo);
    gravar(perfis);
    return salvo;
  }

  function excluir(id) {
    gravar(listar().filter((perfil) => perfil.id !== id));
  }

  /** Mesmo conteúdo, para saber se algo mudou. */
  const iguais = (a, b) => JSON.stringify(paraJson(a)) === JSON.stringify(paraJson(b));

  return { disponivel, listar, buscar, salvar, excluir, iguais };
})();

/** Classe e personagem juntos ("Blade Master · Raven"). */
const classeEPersonagem = (perfil) => [perfil.classe, perfil.personagem].filter(Boolean).join(' · ');

/** Foto do perfil num círculo dourado; sem foto, a inicial do nick. */
function avatarPerfil({ foto, nick }, tamanho) {
  const texto = (nick ?? '').trim();
  const inicial = texto
    ? h('span.avatar-inicial', { style: { 'font-size': `${tamanho * 0.42}px` } }, [...texto][0].toUpperCase())
    : h('span.avatar-inicial', UI.icone('person', Math.round(tamanho * 0.55)));
  const avatar = h('span.avatar', { style: { width: `${tamanho}px`, height: `${tamanho}px` } });
  if (foto) {
    const imagem = h('img', { src: foto, alt: '', onError: () => imagem.replaceWith(inicial) });
    avatar.append(imagem);
  } else {
    avatar.append(inicial);
  }
  return avatar;
}

/**
 * Abre o seletor de arquivo e devolve a imagem escolhida já reduzida (lado
 * maior de até 256 px, em JPEG), ou null se a pessoa desistiu. No celular, o
 * próprio seletor oferece a câmera.
 */
function escolherFotoPerfil() {
  return new Promise((resolver, rejeitar) => {
    const entrada = h('input', { type: 'file', accept: 'image/*' });
    entrada.addEventListener('change', () => {
      const arquivo = entrada.files?.[0];
      if (!arquivo) return resolver(null);
      const url = URL.createObjectURL(arquivo);
      const imagem = new Image();
      imagem.onload = () => {
        const escala = Math.min(1, 256 / Math.max(imagem.width, imagem.height));
        const tela = h('canvas', { width: Math.round(imagem.width * escala), height: Math.round(imagem.height * escala) });
        tela.getContext('2d').drawImage(imagem, 0, 0, tela.width, tela.height);
        URL.revokeObjectURL(url);
        resolver(tela.toDataURL('image/jpeg', 0.85));
      };
      imagem.onerror = () => {
        URL.revokeObjectURL(url);
        rejeitar(new Error('imagem inválida'));
      };
      imagem.src = url;
    });
    entrada.click();
  });
}

/** Nível de aprimoramento da peça com botões de - e + (SeletorNivelPeca). */
function seletorNivelPeca(nivel, aoAlterar) {
  return h('div.seletor-nivel-peca',
    h('span.descricao', 'Aprimoramento'),
    UI.botaoIcone({ icone: 'remove_circle_outline', titulo: 'Diminuir nível', desabilitado: nivel <= 0, aoClicar: () => aoAlterar(nivel - 1) }),
    h('strong.nivel-peca', `+${nivel}`),
    UI.botaoIcone({
      icone: 'add_circle_outline',
      titulo: 'Aumentar nível',
      desabilitado: nivel >= Regras.NIVEL_MAXIMO_APRIMORAMENTO,
      aoClicar: () => aoAlterar(nivel + 1),
    }));
}

/** Cabeçalho do card de um encaixe: ícone, nome da peça e os botões de trocar e tirar. */
function linhaEncaixe({ encaixe, tipo, peca, textoVazio, opcoes, aoEscolher, aoTirar }) {
  return h('div.linha-encaixe',
    UI.iconePeca(tipo, 32),
    h('div.linha-encaixe-textos',
      h('span.rotulo-mini', encaixe),
      h('span.linha-encaixe-nome', { class: peca ? '' : 'vazio' }, peca ? peca.peca.nome : textoVazio),
      peca ? h('span.descricao', peca.conjunto.nome) : null),
    UI.botaoIcone({
      icone: peca ? 'swap_horiz' : 'add_circle_outline',
      titulo: peca ? 'Trocar peça' : 'Escolher peça',
      desabilitado: !opcoes.length,
      aoClicar: aoEscolher,
    }),
    peca ? UI.botaoIcone({ icone: 'close', titulo: 'Tirar peça', aoClicar: aoTirar }) : null);
}

/** Lista as peças de um encaixe e devolve a escolhida, ou null (EscolhaPecaPage). */
function escolherPeca({ encaixe, opcoes, selecionada }) {
  return UI.paginaSobreposta({
    titulo: encaixe,
    montarConteudo: (fechar) =>
      h('div.lista-cards',
        opcoes.map((opcao) => {
          const escolhida = selecionada && opcao.conjunto.id === selecionada.conjunto.id && opcao.peca.nome === selecionada.peca.nome;
          const visual = CATEGORIA_VISUAL[opcao.conjunto.categoria];
          return h('button.card.card-peca.opcao-peca', { type: 'button', class: escolhida ? 'selecionada' : '', onClick: () => fechar(opcao) },
            h('span.card-linha-interna',
              UI.iconePeca(opcao.peca.tipoPeca, 48),
              h('span.card-textos',
                h('span.card-titulo', opcao.peca.nome),
                h('span.card-selos', h('span.descricao', opcao.conjunto.nome), UI.selo(visual.rotulo, visual.cor))),
              escolhida ? UI.icone('check_circle', 24, { cor: UI.CORES.dourado }) : null),
            statusPeca(opcao.peca.status));
        })),
  });
}

/** Verde para ganho, vermelho para perda, neutro para zero. */
const corDiferenca = (diferenca) =>
  diferenca > 0 ? UI.CORES.ganho : diferenca < 0 ? UI.CORES.bossFinal : UI.CORES.textoSecundario;

/** Tela de erro com "Tentar novamente" (ErroPerfil). */
const erroPerfil = (titulo, pai, mensagem) => ({
  titulo,
  elemento: UI.pagina(
    UI.barraTopo({ titulo, pai }),
    UI.conteudo(UI.estadoVazio({
      icone: 'error_outline',
      cor: UI.CORES.bossFinal,
      texto: mensagem,
      acao: UI.botao({ texto: 'Tentar novamente', icone: 'refresh', aoClicar: () => Rotas.substituir(location.hash.slice(1)) }),
    }))),
});

const MENSAGEM_PERFIS_INVALIDOS = 'Os perfis salvos neste navegador estão corrompidos e não puderam ser lidos.';

const MENSAGEM_SEM_ARMAZENAMENTO = 'Este navegador não deixa guardar perfis nesta página (por exemplo, numa aba anônima). '
  + 'Dá para montar um perfil, mas ele não fica salvo.';
