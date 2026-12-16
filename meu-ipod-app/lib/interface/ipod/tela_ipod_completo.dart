import 'dart:async';

import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'package:meu_ipod_app/controle/controlador_ipod.dart';
import 'package:meu_ipod_app/interface/escolher_pasta.dart';
import 'package:meu_ipod_app/interface/ipod/widgets/barra_reproducao.dart';
import 'package:meu_ipod_app/interface/ipod/widgets/carrossel_capas.dart';
import 'package:meu_ipod_app/interface/ipod/widgets/aviso_temporario.dart';
import 'package:meu_ipod_app/interface/ipod/widgets/menu_inicial.dart';
import 'package:meu_ipod_app/interface/ipod/widgets/pagina_configuracoes.dart';
import 'package:meu_ipod_app/interface/ipod/widgets/pagina_modo_navegacao.dart';
import 'package:meu_ipod_app/interface/spotify/spotify_shell.dart';
import 'package:meu_ipod_app/servicos/config_app.dart';
import 'package:meu_ipod_app/servicos/cor_ambiente.dart';

// ==========================================================
// TELA PRINCIPAL — interface nova fiel à referência:
// carrossel 3D de capas + fundo iluminado pela cor da
// capa + barra de vidro com os controles.
//
// Uma tela só: artistas → álbuns → músicas. Só o
// conteúdo do carrossel muda; o visual é sempre o mesmo.
// ==========================================================

class TelaIpodCompleto extends StatefulWidget {
  const TelaIpodCompleto({super.key});

  @override
  State<TelaIpodCompleto> createState() =>
      _TelaIpodCompletoState();
}

class _TelaIpodCompletoState extends State<TelaIpodCompleto> {
  bool _volumeAberto = false;
  String _corSolicitada = '';

  // Página atual: menu inicial, biblioteca ou ajustes.
  // A estrutura visual é a mesma; só o conteúdo muda.
  String _pagina = 'inicio';

  // Tela de reprodução do modo Modelo padrão (Spotify):
  // aberta = a barra inferior some (controles próprios
  // na tela dedicada).
  bool _spotifyPlayer = false;

  // ----- CORES DO MODELO PADRÃO -----
  // Dois estados INDEPENDENTES: o hover (elemento sob o
  // mouse) vence enquanto existir; ao sair, volta a
  // seleção (conteúdo em foco). Reportados pelo shell.
  String? _spotifyHoverCapa;
  String? _spotifySelecaoCapa;

  // Alternância das capas dos artistas: UM timer/contador
  // único pra TODOS os cards (trocam juntos, mesmo intervalo).
  Timer? _timerCapas;
  int _cicloCapas = 0;

  // Aviso temporário (mensagens do shuffle etc.).
  String? _avisoTexto;
  Timer? _timerAviso;

  void _mostrarAviso(String texto) {
    _timerAviso?.cancel();
    setState(() => _avisoTexto = texto);
    _timerAviso = Timer(const Duration(seconds: 3), () {
      if (mounted) setState(() => _avisoTexto = null);
    });
  }

  // Fecha a barra de volume sozinha depois de parar de
  // usá-la. Ajuste aqui o tempo (em segundos).
  static const int _segundosEsconderVolume = 7;
  Timer? _timerVolume;

  void _agendarEsconderVolume() {
    _timerVolume?.cancel();
    _timerVolume = Timer(
      Duration(seconds: _segundosEsconderVolume),
      () {
        if (mounted) {
          setState(() => _volumeAberto = false);
        }
      },
    );
  }

  void _fecharVolumeAgora() {
    _timerVolume?.cancel();
    if (_volumeAberto) {
      setState(() => _volumeAberto = false);
    }
  }

  @override
  void dispose() {
    _timerVolume?.cancel();
    _timerAviso?.cancel();
    _timerCapas?.cancel();
    super.dispose();
  }

