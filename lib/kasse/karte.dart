import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../detektei/filmplakat.dart';
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../stil/stil.dart';
import '../ui/als_bild.dart';

/// Was auf einer Eintrittskarte steht.
typedef Kartendruck = ({String film, String titel, String zeile, String leute, String dauer, String? womit});

/// Eine Eintrittskarte aus Papier. Den Abschnitt rechts reißt man ab, mit dem Finger oder der Maus; ein Tipp oder die
/// Eingabetaste tut dasselbe. Danach geht es hinein.
class Einlasskarte extends StatefulWidget {
  const Einlasskarte({super.key, required this.druck, required this.onEinlass, this.hoehe = 176, this.gesperrt = false});
  final Kartendruck druck;
  final VoidCallback onEinlass;
  final double hoehe;

  /// Eine andere Karte wird gerade abgerissen.
  final bool gesperrt;

  static const tinte = Color(0xFF2B1B24);

  @override
  State<Einlasskarte> createState() => _EinlasskarteState();
}

class _EinlasskarteState extends State<Einlasskarte> with SingleTickerProviderStateMixin {
  static const tinte = Einlasskarte.tinte, abschnitt = 58.0;

  /// Wie weit der Abschnitt ab ist: Bis [_naht] hält die Lochreihe, dahinter fliegt er davon.
  late final _riss = AnimationController(vsync: this, duration: const Duration(milliseconds: 420));
  static const _naht = 0.4;
  bool _ab = false;

  @override
  void dispose() {
    _riss.dispose();
    super.dispose();
  }

  void _zieh(DragUpdateDetails d) {
    if (_ab || widget.gesperrt) return;
    _riss.value = (_riss.value + d.delta.distance * (d.delta.dx + d.delta.dy >= 0 ? 1 : -1) / 170).clamp(0.0, 1.0);
    if (_riss.value >= _naht) _reisse();
  }

  void _lass() {
    if (!_ab) _riss.animateBack(0, curve: Curves.easeOutBack.flipped);
  }

