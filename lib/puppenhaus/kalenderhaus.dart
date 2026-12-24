import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../l10n/lookup.dart';
import '../l10n/sprache.dart';
import '../stil/stil.dart';
import 'tage.dart';

/// Ein Monat als Haus: für jeden Tag ein Fenster. Gelöste Nächte brennen Licht, kommende haben die Läden zu.
class Kalenderhaus extends StatefulWidget {
  const Kalenderhaus({super.key, required this.sterne, required this.onTag});
  final Map<String, int> sterne;
  final ValueChanged<DateTime> onTag;

  @override
  State<Kalenderhaus> createState() => _KalenderhausState();
}

class _KalenderhausState extends State<Kalenderhaus> {
  late DateTime _monat = DateTime(Nachtkalender.heute.year, Nachtkalender.heute.month);

  void _blaettere(int um) => setState(() => _monat = DateTime(_monat.year, _monat.month + um));

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), heute = Nachtkalender.heute;
    final versatz = _monat.weekday - 1, tage = DateTime(_monat.year, _monat.month + 1, 0).day, reihen = ((versatz + tage) / 7).ceil();
    final name = DateFormat.yMMMM(sprache.value).format(_monat);
    return LayoutBuilder(
      builder: (context, box) {
        final b = box.maxWidth, m = _Mass(b, reihen);
        return SizedBox(
          width: b,
          height: m.hoehe,
          child: Stack(
            children: [
              Positioned.fill(child: RepaintBoundary(child: CustomPaint(painter: _Fassade(m, _monat.month)))),
              Positioned(
                left: m.wand,
                right: m.wand,
                top: m.dach - m.schild,
                height: m.schild,
                child: Row(
                  children: [
                    _Pfeil(key: const ValueKey('monat-zurueck'), icon: Icons.chevron_left_rounded, text: l.phaus_monat_davor, onTap: _monat.isAfter(Nachtkalender.erster) ? () => _blaettere(-1) : null),
                    Expanded(
                      child: Semantics(
                        header: true,
                        liveRegion: true,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(name, textScaler: TextScaler.noScaling, style: MRohSchrift.titel.copyWith(fontSize: m.zelle * 0.62, height: 1, color: const Color(0xFFFFE7BF))),
                        ),
                      ),
                    ),
                    _Pfeil(key: const ValueKey('monat-weiter'), icon: Icons.chevron_right_rounded, text: l.phaus_monat_danach, onTap: _monat.isBefore(DateTime(heute.year, heute.month)) ? () => _blaettere(1) : null),
                  ],
                ),
              ),
              for (var t = 1; t <= tage; t++) _fenster(context, m, versatz + t - 1, DateTime(_monat.year, _monat.month, t)),
            ],
          ),
        );
      },
    );
  }

  Widget _fenster(BuildContext context, _Mass m, int platz, DateTime tag) {
    final l = L.of(context), sterne = widget.sterne[Nachtkalender.kennung(tag)], offen = Nachtkalender.offen(tag), heute = tag == Nachtkalender.heute;
    final datum = DateFormat.MMMMd(sprache.value).format(tag);
    return Positioned(
      left: m.wand + (platz % 7) * m.zelle,
      top: m.dach + (platz ~/ 7) * m.reihe,
      width: m.zelle,
      height: m.reihe,
      child: Semantics(
        button: offen,
        label: [datum, if (sterne != null) '$sterne/3' else if (!offen) l.phaus_tag_zu].join(', '),
        excludeSemantics: true,
        onTap: offen ? () => widget.onTag(tag) : null,
        child: MTipp(
          key: ValueKey('tag-${tag.day}'),
          onTap: offen ? () => widget.onTag(tag) : null,
          child: CustomPaint(painter: _Fensterbild(tag: tag.day, sterne: sterne, offen: offen, heute: heute, saat: tag.day * 7 + tag.month)),
        ),
      ),
    );
  }
}

