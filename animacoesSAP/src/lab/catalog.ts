/**
 * Catálogo das experiências implementadas em Flutter/Dart (sap_animation_lab/lib/animations).
 * É usado apenas pela tela de fallback desta casca web; a fonte da verdade é
 * sap_animation_lab/lib/lab/animation_registry.dart.
 */
export interface CatalogItem {
  n: number;
  title: string;
  category: string;
  idea: string;
}

export const catalog: CatalogItem[] = [
  { n: 1, title: "Roda 3D de Capas", category: "3D", idea: "Anel em perspectiva que gira e se reabre a cada nível." },
  { n: 2, title: "Floração de Artistas", category: "Expansão", idea: "Bolhas que desabrocham em álbuns e faixas." },
  { n: 3, title: "Luva do Disco", category: "Metáfora", idea: "Álbuns deslizam para fora da capa do artista." },
  { n: 4, title: "Discos que se Reorganizam", category: "Transição", idea: "Vinis girando que voam para novas posições." },
  { n: 5, title: "Container que Expande", category: "Expansão", idea: "A tela nasce do retângulo exato do cartão tocado." },
  { n: 6, title: "Túnel de Profundidade", category: "Espacial", idea: "Voo pelo eixo Z e mergulho no item escolhido." },
  { n: 7, title: "Espiral do Vinil", category: "Orbital", idea: "Itens percorrem o sulco de um disco." },
  { n: 8, title: "Estilhaço de Interface", category: "Transição", idea: "A tela se desmonta em peças e se remonta." },
  { n: 9, title: "Mapa de Painéis", category: "Painéis", idea: "Câmera desliza em várias direções, com minimapa." },
  { n: 10, title: "Capa vira Ambiente", category: "Imersivo", idea: "A arte do álbum cresce até virar o cenário." },
  { n: 11, title: "Acordeão de Faixas", category: "Expansão", idea: "Bandas que se expandem e se subdividem." },
  { n: 12, title: "Caixote de LPs", category: "3D", idea: "Folheie discos; o escolhido vira e mostra o verso." },
  { n: 13, title: "Cubo de Telas", category: "3D", idea: "Cubo de quatro faces que acompanha o dedo." },
  { n: 14, title: "Baralho de Artistas", category: "Gestual", idea: "Cartas arremessáveis e mão de álbuns em leque." },
  { n: 15, title: "Linha do Tempo Parallax", category: "Rolagem", idea: "Discografia cronológica com capas em paralaxe." },
  { n: 16, title: "Sistema Solar Musical", category: "Espacial", idea: "Zoom semântico: estrelas, planetas e luas." },
  { n: 17, title: "Sintonizador Retrô", category: "Retrô", idea: "Dial de rádio, botão rotativo e teclas de memória." },
  { n: 18, title: "Pilha de Folhas", category: "Painéis", idea: "Folhas empilhadas que seguem o dedo ao fechar." },
  { n: 19, title: "Favo Hexagonal", category: "Transição", idea: "Onda de giros 3D a partir da célula tocada." },
  { n: 20, title: "Treemap com Zoom", category: "Dados", idea: "Retângulos proporcionais que se subdividem." },
  { n: 21, title: "Bolhas Físicas", category: "Físico", idea: "Gravidade, colisões e arremesso com o dedo." },
  { n: 22, title: "Livro de Páginas", category: "Metáfora", idea: "Páginas viram em torno da lombada." },
  { n: 23, title: "Cofre de Combinação", category: "Retrô", idea: "Três tambores e uma porta de cofre que abre." },
  { n: 24, title: "Persianas Giratórias", category: "Transição", idea: "Lâminas giram em cascata e revelam o próximo nível." },
  { n: 25, title: "Voo do Herói", category: "Hero", idea: "Hero + Navigator: a capa voa e vira vinil." },
];
