import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:media_kit/media_kit.dart';

import '../modelos/musica.dart';
import '../servicos/pasta_musica.dart';
import '../servicos/permissao_armazenamento.dart';
import 'gerentes/gerente_navegacao.dart';
import 'gerentes/gerente_player.dart';
import 'gerentes/gerente_shuffle.dart';
import 'gerentes/gerente_dados.dart';

export 'gerentes/gerente_navegacao.dart' show TelaEstado;

class ControladorIpod extends ChangeNotifier {
  final GerenteDados _dados = GerenteDados();
  final GerenteNavegacao _nav = GerenteNavegacao();
  final GerentePlayer _play = GerentePlayer();
  final GerenteShuffle _shuf = GerenteShuffle();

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
  // PASTA DE MÚSICAS (escolhida uma vez; fica guardada)
  // ==========================================================

  /// true = ainda não há pasta válida → mostra a tela
  /// de escolha de pasta antes do iPod.
  bool precisaEscolherPasta = false;

  /// Mensagem para exibir na tela de escolha (se houver).
  String? avisoPasta;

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

    // Pasta de músicas: escolhida na 1ª execução; depois
    // reaberta sozinha e re-escaneada (pega MP3s novos).
    final String? pastaSalva = await PastaMusica.ler();

    if (pastaSalva == null) {
      precisaEscolherPasta = true;
      avisoPasta = null;
    } else {
      final bool carregou =
          await _carregarBiblioteca(pastaSalva);

      if (!carregou) {
        precisaEscolherPasta = true;
      }
    }

    if (!precisaEscolherPasta) {
      _nav.estadoAtual = TelaEstado.listaArtistas;
    } else {
      _nav.estadoAtual = TelaEstado.carregando;
    }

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
  // BIBLIOTECA LOCAL (pasta escolhida)
  // ==========================================================

  /// Carrega a pasta no leitor local. Retorna false se a
  /// permissão foi negada ou se não houver nenhum MP3.
  Future<bool> _carregarBiblioteca(String pasta) async {
    avisoPasta = null;

    // Permissão de áudio (Android 13+ / anteriores).
    final bool temPermissao =
        await PermissaoArmazenamento.solicitarAudio();

    if (!temPermissao) {
      avisoPasta =
          'Permissão de áudio negada. Libere nas '
          'configurações do celular e tente de novo.';
      _dados.pastaEscolhida = null;
      await _dados.atualizarBanco();
      return false;
    }

    // Bolinha de carregamento durante a varredura.
    _nav.estadoAtual = TelaEstado.carregando;
    notifyListeners();

    _dados.pastaEscolhida = pasta;
    await _dados.atualizarBanco();

    if (_dados.todasAsMusicas.isEmpty) {
      avisoPasta =
          'Nenhum MP3 encontrado na pasta:\n$pasta';
      return false;
    }

    print(
      '✅ [iPod] ${_dados.todasAsMusicas.length} MP3(s) '
      'em $pasta — ${_dados.artistas.length} artista(s), '
      '${_dados.albuns.length} álbum(ns).',
    );

    return true;
  }

  /// Chamada pela tela de escolha de pasta.
  Future<bool> definirPasta(String pasta) async {
    final bool carregou = await _carregarBiblioteca(pasta);

    if (carregou) {
      await PastaMusica.salvar(pasta);

      precisaEscolherPasta = false;
      avisoPasta = null;

      _nav.estadoAtual = TelaEstado.listaArtistas;
      _nav.sincronizarIndice(_dados.artistas.length);
    }

    notifyListeners();
    return carregou;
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

    if (estadoAtual == TelaEstado.tocandoPlayer) {
      // Tocando: a tela continua mostrando as músicas.
      return faixasFiltradas.length;
    }

    return 0;
  }

  // ==========================================================
  // NAVEGAÇÃO PELA RODA
  // (na tela do player o giro avança/retrocede a música;
  //  o volume agora é o slider do próprio player)
  // ==========================================================