class _Pfeil extends StatelessWidget {
  const _Pfeil({super.key, required this.icon, required this.text, required this.onTap});
  final IconData icon;
  final String text;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Opacity(
        opacity: onTap == null ? 0.2 : 1,
        child: IconButton(onPressed: onTap, tooltip: text, icon: Icon(icon, color: const Color(0xFFFFE7BF), size: 28), constraints: const BoxConstraints(minWidth: MMass.tippflaeche, minHeight: MMass.tippflaeche)),
      );
}

/// Alle Maße des Hauses aus seiner Breite.
class _Mass {
  _Mass(this.b, this.reihen);
  final double b;
  final int reihen;
  double get wand => b * 0.045;
  double get zelle => (b - 2 * wand) / 7;
  double get reihe => math.max(46, zelle * 1.12);
  double get schild => math.max(MMass.tippflaeche, zelle * 0.9);
  double get dach => schild + b * 0.13;
  double get boden => b * 0.05;
  double get hoehe => dach + reihen * reihe + boden;

  @override
  bool operator ==(Object other) => other is _Mass && other.b == b && other.reihen == reihen;
  @override
  int get hashCode => Object.hash(b, reihen);
}

/// Das Haus ohne Fenster. Was an Dach und Wand hängt, richtet sich nach der Jahreszeit.
class _Fassade extends CustomPainter {
  _Fassade(this.m, this.monat);
  final _Mass m;
  final int monat;

