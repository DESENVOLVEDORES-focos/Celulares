import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'package:meu_ipod_app/servicos/config_app.dart';

// ==========================================================
// PÁGINA: MODO DE NAVEGAÇÃO DA BIBLIOTECA
//
// Para adicionar um novo modo:
//   1. inclua um item em `modosNavegacao` abaixo;
//   2. trate o id novo no switch de
//      tela_ipod_completo.dart (_biblioteca).
// A escolha é salva por ConfigApp e mantida ao reabrir.
//
// Os "Modelo NN" são os modos do Laboratório de Animações
// (animacoesSAP). Cada um tem um desenho de referência
// (cena em Dart evocando a animação) na cor real da
// experiência original (animation_registry.dart da coleção).
// Ainda não implementados: selecionam e ficam marcados,
// e a biblioteca cai no carrossel atual (fallback do
// switch em tela_ipod_completo.dart).
// ==========================================================

/// Um modo de navegação da biblioteca.
/// `numero`/`cor` só existem nos modos do laboratório
/// (desenho de referência + identificação numérica).
class ModoNavegacao {
  final String id;
  final String nome;
  final int? numero;
  final Color? cor;

  const ModoNavegacao({
    required this.id,
    required this.nome,
    this.numero,
    this.cor,
  });
}

class PaginaModoNavegacao extends StatelessWidget {
  const PaginaModoNavegacao({super.key});

  // Registro dos modos de navegação da biblioteca:
  // os três originais + os quinze do laboratório.
  static const List<ModoNavegacao> modosNavegacao = [
    ModoNavegacao(
      id: 'carrossel_horizontal',
      nome: 'Launcher de carrossel horizontal',
    ),
    ModoNavegacao(
      id: 'carrossel_vertical',
      nome: 'Launcher de carrossel vertical',
    ),
    ModoNavegacao(
      id: 'modelo_padrao',
      nome: 'Modelo padrão',
    ),

    // ---- Laboratório de Animações (SAP) —15 modelos ----
    ModoNavegacao(
      id: 'lab_05',
      nome: 'Container que Expande',
      numero: 5,
      cor: Color(0xFF4CC9F0),
    ),
    ModoNavegacao(
      id: 'lab_06',
      nome: 'Túnel de Profundidade',
      numero: 6,
      cor: Color(0xFF00F5D4),
    ),
    ModoNavegacao(
      id: 'lab_07',
      nome: 'Espiral do Vinil',
      numero: 7,
      cor: Color(0xFFFEE440),
    ),
    ModoNavegacao(
      id: 'lab_10',
      nome: 'Capa vira Ambiente',
      numero: 10,
      cor: Color(0xFF5E60CE),
    ),
    ModoNavegacao(
      id: 'lab_12',
      nome: 'Caixote de LPs',
      numero: 12,
      cor: Color(0xFFFFB703),
    ),
    ModoNavegacao(
      id: 'lab_13',
      nome: 'Cubo de Telas',
      numero: 13,
      cor: Color(0xFF3A86FF),
    ),
    ModoNavegacao(
      id: 'lab_15',
      nome: 'Linha do Tempo Parallax',
      numero: 15,
      cor: Color(0xFF06D6A0),
    ),
    ModoNavegacao(
      id: 'lab_16',
      nome: 'Sistema Solar Musical',
      numero: 16,
      cor: Color(0xFFFFD166),
    ),
    ModoNavegacao(
      id: 'lab_17',
      nome: 'Sintonizador Retrô',
      numero: 17,
      cor: Color(0xFFFF9F1C),
    ),
    ModoNavegacao(
      id: 'lab_18',
      nome: 'Pilha de Folhas',
      numero: 18,
      cor: Color(0xFF8338EC),
    ),
    ModoNavegacao(
      id: 'lab_19',
      nome: 'Favo Hexagonal',
      numero: 19,
      cor: Color(0xFFFFBE0B),
    ),
    ModoNavegacao(
      id: 'lab_21',
      nome: 'Bolhas Físicas',
      numero: 21,
      cor: Color(0xFF00BBF9),
    ),
    ModoNavegacao(
      id: 'lab_22',
      nome: 'Livro de Páginas',
      numero: 22,
      cor: Color(0xFFE76F51),
    ),
    ModoNavegacao(
      id: 'lab_23',
      nome: 'Cofre de Combinação',
      numero: 23,
      cor: Color(0xFFCDB4DB),
    ),
    ModoNavegacao(
      id: 'lab_25',
      nome: 'Voo do Herói',
      numero: 25,
      cor: Color(0xFFF15BB5),
    ),
  ];

