import 'package:flutter/material.dart';

/// Estilos de capa gerados proceduralmente (ver widgets/artwork.dart).
enum CoverStyle {
  sunset,
  grid,
  rings,
  waves,
  mosaic,
  mountains,
  stripes,
  orbit,
  bloom,
  halftone,
  diamonds,
  aurora,
}

class Track {
  final int number;
  final String title;
  final int seconds;
  final int plays; // em milhares
  const Track(this.number, this.title, this.seconds, this.plays);

  String get duration =>
      '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
}

class Album {
  final String id;
  final String title;
  final int year;
  final CoverStyle style;
  final List<Color> palette; // [dominante, secundária, escura/acento]
  final List<Track> tracks;
  late Artist artist;

  Album({
    required this.id,
    required this.title,
    required this.year,
    required this.style,
    required this.palette,
    required this.tracks,
  });

  int get seed => _hash(id);
  int get totalSeconds => tracks.fold(0, (a, t) => a + t.seconds);
  String get totalLabel => '${(totalSeconds / 60).round()} min';
  int get plays => tracks.fold(0, (a, t) => a + t.plays);
  Color get color => palette[0];
  Color get dark => palette[2];
}

class Artist {
  final String id;
  final String name;
  final String genre;
  final String city;
  final String tagline;
  final int listeners; // em milhares
  final CoverStyle style;
  final List<Color> palette;
  final List<Album> albums;

  Artist({
    required this.id,
    required this.name,
    required this.genre,
    required this.city,
    required this.tagline,
    required this.listeners,
    required this.style,
    required this.palette,
    required this.albums,
  }) {
    for (final a in albums) {
      a.artist = this;
    }
  }

  int get seed => _hash(id);
  Color get color => palette[0];
  Color get dark => palette[2];
  String get initials {
    final parts = name.split(' ');
    return parts.take(2).map((p) => p[0]).join().toUpperCase();
  }

  String get listenersLabel => listeners >= 1000
      ? '${(listeners / 1000).toStringAsFixed(1)} mi'
      : '$listeners mil';
  int get trackCount => albums.fold(0, (a, b) => a + b.tracks.length);
}

int _hash(String s) {
  var h = 7;
  for (final c in s.codeUnits) {
    h = (h * 31 + c) & 0x7fffffff;
  }
  return h;
}

List<Track> _tr(String albumId, List<String> titles) {
  final base = _hash(albumId);
  return [
    for (var i = 0; i < titles.length; i++)
      Track(i + 1, titles[i], 150 + ((base + i * 53) % 130),
          120 + ((base ~/ 7 + i * 131) % 880)),
  ];
}

Album _alb(String id, String title, int year, CoverStyle style, List<int> pal,
        List<String> tracks) =>
    Album(
      id: id,
      title: title,
      year: year,
      style: style,
      palette: [for (final c in pal) Color(c)],
      tracks: _tr(id, tracks),
    );

List<Color> _pal(List<int> v) => [for (final c in v) Color(c)];