  @override
  void paint(Canvas c, Size g) {
    final b = m.b, unten = g.height - m.boden, traufe = m.dach - m.schild * 0.12;
    final zufall = math.Random(monat);
    final winter = monat == 12 || monat <= 2, herbst = monat >= 9 && monat <= 11;
    Paint farbe(int f) => Paint()..color = Color(f);

    // Wand mit Putz und einzelnen Ziegeln.
    final wand = Rect.fromLTRB(b * 0.025, traufe, b * 0.975, unten);
    c.drawRect(wand, Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF6E3B45), Color(0xFF4A2A3A)]).createShader(wand));
    final z = b * 0.05, zh = b * 0.018;
    for (var i = 0; i < 60 * m.reihen ~/ 5; i++) {
      final reihe = zufall.nextInt((wand.height / zh).floor() - 1), x = zufall.nextInt(19) * z + (reihe.isOdd ? z / 2 : 0);
      c.drawRect(Rect.fromLTWH(wand.left + x * 0.94, wand.top + reihe * zh, z * 0.88, zh * 0.8), farbe(i.isEven ? 0x22FFC9A0 : 0x26180A14));
    }
    // Eckquader.
    for (var y = 0; y * zh * 2.4 < wand.height - zh; y++) {
      final lang = y.isEven ? b * 0.036 : b * 0.024;
      for (final links in const [true, false]) {
        c.drawRect(Rect.fromLTWH(links ? wand.left : wand.right - lang, wand.top + y * zh * 2.4, lang, zh * 2.2), farbe(0xFF8C6A5C));
      }
    }

    // Dach mit Ziegelreihen, davor das Schild mit dem Monat.
    final first = b * 0.035, dach = Path()
      ..moveTo(0, traufe)
      ..lineTo(b * 0.12, first)
      ..lineTo(b * 0.88, first)
      ..lineTo(b, traufe)
      ..close();
    for (final x in [b * 0.2, b * 0.74]) {
      c.drawRect(Rect.fromLTWH(x, 0, b * 0.06, first + b * 0.03), farbe(0xFF5A3040));
      c.drawRect(Rect.fromLTWH(x - b * 0.008, 0, b * 0.076, b * 0.014), farbe(winter ? 0xFFE9F1FA : 0xFF7C4A50));
    }
    c.drawPath(dach, farbe(0xFF28384C));
    c.save();
    c.clipPath(dach);
    final strich = Paint()
      ..color = const Color(0x33A9C4DC)
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1, b * 0.0025);
    for (var y = first, i = 0; y < traufe; y += b * 0.026, i++) {
      for (var x = i.isEven ? 0.0 : b * 0.02; x < b; x += b * 0.04) {
        c.drawArc(Rect.fromLTWH(x, y - b * 0.013, b * 0.04, b * 0.026), 0, math.pi, false, strich);
      }
    }
    c.restore();
    final schild = RRect.fromLTRBR(m.wand * 0.7, m.dach - m.schild - b * 0.004, b - m.wand * 0.7, m.dach - b * 0.012, Radius.circular(b * 0.012));
    c.drawRRect(schild, farbe(0xE61A1220));
    c.drawRRect(
      schild,
      Paint()
        ..color = const Color(0xFFC08A3E)
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1.2, b * 0.004),
    );

    if (winter) {
      // Schnee auf First und Traufe.
      Path schnee(double von, double bis, double y, double h) {
        final p = Path()..moveTo(von, y);
        const n = 14;
        for (var i = 0; i < n; i++) {
          final x = von + (bis - von) * i / n, x2 = von + (bis - von) * (i + 1) / n;
          p.quadraticBezierTo((x + x2) / 2, y + h * (0.7 + zufall.nextDouble() * 1.3), x2, y);
        }
        return p
          ..lineTo(bis, y - h * 0.7)
          ..lineTo(von, y - h * 0.7)
          ..close();
      }

      c.drawPath(schnee(b * 0.11, b * 0.89, first + b * 0.004, b * 0.018), farbe(0xFFE9F1FA));
      c.drawRect(Rect.fromLTRB(0, unten + m.boden * 0.3, b, g.height), farbe(0xFFD5E2F0));
      c.drawPath(schnee(0, b, unten + m.boden * 0.34, b * 0.014), farbe(0xFFE9F1FA));
    } else {
      c.drawRect(Rect.fromLTRB(0, unten, b, g.height), farbe(herbst ? 0xFF4A3524 : 0xFF2F4A34));
      // Wilder Wein an beiden Ecken, im Herbst rot.
      final laub = herbst ? const [0xFFB5472B, 0xFFD98032, 0xFF8E2F2B] : const [0xFF3F6B3E, 0xFF55884B, 0xFF2F5434];
      for (var i = 0; i < 70; i++) {
        final links = i.isEven, hoch = math.pow(zufall.nextDouble(), 0.7) * wand.height * 0.9;
        final x = (links ? wand.left : wand.right) + (links ? 1 : -1) * zufall.nextDouble() * b * 0.035;
        c.drawCircle(Offset(x, unten - hoch), b * (0.006 + zufall.nextDouble() * 0.007), farbe(laub[i % 3]));
      }
    }
  }

  @override
  bool shouldRepaint(_Fassade alt) => alt.m != m || alt.monat != monat;
}

/// Ein Fenster: Licht und Sterne, dunkles Glas oder geschlossene Läden.
class _Fensterbild extends CustomPainter {
  _Fensterbild({required this.tag, required this.sterne, required this.offen, required this.heute, required this.saat});
  final int tag, saat;
  final int? sterne;
  final bool offen, heute;

