'use strict';

Telas.edicaoPerfil = (id) => {
  let original = null;
  if (id) {
    try {
      original = ArmazemPerfis.buscar(id);
    } catch {
      return erroPerfil('Editar perfil', '/perfis', MENSAGEM_PERFIS_INVALIDOS);
    }
    if (!original) {
      return {
        titulo: 'Editar perfil',
        elemento: UI.pagina(UI.barraTopo({ titulo: 'Editar perfil', pai: '/perfis' }),
          UI.conteudo(UI.estadoVazio({ icone: 'search_off', texto: 'Esse perfil não existe mais neste navegador.' }))),
      };
    }
  }

  const titulo = original ? 'Editar perfil' : 'Novo perfil';
  const pai = original ? `/perfil/${encodeURIComponent(original.id)}` : '/perfis';
  const catalogo = Regras.criarCatalogo(Regras.conjuntos);
  const estado = {
    nick: original?.nick ?? '',
    personagem: original?.personagem ?? '',
    classe: original?.classe ?? '',
    foto: original?.foto ?? null,
    valores: { ...(original?.status ?? {}) },
    equipamento: catalogo.porEncaixe(original?.equipamento ?? []),
  };
  let salvo = false;

  const personagemEscolhido = () => Regras.personagens.find((p) => p.nome === estado.personagem) ?? null;
  const classeEscolhida = () => personagemEscolhido()?.classes.find((c) => c.segunda === estado.classe) ?? null;
  const podeSalvar = () =>
    estado.nick.trim() !== '' && estado.personagem !== '' && estado.classe !== '' && Regras.atributosFaltando(estado.valores).length === 0;

  /** Se há algo que se perde ao sair sem salvar (EdicaoPerfilState.alterado). */
  function alterado() {
    const quantidade = (objeto) => Object.keys(objeto).length;
    if (!original) {
      return estado.nick.trim() !== '' || estado.personagem !== '' || estado.classe !== '' || estado.foto !== null
        || quantidade(estado.valores) > 0 || quantidade(estado.equipamento) > 0;
    }
    const valoresMudaram = quantidade(estado.valores) !== quantidade(original.status)
      || Object.entries(estado.valores).some(([chave, valor]) => original.status[chave] !== valor);
    const inicial = catalogo.porEncaixe(original.equipamento);
    const equipamentoMudou = quantidade(inicial) !== quantidade(estado.equipamento)
      || Object.entries(inicial).some(([encaixe, peca]) => !Regras.pecasIguais(estado.equipamento[encaixe], peca));
    return estado.nick !== original.nick || estado.personagem !== original.personagem || estado.classe !== original.classe
      || estado.foto !== original.foto || valoresMudaram || equipamentoMudou;
  }

  /** Só dígitos no campo; devolve o texto limpo. */
  function soDigitos(entrada) {
    const limpo = entrada.value.replace(/\D/g, '');
    if (limpo !== entrada.value) entrada.value = limpo;
    return limpo;
  }

  const campo = ({ rotulo, icone, controle, extra = null }) =>
    h('label.campo', h('span.campo-rotulo', rotulo), h('span.campo-caixa', UI.icone(icone, 24), controle), extra);

  const areaFoto = h('div.foto-editavel');
  function desenharFoto() {
    areaFoto.replaceChildren(...[
      h('button.botao-foto', { type: 'button', title: 'Escolher foto', 'aria-label': 'Escolher foto do perfil', onClick: trocarFoto },
        avatarPerfil({ foto: estado.foto, nick: estado.nick }, 96),
        h('span.selo-camera', UI.icone('photo_camera', 20))),
      estado.foto
        ? UI.botao({
            texto: 'Remover foto',
            icone: 'delete_outline',
            variante: 'texto',
            aoClicar: () => {
              estado.foto = null;
              desenharFoto();
              atualizarBarra();
            },
          })
        : null,
    ].filter(Boolean));
  }

  async function trocarFoto() {
    try {
      const foto = await escolherFotoPerfil();
      if (!foto) return;
      estado.foto = foto;
      desenharFoto();
      atualizarBarra();
    } catch {
      UI.avisoRapido('Não foi possível abrir essa imagem. Tente outra.');
    }
  }

  const contadorNick = h('span.campo-contador', `${estado.nick.length}/30`);
  const campoNick = h('input.campo-entrada', {
    type: 'text',
    maxlength: 30,
    value: estado.nick,
    placeholder: 'O nome do personagem no jogo',
    autocomplete: 'off',
    onInput: (evento) => {
      estado.nick = evento.target.value;
      contadorNick.textContent = `${estado.nick.length}/30`;
      if (!estado.foto) desenharFoto();
      atualizarBarra();
    },
  });

  const selectPersonagem = h('select.campo-entrada', {
    onChange: (evento) => {
      const nome = evento.target.value;
      const serve = Regras.personagens.some((p) => p.nome === nome && p.classes.some((c) => c.segunda === estado.classe));
      estado.personagem = nome;
      if (!serve) estado.classe = '';
      desenharClasse();
      atualizarBarra();
    },
  },
  h('option', { value: '', disabled: true, selected: !personagemEscolhido() }, 'Escolha o personagem'),
  Regras.personagens.map((p) => h('option', { value: p.nome, selected: p.nome === estado.personagem }, p.nome)));

  const areaClasse = h('div');
  function desenharClasse() {
    const personagem = personagemEscolhido();
    const escolhida = classeEscolhida();
    const ajuda = escolhida
      ? `1ª classe: ${escolhida.primeira}`
      : estado.classe ? `Classe salva antes: ${estado.classe}. Escolha de novo na lista.` : null;
    const select = h('select.campo-entrada', {
      disabled: !personagem,
      onChange: (evento) => {
        estado.classe = evento.target.value;
        desenharClasse();
        atualizarBarra();
      },
    },
    h('option', { value: '', disabled: true, selected: !escolhida }, personagem ? 'Escolha a classe' : 'Escolha o personagem primeiro'),
    (personagem?.classes ?? []).map((classe) =>
      h('optgroup', { label: `1ª classe: ${classe.primeira}` },
        h('option', { value: classe.segunda, selected: classe.segunda === escolhida?.segunda }, classe.segunda))));
    areaClasse.replaceChildren(campo({
      rotulo: 'Classe',
      icone: 'shield_moon_outlined',
      controle: select,
      extra: ajuda ? h('span.campo-ajuda', ajuda) : null,
    }));
  }

  /** Ids que o leitor do print lê (a grade do painel; as resistências não). */
  const ATRIBUTOS_DO_PRINT = LeitorPainel.GRADE.flat();
  const areaPrint = h('div.area-print');
  let lendoPrint = false;

  function desenharPrint() {
    areaPrint.replaceChildren(lendoPrint
      ? h('div.lendo-print', { role: 'status' },
          h('div.progresso-linear'),
          h('span', 'Lendo os números do print...'))
      : UI.botao({ texto: 'Escolher print', icone: 'photo_library_outlined', classe: 'largo', aoClicar: escolherPrint }));
  }

  function escolherPrint() {
    const entrada = h('input', { type: 'file', accept: 'image/*' });
    entrada.addEventListener('change', () => {
      const arquivo = entrada.files?.[0];
      if (arquivo) lerPrint(arquivo);
    });
    entrada.click();
  }

  /**
   * Troca os números da grade pelos lidos (EdicaoPerfilCubit.lerPrint). O que
   * não for reconhecido fica em branco, para o jogador preencher.
   */
  async function lerPrint(arquivo) {
    lendoPrint = true;
    desenharPrint();
    await new Promise((resolver) => {
      requestAnimationFrame(() => setTimeout(resolver, 0));
      setTimeout(resolver, 100);
    });
    try {
      const lidos = await LeitorPainel.lerPrint(arquivo);
      const mantidos = Object.fromEntries(Object.entries(estado.valores).filter(([id]) => !ATRIBUTOS_DO_PRINT.includes(id)));
      estado.valores = { ...mantidos, ...lidos };
      desenharCamposStatus();
      desenharResumoStatus();
      atualizarBarra();
      const lidosDoPrint = Object.keys(lidos).length;
      const doPainel = ATRIBUTOS_DO_PRINT.length;
      const faltando = Regras.atributosFaltando(estado.valores).length;
      UI.avisoRapido(faltando === 0
        ? `${lidosDoPrint} de ${doPainel} números do painel lidos. Confira os valores antes de salvar.`
        : `${lidosDoPrint} de ${doPainel} números do painel lidos. Preencha os campos em branco.`);
    } catch (erro) {
      UI.avisoRapido(erro?.name === 'PainelStatusNaoReconhecido'
        ? 'Não encontrei o painel de status nessa imagem. Use um print da aba "Dungeon Stat.".'
        : erro?.name === 'LeituraImagemFalhou'
          ? 'Não foi possível ler a imagem. Tente outro print.'
          : 'Erro inesperado ao ler o print.');
    } finally {
      lendoPrint = false;
      desenharPrint();
    }
  }

  const resumoStatus = h('div');
  function desenharResumoStatus() {
    const faltando = Regras.atributosFaltando(estado.valores).length;
    resumoStatus.replaceChildren(faltando === 0
      ? UI.aviso('Todos os status estão preenchidos.', { icone: 'check_circle_outline', cor: UI.CORES.ganho })
      : UI.aviso(faltando === 1
        ? 'Falta 1 status para poder salvar. O campo vazio está marcado em vermelho.'
        : `Faltam ${faltando} status para poder salvar. Os campos vazios estão marcados em vermelho.`,
      { icone: 'edit_note', cor: UI.CORES.bossFinal }));
  }

  function campoStatus(atributo) {
    const entrada = h('input.campo-numero', {
      type: 'text',
      inputmode: 'numeric',
      maxlength: 9,
      value: estado.valores[atributo.id] ?? '',
      placeholder: '—',
      'aria-label': atributo.rotulo,
      onInput: () => {
        const limpo = soDigitos(entrada);
        if (limpo === '') delete estado.valores[atributo.id];
        else estado.valores[atributo.id] = Number(limpo);
        entrada.classList.toggle('vazio', limpo === '');
        desenharResumoStatus();
        atualizarBarra();
      },
    });
    entrada.classList.toggle('vazio', !(atributo.id in estado.valores));
    return h('label.linha-campo',
      h('span.linha-campo-textos', h('span', atributo.rotulo), h('small', `No jogo: ${atributo.rotuloNoJogo}`)),
      entrada);
  }

  const areaCamposStatus = h('div');
  function desenharCamposStatus() {
    areaCamposStatus.replaceChildren(...Regras.GRUPOS_ATRIBUTOS.map((grupo) =>
      h('section.card.card-plano.grupo-campos',
        h('h3.cabecalho-grupo', UI.icone(grupo.icone, 20), h('span', grupo.titulo.toUpperCase())),
        grupo.atributos.map(campoStatus))));
  }

  const areaEquipamento = h('div.lista-cards');

  function trocarPeca(encaixe, peca) {
    estado.equipamento = { ...estado.equipamento, [encaixe]: peca };
    desenharEquipamento();
    atualizarBarra();
  }

  /** A peça nova mantém o nível da anterior; os extras só ficam se for a mesma peça. */
  function definirPeca(encaixe, pecaCatalogo) {
    const anterior = estado.equipamento[encaixe];
    if (!pecaCatalogo) {
      estado.equipamento = { ...estado.equipamento };
      delete estado.equipamento[encaixe];
      desenharEquipamento();
      atualizarBarra();
    } else if (!anterior || !catalogo.corresponde(pecaCatalogo, anterior)) {
      trocarPeca(encaixe, Regras.equipar(pecaCatalogo, anterior?.nivel ?? 0));
    }
  }

  async function adicionarExtra(encaixe) {
    const peca = estado.equipamento[encaixe];
    const disponiveis = Regras.ATRIBUTOS.filter((atributo) => !(atributo.id in peca.extras));
    const escolhido = await UI.folha((fechar) =>
      h('div.menu-folha',
        h('h2.card-titulo', 'Qual status a peça tem a mais?'),
        disponiveis.map((atributo) => h('button.item-folha', { type: 'button', onClick: () => fechar(atributo.id) }, atributo.rotulo))));
    if (!escolhido) return;
    const atual = estado.equipamento[encaixe];
    trocarPeca(encaixe, { ...atual, extras: { ...atual.extras, [escolhido]: 0 } });
    areaEquipamento.querySelector(`[data-extra="${CSS.escape(`${encaixe}|${escolhido}`)}"]`)?.focus();
  }

  function extrasPeca(encaixe, peca) {
    const linhas = Regras.ATRIBUTOS.filter((atributo) => atributo.id in peca.extras).map((atributo) => {
      const entrada = h('input.campo-numero', {
        type: 'text',
        inputmode: 'numeric',
        maxlength: 7,
        value: String(peca.extras[atributo.id]),
        'aria-label': `${atributo.rotulo} a mais`,
        'data-extra': `${encaixe}|${atributo.id}`,
        onInput: () => {
          const atual = estado.equipamento[encaixe];
          estado.equipamento = { ...estado.equipamento, [encaixe]: { ...atual, extras: { ...atual.extras, [atributo.id]: Number(soDigitos(entrada) || 0) } } };
          atualizarBarra();
        },
      });
      return h('div.linha-extra',
        h('span', atributo.rotulo),
        h('span.campo-extra', h('span.prefixo', '+'), entrada),
        UI.botaoIcone({
          icone: 'delete_outline',
          titulo: 'Remover extra',
          aoClicar: () => {
            const atual = estado.equipamento[encaixe];
            const extras = { ...atual.extras };
            delete extras[atributo.id];
            trocarPeca(encaixe, { ...atual, extras });
          },
        }));
    });
    return [linhas, UI.botao({ texto: 'Adicionar extra', icone: 'add', variante: 'texto', aoClicar: () => adicionarExtra(encaixe) })];
  }

  function desenharEquipamento() {
    areaEquipamento.replaceChildren(...catalogo.encaixes.map((encaixe) => {
      const equipada = estado.equipamento[encaixe];
      const peca = catalogo.buscar(equipada);
      const opcoes = catalogo.pecasDoEncaixe(encaixe);
      return h('section.card.card-plano.card-encaixe',
        linhaEncaixe({
          encaixe,
          tipo: catalogo.tipoDoEncaixe(encaixe),
          peca,
          textoVazio: 'Nenhuma peça do guia',
          opcoes,
          aoEscolher: async () => {
            const escolhida = await escolherPeca({ encaixe, opcoes, selecionada: peca });
            if (escolhida) definirPeca(encaixe, escolhida);
          },
          aoTirar: () => definirPeca(encaixe, null),
        }),
        equipada
          ? [
              seletorNivelPeca(equipada.nivel, (nivel) => {
                if (nivel < 0 || nivel > Regras.NIVEL_MAXIMO_APRIMORAMENTO) return;
                trocarPeca(encaixe, { ...estado.equipamento[encaixe], nivel });
              }),
              extrasPeca(encaixe, equipada),
            ]
          : null);
    }));
  }

  const avisoSalvar = h('p.barra-salvar-aviso', 'Preencha nick, personagem, classe e todos os status para salvar.');
  const botaoSalvar = UI.botao({ texto: 'Salvar perfil', icone: 'save_outlined', classe: 'largo', aoClicar: salvar });

  function atualizarBarra() {
    const pode = podeSalvar();
    avisoSalvar.hidden = pode;
    botaoSalvar.disabled = !pode;
  }

  function salvar() {
    if (!podeSalvar()) return;
    const perfil = {
      id: original?.id ?? '',
      nick: estado.nick.trim(),
      personagem: estado.personagem,
      classe: estado.classe,
      foto: estado.foto,
      status: { ...estado.valores },
      equipamento: catalogo.emLista(estado.equipamento),
    };
    try {
      ArmazemPerfis.salvar(perfil);
    } catch (erro) {
      UI.avisoRapido(erro?.name === 'QuotaExceededError'
        ? 'Não há espaço para salvar neste navegador. Tente sem a foto.'
        : erro?.name === 'PerfisSalvosInvalidos'
          ? 'Os perfis salvos neste navegador estão corrompidos; não foi possível salvar.'
          : erro?.name === 'ArmazenamentoIndisponivel'
            ? 'Este navegador não deixa salvar perfis nesta página.'
            : 'Erro inesperado ao salvar o perfil.');
      return;
    }
    salvo = true;
    Rotas.voltar(pai);
  }

  desenharFoto();
  desenharClasse();
  desenharPrint();
  desenharCamposStatus();
  desenharResumoStatus();
  desenharEquipamento();
  atualizarBarra();

  return {
    titulo,
    elemento: UI.pagina(
      UI.barraTopo({ titulo, pai }),
      UI.conteudo(
        h('section.dados-perfil',
          areaFoto,
          campo({ rotulo: 'Nick', icone: 'badge_outlined', controle: campoNick, extra: contadorNick }),
          campo({ rotulo: 'Personagem', icone: 'person_outline', controle: selectPersonagem }),
          areaClasse),
        UI.tituloSecao('Status do personagem', 'insights'),
        UI.aviso('No jogo, abra o painel de status na aba "Dungeon Stat." e tire um print da tela. O site lê os '
          + 'números; depois é só conferir e corrigir o que precisar. As resistências (a linha de ícones embaixo '
          + 'do painel) ainda não são lidas: digite essas. Embaixo de cada nome está como ele aparece no jogo.'),
        h('div.espaco'),
        areaPrint,
        h('div.espaco'),
        resumoStatus,
        areaCamposStatus,
        UI.tituloSecao('Peças que você vestia', 'checkroom'),
        UI.aviso('Marque as peças dos sets do guia que o personagem vestia quando você copiou os status, com o '
          + 'aprimoramento. O simulador calcula as trocas a partir delas. Em "extras", coloque o que a peça tem a '
          + 'mais, como efeito adicional e soquetes. Peça de fora do guia não precisa marcar.'),
        h('div.espaco'),
        areaEquipamento),
      h('div.barra-salvar', h('div.barra-salvar-interna', avisoSalvar, botaoSalvar))),
    aoMontar: () => {
      Rotas.definirGuarda({
        bloquear: () => !salvo && alterado(),
        confirmar: () => UI.dialogo({
          titulo: 'Sair sem salvar?',
          texto: 'As alterações deste perfil serão perdidas.',
          acoes: [
            { texto: 'Continuar', valor: false },
            { texto: 'Sair', valor: true, variante: 'cheio' },
          ],
        }),
      });
    },
  };
};
