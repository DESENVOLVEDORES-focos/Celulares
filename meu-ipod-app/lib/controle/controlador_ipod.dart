import 'dart:async';

import 'package:flutter/material.dart';
import 'package:media_kit/media_kit.dart';

import '../modelos/musica.dart';
import 'gerentes/gerente_navegacao.dart';
import 'gerentes/gerente_player.dart';
import 'gerentes/gerente_shuffle.dart';
import 'gerentes/gerente_dados.dart';
import 'gerentes/gerente_conexao.dart';

export 'gerentes/gerente_navegacao.dart' show TelaEstado;

class ControladorIpod extends ChangeNotifier {
  final GerenteDados _dados = GerenteDados();
  final GerenteNavegacao _nav = GerenteNavegacao();
  final GerentePlayer _play = GerentePlayer();
  final GerenteShuffle _shuf = GerenteShuffle();
  final GerenteConexao _conexao = GerenteConexao();

  Musica? musicaAtiva;

  // ==========================================================
  // PROTEÇÃO DE REPRODUÇÃO
  // ==========================================================

  int _geracaoReproducao = 0;

  // ==========================================================
  // ESTADO DAS CAPAS DO AURORA
  // ==========================================================

  final Map<String, int> indiceCapaAuroraPorArtista = {};

  final List<StreamSubscription> _escutasNativas = [];

  // ==========================================================
  // GETTERS
  // ==========================================================

  TelaEstado get estadoAtual => _nav.estadoAtual;

  int get indexSelecionado => _nav.indexSelecionado;

  String get artistaEscolhido => _nav.artistaEscolhido;

  String get albumEscolhido => _nav.albumEscolhido;

  List<String> get artistas => _dados.artistas;

  List<String> get albuns => _dados.albuns;

  List<Musica> get faixasFiltradas =>
      _dados.faixasFiltradas;

  List<Musica> get todasAsMusicas =>
      _dados.todasAsMusicas;

  double get volume => _play.volume;

  Duration get posicaoAtual => _play.posicaoAtual;

  Duration get durationTotal => _play.duracaoTotal;

  Duration get duracaoTotal => _play.duracaoTotal;

  bool get estaTocando => _play.estaTocando;

  String get modoShuffle => _shuf.modoShuffle;

  // ==========================================================
  // CONEXÃO COM A INTERNET
  // ==========================================================

  EstadoConexao get estadoConexao => _conexao.estado;

  int get latenciaConexaoMs => _conexao.latenciaMs;

  double get velocidadeConexaoMbps =>
      _conexao.velocidadeMbps;

  String get textoConexao => _conexao.texto;

  bool get conexaoOnline => _conexao.estaOnline;

  bool get conexaoBoa => _conexao.estaBoa;

  bool get conexaoLenta => _conexao.estaLenta;

  bool get conexaoOffline => _conexao.estaOffline;

  GerenteConexao get gerenteConexao => _conexao;

  // ==========================================================
  // CONSTRUTOR
  // ==========================================================

  ControladorIpod() {
    _inicializar();
  }

  // ==========================================================
  // INICIALIZAÇÃO
  // ==========================================================

  Future<void> _inicializar() async {
    for (final escuta in _escutasNativas) {
      await escuta.cancel();
    }

    _escutasNativas.clear();

    await _dados.atualizarBanco();

    _nav.estadoAtual = TelaEstado.listaArtistas;

    _nav.sincronizarIndice(
      _dados.artistas.length,
    );

    _play.inicializarVolume();

    _escutasNativas.add(
      _play.player.stream.playing.listen((p) {
        _play.estaTocando = p;
        notifyListeners();
      }),
    );

    _escutasNativas.add(
      _play.player.stream.position.listen((p) {
        _play.posicaoAtual = p;
        notifyListeners();
      }),
    );

    _escutasNativas.add(
      _play.player.stream.duration.listen((d) {
        if (d == Duration.zero ||
            d.inMilliseconds <= 0) {
          _play.duracaoTotal = const Duration(
            minutes: 4,
            seconds: 20,
          );
        } else {
          _play.duracaoTotal = d;
        }

        notifyListeners();
      }),
    );

    _escutasNativas.add(
      _play.player.stream.completed.listen((concluido) {
        if (concluido) {
          Future.delayed(
            const Duration(milliseconds: 200),
            () => tocarProximaDaFila(),
          );
        }
      }),
    );

    notifyListeners();
  }

  // ==========================================================
  // PROTEÇÃO DO ÍNDICE ATUAL
  // ==========================================================