  Future<void> _reisse() async {
    if (_ab || widget.gesperrt) return;
    _ab = true;
    Klang.instanz.spiele('karte_ab', laut: 0.9);
    if (!MBewegung.ruhig(context)) await _riss.forward().orCancel.catchError((_) {});
    if (mounted) widget.onEinlass();
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), d = widget.druck;
    return Semantics(
      container: true,
      button: true,
      label: '${d.titel}. ${d.zeile} ${[d.leute, d.dauer, ?d.womit].join(', ')}.',
      hint: l.kasse_einlass,
      onTap: _reisse,
      excludeSemantics: true,
      child: MTipp(
        onTap: _reisse,
        child: GestureDetector(
          onHorizontalDragUpdate: _zieh,
          onHorizontalDragEnd: (_) => _lass(),
          onHorizontalDragCancel: _lass,
          child: SizedBox(
            height: widget.hoehe,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  // Solange Kassandra redet, malt der Browser die ganze Seite neu: Die Karten liegen darum als Bild da.
                  child: AlsBild(
                    rand: 6,
                    child: CustomPaint(
                      painter: const Kartenpapier(rechts: true),
                      child: ClipPath(clipper: const Kartenrand(rechts: true), child: _haupt(context)),
                    ),
                  ),
                ),
                AnimatedBuilder(
                  animation: _riss,
                  builder: (_, kind) {
                    final t = _riss.value, los = ((t - _naht) / (1 - _naht)).clamp(0.0, 1.0);
                    return Opacity(
                      opacity: 1 - Curves.easeIn.transform(los) * 0.9,
                      child: Transform(
                        alignment: Alignment.bottomLeft,
                        transform: Matrix4.identity()
                          ..translateByDouble(t * 5 + los * 46, los * los * 60, 0, 1)
                          ..rotateZ(math.min(t, _naht) * 0.28 + los * 0.5),
                        child: kind,
                      ),
                    );
                  },
                  child: SizedBox(
                    width: abschnitt,
                    child: CustomPaint(
                      painter: const Kartenpapier(rechts: false),
                      child: Center(
                        child: RotatedBox(
                          quarterTurns: 1,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  l.kasse_einlass,
                                  textScaler: TextScaler.noScaling,
                                  style: MRohSchrift.titel.copyWith(fontSize: 25, height: 1, letterSpacing: 2.4, color: const Color(0xFFB3301F)),
                                ),
                                const SizedBox(width: 8),
                                const Icon(Icons.arrow_upward_rounded, size: 20, color: Color(0xFFB3301F)),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _haupt(BuildContext context) {
    final d = widget.druck, h = widget.hoehe, text = MSchrift.von(context).text.copyWith(color: tinte, fontSize: 15.5, height: 1.2);
    Widget angabe(IconData zeichen, String wort) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(zeichen, size: 16, color: const Color(0xFFB3301F)),
        const SizedBox(width: 5),
        Flexible(
          child: Text(wort, style: MRohSchrift.marke.copyWith(fontSize: 14.5, letterSpacing: 0.3, height: 1.15, color: tinte)),
        ),
      ],
    );
    return LayoutBuilder(
      builder: (context, box) {
        // Auf einer kleinen Karte geht der eine Satz zum Spiel vor: Womit gespielt wird, hat man eben erst gesagt.
        final bild = math.min(h * 0.56, box.maxWidth * 0.36), schmal = box.maxWidth < 230, eng = schmal || h < 180;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: bild,
              child: Plakatkunst(akte: d.film, breite: bild),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(13, 11, 14, 9),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Flexible(
                            flex: 3,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.topLeft,
                              child: ConstrainedBox(
                                constraints: BoxConstraints(maxWidth: math.max(150, box.maxWidth - bild - 27)),
                                child: MAktentitel(akte: d.film, titel: d.titel, groesse: math.min(34, h * 0.185), fugen: false, farbe: tinte, schatten: false),
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Flexible(
                            flex: 4,
                            child: _Satzweise(d.zeile, style: schmal ? text.copyWith(fontSize: 14.5) : text),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(spacing: 12, runSpacing: 2, children: [angabe(Icons.group_rounded, d.leute), angabe(Icons.schedule_rounded, d.dauer), if (d.womit case final womit? when !eng) angabe(Icons.devices_rounded, womit)]),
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

/// Zeigt so viele ganze Sätze, wie Platz haben. Nach „Mrs.“ geht ein Satz weiter. Nur ein einzelner zu langer Satz blendet unten aus.
class _Satzweise extends StatelessWidget {
  const _Satzweise(this.text, {required this.style});
  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final saetze = text.split(RegExp(r'(?<=[.!?])(?<!\b(?:Mr|Mrs|Dr)\.)\s+(?=[A-ZÄÖÜ])')), stift = TextPainter(textDirection: TextDirection.ltr, textScaler: MediaQuery.textScalerOf(context));
      var stil = style;
      bool passt() {
        stift
          ..text = TextSpan(text: saetze.join(' '), style: DefaultTextStyle.of(context).style.merge(stil))
          ..layout(maxWidth: box.maxWidth);
        return stift.height <= box.maxHeight;
      }

      while (saetze.length > 1 && !passt()) {
        saetze.removeLast();
      }
      // Ein einzelner Satz darf ein wenig kleiner werden, bevor er ausblendet.
      for (var kleiner = 1; kleiner <= 3 && !passt(); kleiner++) {
        stil = style.copyWith(fontSize: style.fontSize! * (1 - 0.055 * kleiner));
      }
      stift.dispose();
      return Text(saetze.join(' '), overflow: TextOverflow.fade, style: stil);
    },
  );
}

/// Der Umriss einer Kartenhälfte: außen gezackt, zur Naht hin zwei runde Kerben.
Path _umriss(Size s, {required bool rechts}) {
  const zacke = 4.0, kerbe = 9.0;
  final n = (s.height / 11).round(), h = s.height / n, aussen = rechts ? 0.0 : s.width, innen = rechts ? s.width : 0.0, ein = rechts ? zacke : -zacke;
  final p = Path()..moveTo(aussen + ein, 0);
  for (var i = 0; i < n; i++) {
    p.quadraticBezierTo(aussen - ein * 0.6, h * (i + 0.5), aussen + ein, h * (i + 1));
  }
  p
    ..lineTo(innen - (rechts ? kerbe : -kerbe), s.height)
    ..arcToPoint(Offset(innen, s.height - kerbe), radius: const Radius.circular(kerbe), clockwise: rechts)
    ..lineTo(innen, kerbe)
    ..arcToPoint(Offset(innen - (rechts ? kerbe : -kerbe), 0), radius: const Radius.circular(kerbe), clockwise: rechts)
    ..close();
  return p;
}

/// Schneidet den Inhalt einer Kartenhälfte zu.
class Kartenrand extends CustomClipper<Path> {
  const Kartenrand({required this.rechts});
  final bool rechts;
  @override
  Path getClip(Size size) => _umriss(size, rechts: rechts);
  @override
  bool shouldReclip(Kartenrand alt) => alt.rechts != rechts;
}

/// Das Papier einer Kartenhälfte, mit Schatten und Lochreihe.
class Kartenpapier extends CustomPainter {
  const Kartenpapier({required this.rechts});

  /// Liegt die Naht rechts?
  final bool rechts;

  @override
  void paint(Canvas c, Size s) {
    final u = _umriss(s, rechts: rechts), naht = rechts ? s.width - 0.5 : 0.5;
    c
      ..drawPath(u.shift(const Offset(0, 5)), Paint()..color = Colors.black.withValues(alpha: 0.32))
      ..drawPath(u, Paint()..shader = const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFFBF3E2), Color(0xFFEBDDC0)]).createShader(Offset.zero & s));
    final loch = Paint()
      ..color = const Color(0xFF8C7A62)
      ..strokeWidth = 1.6;
    for (var y = 14.0; y < s.height - 12; y += 9) {
      c.drawLine(Offset(naht, y), Offset(naht, y + 4.5), loch);
    }
    if (!rechts) {
      c.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTRB(9, 12, s.width - 11, s.height - 12), const Radius.circular(3)),
        Paint()
          ..color = const Color(0x55B3301F)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4,
      );
    }
  }

  @override
  bool shouldRepaint(Kartenpapier alt) => alt.rechts != rechts;
}

/// Die kleine Karte auf der Startseite: Wer sich nicht entscheiden kann, geht damit an die Abendkasse.
class Kassenmarke extends StatelessWidget {
  const Kassenmarke({super.key, required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return Semantics(
      container: true,
      button: true,
      label: l.start_kasse,
      hint: l.start_kasse_text,
      excludeSemantics: true,
      onTap: onTap,
      child: Tooltip(
        message: l.start_kasse_text,
        excludeFromSemantics: true,
        waitDuration: const Duration(milliseconds: 500),
        child: MTipp(
          onTap: onTap,
          child: CustomPaint(
            painter: const _Markenmaler(),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(17, 7, 19, 7),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.confirmation_number_rounded, size: 18, color: Color(0xFFB3301F)),
                  const SizedBox(width: 8),
                  Text(
                    l.start_kasse,
                    textScaler: TextScaler.noScaling,
                    style: MPapierSchrift.marke.copyWith(color: const Color(0xFF2B1B24), height: 1.1),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Markenmaler extends CustomPainter {
  const _Markenmaler();
  @override
  void paint(Canvas c, Size s) {
    const kerbe = Radius.circular(6);
    final m = s.height / 2,
        p = Path()
          ..lineTo(s.width, 0)
          ..lineTo(s.width, m - 6)
          ..arcToPoint(Offset(s.width, m + 6), radius: kerbe, clockwise: false)
          ..lineTo(s.width, s.height)
          ..lineTo(0, s.height)
          ..lineTo(0, m + 6)
          ..arcToPoint(Offset(0, m - 6), radius: kerbe, clockwise: false)
          ..close();
    c
      ..drawPath(p.shift(const Offset(0, 3)), Paint()..color = Colors.black.withValues(alpha: 0.35))
      ..drawPath(p, Paint()..color = const Color(0xFFF4EAD5));
  }

  @override
  bool shouldRepaint(_Markenmaler alt) => false;
}