  // -------------------------------------------------------
  // NÍVEL ATUAL (conteúdo do carrossel)
  // -------------------------------------------------------
  ({
    String chave,
    List<ItemCarrossel> itens,
    int indice,
  }) _nivel(ControladorIpod c) {
    final TelaEstado estado = c.estadoAtual;

    // ----- MÚSICAS (também quando está tocando) -----
    if (estado == TelaEstado.listaFaixas ||
        estado == TelaEstado.tocandoPlayer) {
      return (
        chave: 'musicas',
        itens: [
          for (final m in c.faixasFiltradas)
            ItemCarrossel(
              capa: m.caminhoCapa,
              titulo: m.titulo,
              subtitulo: m.artista,
            ),
        ],
        indice: c.indexSelecionado,
      );
    }

    // ----- ÁLBUNS DO ARTISTA ESCOLHIDO -----
    if (estado == TelaEstado.listaAlbuns) {
      final Map<String, String> capas = <String, String>{};
      for (final m in c.todasAsMusicas) {
        if (m.artista == c.artistaEscolhido) {
          capas.putIfAbsent(m.album, () => m.caminhoCapa);
        }
      }

      return (
        chave: 'albuns',
        itens: [
          for (final a in c.albuns)
            ItemCarrossel(
              capa: capas[a] ?? '',
              titulo: a,
              subtitulo: c.artistaEscolhido,
            ),
        ],
        indice: c.indexSelecionado,
      );
    }

    // ----- ARTISTAS (raiz) -----
    // Capas DE CADA artista (sem repetir) — o card alterna
    // entre elas pelo contador único _cicloCapas. Recalculado
    // a cada build: MP3s novos entram sozinhos.
    final Map<String, List<String>> capas =
        <String, List<String>>{};
    final Map<String, int> contagens = <String, int>{};
    for (final m in c.todasAsMusicas) {
      final List<String> lista = capas.putIfAbsent(
        m.artista,
        () => <String>[],
      );
      if (m.caminhoCapa.isNotEmpty &&
          !lista.contains(m.caminhoCapa)) {
        lista.add(m.caminhoCapa);
      }
      contagens[m.artista] = (contagens[m.artista] ?? 0) + 1;
    }

    return (
      chave: 'artistas',
      itens: [
        for (final a in c.artistas)
          ItemCarrossel(
            capa: _capaDoArtista(capas[a], _cicloCapas),
            titulo: a,
            subtitulo: '${contagens[a] ?? 0} música(s)',
          ),
      ],
      indice: c.indexSelecionado,
    );
  }

  // Escolhe a capa do artista no ciclo atual. O MESMO
  // contador vale pra todos (trocam simultaneamente);
  // artista com1 capa cai sempre no0 (parado).
  String _capaDoArtista(List<String>? lista, int ciclo) {
    if (lista == null || lista.isEmpty) return '';
    return lista[ciclo % lista.length];
  }

  // Liga/desliga o timer conforme onde estamos: roda só
  // enquanto a lista de artistas estiver na tela — nos
  // launchers OU na Biblioteca do Modelo padrão (o MESMO
  // timer/contador global, nunca um segundo timer).
  void _sincronizarAlternanciaCapas(ControladorIpod c) {
    // Launchers: lista de artistas no carrossel.
    final bool noCarrossel = _pagina == 'biblioteca' &&
        c.estadoAtual == TelaEstado.listaArtistas;

    // Modelo padrão: nível de artistas visível (as abas
    // são internas ao shell; player aberto = sem lista).
    final bool noModeloPadrao =
        ConfigApp.instancia.modoNavegacao ==
            'modelo_padrao' &&
        _pagina == 'inicio' &&
        !_spotifyPlayer &&
        c.estadoAtual == TelaEstado.listaArtistas;

    final bool deveRodar = noCarrossel || noModeloPadrao;

    if (deveRodar && _timerCapas == null) {
      _timerCapas = Timer.periodic(
        Duration(seconds: ConfigApp.segundosAlternarCapas),
        (_) {
          if (mounted) setState(() => _cicloCapas++);
        },
      );
    } else if (!deveRodar && _timerCapas != null) {
      _timerCapas?.cancel();
      _timerCapas = null;
    }
  }

