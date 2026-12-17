# SAP Animation Lab

Laboratório de animações e navegações do **SondAudioPlay (SAP)**, em **Flutter/Dart**.
São **25 experiências reais e independentes** para navegar por **Artistas → Álbuns → Músicas**.
Todo o conteúdo é fictício e as capas são geradas por código (`CustomPainter`), sem imagens externas
e sem reprodução de áudio.

## Como executar

```bash
cd sap_animation_lab
flutter pub get
flutter run -d chrome      # ou: flutter run   (celular / emulador / desktop)
```

Requisitos: Flutter 3.x estável (Dart ≥ 3.0). O projeto usa só `package:flutter/material.dart`,
sem dependências externas. As fontes (Space Grotesk, Unbounded, Bebas Neue, Playfair Display e
Space Mono) estão em `assets/fonts`.

Para gerar o preview web que a casca React deste repositório incorpora (`public/lab`):

```bash
flutter build web --release --base-href /lab/ --no-web-resources-cdn --pwa-strategy=none
```

## Como usar o laboratório

- **Galeria**: cartões numerados com filtro por categoria.
- **Visualizador**: cada experiência abre numa área própria (moldura de celular).
  - `‹` `›` (ou as setas ← →): anterior / próxima experiência.
  - `↺` (ou a tecla **R**): reinicia a experiência atual do zero.
  - **Comparar**: mostra duas experiências lado a lado, cada uma com seus controles.
    Um toque longo num número da faixa inferior abre aquela experiência ao lado.
  - **Moldura**: alterna entre moldura de celular e área livre.
  - **Esc**: volta à galeria.
- A navegação do laboratório é feita por estado próprio (sem `Navigator`), então é independente das
  navegações demonstradas dentro de cada experiência (a 25 usa um `Navigator` aninhado com `Hero`).

## Estrutura

```
lib/
  main.dart                    # MaterialApp + comportamento de rolagem com mouse
  data/music_data.dart         # 8 artistas, 24 álbuns, 154 faixas fictícias
  widgets/
    artwork.dart               # capas/retratos procedurais (12 estilos) e disco de vinil
    common.dart                # SnapScroll, AnimatedRect, StaggerIn, TrackRow, tipografia...
  lab/
    animation_registry.dart    # lista das experiências (única integração necessária)
    lab_home.dart              # galeria + visualizador + comparação
  animations/
    animation_01.dart ... animation_25.dart   # uma experiência por arquivo
test/experiences_test.dart     # "monkey test" de todas as experiências
```

### Adicionar, trocar ou remover uma experiência

Cada `animation_NN.dart` expõe um widget (`AnimationNN`) e contém sua própria lógica de animação e
interação. Para incluir uma nova, crie o arquivo e acrescente um `LabExperience(...)` em
`lib/lab/animation_registry.dart`. Para remover, apague a entrada e o arquivo.

## As 25 experiências

| # | Experiência | Ideia |
|---|-------------|-------|
| 01 | Roda 3D de Capas | Anel em perspectiva (Matrix4) que gira e se reabre a cada nível |
| 02 | Floração de Artistas | Bolha que se expande em círculo; álbuns viram pétalas; faixas florescem ao redor |
| 03 | Luva do Disco | Álbuns deslizam para fora da capa do artista, como abas |
| 04 | Discos que se Reorganizam | Vinis giram o tempo todo e voam para novas posições |
| 05 | Container que Expande | A tela nasce do retângulo exato do cartão tocado |
| 06 | Túnel de Profundidade | Itens em hélice no eixo Z; mergulho atravessa a câmera |
| 07 | Espiral do Vinil | Itens percorrem o sulco em espiral de um disco |
| 08 | Estilhaço de Interface | `toImage` + grade de peças que voam e se remontam |
| 09 | Mapa de Painéis | Câmera 2D desliza em várias direções, com minimapa |
| 10 | Capa vira Ambiente | A capa cresce em círculo e vira cenário animado |
| 11 | Acordeão de Faixas | Bandas que se expandem e se subdividem |
| 12 | Caixote de LPs | Folhear discos; o escolhido gira (flip 3D) e mostra o verso |
| 13 | Cubo de Telas | Cubo de 4 faces que acompanha o dedo |
| 14 | Baralho de Artistas | Cartas arremessáveis, mão de álbuns em leque, carta que vira |
| 15 | Linha do Tempo Parallax | Discografia cronológica com capas em paralaxe (`Flow`) |
| 16 | Sistema Solar Musical | Zoom semântico: estrelas, planetas e luas em órbita |
| 17 | Sintonizador Retrô | Dial de rádio, botão rotativo, teclas de memória |
| 18 | Pilha de Folhas | Folhas empilhadas que seguem o dedo ao fechar |
| 19 | Favo Hexagonal | Onda de giros 3D a partir da célula tocada |
| 20 | Treemap com Zoom | Retângulos proporcionais que se subdividem |
| 21 | Bolhas Físicas | Gravidade, colisões, arremesso |
| 22 | Livro de Páginas | Páginas viram em torno da lombada |
| 23 | Cofre de Combinação | Três tambores simultâneos e porta de cofre |
| 24 | Persianas Giratórias | Lâminas giram em cascata (horizontal ao avançar, vertical ao voltar) |
| 25 | Voo do Herói | `Hero` + `Navigator` aninhado; a capa vira vinil durante o voo |

## Testes

```bash
flutter analyze
flutter test
```

`test/experiences_test.dart` monta cada experiência em três tamanhos de tela (330×640, 240×420 e 560×720),
com as fontes reais, e executa toques e arrastos aleatórios. Qualquer exceção, inclusive *overflow* de
layout, reprova o teste.