  /// Nome amigável do modo salvo (também usado pela
  /// página principal de Configurações, como resumo).
  static String nomeDoModo(String id) {
    for (final modo in modosNavegacao) {
      if (modo.id == id) {
        if (modo.numero == null) return modo.nome;
        return 'Modelo ${modo.numero.toString().padLeft(2, '0')}'
            ' — ${modo.nome}';
      }
    }
    return modosNavegacao.first.nome;
  }

  @override
  Widget build(BuildContext context) {
    final ConfigApp config = context.watch<ConfigApp>();

    return LayoutBuilder(
      builder: (context, restricoes) {
        // Lista com rolagem: os dezoito modos não cabem
        // todos em telas pequenas.
        final double altura =
            restricoes.maxHeight.isFinite
                ? restricoes.maxHeight
                : 460.0;
        final double maxLista =
            altura > 170
                ? (altura - 130).clamp(150.0, altura).toDouble()
                : altura;

        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Modo de navegação',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Como a biblioteca apresenta artistas, '
              'álbuns e músicas',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white.withOpacity(0.55),
                fontSize: 12.5,
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: 340,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: maxLista,
                ),
                child: ListView(
                  padding: EdgeInsets.zero,
                  shrinkWrap: true,
                  children: [
                    for (final modo in modosNavegacao)
                      _OpcaoNavegacao(
                        modo: modo,
                        selecionada:
                            config.modoNavegacao == modo.id,
                        aoEscolher: () =>
                            config.definirModoNavegacao(
                                modo.id),
                      ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

// Linha de opção no padrão visual do app: cartão de
// vidro com borda suave e destaque azul quando ativo.
// Nos modos do laboratório entra o desenho de referência
// (miniatura) + número do modelo.
class _OpcaoNavegacao extends StatelessWidget {
  const _OpcaoNavegacao({
    required this.modo,
    required this.selecionada,
    required this.aoEscolher,
  });

  final ModoNavegacao modo;
  final bool selecionada;
  final VoidCallback aoEscolher;

  @override
  Widget build(BuildContext context) {
    final int? numero = modo.numero;
    final Color cor = modo.cor ?? const Color(0xFF7DDCFF);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        HapticFeedback.lightImpact();
        aoEscolher();
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        decoration: BoxDecoration(
          color: Colors.white
              .withOpacity(selecionada ? 0.14 : 0.05),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selecionada
                ? const Color(0xFF7DDCFF)
                : Colors.white.withOpacity(0.14),
          ),
        ),
        child: numero == null
            // Três modos originais: linha exatamente como
            // sempre foi.
            ? Row(
                children: [
                  Expanded(
                    child: Text(
                      modo.nome,
                      style: TextStyle(
                        color: Colors.white.withOpacity(
                          selecionada ? 1.0 : 0.85,
                        ),
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (selecionada)
                    const Icon(
                      Icons.check_rounded,
                      color: Color(0xFF7DDCFF),
                      size: 18,
                    ),
                ],
              )
            // Modelos do laboratório: miniatura + número.
            : Row(
                children: [
                  _DesenhoReferencia(
                    numero: numero,
                    cor: cor,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Text(
                              'MODELO '
                              '${numero.toString().padLeft(2, '0')}',
                              style: TextStyle(
                                color: cor,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.6,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'em breve',
                              style: TextStyle(
                                color: Colors.white
                                    .withOpacity(0.38),
                                fontSize: 10.5,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 1),
                        Text(
                          modo.nome,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white.withOpacity(
                              selecionada ? 1.0 : 0.85,
                            ),
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (selecionada)
                    const Icon(
                      Icons.check_rounded,
                      color: Color(0xFF7DDCFF),
                      size: 18,
                    ),
                ],
              ),
      ),
    );
  }
}

// Miniatura de referência: a cena do laboratório desenhada
// em Dart (cada número = uma animação diferente), na cor
// real da experiência original.
class _DesenhoReferencia extends StatelessWidget {
  const _DesenhoReferencia({
    required this.numero,
    required this.cor,
  });

  final int numero;
  final Color cor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        color: cor.withOpacity(0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: cor.withOpacity(0.45),
        ),
      ),
      child: Center(
        child: CustomPaint(
          size: const Size(46, 46),
          painter: _PintorReferencia(numero, cor),
        ),
      ),
    );
  }
}

class _PintorReferencia extends CustomPainter {
  const _PintorReferencia(this.numero, this.cor);

  final int numero;
  final Color cor;

  @override
  void paint(Canvas canvas, Size s) {
    // Recorte na miniatura (algumas cenas passam da borda).
    canvas.save();
    canvas.clipRect(Offset.zero & s);

    final Offset c = Offset(s.width / 2, s.height / 2);
    final Paint cheio = Paint()..color = cor;
    final Paint traco = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..color = cor;

    RRect ret(double w, double h, [double raio = 4]) =>
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: c,
            width: w,
            height: h,
          ),
          Radius.circular(raio),
        );

    switch (numero) {
      //05 — Container que Expande: retângulo que cresce
      // a partir do cartão exato.
      case 5:
        final dims = [16.0, 28.0, 40.0];
        final opac = [1.0, 0.5, 0.26];
        for (int i = 2; i >= 0; i--) {
          canvas.drawRRect(
            ret(dims[i], dims[i] * 0.76),
            Paint()..color = cor.withOpacity(opac[i]),
          );
        }
        break;

      //06 — Túnel de Profundidade: voo pelo eixo Z.
      case 6:
        for (int i = 0; i < 4; i++) {
          final double lado = 40 - i * 10;
          canvas.drawRRect(
            ret(lado, lado),
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2
              ..color = cor.withOpacity(0.32 + i * 0.22),
          );
        }
        canvas.drawCircle(c, 2.5, cheio);
        break;

      //07 — Espiral do Vinil: sulcos e centro.
      case 7:
        for (int i = 0; i < 3; i++) {
          canvas.drawCircle(
            c,
            19 - i * 5,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.6
              ..color = cor.withOpacity(0.9 - i * 0.28),
          );
        }
        canvas.drawCircle(c, 4, cheio);
        canvas.drawCircle(
          c + const Offset(0, -14),
          2.4,
          Paint()..color = cor.withOpacity(0.95),
        );
        break;

      //10 — Capa vira Ambiente: a arte cresce até
      // ultrapassar o quadro.
      case 10:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: c,
              width: 58,
              height: 58,
            ),
            const Radius.circular(10),
          ),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..color = cor.withOpacity(0.4),
        );
        canvas.drawRRect(
          ret(26, 26, 6),
          Paint()..color = cor.withOpacity(0.95),
        );
        canvas.drawRRect(
          ret(38, 38, 8),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6
            ..color = cor.withOpacity(0.65),
        );
        break;

      //12 — Caixote de LPs: discos de lado e um virado.
      case 12:
        final caixa = RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(c.dx, c.dy + 6),
            width: 38,
            height: 24,
          ),
          const Radius.circular(4),
        );
        canvas.drawRRect(
          caixa,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.8
            ..color = cor.withOpacity(0.7),
        );
        for (int i = 0; i < 4; i++) {
          final double x = c.dx - 13 + i * 6.5;
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(
                center: Offset(x, c.dy - 4),
                width: 4,
                height: 17,
              ),
              const Radius.circular(2),
            ),
            Paint()
              ..color = cor.withOpacity(0.55 + i * 0.12),
          );
        }
        canvas.save();
        canvas.translate(c.dx + 12, c.dy - 6);
        canvas.rotate(0.5);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset.zero,
              width: 11,
              height: 16,
            ),
            const Radius.circular(2),
          ),
          Paint()..color = cor.withOpacity(0.95),
        );
        canvas.restore();
        break;

      //13 — Cubo de Telas: cubo isométrico.
      case 13:
        final topo = Path()
          ..moveTo(c.dx, c.dy - 15)
          ..lineTo(c.dx + 15, c.dy - 7)
          ..lineTo(c.dx, c.dy + 1)
          ..lineTo(c.dx - 15, c.dy - 7)
          ..close();
        final esq = Path()
          ..moveTo(c.dx - 15, c.dy - 7)
          ..lineTo(c.dx, c.dy + 1)
          ..lineTo(c.dx, c.dy + 16)
          ..lineTo(c.dx - 15, c.dy + 8)
          ..close();
        final dir = Path()
          ..moveTo(c.dx + 15, c.dy - 7)
          ..lineTo(c.dx, c.dy + 1)
          ..lineTo(c.dx, c.dy + 16)
          ..lineTo(c.dx + 15, c.dy + 8)
          ..close();
        canvas.drawPath(
          topo,
          Paint()..color = cor.withOpacity(0.95),
        );
        canvas.drawPath(
          esq,
          Paint()..color = cor.withOpacity(0.55),
        );
        canvas.drawPath(
          dir,
          Paint()..color = cor.withOpacity(0.78),
        );
        break;

      //15 — Linha do Tempo Parallax: camadas deslocadas.
      case 15:
        canvas.drawLine(
          Offset(4, c.dy),
          Offset(s.width - 4, c.dy),
          Paint()
            ..strokeWidth = 1.6
            ..color = cor.withOpacity(0.5),
        );
        final camadas = [
          [6.0, -11.0, 0.95],
          [18.0, 3.0, 0.6],
          [30.0, -8.0, 0.35],
        ];
        for (final l in camadas) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(l[0], c.dy + l[1], 11, 11),
              const Radius.circular(2.5),
            ),
            Paint()..color = cor.withOpacity(l[2]),
          );
        }
        break;

      //16 — Sistema Solar Musical: estrela, órbitas,
      // planetas.
      case 16:
        canvas.drawCircle(
          c,
          13,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.4
            ..color = cor.withOpacity(0.5),
        );
        canvas.drawCircle(
          c,
          20,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.2
            ..color = cor.withOpacity(0.32),
        );
        canvas.drawCircle(c, 5, cheio);
        canvas.drawCircle(
          c + const Offset(13, 0),
          3.2,
          Paint()..color = cor.withOpacity(0.9),
        );
        canvas.drawCircle(
          c + const Offset(-8, -18),
          2.4,
          Paint()..color = cor.withOpacity(0.75),
        );
        break;

      //17 — Sintonizador Retrô: dial, marcas e ponteiro.
      case 17:
        final arco = Path()
          ..addArc(
            Rect.fromCenter(
              center: Offset(c.dx, c.dy + 6),
              width: 36,
              height: 36,
            ),
            3.6,
            2.2,
          );
        canvas.drawPath(arco, traco);
        for (int i = 0; i < 5; i++) {
          final double ang = 3.7 + i * 0.5;
          final double x1 = c.dx + 21 * math.cos(ang);
          final double y1 = c.dy + 6 + 21 * math.sin(ang);
          final double x2 = c.dx + 16 * math.cos(ang);
          final double y2 = c.dy + 6 + 16 * math.sin(ang);
          canvas.drawLine(
            Offset(x1, y1),
            Offset(x2, y2),
            Paint()
              ..strokeWidth = 1.4
              ..color = cor.withOpacity(0.7),
          );
        }
        canvas.drawLine(
          c + const Offset(0, 6),
          Offset(
            c.dx + 11 * math.cos(4.9),
            c.dy + 6 + 11 * math.sin(4.9),
          ),
          Paint()
            ..strokeWidth = 2.4
            ..strokeCap = StrokeCap.round
            ..color = cor,
        );
        canvas.drawCircle(
          c + const Offset(0, 6),
          3,
          cheio,
        );
        break;

      //18 — Pilha de Folhas: folhas empilhadas.
      case 18:
        for (int i = 3; i >= 0; i--) {
          final dx = -14 + i * 4.5;
          final dy = -14 + i * 4.5;
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(
                c.dx + dx,
                c.dy + dy,
                26,
                17,
              ),
              const Radius.circular(3),
            ),
            Paint()
              ..style = i == 3
                  ? PaintingStyle.stroke
                  : PaintingStyle.fill
              ..strokeWidth = 1.6
              ..color = cor.withOpacity(0.35 + i * 0.2),
          );
        }
        break;

      //19 — Favo Hexagonal: células em onda.
      case 19:
        Path hexagono(Offset centro, double r) {
          final p = Path();
          for (int i = 0; i < 6; i++) {
            final double a =
                (60 * i - 90) * 3.14159265 / 180;
            final double x = centro.dx + r * math.cos(a);
            final double y = centro.dy + r * math.sin(a);
            if (i == 0) {
              p.moveTo(x, y);
            } else {
              p.lineTo(x, y);
            }
          }
          p.close();
          return p;
        }

        canvas.drawPath(
          hexagono(c, 11),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..color = cor.withOpacity(0.95),
        );
        canvas.drawPath(
          hexagono(
            c + Offset(-17, 9),
            10,
          ),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.7
            ..color = cor.withOpacity(0.6),
        );
        canvas.drawPath(
          hexagono(
            c + Offset(17, 9),
            10,
          ),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.7
            ..color = cor.withOpacity(0.6),
        );
        break;

      //21 — Bolhas Físicas: gravidade e colisões.
      case 21:
        final bolhas = [
          [13.0, 15.0, 9.5, 0.9],
          [31.0, 12.0, 6.0, 0.7],
          [29.0, 31.0, 8.0, 0.82],
          [10.0, 33.0, 5.0, 0.6],
          [22.0, 24.0, 3.4, 1.0],
        ];
        for (final b in bolhas) {
          canvas.drawCircle(
            Offset(b[0], b[1]),
            b[2],
            Paint()..color = cor.withOpacity(b[3]),
          );
        }
        break;

      //22 — Livro de Páginas: páginas em torno da
      // lombada.
      case 22:
        canvas.drawLine(
          Offset(c.dx, c.dy - 13),
          Offset(c.dx, c.dy + 13),
          Paint()
            ..strokeWidth = 2.4
            ..strokeCap = StrokeCap.round
            ..color = cor.withOpacity(0.95),
        );
        final esq = Path()
          ..moveTo(c.dx - 17, c.dy - 9)
          ..lineTo(c.dx - 2, c.dy - 5)
          ..lineTo(c.dx - 2, c.dy + 12)
          ..lineTo(c.dx - 17, c.dy + 8)
          ..close();
        final dir = Path()
          ..moveTo(c.dx + 17, c.dy - 9)
          ..lineTo(c.dx + 2, c.dy - 5)
          ..lineTo(c.dx + 2, c.dy + 12)
          ..lineTo(c.dx + 17, c.dy + 8)
          ..close();
        canvas.drawPath(
          esq,
          Paint()..color = cor.withOpacity(0.6),
        );
        canvas.drawPath(
          dir,
          Paint()..color = cor.withOpacity(0.9),
        );
        break;

      //23 — Cofre de Combinação: tambores e maçaneta.
      case 23:
        canvas.drawCircle(
          c,
          18,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.4
            ..color = cor.withOpacity(0.95),
        );
        canvas.drawCircle(
          c,
          11,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5
            ..color = cor.withOpacity(0.55),
        );
        for (int i = 0; i < 8; i++) {
          final double a = i * 3.14159265 / 4;
          canvas.drawLine(
            Offset(
              c.dx + 13.5 * math.cos(a),
              c.dy + 13.5 * math.sin(a),
            ),
            Offset(
              c.dx + 16.5 * math.cos(a),
              c.dy + 16.5 * math.sin(a),
            ),
            Paint()
              ..strokeWidth = 1.4
              ..color = cor.withOpacity(0.8),
          );
        }
        canvas.drawLine(
          c,
          Offset(c.dx + 8, c.dy - 8),
          Paint()
            ..strokeWidth = 3
            ..strokeCap = StrokeCap.round
            ..color = cor,
        );
        break;

      //25 — Voo do Herói: a capa voa e vira vinil.
      case 25:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(5, 5, 12, 12),
            const Radius.circular(2.5),
          ),
          Paint()..color = cor.withOpacity(0.95),
        );
        final voo = Path()
          ..moveTo(16, 13)
          ..quadraticBezierTo(30, 10, 31, 24);
        canvas.drawPath(
          voo,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.8
            ..strokeCap = StrokeCap.round
            ..color = cor.withOpacity(0.6),
        );
        canvas.drawCircle(
          Offset(32, 33),
          8.5,
          Paint()..color = cor.withOpacity(0.95),
        );
        canvas.drawCircle(
          Offset(32, 33),
          2.6,
          Paint()..color = const Color(0xFF12121A),
        );
        break;

      default:
        canvas.drawRRect(ret(30, 30), traco);
        break;
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(_PintorReferencia old) =>
      old.numero != numero || old.cor != cor;
}
