import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../stil/stil.dart';
import 'band.dart';
import 'figur.dart';
import 'geraet.dart';
import 'kulisse.dart';

/// Der Raum, von Poldis Mikrofon aus gesehen: ein Boden im Dunkeln, darauf Ringe, wo etwas
/// klingt. Erst wenn der Zettel stimmt, geht das Licht an, und man sieht, wer da ging.
class RaumBild extends StatefulWidget {
  const RaumBild({super.key, required this.geraet, required this.licht, this.kreise = true, this.wer = const {}});
  final Bandgeraet geraet;

  /// 0 dunkel, 1 hell.
  final double licht;

  /// Ob man im Dunkeln Ringe sieht; ohne sie zählt nur das Ohr.
  final bool kreise;

  /// Schuhe, die der Spieler einer Spur schon zugeordnet hat.
  final Map<int, String> wer;

  static const verhaeltnis = 16 / 9.4;

  @override
  State<RaumBild> createState() => _RaumBildState();
}

class _RaumBildState extends State<RaumBild> with SingleTickerProviderStateMixin {
  late final AnimationController _bild = AnimationController(vsync: this, duration: const Duration(seconds: 1));

  @override
  void initState() {
    super.initState();
    widget.geraet.addListener(_folge);
    _folge();
  }

  @override
  void didUpdateWidget(RaumBild alt) {
    super.didUpdateWidget(alt);
    if (alt.geraet == widget.geraet) return;
    alt.geraet.removeListener(_folge);
    widget.geraet.addListener(_folge);
    _folge();
  }

  @override
  void dispose() {
    widget.geraet.removeListener(_folge);
    _bild.dispose();
    super.dispose();
  }