final List<Artist> kArtists = [
  Artist(
    id: 'luna',
    name: 'Luna Vermelha',
    genre: 'Dream pop tropical',
    city: 'Recife',
    tagline: 'Sonhos em tom de pôr do sol',
    listeners: 2400,
    style: CoverStyle.sunset,
    palette: _pal([0xFFFF4D6D, 0xFFFF9E64, 0xFF2B0A4A]),
    albums: [
      _alb('luna-mare', 'Maré Alta', 2021, CoverStyle.waves,
          [0xFF0096C7, 0xFF90E0EF, 0xFFFF4D6D], [
        'Onda Primeira',
        'Sal na Pele',
        'Farol Apagado',
        'Meia-Noite no Cais',
        'Espuma',
        'Retorno de Maré',
        'Horizonte Rosa'
      ]),
      _alb('luna-neon', 'Neon Jabuticaba', 2022, CoverStyle.halftone,
          [0xFFF72585, 0xFFFFD60A, 0xFF3A0CA3], [
        'Fruta Elétrica',
        'Madrugada Violeta',
        'Jabuti Digital',
        'Caroço de Luz',
        'Eco de Quintal',
        'Doce Sintético'
      ]),
      _alb('luna-quarto', 'Quarto Escuro', 2024, CoverStyle.rings,
          [0xFF7B2CBF, 0xFFFF9E00, 0xFF10002B], [
        'Persiana Fechada',
        'Lua no Teto',
        'Velas Falsas',
        'Sussurro 3AM',
        'Sombra Amiga',
        'Despertador Mudo'
      ]),
    ],
  ),
  Artist(
    id: 'orbital',
    name: 'Orbital Kid',
    genre: 'Synthwave',
    city: 'São Paulo',
    tagline: 'Trilhas para viajar sem sair do lugar',
    listeners: 3100,
    style: CoverStyle.orbit,
    palette: _pal([0xFF00F5D4, 0xFF9D4EDD, 0xFF0A0A2A]),
    albums: [
      _alb('orb-pixel', 'Pixel Rain', 2020, CoverStyle.grid,
          [0xFF00BBF9, 0xFF00F5D4, 0xFF1B1B3A], [
        'Boot Sequence',
        'Chuva de Pixels',
        'Neon Highway',
        'Cache Quente',
        'Glitch no Coração',
        'Ctrl+Alt+Sonho',
        'Shutdown'
      ]),
      _alb('orb-zero', 'Zero Gravity Club', 2022, CoverStyle.orbit,
          [0xFF9D4EDD, 0xFFFEE440, 0xFF240046], [
        'Decolagem',
        'Clube da Gravidade Zero',
        'Flutuar',
        'Satélite Dançante',
        'Anel de Saturno',
        'Pouso Suave'
      ]),
      _alb('orb-sat', 'Satélite 9', 2025, CoverStyle.aurora,
          [0xFF06D6A0, 0xFF118AB2, 0xFF073B4C], [
        'Sinal Fraco',
        'Órbita Baixa',
        'Transmissão',
        'Eclipse de Rádio',
        'Ruído Branco',
        'Retorno ao Solo',
        'Última Frequência'
      ]),
    ],
  ),
  Artist(
    id: 'casa',
    name: 'Casa de Vidro',
    genre: 'Folk indie',
    city: 'Belo Horizonte',
    tagline: 'Violão, chuva e janelas abertas',
    listeners: 1300,
    style: CoverStyle.mountains,
    palette: _pal([0xFF2A9D8F, 0xFFE9C46A, 0xFF1D3B45]),
    albums: [
      _alb('casa-janela', 'Janela Aberta', 2019, CoverStyle.mountains,
          [0xFF2A9D8F, 0xFFE9C46A, 0xFF264653], [
        'Café Frio',
        'Janela Aberta',
        'Estrada de Terra',
        'Varal',
        'Cartas não Enviadas',
        'Domingo Longo'
      ]),
      _alb('casa-chuva', 'Chuva de Verão', 2021, CoverStyle.stripes,
          [0xFF457B9D, 0xFFA8DADC, 0xFF1D3557], [
        'Primeira Gota',
        'Telhado de Zinco',
        'Cheiro de Terra',
        'Guarda-chuva Azul',
        'Poças',
        'Arco-íris Torto',
        'Estiagem'
      ]),
      _alb('casa-ninho', 'Ninho', 2023, CoverStyle.bloom,
          [0xFFE76F51, 0xFFF4A261, 0xFF2A5D54], [
        'Galho',
        'Pena',
        'Ovo de Luz',
        'Voo Curto',
        'Casa na Árvore',
        'Ninho Vazio'
      ]),
    ],
  ),
  Artist(
    id: 'marques',
    name: 'Marquês Noir',
    genre: 'Jazz fumê',
    city: 'Rio de Janeiro',
    tagline: 'Madrugada, fumaça e contrabaixo',
    listeners: 890,
    style: CoverStyle.diamonds,
    palette: _pal([0xFFFFB703, 0xFFFB8500, 0xFF15110E]),
    albums: [
      _alb('marq-blue', 'Blue Hour', 2018, CoverStyle.diamonds,
          [0xFF3A86FF, 0xFFFFB703, 0xFF0D1B2A], [
        'Hora Azul',
        'Saxofone na Chuva',
        'Piano Bar 2AM',
        'Contrabaixo',
        'Fumaça',
        'Último Set',
        'Bis'
      ]),
      _alb('marq-contra', 'Contratempo', 2020, CoverStyle.mosaic,
          [0xFFFFB703, 0xFFFB5607, 0xFF14110F], [
        'Compasso Quebrado',
        'Síncope',
        'Swing de Esquina',
        'Vassourinha',
        'Pausa Longa',
        'Tempo Torto'
      ]),
      _alb('marq-ouro', 'Cinza e Ouro', 2024, CoverStyle.stripes,
          [0xFFFFD166, 0xFF8D99AE, 0xFF1B1B1E], [
        'Ouro Velho',
        'Cinzeiro de Cristal',
        'Solo de Trompete',
        'Baile de Máscaras',
        'Madrugada Dourada',
        'Cortina'
      ]),
    ],
  ),
  Artist(
    id: 'tropi',
    name: 'Tropicália Cyborg',
    genre: 'Tropical futurismo',
    city: 'Salvador',
    tagline: 'Tambores analógicos, circuitos tropicais',
    listeners: 1750,
    style: CoverStyle.bloom,
    palette: _pal([0xFFB5FF3C, 0xFFFF2E93, 0xFF0B3D2E]),
    albums: [
      _alb('tropi-cibrido', 'Cíbrido', 2022, CoverStyle.bloom,
          [0xFFB5FF3C, 0xFFFF2E93, 0xFF0B3D2E], [
        'Nascer Binário',
        'Palmeira de Silício',
        'Axé Quântico',
        'Fio Desencapado',
        'Marimba Digital',
        'Oferenda 2.0'
      ]),
      _alb('tropi-samba', 'Samba Binário', 2023, CoverStyle.grid,
          [0xFFFF2E93, 0xFFFFE066, 0xFF2D0A3F], [
        'Zero e Um',
        'Pandeiro de Neon',
        'Roda de Dados',
        'Cavaquinho Laser',
        'Feijoada Virtual',
        'Bloco do Algoritmo',
        'Cinzas de Quarta'
      ]),
      _alb('tropi-jardim', 'Jardim de Silício', 2025, CoverStyle.aurora,
          [0xFF80ED99, 0xFF38A3A5, 0xFF1B3A4B], [
        'Semente',
        'Raiz Óptica',
        'Orvalho Sintético',
        'Cipó de Cobre',
        'Colheita',
        'Estufa'
      ]),
    ],
  ),
  Artist(
    id: 'velvet',
    name: 'Velvet Hornet',
    genre: 'Garage rock',
    city: 'Porto Alegre',
    tagline: 'Riffs sujos, refrões grudentos',
    listeners: 2050,
    style: CoverStyle.stripes,
    palette: _pal([0xFFE63946, 0xFFF1FAEE, 0xFF1A1A1D]),
    albums: [
      _alb('vel-ferrao', 'Ferrão', 2017, CoverStyle.stripes,
          [0xFFE63946, 0xFFF1FAEE, 0xFF1D1D1F], [
        'Primeira Picada',
        'Garagem 12',
        'Pedal Fuzz',
        'Vespeiro',
        'Amplificador Quente',
        'Sem Volume'
      ]),
      _alb('vel-zumbido', 'Zumbido', 2019, CoverStyle.halftone,
          [0xFFFFBE0B, 0xFFE63946, 0xFF14213D], [
        'Zum',
        'Cordas Enferrujadas',
        'Dia de Show',
        'Palheta',
        'Distorção Doce',
        'Bateria Fantasma',
        'Eco de Palco'
      ]),
      _alb('vel-colmeia', 'Colmeia Elétrica', 2023, CoverStyle.sunset,
          [0xFFFF006E, 0xFFFFBE0B, 0xFF240046], [
        'Mel Ácido',
        'Rainha',
        'Operárias',
        'Favo de Voltagem',
        'Enxame',
        'Voo Final'
      ]),
    ],
  ),
  Artist(
    id: 'aurora',
    name: 'Aurora Boreal Quartet',
    genre: 'Câmara ambiente',
    city: 'Curitiba',
    tagline: 'Cordas lentas para dias de neblina',
    listeners: 640,
    style: CoverStyle.aurora,
    palette: _pal([0xFF48BFE3, 0xFF5E60CE, 0xFF0B132B]),
    albums: [
      _alb('aur-neblina', 'Neblina', 2020, CoverStyle.aurora,
          [0xFF72EFDD, 0xFF5E60CE, 0xFF0B132B], [
        'Primeira Luz',
        'Viola na Bruma',
        'Cello Lento',
        'Respiro',
        'Orvalho',
        'Manhã Branca'
      ]),
      _alb('aur-estacoes', 'Quatro Estações Frias', 2021, CoverStyle.waves,
          [0xFF4EA8DE, 0xFFC8B6FF, 0xFF1B263B], [
        'Outono Cinza',
        'Inverno I',
        'Inverno II',
        'Degelo',
        'Primavera Tímida',
        'Verão Distante',
        'Coda'
      ]),
      _alb('aur-silencio', 'Silêncio Mineral', 2024, CoverStyle.rings,
          [0xFF64DFDF, 0xFF6930C3, 0xFF03071E], [
        'Quartzo',
        'Ametista',
        'Eco de Caverna',
        'Pedra Lisa',
        'Geodo',
        'Pausa'
      ]),
    ],
  ),
  Artist(
    id: 'ferrugem',
    name: 'DJ Ferrugem',
    genre: 'Funk bass',
    city: 'Fortaleza',
    tagline: 'Grave que sacode a laje',
    listeners: 3600,
    style: CoverStyle.halftone,
    palette: _pal([0xFFFF6B35, 0xFFFFC857, 0xFF2A0E08]),
    albums: [
      _alb('fer-laje', 'Laje 808', 2021, CoverStyle.mosaic,
          [0xFFFF6B35, 0xFFFFC857, 0xFF1A0F0A], [
        'Subwoofer',
        'Laje Cheia',
        'Pancadão do Bairro',
        'Grave Profundo',
        'Cabo Desencapado',
        'Tamborzão Zero',
        'Fim de Noite'
      ]),
      _alb('fer-ferro', 'Ferro Velho', 2023, CoverStyle.grid,
          [0xFFD00000, 0xFFFFBA08, 0xFF1D0A0A], [
        'Sucata',
        'Parafuso Solto',
        'Ritmo de Soldador',
        'Ferrugem no Beat',
        'Reciclar',
        'Martelo'
      ]),
      _alb('fer-calor', 'Calor de Asfalto', 2025, CoverStyle.sunset,
          [0xFFF48C06, 0xFFDC2F02, 0xFF370617], [
        'Meio-Dia',
        'Miragem',
        'Chinelo Quente',
        'Sombra Curta',
        'Ventilador',
        'Pôr do Sol na Laje',
        'Chuva Rápida'
      ]),
    ],
  ),
];

final List<Album> kAlbums = [for (final a in kArtists) ...a.albums];