  // -------------------------------------------------------
  // LAYOUT DA BIBLIOTECA (Config. › Modo de navegação)
  // -------------------------------------------------------
  // Ponto Único de decisão: o id vem de
  // ConfigApp.modoNavegacao (registro da opção em
  // PaginaModoNavegacao.modosNavegacao). Novos modos
  // entram neste switch — o resto do app não muda.
  Widget _biblioteca(
    ControladorIpod c,
    ({
      String chave,
      List<ItemCarrossel> itens,
      int indice,
    }) nivel,
  ) {
    final String modo = ConfigApp.instancia.modoNavegacao;

    switch (modo) {
      // Mesmo carrossel, eixo trocado: artistas →
      // álbuns → músicas, tudo igual ao horizontal.
      case 'carrossel_vertical':
        return CarrosselCapas(
          eixo: Axis.vertical,
          itens: nivel.itens,
          indexSelecionado: nivel.indice,
          chave: nivel.chave,
          aoSelecionarLado: (i) => _selecionarLado(c, i),
          aoTocarCentro: (i) => _tocarCentro(c, i),
        );

      // 'carrossel_horizontal' (padrão) e modos ainda
      // não implementados usam o carrossel atual.
      default:
        return CarrosselCapas(
          itens: nivel.itens,
          indexSelecionado: nivel.indice,
          chave: nivel.chave,
          aoSelecionarLado: (i) => _selecionarLado(c, i),
          aoTocarCentro: (i) => _tocarCentro(c, i),
        );
    }
  }

  // -------------------------------------------------------
  // VOLTAR (artistas → álbuns → músicas)
  // -------------------------------------------------------
  void _voltar(ControladorIpod c) {
    _fecharVolumeAgora();

    // Modo de navegação → Configurações.
    if (_pagina == 'modosNavegacao') {
      setState(() => _pagina = 'configuracoes');
      return;
    }

    // Configurações → menu inicial.
    if (_pagina == 'configuracoes') {
      setState(() => _pagina = 'inicio');
      return;
    }

    if (_pagina != 'biblioteca') return;

    // Biblioteca na raiz (artistas) → menu inicial.
    if (c.estadoAtual == TelaEstado.listaArtistas) {
      setState(() => _pagina = 'inicio');
      return;
    }

    if (c.estadoAtual == TelaEstado.tocandoPlayer) {
      // Tocando: a tela já está nas músicas — volta
      // direto pro nível dos álbuns.
      c.pressionarBotaoMenu(); // → músicas
      c.pressionarBotaoMenu(); // → álbuns
    } else if (c.estadoAtual == TelaEstado.listaFaixas ||
        c.estadoAtual == TelaEstado.listaAlbuns) {
      c.pressionarBotaoMenu(); // um nível acima
    }
  }

  // -------------------------------------------------------
  // TOQUE NO CARROSSEL
  // -------------------------------------------------------
  void _tocarCentro(ControladorIpod c, int indice) {
    HapticFeedback.mediumImpact();
    c.tocarItem(indice);
  }

  void _selecionarLado(ControladorIpod c, int indice) {
    HapticFeedback.selectionClick();
    c.selecionarItem(indice);
  }

  // -------------------------------------------------------
  // BOTÃO DE VOLUME (uma tecla, três funções):
  // 1) ligado + barra fechada → abre a barra;
  // 2) ligado + barra aberta → silencia (guarda o volume);
  // 3) mutado → reativa e restaura o volume anterior.
  // -------------------------------------------------------
  void _cliqueVolume(ControladorIpod c) {
    if (c.audioMudo) {
      // Reativa e mostra a barra de novo.
      c.desmutarAudio();
      setState(() => _volumeAberto = true);
      _agendarEsconderVolume();
    } else if (!_volumeAberto) {
      setState(() => _volumeAberto = true);
      _agendarEsconderVolume();
    } else {
      // Mutar é interação: reinicia o relógio.
      c.mutarAudio();
      _agendarEsconderVolume();
    }
  }

  // -------------------------------------------------------
  // SHUFFLE (com aviso temporário de3 segundos)
  // -------------------------------------------------------
  Future<void> _shuffleAlbum(ControladorIpod c) async {
    final String msg = await c.ativarShuffleAlbum();
    if (msg.isNotEmpty) _mostrarAviso(msg);
  }

  Future<void> _shuffleGlobal(ControladorIpod c) async {
    final String msg = await c.ativarsuffleGeral();
    if (msg.isNotEmpty) _mostrarAviso(msg);
  }

  // Hover no Modelo padrão: fundo acompanha a capa do
  // elemento sob o mouse (null = saiu, volta a seleção).
  void _spotifyAoHover(String? capa) {
    if (_spotifyHoverCapa == capa) return;
    setState(() => _spotifyHoverCapa = capa);
  }