  /// Nur solange das Band läuft, wird neu gezeichnet.
  void _folge() => widget.geraet.laeuft ? (_bild.isAnimating ? null : _bild.repeat()) : _bild.stop();

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context), s = MSchrift.von(context);
    final k = widget.geraet.ton.kiste;
    return ExcludeSemantics(
      child: AspectRatio(
        aspectRatio: RaumBild.verhaeltnis,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(MMass.r14),
          child: LayoutBuilder(
            builder: (context, box) => Stack(
              fit: StackFit.expand,
              children: [
                RepaintBoundary(child: CustomPaint(painter: _BodenMaler(k, widget.licht, f, s.leise.copyWith(fontSize: (box.maxWidth / 46).clamp(12.0, 19.0), height: 1.05), Directionality.of(context)))),
                CustomPaint(painter: _RingMaler(widget.geraet, widget.licht, widget.kreise, widget.wer, f, s.marke.copyWith(fontSize: (box.maxWidth / 40).clamp(13.0, 22.0), color: Colors.white), _bild)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Der Boden in der Schräge: vorn am Mikrofon breit, hinten an der Wand schmal.
Offset _punkt(Size g, double x, double y) {
  final tief = 1 / (1 + 0.62 * y);
  return Offset(g.width / 2 + x * g.width * 0.47 * tief, g.height * (0.93 - 1.62 * (1 - tief) * 1.02));
}

double _gross(double y) => 1 / (1 + 0.62 * y);

class _BodenMaler extends CustomPainter {
  _BodenMaler(this.k, this.licht, this.f, this.schrift, this.richtung);
  final Kiste k;
  final double licht;
  final MFarben f;
  final TextStyle schrift;
  final TextDirection richtung;

  @override
  void paint(Canvas canvas, Size g) {
    final wand = Color.lerp(const Color(0xFF0B0910), Color.lerp(f.nachtOben, const Color(0xFFE2B873), 0.32), licht)!;
    final boden = Color.lerp(const Color(0xFF120E16), const Color(0xFF8A5E38), licht)!;
    canvas.drawRect(Offset.zero & g, Paint()..color = wand);
    final hl = _punkt(g, -1.04, 1), hr = _punkt(g, 1.04, 1), vl = _punkt(g, -1.14, -0.12), vr = _punkt(g, 1.14, -0.12);
    final flaeche = Path()..addPolygon([hl, hr, vr, vl], true);
    maleKulisse(canvas, k.id, Rect.fromLTRB(hl.dx, 0, hr.dx, hl.dy), licht);
    // Die Seitenwände liegen im Schatten, die Lampe hängt in der Mitte.
    for (final (h, v) in [(hl, vl), (hr, vr)]) {
      final aussen = v.dx < g.width / 2 ? 0.0 : g.width;
      canvas.drawPath(Path()..addPolygon([Offset(h.dx, 0), h, v, Offset(aussen, g.height), Offset(aussen, 0)], true), Paint()..color = Color.lerp(const Color(0xFF09070D), Color.lerp(wand, Colors.black, 0.34), licht)!);
    }
    canvas.drawPath(
      flaeche,
      Paint()..shader = LinearGradient(begin: Alignment.bottomCenter, end: Alignment.topCenter, colors: [boden, Color.lerp(boden, Colors.black, 0.5)!]).createShader(Rect.fromLTRB(0, hl.dy, g.width, g.height)),
    );
    // Dielen, die auf die Wand zulaufen.
    final fuge = Paint()
      ..color = Color.lerp(const Color(0x14FFFFFF), const Color(0x55301B0C), licht)!
      ..strokeWidth = 1;
    for (var i = -9; i <= 9; i++) {
      canvas.drawLine(_punkt(g, i / 9 * 1.04, -0.12), _punkt(g, i / 9 * 1.04, 1), fuge);
    }
    canvas.drawLine(hl, hr, Paint()..color = Color.lerp(const Color(0x33FFFFFF), const Color(0x88301B0C), licht)!..strokeWidth = 1.5);
    if (licht > 0) {
      // Das Licht kommt von einer Lampe in der Mitte.
      canvas.drawRect(Offset.zero & g, Paint()..shader = RadialGradient(center: const Alignment(0, -0.7), radius: 0.9, colors: [const Color(0xFFFFE2A8).withValues(alpha: 0.42 * licht), const Color(0x00FFE2A8)]).createShader(Offset.zero & g));
    }
    for (final o in k.orte.values.toList()..sort((a, b) => b.y.compareTo(a.y))) {
      o.tuer ? _tuer(canvas, g, o) : _ding(canvas, g, o);
    }
    _lampe(canvas, g);
    _mikrofon(canvas, g);
  }

  void _tuer(Canvas canvas, Size g, Ort o) {
    final seite = o.x <= -0.88 ? -1 : (o.x >= 0.88 ? 1 : 0);
    final farbe = Color.lerp(f.akzent.withValues(alpha: 0.75), f.akzentHell, licht)!;
    final innen = Paint()..color = Color.lerp(f.akzent.withValues(alpha: 0.1), const Color(0xFF5A3921), licht)!;
    final rand = Paint()
      ..color = farbe
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    final Path p;
    final Offset schild;
    if (seite == 0) {
      final m = _punkt(g, o.x, 1), b = g.width * 0.045, h = g.height * 0.24;
      p = Path()..addRect(Rect.fromLTRB(m.dx - b, m.dy - h, m.dx + b, m.dy));
      schild = Offset(m.dx, m.dy - h - schrift.fontSize! * 0.9);
    } else {
      final v = _punkt(g, seite * 1.04, o.y - 0.13), h = _punkt(g, seite * 1.04, o.y + 0.13), hoch = g.height * 0.33;
      p = Path()..addPolygon([v, h, h.translate(0, -hoch * _gross(o.y + 0.13)), v.translate(0, -hoch * _gross(o.y - 0.13))], true);
      schild = Offset((v.dx + h.dx) / 2 - seite * g.width * 0.012, h.dy - hoch * _gross(o.y) - schrift.fontSize! * 1.1);
    }
    canvas
      ..drawPath(p, innen)
      ..drawPath(p, rand);
    _wort(canvas, g, o.name.text, schild, farbe);
  }

  void _lampe(Canvas canvas, Size g) {
    final m = Offset(g.width / 2, g.height * 0.085), r = g.width * 0.022;
    canvas.drawLine(Offset(m.dx, 0), m, Paint()
      ..color = Color.lerp(const Color(0x33FFFFFF), const Color(0xFF2B1B14), licht)!
      ..strokeWidth = 2);
    if (licht > 0) canvas.drawCircle(m.translate(0, r * 0.7), r * 3.4, Paint()..shader = RadialGradient(colors: [const Color(0xFFFFEFC2).withValues(alpha: 0.75 * licht), const Color(0x00FFEFC2)]).createShader(Rect.fromCircle(center: m.translate(0, r * 0.7), radius: r * 3.4)));
    canvas
      ..drawCircle(m.translate(0, r * 0.62), r * 0.42, Paint()..color = Color.lerp(const Color(0xFF2A2530), const Color(0xFFFFF6DC), licht)!)
      ..drawPath(Path()..addPolygon([m.translate(-r * 0.3, 0), m.translate(r * 0.3, 0), m.translate(r, r * 0.72), m.translate(-r, r * 0.72)], true), Paint()..color = Color.lerp(const Color(0xFF231C28), const Color(0xFF9E3527), licht)!);
  }

  void _ding(Canvas canvas, Size g, Ort o) {
    final m = _punkt(g, o.x, o.y), r = g.width * 0.034 * _gross(o.y);
    final farbe = Color.lerp(f.papierLeise.withValues(alpha: 0.7), f.papier, licht)!;
    if (o.bild == 'leiter') {
      final p = Path();
      for (final x in const [-0.55, 0.55]) {
        p
          ..moveTo(m.dx + x * r * 1.15, m.dy)
          ..lineTo(m.dx + x * r * 0.85, m.dy - r * 5.4);
      }
      for (var i = 1; i < 8; i++) {
        p
          ..moveTo(m.dx - r * 0.58, m.dy - r * 0.66 * i)
          ..lineTo(m.dx + r * 0.58, m.dy - r * 0.66 * i);
      }
      canvas.drawPath(p, Paint()
        ..color = Color.lerp(farbe.withValues(alpha: 0.4), const Color(0xFFD9A766), licht)!
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4 + 1.6 * licht
        ..strokeCap = StrokeCap.round);
      return _wort(canvas, g, o.name.text, Offset(m.dx, m.dy + schrift.fontSize! * 0.8), farbe);
    }
    if (o.bild == 'krone') {
      // Ein Tischchen mit Decke, darauf die Krone.
      final tuch = Rect.fromLTRB(m.dx - r, m.dy - r * 1.5, m.dx + r, m.dy), gold = Color.lerp(farbe.withValues(alpha: 0.4), const Color(0xFFF2C14E), licht)!;
      final k = Path()..moveTo(m.dx - r * 0.75, tuch.top - r * 0.1);
      for (final (x, y) in const [(-0.95, 1.25), (-0.42, 0.75), (0.0, 1.5), (0.42, 0.75), (0.95, 1.25), (0.75, 0.1)]) {
        k.lineTo(m.dx + x * r, tuch.top - y * r);
      }
      canvas
        ..drawOval(Rect.fromCenter(center: m, width: r * 3, height: r * 0.8), Paint()..color = const Color(0x55000000))
        ..drawRect(tuch, Paint()..color = Color.lerp(farbe.withValues(alpha: 0.14), const Color(0xFF7E2430), licht)!)
        ..drawPath(k..close(), Paint()..color = gold);
      return _wort(canvas, g, o.name.text, Offset(m.dx, m.dy + schrift.fontSize! * 0.95), farbe);
    }
    if (dingBilder[o.bild] case final bild?) {
      canvas.drawOval(Rect.fromCenter(center: m, width: r * 3, height: r * 0.8), Paint()..color = const Color(0x55000000));
      void zeichen(Color c, Offset ab) {
        final t = TextPainter(text: TextSpan(text: String.fromCharCode(bild.codePoint), style: TextStyle(fontFamily: bild.fontFamily, package: bild.fontPackage, fontSize: r * 3.1, height: 1, color: c)), textDirection: richtung)..layout();
        t
          ..paint(canvas, m + ab - Offset(t.width / 2, t.height * 0.9))
          ..dispose();
      }

      if (licht > 0) zeichen(const Color(0xFF2B1712).withValues(alpha: 0.8 * licht), Offset(r * 0.14, r * 0.12));
      zeichen(Color.lerp(farbe.withValues(alpha: 0.32), const Color(0xFFF0CF96), licht)!, Offset.zero);
      return _wort(canvas, g, o.name.text, Offset(m.dx, m.dy + schrift.fontSize! * 0.95), farbe);
    }
    final oben = Rect.fromCenter(center: m.translate(0, -r * 0.9), width: r * 2, height: r * 0.9);
    final koerper = Path()
      ..addRRect(RRect.fromRectAndRadius(Rect.fromLTRB(m.dx - r, oben.center.dy, m.dx + r, m.dy + r * 0.3), Radius.circular(r * 0.16)))
      ..addOval(oben);
    canvas
      ..drawPath(koerper, Paint()..color = Color.lerp(const Color(0xFF1D1822), const Color(0xFFB98A54), licht)!)
      ..drawOval(oben, Paint()
        ..color = farbe.withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2);
    _wort(canvas, g, o.name.text, Offset(m.dx, m.dy + r * 0.3 + schrift.fontSize! * 0.75), farbe);
  }

  void _mikrofon(Canvas canvas, Size g) {
    final m = _punkt(g, 0, -0.02), r = g.width * 0.012;
    final hell = Paint()..color = f.akzentHell;
    canvas
      ..drawLine(m.translate(0, r * 1.2), m.translate(0, r * 5), Paint()
        ..color = f.akzentHell.withValues(alpha: 0.6)
        ..strokeWidth = 2)
      ..drawOval(Rect.fromCenter(center: m, width: r * 1.7, height: r * 2.6), hell);
    for (final s in const [-1.0, 1.0]) {
      canvas.drawArc(Rect.fromCenter(center: m, width: r * 4.6, height: r * 4.6), s < 0 ? math.pi - 0.6 : -0.6, 1.2, false, Paint()
        ..color = f.akzentHell.withValues(alpha: 0.7)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6);
    }
  }

  void _wort(Canvas canvas, Size g, String wort, Offset mitte, Color farbe) {
    final t = TextPainter(text: TextSpan(text: wort, style: schrift.copyWith(color: farbe)), textDirection: richtung, textAlign: TextAlign.center, maxLines: 2)..layout(maxWidth: g.width * 0.24);
    final x = (mitte.dx - t.width / 2).clamp(6.0, g.width - t.width - 6);
    t
      ..paint(canvas, Offset(x, math.max(4, mitte.dy - t.height / 2)))
      ..dispose();
  }

  @override
  bool shouldRepaint(_BodenMaler alt) => alt.licht != licht || alt.k != k || alt.f != f || alt.schrift != schrift;
}

class _RingMaler extends CustomPainter {
  _RingMaler(this.geraet, this.licht, this.kreise, this.wer, this.f, this.schrift, Listenable bild) : super(repaint: Listenable.merge([bild, geraet]));
  final Bandgeraet geraet;
  final double licht;
  final bool kreise;
  final Map<int, String> wer;
  final MFarben f;
  final TextStyle schrift;

  static const _lang = 1100.0;

  @override
  void paint(Canvas canvas, Size g) {
    final ton = geraet.ton, jetzt = geraet.stelle;
    if (licht > 0) {
      _fussspuren(canvas, g, jetzt);
      _leute(canvas, g, jetzt);
    }
    if (!kreise && licht == 0) return;
    // Suchen, wo es losgeht: Alles davor ist verklungen.
    var a = 0, b = ton.schall.length;
    while (a < b) {
      final m = (a + b) >> 1;
      ton.schall[m].ms < jetzt - _lang ? a = m + 1 : b = m;
    }
    final letzte = <int, Offset>{};
    for (var i = a; i < ton.schall.length && ton.schall[i].ms <= jetzt; i++) {
      final s = ton.schall[i];
      if (s.datei.startsWith('ding_pendel') || s.datei.startsWith('ding_schnitt')) continue;
      final t = (jetzt - s.ms) / _lang, p = _punkt(g, s.x, s.y), stark = switch (s.art) { Schallart.schritt => 0.55, Schallart.tuer => 1.0, Schallart.eigen => 0.8, Schallart.ding => 0.9 } * (0.5 + 0.5 * s.laut.clamp(0.0, 1.0));
      final farbe = switch (s.art) { Schallart.schritt => f.papier, Schallart.tuer => f.akzent, Schallart.eigen => f.akzent2, Schallart.ding => f.akzentHell };
      final r = g.width * (0.012 + 0.075 * stark * Curves.easeOut.transform(t)) * _gross(s.y);
      for (var n = 0; n < (s.art == Schallart.schritt ? 1 : 3); n++) {
        final q = r * (1 - 0.3 * n);
        canvas.drawOval(Rect.fromCenter(center: p, width: q * 2, height: q * 0.92), Paint()
          ..color = farbe.withValues(alpha: ((1 - t) * (0.95 - 0.2 * n)).clamp(0.0, 1.0))
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1 + 2.6 * (1 - t) * stark);
      }
      if (s.art == Schallart.schritt && t < 0.5) canvas.drawOval(Rect.fromCenter(center: p, width: g.width * 0.012, height: g.width * 0.006), Paint()..color = farbe.withValues(alpha: 1 - t * 2));
      if (s.spur case final n?) letzte[n] = p.translate(0, -g.height * 0.075 * _gross(s.y) - 4);
    }
    if (licht > 0) return;
    for (final MapEntry(key: n, value: p) in letzte.entries) {
      _schild(canvas, '${n + 1}', p, wer[n] == null ? f.signal : geraet.ton.kiste.leute[wer[n]]!.schuh.farbe);
    }
  }

  /// Bei Licht: die Leute selbst, dort, wo sie gerade gehen oder stehen.
  void _leute(Canvas canvas, Size g, double jetzt) {
    final ton = geraet.ton, alles = !geraet.laeuft && (geraet.amEnde || jetzt < 1);
    final da = <(Person, double x, double y, double schritt, bool geht, bool rechts)>[];
    for (final MapEntry(key: id, value: w) in ton.wege.entries) {
      final p = ton.kiste.leute[id]!;
      var i = w.length - 1;
      if (alles) {
        while (i > 0 && !w[i].da) {
          i--;
        }
        final v = w[math.max(0, i - 2)];
        da.add((p, w[i].x, w[i].y, 0, false, w[i].x >= v.x));
        continue;
      }
      while (i >= 0 && w[i].ms > jetzt) {
        i--;
      }
      if (i < 0 || !w[i].da) continue;
      final a = w[i], b = i + 1 < w.length ? w[i + 1] : a, u = b.ms > a.ms && b.ms - a.ms < 1800 ? ((jetzt - a.ms) / (b.ms - a.ms)).clamp(0.0, 1.0) : 0.0;
      final geht = u > 0 && (a.x != b.x || a.y != b.y);
      final x = geht ? a.x + (b.x - a.x) * u : a.x, y = geht ? a.y + (b.y - a.y) * u : a.y, v = w[math.max(0, i - 2)];
      da.add((p, x, y, (i.isEven ? 0 : 0.5) + u * 0.5, geht, (geht ? b.x - a.x : a.x - v.x) >= 0));
    }
    da.sort((a, b) => b.$3.compareTo(a.$3));
    if (alles) {
      // Wer durch dieselbe Tür ist, steht zum Schluss nebeneinander.
      for (var i = 1; i < da.length; i++) {
        final (p, x, y, s, geht, rechts) = da[i];
        var n = 0;
        double neu() => x + 0.27 * ((n + 1) ~/ 2) * (n.isOdd ? 1 : -1) * (x > 0.6 ? -1 : 1);
        while (n < 8 && (neu().abs() > 1.05 || da.take(i).any((q) => (q.$2 - neu()).abs() < 0.24 && (q.$3 - y).abs() < 0.22))) {
          n++;
        }
        da[i] = (p, neu(), n == 0 ? y : math.min(y, 0.88), s, geht, rechts);
      }
      da.sort((a, b) => b.$3.compareTo(a.$3));
    }
    for (final (p, x, y, schritt, geht, rechts) in da) {
      maleFigur(canvas, p, _punkt(g, x, y), g.height * 0.36 * _gross(y), schritt: schritt, geht: geht, rechts: rechts, sicht: licht);
    }
    final belegt = <Rect>[];
    for (final (p, x, y, _, _, _) in da.reversed) {
      final hoch = switch (p.gestalt) { Gestalt.hund || Gestalt.gans => 0.2, Gestalt.kind => 0.28, _ => 0.385 };
      _schild(canvas, p.name.text, _punkt(g, x, y).translate(0, -g.height * hoch * _gross(y)), p.schuh.farbe, sicht: licht, rand: g, belegt: belegt);
    }
  }

  void _schild(Canvas canvas, String wort, Offset p, Color farbe, {double sicht = 1, Size? rand, List<Rect>? belegt}) {
    final schrift = rand == null ? this.schrift : this.schrift.copyWith(fontSize: this.schrift.fontSize! * 0.82, color: Colors.white.withValues(alpha: sicht));
    final t = TextPainter(text: TextSpan(text: wort, style: schrift), textDirection: TextDirection.ltr)..layout();
    final breit = math.max(t.height, t.width + 12);
    final x = rand == null ? p.dx : p.dx.clamp(breit / 2 + 4, rand.width - breit / 2 - 4);
    var r = Rect.fromCenter(center: Offset(x, p.dy - t.height / 2), width: breit, height: t.height + 2);
    if (belegt != null) {
      // Zwei Namen am selben Fleck: der hintere rückt nach oben, unter der Decke nach unten.
      for (var n = 0; n < 6 && belegt.any((q) => q.overlaps(r)); n++) {
        r = r.top > r.height + 4 ? r.translate(0, -r.height - 2) : r.translate(0, (r.height + 2) * (n + 2));
      }
      belegt.add(r);
    }
    canvas.drawRRect(RRect.fromRectAndRadius(r, Radius.circular(r.height / 2)), Paint()..color = Color.lerp(farbe, Colors.black, 0.35)!.withValues(alpha: sicht));
    t
      ..paint(canvas, r.center - Offset(t.width / 2, t.height / 2))
      ..dispose();
  }

  /// Bei Licht: jeder Schritt als Abdruck in der Farbe seiner Schuhe, bis zur Stelle am Band.
  void _fussspuren(Canvas canvas, Size g, double jetzt) {
    final alles = !geraet.laeuft && (geraet.amEnde || jetzt < 1);
    for (final s in geraet.ton.spuren) {
      final farbe = geraet.ton.kiste.leute[s.person]!.schuh.farbe;
      for (final (i, (ms, x, y)) in s.punkte.indexed) {
        if (!alles && ms > jetzt) break;
        final (_, x2, y2) = s.punkte[i + 1 < s.punkte.length ? i + 1 : i - 1];
        final p = _punkt(g, x, y), q = _punkt(g, x2, y2), d = i + 1 < s.punkte.length ? q - p : p - q;
        final w = math.atan2(d.dy, d.dx), z = _gross(y), quer = Offset(-math.sin(w), math.cos(w)) * (i.isEven ? 1 : -1) * g.width * 0.009 * z;
        canvas
          ..save()
          ..translate(p.dx + quer.dx, p.dy + quer.dy * 0.6)
          ..rotate(w)
          ..scale(z, z * 0.7);
        final farb = Paint()..color = farbe.withValues(alpha: 0.95 * licht), b = g.width * 0.016;
        canvas
          ..drawOval(Rect.fromCenter(center: Offset(b * 0.5, 0), width: b * 1.7, height: b * 0.95), farb)
          ..drawOval(Rect.fromCenter(center: Offset(-b * 0.85, 0), width: b * 0.75, height: b * 0.75), farb)
          ..restore();
      }
    }
  }

  @override
  bool shouldRepaint(_RingMaler alt) => alt.licht != licht || alt.kreise != kreise || alt.wer != wer || alt.geraet != geraet || alt.f != f;
}