  void _sincronizarIndiceAtual() {
    _nav.sincronizarIndice(
      quantityItensAtuais,
    );
  }

  // ==========================================================
  // QUANTIDADE DE ITENS DA TELA
  // ==========================================================

  int get quantityItensAtuais {
    if (estadoAtual == TelaEstado.listaArtistas) {
      return artistas.length;
    }

    if (estadoAtual == TelaEstado.listaAlbuns) {
      return albuns.length;
    }

    if (estadoAtual == TelaEstado.listaFaixas) {
      return faixasFiltradas.length;
    }

    return 0;
  }

  // ==========================================================
  // NAVEGAÇÃO / VOLUME
  // ==========================================================

  void moverParaBaixoOuAumentarVolume() {
    if (estadoAtual == TelaEstado.tocandoPlayer) {
      _play.aumentarVolume();
    } else if (estadoAtual == TelaEstado.listaAlbuns) {
      _sincronizarIndiceAtual();

      if (quantityItensAtuais > 0 &&
          indexSelecionado <
              quantityItensAtuais - 1) {
        _nav.indexSelecionado++;
      }
    } else if (estadoAtual == TelaEstado.listaArtistas) {
      if (quantityItensAtuais > 0) {
        _nav.indexSelecionado =
            (_nav.indexSelecionado + 1) %
                quantityItensAtuais;
      }
    } else {
      _nav.moverParaBaixo(
        quantityItensAtuais,
      );
    }

    notifyListeners();
  }

  void moverParaCimaOuDiminuirVolume() {
    if (estadoAtual == TelaEstado.tocandoPlayer) {
      _play.diminuirVolume();
    } else if (estadoAtual == TelaEstado.listaAlbuns) {
      _sincronizarIndiceAtual();

      if (quantityItensAtuais > 0 &&
          indexSelecionado > 0) {
        _nav.indexSelecionado--;
      }
    } else if (estadoAtual == TelaEstado.listaArtistas) {
      if (quantityItensAtuais > 0) {
        _nav.indexSelecionado =
            (_nav.indexSelecionado - 1 +
                    quantityItensAtuais) %
                quantityItensAtuais;
      }
    } else {
      _nav.moverParaCima(
        quantityItensAtuais,
      );
    }

    notifyListeners();
  }

  // ==========================================================
  // CONTROLE DE TEMPO
  // ==========================================================

  void avancarDezSegundos() {
    _play.avancarSegundos(10);
    notifyListeners();
  }

  void voltarDezSegundos() {
    _play.voltarSegundos(10);
    notifyListeners();
  }

  void avancarUmSegundo() {
    _play.avancarSegundos(1);
    notifyListeners();
  }

  void voltarUmSegundo() {
    _play.voltarSegundos(1);
    notifyListeners();
  }

  // ==========================================================
  // PLAY / PAUSE
  // ==========================================================

  void alternarPlayPause() {
    _play.alternarPlayPause();
    notifyListeners();
  }

  // ==========================================================
  // SHUFFLE POR ARTISTA
  // ==========================================================

  void activarShuffleArtista() async {
    if (musicaAtiva == null) return;

    await _dados.atualizarBanco();

    if (_shuf.modoShuffle != "Desativado") {
      _shuf.modoShuffle = "Desativado";

      _shuf.filaReproducao =
          List.from(faixasFiltradas);

      _shuf.indiceFilaAtual =
          _shuf.filaReproducao.indexWhere(
        (m) => m.id == musicaAtiva!.id,
      );

      if (_shuf.indiceFilaAtual == -1) {
        _shuf.indiceFilaAtual = 0;
      }

      print("🛑 Shuffle Artista Desativado.");
    } else {
      _shuf.configurarShuffleArtista(
        musicaAtiva!,
        todasAsMusicas,
      );
    }

    notifyListeners();
  }

  // ==========================================================
  // SHUFFLE GERAL
  // ==========================================================

  void ativarsuffleGeral() async {
    await _dados.atualizarBanco();

    if (todasAsMusicas.isEmpty) return;

    if (_shuf.modoShuffle == "Geral") {
      _shuf.modoShuffle = "Desativado";

      _shuf.filaReproducao = List.from(
        faixasFiltradas.isNotEmpty
            ? faixasFiltradas
            : todasAsMusicas,
      );

      _shuf.indiceFilaAtual =
          _shuf.filaReproducao.indexWhere(
        (m) => m.id == (musicaAtiva?.id ?? ""),
      );

      if (_shuf.indiceFilaAtual == -1) {
        _shuf.indiceFilaAtual = 0;
      }

      print("🛑 Shuffle Geral Desativado.");
    } else {
      final listaEquilibrada =
          _dados.misturarBibliotecaDeFormaEquilibrada();

      _shuf.configurarShuffleGeral(
        musicaAtiva,
        listaEquilibrada,
      );

      print(
        "🔀 Smart Shuffle Geral Ativado via Round-Robin.",
      );
    }

    notifyListeners();
  }