  // Seleção/conteúdo em foco no Modelo padrão (aba,
  // nível, música tocando) — reportada pelo shell.
  void _spotifyAoSelecao(String? capa) {
    if (_spotifySelecaoCapa == capa) return;
    setState(() => _spotifySelecaoCapa = capa);
  }

  // Fecha a tela de reprodução do modo Modelo padrão e
  // volta pro nível das músicas.
  void _fecharSpotifyPlayer(ControladorIpod c) {
    setState(() => _spotifyPlayer = false);
    if (c.estadoAtual == TelaEstado.tocandoPlayer) {
      c.pressionarBotaoMenu();
    }
  }

  void _centralizarMusicaTocando(ControladorIpod c) {
    final musica = c.musicaAtiva;
    if (musica == null) return;

    // No modo Modelo padrão, o mini-player abre a tela
    // de reprodução dedicada.
    if (ConfigApp.instancia.modoNavegacao ==
        'modelo_padrao') {
      setState(() => _spotifyPlayer = true);
      return;
    }

    if (c.estadoAtual != TelaEstado.listaFaixas &&
        c.estadoAtual != TelaEstado.tocandoPlayer) {
      return;
    }

    final int i = c.faixasFiltradas.indexWhere(
      (m) => m.id == musica.id,
    );
    if (i != -1) {
      c.selecionarItem(i);
    }
  }

  // -------------------------------------------------------
  // BUILD
  // -------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    final ControladorIpod c =
        Provider.of<ControladorIpod>(context);

    // Escuta as configurações (modo de animação) para
    // reconstruir a tela quando o usuário mudar.
    context.watch<ConfigApp>();

    // Mantém o timer de troca de capas sincronizado com a
    // página atual (UM contador pra todos os cards).
    _sincronizarAlternanciaCapas(c);

    // Escolher pasta (primeira vez).
    if (c.precisaEscolherPasta) {
      return EscolherPasta(
        aviso: c.avisoPasta,
        onEscolher: c.definirPasta,
      );
    }

    // Carregando.
    if (c.estadoAtual == TelaEstado.carregando) {
      return const Scaffold(
        backgroundColor: Color(0xFF0E0D0C),
        body: Center(
          child: CircularProgressIndicator(
            color: Colors.white,
          ),
        ),
      );
    }

    // Terceiro modo de navegação: Modelo padrão (estilo
    // Spotify) — shell próprio com abas Início/Biblioteca,
    // independente dos dois launchers.
    final bool modoSpotify =
        ConfigApp.instancia.modoNavegacao == 'modelo_padrao';

    final nivel = _nivel(c);

    // ----- COR AMBIENTE (fundo = cor da capa em foco) -----
    String capaCentro = '';
    if (modoSpotify) {
      // Modelo padrão: fonte própria — o HOVER (se
      // houver) vence; senão, o conteúdo selecionado.
      // Nunca fica a cor de um elemento que saiu de
      // foco: ao navegar, a seleção muda e a cor volta.
      capaCentro =
          _spotifyHoverCapa ?? _spotifySelecaoCapa ?? '';
    } else if (nivel.itens.isNotEmpty) {
      // Launchers: capa do item central do carrossel.
      int i = nivel.indice;
      if (i < 0) i = 0;
      if (i >= nivel.itens.length) {
        i = nivel.itens.length - 1;
      }
      capaCentro = nivel.itens[i].capa;
    }

    final Color? extraida = CorAmbiente.obter(capaCentro);