  void girarRodaHorario() {
    if (estadoAtual == TelaEstado.tocandoPlayer) {
      _play.avancarSegundos(5);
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

  void girarRodaAntiHorario() {
    if (estadoAtual == TelaEstado.tocandoPlayer) {
      _play.voltarSegundos(5);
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
  // SHUFFLE DO ÁLBUM ATUAL (clique normal no botão)
  // ==========================================================

  Future<String> ativarShuffleAlbum() async {
    if (todasAsMusicas.isEmpty) {
      return "Biblioteca vazia";
    }

    await _dados.atualizarBanco();

    // Clique de novo no mesmo modo = desliga.
    if (_shuf.modoShuffle == "Album") {
      _restaurarFilaAlbum();
      print("🛑 Shuffle do álbum desativado.");
      notifyListeners();
      return "Modo aleatório desativado";
    }

    // Faixas do álbum aberto/selecionado (senão, o álbum
    // da música que está tocando).
    List<Musica> album = List<Musica>.from(faixasFiltradas);

    if (album.isEmpty && musicaAtiva != null) {
      album = todasAsMusicas
          .where((m) => m.album == musicaAtiva!.album)
          .toList();
    }

    if (album.isEmpty) {
      return "Abra um álbum primeiro";
    }

    _shuf.configurarShuffleAlbum(album, musicaAtiva);

    notifyListeners();
    return "Modo aleatório ativado neste álbum";
  }

  // ==========================================================
  // SHUFFLE GERAL / BIBLIOTECA INTEIRA (clique prolongado)
  // ==========================================================

  Future<String> ativarsuffleGeral() async {
    if (todasAsMusicas.isEmpty) {
      return "Biblioteca vazia";
    }

    await _dados.atualizarBanco();

    if (_shuf.modoShuffle == "Geral") {
      _restaurarFilaAlbum();
      print("🛑 Shuffle Geral Desativado.");
      notifyListeners();
      return "Modo aleatório desativado";
    }

    final listaEquilibrada =
        _dados.misturarBibliotecaDeFormaEquilibrada();

    _shuf.configurarShuffleGeral(
      musicaAtiva,
      listaEquilibrada,
    );

    notifyListeners();
    return "Modo aleatório ativado para toda a biblioteca";
  }

  // Volta a fila pra ordem normal do álbum aberto.
  void _restaurarFilaAlbum() {
    _shuf.modoShuffle = "Desativado";

    _shuf.filaReproducao = List.from(
      faixasFiltradas.isNotEmpty
          ? faixasFiltradas
          : todasAsMusicas,
    );

    _shuf.indiceFilaAtual = _shuf.filaReproducao.indexWhere(
      (m) => m.id == (musicaAtiva?.id ?? ""),
    );

    if (_shuf.indiceFilaAtual == -1) {
      _shuf.indiceFilaAtual = 0;
    }
  }

  // ==========================================================
  // ARQUIVO LOCAL / MEDIA_KIT
  // ==========================================================

  String _obterRotaMediaKit(Musica musica) {
    final String url = musica.url.trim();

    if (url.isEmpty) {
      print(
        "❌ Caminho vazio para a música: ${musica.titulo}",
      );
      return "";
    }

    // Compatibilidade com URLs remotas antigas.
    if (url.startsWith('http://') ||
        url.startsWith('https://')) {
      return url;
    }

    // Arquivo local (o jeito agora): precisa existir.
    if (File(url).existsSync()) {
      return url;
    }

    print("❌ Arquivo não encontrado: $url");
    return "";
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
  // SELEÇÃO DIRETA (toque nas capas/linhas do visor)
  // ==========================================================

  void selecionarItem(int indice) {
    if (indice < 0 || indice >= quantityItensAtuais) {
      return;
    }

    _nav.indexSelecionado = indice;
    notifyListeners();
  }

  // ==========================================================
  // VOLUME DIRETO (slider do player) + MUDO
  // ==========================================================

  // Áudio ligado por padrão. Quando muta, guarda o volume
  // anterior pra restaurar quando reativar.
  bool _audioMudo = false;
  double _volumeSalvo = 0.7;

  bool get audioMudo => _audioMudo;

  // Silencia o player de verdade (volume → 0) preservando
  // o nível anterior.
  void mutarAudio() {
    if (_audioMudo) return;
    _volumeSalvo = _play.volume;
    _play.definirVolume(0.0);
    _audioMudo = true;
    notifyListeners();
  }

  // Reativa e devolve o volume salvo ao player.
  void desmutarAudio() {
    if (!_audioMudo) return;
    _play.definirVolume(_volumeSalvo);
    _audioMudo = false;
    notifyListeners();
  }

  void definirVolume(double nivel) {
    _play.definirVolume(nivel);
    // Ajuste manual no slider = áudio ativo de novo.
    _audioMudo = false;
    notifyListeners();
  }

  // ==========================================================
  // INTERAÇÃO DIRETA (interface moderna: tocar na linha)
  // ==========================================================

  void tocarItem(int indice) {
    if (indice < 0 || indice >= quantityItensAtuais) {
      return;
    }

    _nav.indexSelecionado = indice;

    // Tocando: a tela continua mostrando as músicas —
    // volta pro estado de lista só pra entrar no fluxo
    // normal de troca de faixa (o final volta a ser
    // tocandoPlayer, a interface não muda de nível).
    if (estadoAtual == TelaEstado.tocandoPlayer) {
      _nav.estadoAtual = TelaEstado.listaFaixas;
    }

    practionarBotaoCentral();
  }

  // ==========================================================
  // PLAYER COMPLETO: seek absoluto e faixa anterior
  // ==========================================================

  void posicionarEm(Duration alvo) {
    _play.posicionar(alvo);
  }

  Future<void> tocarAnteriorDaFila() async {
    final anterior = _shuf.obterMusicaAnterior();

    if (anterior != null) {
      final String rotaPronta =
          _obterRotaMediaKit(anterior);

      if (rotaPronta.isNotEmpty) {
        final int geracaoAtual =
            ++_geracaoReproducao;

        musicaAtiva = anterior;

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
  // TROCAR PASTA DE MÚSICAS
  // ==========================================================

  void trocarPasta() {
    precisaEscolherPasta = true;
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

    super.dispose();
  }
}