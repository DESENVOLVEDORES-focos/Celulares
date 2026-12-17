import 'package:flutter/material.dart';

import '../animations/animation_01.dart';
import '../animations/animation_02.dart';
import '../animations/animation_03.dart';
import '../animations/animation_04.dart';
import '../animations/animation_05.dart';
import '../animations/animation_06.dart';
import '../animations/animation_07.dart';
import '../animations/animation_08.dart';
import '../animations/animation_09.dart';
import '../animations/animation_10.dart';
import '../animations/animation_11.dart';
import '../animations/animation_12.dart';
import '../animations/animation_13.dart';
import '../animations/animation_14.dart';
import '../animations/animation_15.dart';
import '../animations/animation_16.dart';
import '../animations/animation_17.dart';
import '../animations/animation_18.dart';
import '../animations/animation_19.dart';
import '../animations/animation_20.dart';
import '../animations/animation_21.dart';
import '../animations/animation_22.dart';
import '../animations/animation_23.dart';
import '../animations/animation_24.dart';
import '../animations/animation_25.dart';

/// Metadados + construtor de uma experiência do laboratório.
/// Para remover/substituir uma experiência basta editar esta lista.
class LabExperience {
  final int number;
  final String title;
  final String subtitle;
  final String description;
  final String how;
  final String category;
  final List<String> tags;
  final Color accent;
  final IconData icon;
  final WidgetBuilder builder;

  const LabExperience({
    required this.number,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.how,
    required this.category,
    required this.tags,
    required this.accent,
    required this.icon,
    required this.builder,
  });

  String get code => number.toString().padLeft(2, '0');
}