    if (capaCentro.isNotEmpty && _corSolicitada != capaCentro) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _corSolicitada = capaCentro;
        CorAmbiente.carregar(capaCentro, () {
          if (mounted) setState(() {});
        });
      });
    }

    final Color corViva =
        extraida ?? const Color(0xFF6E5A44);

    final Color corEscura = Color.fromARGB(
      255,
      (corViva.red * 0.22).round(),
      (corViva.green * 0.20).round(),
      (corViva.blue * 0.18).round(),
    );

    final Color corMeio = Color.lerp(corViva, corEscura, 0.55)!;

    final bool podeVoltar = _pagina != 'inicio';

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(0, -0.28),
            radius: 1.55,
            colors: [corViva, corMeio, corEscura],
            stops: const [0.0, 0.5, 1.0],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              // ---------- CONTEÚDO CENTRAL ----------
              // Mesma estrutura em todas as páginas: só o
              // conteúdo muda (menu, biblioteca, ajustes).
              Positioned.fill(
                child: Padding(
                  padding: const EdgeInsets.only(
                    top: 48,
                    bottom: 108,
                  ),
                  child: Center(
                    child: _pagina == 'configuracoes'
                        ? PaginaConfiguracoes(
                            aoAbrirModos: () =>
                                setState(() =>
                                    _pagina = 'modosNavegacao'),
                          )
                        : _pagina == 'modosNavegacao'
                            ? const PaginaModoNavegacao()
                            : modoSpotify
                                ? SpotifyShell(
                                    controller: c,
                                    audioMudo: c.audioMudo,
                                    playerAberto: _spotifyPlayer,
                                    aoAbrirPlayer: () =>
                                        setState(() =>
                                            _spotifyPlayer = true),
                                    aoFecharPlayer: () =>
                                        _fecharSpotifyPlayer(c),
                                    aoConfiguracoes: () =>
                                        setState(() =>
                                            _pagina = 'configuracoes'),
                                    aoClicarVolume: () =>
                                        _cliqueVolume(c),
                                    aoShuffleAlbum: () =>
                                        _shuffleAlbum(c),
                                    aoShuffleGlobal: () =>
                                        _shuffleGlobal(c),
                                    aoHoverCor:
                                        _spotifyAoHover,
                                    aoSelecaoCor:
                                        _spotifyAoSelecao,
                                    cicloCapas: _cicloCapas,
                                  )
                                : _pagina == 'biblioteca'
                                    ? _biblioteca(c, nivel)
                                    : MenuInicial(
                                        onBiblioteca: () =>
                                            setState(() =>
                                                _pagina = 'biblioteca'),
                                        onConfiguracoes: () =>
                                            setState(() =>
                                                _pagina = 'configuracoes'),
                                      ),
                  ),
                ),
              ),

              // ---------- VOLTAR ----------
              if (podeVoltar)
                Positioned(
                  top: 10,
                  left: 10,
                  child: GestureDetector(
                    onTap: () {
                      HapticFeedback.lightImpact();
                      _voltar(c);
                    },
                    child: ClipRRect(
                      borderRadius:
                          BorderRadius.circular(24),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(
                          sigmaX: 18,
                          sigmaY: 18,
                        ),
                        child: Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            color: Colors.white
                                .withOpacity(0.14),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white
                                  .withOpacity(0.2),
                            ),
                          ),
                          child: const Icon(
                            Icons.arrow_back,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

              // ---------- FECHA O VOLUME AO TOCAR FORA ----------
              // Fica ABAIXO da barra: a barra e o painel de
              // volume continuam clicáveis; só o que está
              // fora deles fecha o painel.
              if (_volumeAberto)
                Positioned.fill(
                  child: GestureDetector(
                    onTap: _fecharVolumeAgora,
                    behavior: HitTestBehavior.opaque,
                    child: const SizedBox.expand(),
                  ),
                ),

              // ---------- AVISO TEMPORÁRIO ----------
              if (_avisoTexto != null)
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: 92,
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: 340,
                      ),
                      child: AvisoTemporario(
                        texto: _avisoTexto!,
                      ),
                    ),
                  ),
                ),

              // ---------- PAINEL DE VOLUME ----------
              // Direto na tela, ACIMA da barreira e da barra,
              // pra receber o toque do slider.
              if (_volumeAberto)
                Positioned(
                  bottom: 88,
                  right: 20,
                  child: PainelVolume(
                    controller: c,
                    audioMudo: c.audioMudo,
                    aoInteragir: _agendarEsconderVolume,
                  ),
                ),

              // ---------- BARRA DE VIDRO ----------
              // No modo Modelo padrão ela some enquanto a
              // tela de reprodução dedicada está aberta
              // (os controles estão lá em cima).
              if (!(modoSpotify && _spotifyPlayer))
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: 14,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: 560,
                    ),
                    child: BarraReproducao(
                      controller: c,
                      audioMudo: c.audioMudo,
                      mostrarArtista: modoSpotify,
                      aoClicarVolume: () =>
                          _cliqueVolume(c),
                      aoShuffleAlbum: () =>
                          _shuffleAlbum(c),
                      aoShuffleGlobal: () =>
                          _shuffleGlobal(c),
                      aoCentralizarMusica: () =>
                          _centralizarMusicaTocando(c),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