  @override
  void paint(Canvas c, Size g) {
    final an = sterne != null, b = g.width * 0.72, h = g.height * 0.8;
    final r = Rect.fromCenter(center: g.center(Offset(0, -g.height * 0.01)), width: b, height: h);
    final form = RRect.fromRectAndCorners(r, topLeft: Radius.circular(b * 0.42), topRight: Radius.circular(b * 0.42), bottomLeft: Radius.circular(b * 0.06), bottomRight: Radius.circular(b * 0.06));
    if (an || heute) c.drawRRect(form.inflate(b * 0.1), Paint()..color = (an ? const Color(0xFFFFC766) : const Color(0xFFFFE2A8)).withValues(alpha: heute && !an ? 0.5 : 0.22));
    if (!offen) {
      // Läden zu.
      c.drawRRect(form, Paint()..color = const Color(0xFF2E3F3C));
      final linie = Paint()
        ..color = const Color(0x40101A18)
        ..strokeWidth = math.max(1, b * 0.035);
      c.save();
      c.clipRRect(form);
      for (var y = r.top + h * 0.2; y < r.bottom; y += h * 0.11) {
        c.drawLine(Offset(r.left, y), Offset(r.right, y), linie);
      }
      c.drawLine(Offset(r.center.dx, r.top), Offset(r.center.dx, r.bottom), linie..color = const Color(0x90101A18));
      c.restore();
    } else {
      c.drawRRect(form, Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: an ? const [Color(0xFFFFE9B5), Color(0xFFF5B34E)] : const [Color(0xFF26314A), Color(0xFF141B2B)]).createShader(r));
      c.save();
      c.clipRRect(form);
      if (an) {
        // Jemand steht am Fenster, jeden Tag ein wenig anders.
        final schatten = Paint()..color = const Color(0x40703A16), x = r.left + b * (0.24 + (saat % 5) * 0.13), k = b * 0.12;
        c.drawCircle(Offset(x, r.bottom - h * 0.42), k, schatten);
        c.drawRRect(RRect.fromLTRBR(x - k * 1.6, r.bottom - h * 0.32, x + k * 1.6, r.bottom + 4, Radius.circular(k)), schatten);
      }
      final kreuz = Paint()
        ..color = an ? const Color(0x80A8692C) : const Color(0x3389A0C4)
        ..strokeWidth = math.max(1, b * 0.03);
      c.drawLine(Offset(r.center.dx, r.top), Offset(r.center.dx, r.bottom), kreuz);
      c.drawLine(Offset(r.left, r.top + h * 0.36), Offset(r.right, r.top + h * 0.36), kreuz);
      c.restore();
    }
    c.drawRRect(
      form,
      Paint()
        ..color = heute ? const Color(0xFFFFE2A8) : (offen ? const Color(0xFFC08A3E) : const Color(0xFF6B5A44))
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1.2, b * (heute ? 0.075 : 0.045)),
    );
    c.drawRect(Rect.fromLTWH(r.left - b * 0.08, r.bottom - b * 0.02, b * 1.16, b * 0.09), Paint()..color = const Color(0xFF9A7B62));

    final zahl = TextPainter(
      text: TextSpan(text: '$tag', style: MRohSchrift.knopf.copyWith(fontSize: b * 0.5, height: 1, color: an ? const Color(0xFF4A2410) : (offen ? const Color(0xFFFFE2A8) : const Color(0xFF9FB3AC)))),
      textDirection: TextDirection.ltr,
    )..layout();
    zahl.paint(c, Offset(r.center.dx - zahl.width / 2, r.top + h * (an ? 0.2 : 0.3)));
    zahl.dispose();
    if (an) {
      for (var i = 0; i < 3; i++) {
        _stern(c, Offset(r.center.dx + (i - 1) * b * 0.27, r.bottom - h * 0.17), b * 0.13, Paint()..color = i < sterne! ? const Color(0xFFA4401A) : const Color(0x33703A16));
      }
    }
  }

  static void _stern(Canvas c, Offset m, double r, Paint p) {
    final w = Path();
    for (var i = 0; i < 10; i++) {
      final a = -math.pi / 2 + i * math.pi / 5, q = i.isEven ? r : r * 0.45, o = m + Offset(math.cos(a), math.sin(a)) * q;
      i == 0 ? w.moveTo(o.dx, o.dy) : w.lineTo(o.dx, o.dy);
    }
    c.drawPath(w..close(), p);
  }

  @override
  bool shouldRepaint(_Fensterbild alt) => alt.tag != tag || alt.sterne != sterne || alt.offen != offen || alt.heute != heute;
}