  // ==========================================================
  // SUPABASE / MEDIA_KIT
  // ==========================================================

  String _obterRotaMediaKit(Musica musica) {
    final String url = musica.url.trim();

    if (url.isEmpty) {
      print(
        "❌ URL vazia para a música: ${musica.titulo}",
      );
      return "";
    }

    if (!url.startsWith('http://') &&
        !url.startsWith('https://')) {
      print(
        "❌ URL inválida para a música: ${musica.titulo}",
      );
      print("   URL recebida: $url");
      return "";
    }

    return url;
  }

  // ==========================================================
  // TOCAR MÚSICA
  // ==========================================================

  Future<void> tocarMusica(Musica musica) async {
    final int geracaoAtual =
        ++_geracaoReproducao;

    final String rotaPronta =
        _obterRotaMediaKit(musica);

    if (rotaPronta.isEmpty) {
      print(
        "❌ Não foi possível encontrar a URL da música: "
        "${musica.titulo}",
      );
      return;
    }

    print("🎵 Tocando:");
    print("   ${musica.titulo}");
    print("   $rotaPronta");

    musicaAtiva = musica;

    await _play.player.open(
      Media(rotaPronta),
      play: true,
    );

    if (geracaoAtual != _geracaoReproducao) {
      return;
    }

    notifyListeners();
  }

  // ==========================================================
  // PRÓXIMA MÚSICA
  // ==========================================================

  Future<void> tocarProximaDaFila() async {
    final proxima = _shuf.obterProximaMusica();

    if (proxima != null) {
      final String rotaPronta =
          _obterRotaMediaKit(proxima);

      if (rotaPronta.isNotEmpty) {
        final int geracaoAtual =
            ++_geracaoReproducao;

        musicaAtiva = proxima;

        await _play.player.open(
          Media(rotaPronta),
          play: true,
        );

        if (geracaoAtual != _geracaoReproducao) {
          return;
        }
      }
    }

    notifyListeners();
  }

  // ==========================================================
  // BOTÃO CENTRAL
  // ==========================================================

