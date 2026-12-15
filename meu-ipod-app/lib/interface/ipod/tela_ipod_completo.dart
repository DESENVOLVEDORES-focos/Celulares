import 'dart:async';

import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'package:meu_ipod_app/controle/controlador_ipod.dart';
import 'package:meu_ipod_app/interface/escolher_pasta.dart';
import 'package:meu_ipod_app/interface/ipod/widgets/barra_reproducao.dart';
import 'package:meu_ipod_app/interface/ipod/widgets/carrossel_capas.dart';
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
    final Map<String, String> capas = <String, String>{};
    final Map<String, int> contagens = <String, int>{};
    for (final m in c.todasAsMusicas) {
      capas.putIfAbsent(m.artista, () => m.caminhoCapa);
      contagens[m.artista] = (contagens[m.artista] ?? 0) + 1;
    }

    return (
      chave: 'artistas',
      itens: [
        for (final a in c.artistas)
          ItemCarrossel(
            capa: capas[a] ?? '',
            titulo: a,
            subtitulo: '${contagens[a] ?? 0} música(s)',
          ),
      ],
      indice: c.indexSelecionado,
    );
  }

  // -------------------------------------------------------
  // VOLTAR (artistas → álbuns → músicas)
  // -------------------------------------------------------
  void _voltar(ControladorIpod c) {
    _fecharVolumeAgora();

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

  void _centralizarMusicaTocando(ControladorIpod c) {
    final musica = c.musicaAtiva;
    if (musica == null) return;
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

    final nivel = _nivel(c);

    // ----- COR AMBIENTE (fundo = cor da capa do centro) -----
    String capaCentro = '';
    if (nivel.itens.isNotEmpty) {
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

    final bool podeVoltar =
        c.estadoAtual != TelaEstado.listaArtistas;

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
              // ---------- CARROSSEL ----------
              Positioned.fill(
                child: Padding(
                  padding: const EdgeInsets.only(
                    top: 48,
                    bottom: 108,
                  ),
                  child: Center(
                    child: CarrosselCapas(
                      itens: nivel.itens,
                      indexSelecionado: nivel.indice,
                      chave: nivel.chave,
                      aoSelecionarLado: (i) =>
                          _selecionarLado(c, i),
                      aoTocarCentro: (i) =>
                          _tocarCentro(c, i),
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
                      aoClicarVolume: () =>
                          _cliqueVolume(c),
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