final List<LabExperience> kExperiences = [
  LabExperience(
    number: 1,
    title: 'Roda 3D de Capas',
    subtitle: 'Uma roda em perspectiva que gira e se reabre a cada nível.',
    description:
        'Artistas, álbuns e músicas vivem em um anel tridimensional. Ao escolher um item, a roda gira, se dissolve e '
        'uma nova roda surge com o próximo nível. As faixas aparecem sob a capa do álbum.',
    how: 'Arraste (ou use a roda do mouse) para girar. Toque na capa da frente para entrar; toque numa lateral para trazê-la ao centro.',
    category: '3D',
    tags: ['Matrix4', 'perspectiva', 'SnapScroll', 'fling'],
    accent: const Color(0xFFFF4D6D),
    icon: Icons.view_carousel,
    builder: (_) => const Animation01(),
  ),
  LabExperience(
    number: 2,
    title: 'Floração de Artistas',
    subtitle: 'O artista desabrocha em álbuns; o álbum desabrocha em faixas.',
    description:
        'Bolhas flutuantes representam os artistas. Ao tocar, a bolha se expande até preencher a tela e os álbuns '
        'brotam do centro como pétalas. As faixas florescem em volta da capa escolhida.',
    how: 'Toque numa bolha, depois num álbum-pétala. Toque nos pontos ao redor da capa para escolher a faixa. O botão voltar fecha a flor.',
    category: 'Expansão',
    tags: ['círculo expansivo', 'elasticOut', 'radial'],
    accent: const Color(0xFFFF9E64),
    icon: Icons.local_florist,
    builder: (_) => const Animation02(),
  ),
  LabExperience(
    number: 3,
    title: 'Luva do Disco',
    subtitle: 'Os álbuns deslizam para fora da capa do artista.',
    description:
        'Cada artista é uma luva (sleeve) de vinil. Ao abri-la, os álbuns surgem de dentro, escalonados como abas '
        'de uma pasta. O álbum escolhido sobe e revela o tracklist enquanto a luva desce.',
    how: 'Deslize as luvas lateralmente, toque numa para abrir; toque numa aba de álbum para puxar o disco.',
    category: 'Metáfora',
    tags: ['PageView', 'camadas', 'clip'],
    accent: const Color(0xFFE9C46A),
    icon: Icons.inventory_2,
    builder: (_) => const Animation03(),
  ),
  LabExperience(
    number: 4,
    title: 'Discos que se Reorganizam',
    subtitle: 'Vinis giram sem parar e voam para novas posições.',
    description:
        'Todos os discos continuam girando enquanto a interface se reorganiza: ao escolher um artista os demais '
        'discos escorregam para o canto e os álbuns nascem do disco escolhido.',
    how: 'Toque num disco para reorganizar a tela. Toque no disco-título para voltar um nível.',
    category: 'Transição',
    tags: ['AnimatedRect', 'vinil', 'stagger'],
    accent: const Color(0xFF9D4EDD),
    icon: Icons.album,
    builder: (_) => const Animation04(),
  ),
  LabExperience(
    number: 5,
    title: 'Container que Expande',
    subtitle: 'A tela nasce do próprio cartão tocado.',
    description:
        'Transformação de contêiner: o cartão selecionado cresce a partir da sua posição exata até ocupar toda a '
        'tela, o conteúdo novo surge dentro dele e, ao voltar, ele se recolhe ao lugar de origem.',
    how: 'Toque num cartão de artista, depois num álbum. Use o X (ou o botão voltar) para recolher a camada.',
    category: 'Expansão',
    tags: ['Rect.lerp', 'GlobalKey', 'camadas'],
    accent: const Color(0xFF4CC9F0),
    icon: Icons.open_in_full,
    builder: (_) => const Animation05(),
  ),
  LabExperience(
    number: 6,
    title: 'Túnel de Profundidade',
    subtitle: 'Voe pelo eixo Z e mergulhe no item escolhido.',
    description:
        'Itens dispostos em hélice ao longo da profundidade. Rolar avança a câmera; mergulhar no foco faz tudo '
        'passar voando pela tela e um novo túnel surge à frente. Voltar recua a câmera.',
    how: 'Arraste na vertical (ou use a roda do mouse) para voar. Toque no item em foco para mergulhar.',
    category: 'Espacial',
    tags: ['eixo Z', 'projeção', 'estrelas'],
    accent: const Color(0xFF00F5D4),
    icon: Icons.filter_center_focus,
    builder: (_) => const Animation06(),
  ),
  LabExperience(
    number: 7,
    title: 'Espiral do Vinil',
    subtitle: 'Itens viajam pelo sulco de um disco rumo ao centro.',
    description:
        'Os itens percorrem uma espiral arquimediana como o sulco de um LP. A agulha fixa no topo marca o item em '
        'foco; ao entrar, o disco gira uma volta e os sulcos se reorganizam com o próximo nível.',
    how: 'Arraste para girar o disco e levar outro item até a agulha. Toque no item sob a agulha para entrar.',
    category: 'Orbital',
    tags: ['CustomPainter', 'espiral', 'trajetória'],
    accent: const Color(0xFFFEE440),
    icon: Icons.rotate_right,
    builder: (_) => const Animation07(),
  ),
  LabExperience(
    number: 8,
    title: 'Estilhaço de Interface',
    subtitle: 'A tela se desmonta em peças e se remonta já no novo nível.',
    description:
        'A interface é fotografada, quebrada em uma grade de peças que voam a partir do ponto do toque e, em seguida, '
        'a nova tela se monta de volta peça por peça.',
    how: 'Toque em qualquer item para ver a tela se despedaçar e remontar. Use o botão voltar para o efeito inverso.',
    category: 'Transição',
    tags: ['toImage', 'drawImageRect', 'grade'],
    accent: const Color(0xFFF72585),
    icon: Icons.grid_view,
    builder: (_) => const Animation08(),
  ),
  LabExperience(
    number: 9,
    title: 'Mapa de Painéis',
    subtitle: 'Cada nível fica numa direção: câmera deslizando num mapa.',
    description:
        'Artistas ficam num eixo horizontal, álbuns descem na vertical e as músicas ficam à direita. Uma câmera '
        'desliza entre painéis e um minimapa mostra onde você está.',
    how: 'Deslize na direção indicada pelas setas ou use os botões: ↑ ↓ ← →. O minimapa também é clicável.',
    category: 'Painéis',
    tags: ['câmera 2D', 'minimapa', 'swipe'],
    accent: const Color(0xFF80ED99),
    icon: Icons.map,
    builder: (_) => const Animation09(),
  ),
  LabExperience(
    number: 10,
    title: 'Capa vira Ambiente',
    subtitle: 'A arte do álbum se expande até virar o cenário.',
    description:
        'Ao abrir um álbum, a própria capa cresce em círculo, ganha movimento e toma conta da tela como um ambiente '
        'vivo. As faixas flutuam como bolhas de vidro dentro dele.',
    how: 'Escolha um artista no topo, toque num álbum e depois numa bolha de faixa para "tocar".',
    category: 'Imersivo',
    tags: ['circular reveal', 'CoverPainter', 'phase'],
    accent: const Color(0xFF5E60CE),
    icon: Icons.blur_on,
    builder: (_) => const Animation10(),
  ),
  LabExperience(
    number: 11,
    title: 'Acordeão de Faixas',
    subtitle: 'Bandas que se expandem e se subdividem.',
    description:
        'Artistas são bandas horizontais empilhadas. A escolhida se estica e mostra seus álbuns; o álbum escolhido '
        'se estica de novo e revela o tracklist. As outras bandas se comprimem sem sair da tela.',
    how: 'Toque numa banda para expandir; toque nos álbuns; toque numa banda comprimida para trocar de artista.',
    category: 'Expansão',
    tags: ['AnimatedContainer', 'flex', 'layout'],
    accent: const Color(0xFFFB5607),
    icon: Icons.view_week,
    builder: (_) => const Animation11(),
  ),
  LabExperience(
    number: 12,
    title: 'Caixote de LPs',
    subtitle: 'Folheie discos e puxe um para fora; ele vira para mostrar o verso.',
    description:
        'Um caixote de discos em perspectiva: arraste para folhear. O disco escolhido é puxado para cima e, nos '
        'álbuns, gira 180° para exibir o tracklist impresso no verso.',
    how: 'Arraste na vertical para folhear. Toque no disco da frente para puxá-lo; no verso toque em "Guardar".',
    category: '3D',
    tags: ['flip 3D', 'rotateX', 'crate digging'],
    accent: const Color(0xFFFFB703),
    icon: Icons.library_music,
    builder: (_) => const Animation12(),
  ),
  LabExperience(
    number: 13,
    title: 'Cubo de Telas',
    subtitle: 'Quatro faces: artistas, álbuns, músicas e player.',
    description:
        'Um cubo de verdade com uma tela em cada face. Você gira o cubo arrastando — ele acompanha o dedo — e ' +
            'encaixa na face seguinte ou volta para a anterior.',
    how: 'Toque em um item para girar à face seguinte. Arraste para a direita para voltar (o cubo segue o dedo).',
    category: '3D',
    tags: ['cubo', 'rotateY', 'arrasto'],
    accent: const Color(0xFF3A86FF),
    icon: Icons.view_in_ar,
    builder: (_) => const Animation13(),
  ),
  LabExperience(
    number: 14,
    title: 'Baralho de Artistas',
    subtitle: 'Cartas para arremessar; a escolhida distribui a mão de álbuns.',
    description:
        'Os artistas são um baralho: arremesse a carta do topo para o lado e a próxima assume. Toque na carta para '
        'distribuir os álbuns em leque; ao escolher um, a carta vira e mostra as faixas no verso.',
    how: 'Arraste a carta do topo; toque nela para abrir a mão. Toque numa carta de álbum para virá-la.',
    category: 'Gestual',
    tags: ['drag', 'flip', 'leque'],
    accent: const Color(0xFFEF476F),
    icon: Icons.style,
    builder: (_) => const Animation14(),
  ),
  LabExperience(
    number: 15,
    title: 'Linha do Tempo Parallax',
    subtitle: 'Discografia em cronologia com capas em paralaxe.',
    description:
        'Uma faixa de avatares escolhe o artista e a discografia se reconstrói em uma linha do tempo vertical. As '
        'capas se deslocam em paralaxe com a rolagem; tocar num álbum o abre no próprio lugar.',
    how: 'Escolha um avatar no topo, role a linha do tempo e toque num álbum para expandir as faixas.',
    category: 'Rolagem',
    tags: ['Flow', 'parallax', 'AnimatedSize'],
    accent: const Color(0xFF06D6A0),
    icon: Icons.timeline,
    builder: (_) => const Animation15(),
  ),
  LabExperience(
    number: 16,
    title: 'Sistema Solar Musical',
    subtitle: 'Zoom semântico: artistas são estrelas, álbuns planetas, faixas luas.',
    description:
        'Um universo contínuo com câmera que acompanha os corpos em órbita. Ao tocar numa estrela a câmera voa até '
        'ela e os álbuns surgem em órbita; ao tocar num planeta as faixas viram luas.',
    how: 'Toque numa estrela, depois num planeta. Toque numa lua para destacar a faixa. Botão voltar afasta a câmera.',
    category: 'Espacial',
    tags: ['Ticker', 'câmera', 'órbitas'],
    accent: const Color(0xFFFFD166),
    icon: Icons.public,
    builder: (_) => const Animation16(),
  ),
  LabExperience(
    number: 17,
    title: 'Sintonizador Retrô',
    subtitle: 'Dial de rádio, botão rotativo e teclas de memória.',
    description:
        'Uma interface analógica: arraste o ponteiro pelo dial para sintonizar artistas (com chiado entre as '
        'estações), gire o botão para escolher o álbum e aperte as teclas de memória para escolher a faixa.',
    how: 'Arraste o ponteiro no dial até travar numa estação; gire o botão com o dedo; pressione as teclas.',
    category: 'Retrô',
    tags: ['skeuomorfismo', 'gesto circular', 'ruído'],
    accent: const Color(0xFFFF9F1C),
    icon: Icons.radio,
    builder: (_) => const Animation17(),
  ),
  LabExperience(
    number: 18,
    title: 'Pilha de Folhas',
    subtitle: 'Cada nível é uma folha que sobe e empurra a anterior para trás.',
    description:
        'Folhas modais empilhadas: a tela anterior recua, escurece e ganha cantos arredondados enquanto a nova '
        'folha sobe. Arraste a folha para baixo para dispensá-la com o dedo acompanhando o movimento.',
    how: 'Toque num artista e num álbum. Arraste a alça das folhas para baixo para fechá-las.',
    category: 'Painéis',
    tags: ['bottom sheet', 'drag', 'escala'],
    accent: const Color(0xFF8338EC),
    icon: Icons.layers,
    builder: (_) => const Animation18(),
  ),
  LabExperience(
    number: 19,
    title: 'Favo Hexagonal',
    subtitle: 'Hexágonos viram em onda a partir do ponto tocado.',
    description:
        'Uma colmeia de hexágonos. Ao tocar numa célula, uma onda de giros 3D se propaga a partir dela: cada '
        'hexágono vira e revela o conteúdo do próximo nível com atraso proporcional à distância.',
    how: 'Toque num hexágono para propagar a onda. O hexágono-central serve de botão voltar.',
    category: 'Transição',
    tags: ['onda', 'ClipPath', 'flip por atraso'],
    accent: const Color(0xFFFFBE0B),
    icon: Icons.hexagon,
    builder: (_) => const Animation19(),
  ),
  LabExperience(
    number: 20,
    title: 'Treemap com Zoom',
    subtitle: 'Retângulos proporcionais que se subdividem ao entrar.',
    description:
        'Artistas, álbuns e faixas desenhados como um treemap proporcional (ouvintes, execuções). A câmera dá zoom '
        'no retângulo escolhido, que se subdivide no próximo nível.',
    how: 'Toque num retângulo para dar zoom; toque numa faixa para destacá-la. Use o botão voltar para afastar.',
    category: 'Dados',
    tags: ['treemap', 'zoom', 'CustomPainter'],
    accent: const Color(0xFF2EC4B6),
    icon: Icons.dashboard,
    builder: (_) => const Animation20(),
  ),
  LabExperience(
    number: 21,
    title: 'Bolhas Físicas',
    subtitle: 'Corpos que colidem, quicam e se arremessam.',
    description:
        'Uma pequena simulação de física: bolhas com gravidade, colisão entre si e com as paredes. Estoure uma '
        'bolha e seus filhos explodem dela. Dá para arremessar qualquer bolha.',
    how: 'Arraste e solte para arremessar; toque rápido para estourar/entrar. Há botões de gravidade e de sacudir.',
    category: 'Físico',
    tags: ['Ticker', 'colisão', 'gravidade'],
    accent: const Color(0xFF00BBF9),
    icon: Icons.bubble_chart,
    builder: (_) => const Animation21(),
  ),
  LabExperience(
    number: 22,
    title: 'Livro de Páginas',
    subtitle: 'Virar a página para trocar de artista, álbum ou faixa.',
    description:
        'Um livro em perspectiva: cada artista é uma página e cada álbum um capítulo. A página vira em torno da '
        'lombada, com sombra dinâmica sobre a página de baixo.',
    how: 'Arraste para os lados para folhear artistas. Toque num álbum no índice para virar para o capítulo.',
    category: 'Metáfora',
    tags: ['page flip', 'rotateY', 'sombra'],
    accent: const Color(0xFFE76F51),
    icon: Icons.menu_book,
    builder: (_) => const Animation22(),
  ),
  LabExperience(
    number: 23,
    title: 'Cofre de Combinação',
    subtitle: 'Três tambores simultâneos formam a combinação.',
    description:
        'Artistas, álbuns e faixas aparecem ao mesmo tempo em três tambores de roleta. Girar um tambor atualiza '
        'os seguintes (que giram sozinhos). Ao confirmar, a porta do cofre se abre revelando a escolha.',
    how: 'Gire cada tambor com o dedo/mouse. Toque em "Abrir" para abrir a porta do cofre; toque de novo para fechar.',
    category: 'Retrô',
    tags: ['ListWheelScrollView', 'tambores', 'porta'],
    accent: const Color(0xFFCDB4DB),
    icon: Icons.lock_open,
    builder: (_) => const Animation23(),
  ),
  LabExperience(
    number: 24,
    title: 'Persianas Giratórias',
    subtitle: 'Lâminas giram em cascata e revelam o próximo nível.',
    description:
        'A tela é fatiada em lâminas que giram uma após a outra: uma face mostra o nível atual, a outra o próximo. '
        'Ao avançar as lâminas giram na horizontal; ao voltar, na vertical.',
    how: 'Toque em itens para avançar (lâminas horizontais) e use "Voltar" para o giro inverso (verticais).',
    category: 'Transição',
    tags: ['fatias', 'rotateX/Y', 'cascata'],
    accent: const Color(0xFF90E0EF),
    icon: Icons.view_agenda,
    builder: (_) => const Animation24(),
  ),
  LabExperience(
    number: 25,
    title: 'Voo do Herói',
    subtitle: 'Hero + Navigator: a capa viaja de uma tela para outra virando vinil.',
    description:
        'Usa um Navigator aninhado com Hero. A capa voa entre as telas e, durante o voo, se transforma num vinil '
        'girando (flightShuttleBuilder). As rotas têm transições próprias.',
    how: 'Toque num artista, depois num álbum. Use o botão voltar do app ou o gesto de voltar para ver o voo inverso.',
    category: 'Hero',
    tags: ['Hero', 'Navigator', 'flightShuttleBuilder'],
    accent: const Color(0xFFF15BB5),
    icon: Icons.flight_takeoff,
    builder: (_) => const Animation25(),
  ),
];