  Future<void> practionarBotaoCentral() async {
    // ----------------------------------------------------------
    // ARTISTAS → ÁLBUNS
    // ----------------------------------------------------------

    if (estadoAtual == TelaEstado.listaArtistas &&
        artistas.isNotEmpty) {
      _sincronizarIndiceAtual();

      _nav.artistaEscolhido =
          artistas[indexSelecionado];

      _dados.albuns = todasAsMusicas
          .where(
            (m) =>
                m.artista ==
                _nav.artistaEscolhido,
          )
          .map((m) => m.album)
          .toSet()
          .toList();

      _nav.estadoAtual =
          TelaEstado.listaAlbuns;

      _nav.indexSelecionado = 0;
    }

    // ----------------------------------------------------------
    // ÁLBUNS → FAIXAS
    // ----------------------------------------------------------

    else if (estadoAtual == TelaEstado.listaAlbuns &&
        albuns.isNotEmpty) {
      _sincronizarIndiceAtual();

      _nav.albumEscolhido =
          albuns[indexSelecionado];

      _dados.faixasFiltradas = todasAsMusicas
          .where(
            (m) =>
                m.artista ==
                    _nav.artistaEscolhido &&
                m.album ==
                    _nav.albumEscolhido,
          )
          .toList();

      // IMPORTANTE:
      // Sempre que entramos em um álbum, a seleção começa
      // explicitamente na primeira faixa.
      _nav.indexSelecionado = 0;

      _nav.estadoAtual =
          TelaEstado.listaFaixas;
    }

    // ----------------------------------------------------------
    // FAIXAS → PLAYER
    // ----------------------------------------------------------

    else if (estadoAtual == TelaEstado.listaFaixas &&
        faixasFiltradas.isNotEmpty) {
      // Primeiro garante que o índice pertence à lista atual.
      _nav.sincronizarIndice(
        faixasFiltradas.length,
      );

      final int indiceDaFaixa =
          _nav.indexSelecionado;

      final Musica musicaClicada =
          faixasFiltradas[indiceDaFaixa];

      print('');
      print('=====================================');
      print('       SELEÇÃO DE FAIXA');
      print('=====================================');
      print('Índice: $indiceDaFaixa');
      print('Faixas no álbum: ${faixasFiltradas.length}');
      print('Artista: ${musicaClicada.artista}');
      print('Álbum: ${musicaClicada.album}');
      print('Faixa: ${musicaClicada.titulo}');
      print('ID: ${musicaClicada.id}');
      print('URL: ${musicaClicada.url}');
      print('=====================================');
      print('');

      // Se for exatamente a mesma música que já está ativa,
      // apenas volta para o player sem abrir novamente.
      if (musicaAtiva != null &&
          musicaAtiva!.id == musicaClicada.id &&
          musicaAtiva!.url == musicaClicada.url) {
        _nav.estadoAtual =
            TelaEstado.tocandoPlayer;

        notifyListeners();
        return;
      }

      final String rotaPronta =
          _obterRotaMediaKit(musicaClicada);

      if (rotaPronta.isEmpty) {
        print(
          "❌ URL da música está vazia ou inválida: "
          "${musicaClicada.titulo}",
        );
        return;
      }

      // Nova tentativa de reprodução.
      final int geracaoAtual =
          ++_geracaoReproducao;

      // A nova música passa a ser a ativa ANTES de abrir
      // o player. Isso mantém a interface sincronizada.
      musicaAtiva = musicaClicada;

      _nav.estadoAtual =
          TelaEstado.tocandoPlayer;

      // A fila sempre corresponde ao álbum atualmente aberto.
      _shuf.filaReproducao =
          List<Musica>.from(faixasFiltradas);

      _shuf.indiceFilaAtual =
          _shuf.filaReproducao.indexWhere(
        (m) =>
            m.id == musicaClicada.id &&
            m.url == musicaClicada.url,
      );

      if (_shuf.indiceFilaAtual == -1) {
        _shuf.indiceFilaAtual = indiceDaFaixa;
      }

      _shuf.modoShuffle =
          "Desativado";

      print("🎵 Abrindo música:");
      print("   ${musicaClicada.titulo}");
      print("   $rotaPronta");

      await _play.player.open(
        Media(rotaPronta),
        play: true,
      );

      // Se outra música foi solicitada enquanto esta
      // ainda estava sendo aberta, não sobrescreve o estado
      // da solicitação mais nova.
      if (geracaoAtual != _geracaoReproducao) {
        return;
      }

      print(
        "✅ Reprodução aberta: "
        "${musicaClicada.titulo}",
      );
    }

    notifyListeners();
  }

  // ==========================================================
  // COMPATIBILIDADE COM CONTROLES ANTIGOS
  // ==========================================================

  void practionarBotaoCentralRapido() {
    practionarBotaoCentral();
  }

  void pressionarBotaoCentral() {
    practionarBotaoCentral();
  }

  // ==========================================================
  // BOTÃO MENU
  // ==========================================================

  void pressionarBotaoMenu() {
    if (estadoAtual == TelaEstado.tocandoPlayer) {
      _nav.estadoAtual =
          TelaEstado.listaFaixas;

      if (musicaAtiva != null) {
        final int indiceMusica =
            faixasFiltradas.indexWhere(
          (m) => m.id == musicaAtiva!.id,
        );

        if (indiceMusica == -1) {
          _nav.indexSelecionado = 0;
        } else {
          _nav.indexSelecionado = indiceMusica;
        }

        _nav.sincronizarIndice(
          faixasFiltradas.length,
        );
      }
    } else {
      _nav.voltarMenu();

      _sincronizarIndiceAtual();
    }

    notifyListeners();
  }

  // ==========================================================
  // BOTÃO MENU LONGO
  // ==========================================================

  void pressionarBotaoMenuLongo() {
    if (musicaAtiva == null) return;

    if (estadoAtual == TelaEstado.tocandoPlayer) {
      _nav.estadoAtual =
          TelaEstado.listaArtistas;

      _nav.indexSelecionado = 0;
    } else {
      _nav.estadoAtual =
          TelaEstado.tocandoPlayer;
    }

    notifyListeners();
  }

  // ==========================================================
  // DISPOSE
  // ==========================================================

  @override
  void dispose() {
    for (final escuta in _escutasNativas) {
      escuta.cancel();
    }

    _escutasNativas.clear();

    _play.fecharPlayer();

    _conexao.dispose();

    super.dispose();
  }
}