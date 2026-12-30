import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show Rng, RngRandom;

import '../alibi/teile.dart' show Tischseite;
import '../klang/durchsage.dart';
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../passagiere/teile.dart' show Blatt, papierschrift;
import '../stil/schonung.dart';
import '../stil/stil.dart';
import 'jagd.dart';
import 'netz.dart';
import 'notizen.dart';
import 'teile.dart';
import 'vorrat.dart';

/// Unterwegs: Draußen zieht die Landschaft vorbei, drinnen passiert etwas, und die Uhr läuft bis zur Ankunft.
class Abteil extends StatefulWidget {
  const Abteil({super.key, required this.jagd, required this.vorrat, required this.fahrt, required this.begegnung, required this.onStand, required this.onAussteigen, required this.onZu});
  final Jagd jagd;
  final Elsternvorrat vorrat;
  final Fahrt fahrt;

  /// Nummer der Begegnung.
  final int begegnung;
  final VoidCallback onStand, onAussteigen, onZu;

  @override
  State<Abteil> createState() => _AbteilState();
}

class _AbteilState extends State<Abteil> with SingleTickerProviderStateMixin {
  static const _lang = Duration(milliseconds: 7000);
  late final _lauf = AnimationController(vsync: this, duration: _lang)..forward();
  int? _wahl;
  Notiz? _neu;
  Sache? _sache;

  @override
  void initState() {
    super.initState();
    if (widget.fahrt.art == Zugart.schiff) {
      Klang.instanz.spiele('pass_ablegen', laut: 0.8);
    } else {
      Klang.instanz
        ..spiele('els_pfiff', varianten: 2, laut: 0.7)
        ..spiele('els_faehrt_an', varianten: 2, laut: 0.8, nach: const Duration(milliseconds: 1100));
    }
  }

  @override
  void dispose() {
    _lauf.dispose();
    super.dispose();
  }

  void _waehle(int i) {
    final w = widget.vorrat.abteil[widget.begegnung].wahl[i], vorher = widget.jagd.sachen.length;
    setState(() {
      _wahl = i;
      _neu = widget.jagd.wirke(w.wirkung);
      if (_neu == null && Sache.values.any((s) => s.name == w.wirkung)) _sache = Sache.values.byName(w.wirkung);
    });
    Klang.instanz.spiele(_neu != null ? 'aufhorchen' : (_sache != null ? 'bunt_glueck' : 'karte_ab'), varianten: _neu != null || _sache != null ? 2 : 3, laut: 0.7);
    assert(vorher <= Jagd.taschen);
    widget.onStand();
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), v = widget.vorrat, f = widget.fahrt, b = v.abteil[widget.begegnung], breit = MRahmen.doppelseite(context), ziel = v.staedte[f.nach]!.name, s = papierschrift(context), w = _wahl;
    return Tischseite(
      key: ValueKey('els-abteil-${f.ab}'),
      marke: l.els_unterwegs(v.staedte[f.von]!.name, ziel),
      titel: b.titel,
      onZu: widget.onZu,
      knoepfe: [
        if (w == null)
          for (final (i, x) in b.wahl.indexed) MKnopf(key: ValueKey('els-wahl-$i'), text: x.name, art: i == 0 ? MKnopfArt.haupt : MKnopfArt.zweit, onPressed: () => _waehle(i))
        else
          MKnopf(key: const ValueKey('els-aussteigen'), text: l.els_aussteigen(ziel), gross: true, icon: Icons.luggage_rounded, onPressed: widget.onAussteigen),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: breit ? 330 : 215,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: AnimatedBuilder(
                animation: _lauf,
                builder: (context, _) {
                  final t = Curves.easeInOut.transform(_lauf.value), zeit = (f.ab + (f.an - f.ab) * t).round();
                  return Stack(
                    fit: StackFit.expand,
                    children: [
                      RepaintBoundary(child: CustomPaint(painter: Fensterblick(saat: f.ab + f.gleis * 7 + Rng.hashString('${f.von}${f.nach}'), zeit: Schonung.an ? zeit ~/ 30 * 30 : zeit, weg: t, schiff: f.art == Zugart.schiff))),
                      Positioned(left: 14, top: 12, child: Bahnhofsuhr(zeit, groesse: breit ? 84 : 58)),
                      Positioned(right: 14, top: 14, child: Klappen('${tagname(l, zeit)} ${Uhr.schreibe(zeit)}', hoehe: breit ? 28 : 21, farbe: Bahn.gold)),
                    ],
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 12),
          Durchsage(
            zeilen: [(null, w == null ? b.text : b.wahl[w].text)],
            nach: w == null ? const Duration(milliseconds: 2600) : const Duration(milliseconds: 300),
            child: Blatt(child: Text(b.text, style: s)),
          ),
          if (w != null) ...[
            const SizedBox(height: 10),
            Blatt(rand: Bahn.blau, child: Text(b.wahl[w].text, style: s)),
            if (_neu case final n?) ...[const SizedBox(height: 10), Notizzettel(n, vorrat: v)],
            if (_sache case final x?) ...[
              const SizedBox(height: 10),
              Blatt(
                child: Row(
                  children: [
                    Container(width: 48, height: 48, decoration: BoxDecoration(color: Bahn.gold, borderRadius: BorderRadius.circular(8)), child: Icon(Taschen.icon(x), size: 28, color: Bahn.tinte)),
                    const SizedBox(width: 12),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(v.sachen[x]!.name, style: s.copyWith(fontWeight: FontWeight.w800)), Text(v.sachen[x]!.text, style: s)])),
                  ],
                ),
              ),
            ],
            if (b.wahl[w].wirkung == 'spaeter' || b.wahl[w].wirkung == 'frueher') ...[
              const SizedBox(height: 10),
              Text(b.wahl[w].wirkung == 'spaeter' ? l.els_spaeter : l.els_frueher, style: MSchrift.von(context).text.copyWith(fontSize: breit ? 19 : 16.5, color: MFarben.von(context).akzentHell)),
            ],
          ],
        ],
      ),
    );
  }
}

/// Der Blick aus dem Abteilfenster. [weg] läuft von null bis eins, nahe Dinge ziehen schneller vorbei als ferne.
class Fensterblick extends CustomPainter {
  Fensterblick({required this.saat, required this.zeit, required this.weg, required this.schiff});
  final int saat, zeit;
  final double weg;
  final bool schiff;

  @override
  void paint(Canvas c, Size s) {
    final m = s.height / 300, b = s.width / m;
    c
      ..save()
      ..scale(m);
    final licht = Uhr.licht(zeit), glut = Uhr.glut(zeit), ganz = Rect.fromLTWH(0, 0, b, 300);
    final oben = Color.lerp(const Color(0xFF0A1230), const Color(0xFF7DB4D2), licht)!, unten = Color.lerp(const Color(0xFF2E3568), const Color(0xFFF3E6C6), licht)!;
    c.drawRect(ganz, Paint()..shader = ui.Gradient.linear(Offset.zero, const Offset(0, 190), [oben, Color.lerp(unten, const Color(0xFFFFA860), glut * 0.8)!]));
    final z = RngRandom(Rng(saat));
    if (licht < 0.5) {
      for (var i = 0; i < 40; i++) {
        c.drawCircle(Offset(z.nextDouble() * b, z.nextDouble() * 130), 0.8 + z.nextDouble(), Paint()..color = Color.fromRGBO(255, 244, 214, (0.4 + z.nextDouble() * 0.5) * (1 - licht * 2)));
      }
      c.drawCircle(Offset(b * 0.72, 62), 20, Paint()..color = const Color(0xFFF4F1DC));
    } else {
      c.drawCircle(Offset(b * 0.3 + weg * 60, 70), 20, Paint()..color = const Color(0xFFFFE9A8));
    }
    Color ton(Color f) => Color.lerp(Color.lerp(f, const Color(0xFF141B40), 0.78), Color.lerp(f, const Color(0xFFFFA060), glut * 0.25), licht)!;
    if (schiff) {
      _meer(c, b, ton);
    } else {
      _huegel(c, b, 175, 46, 90, ton(const Color(0xFF8FAE93)), 0.5);
      _huegel(c, b, 200, 30, 210, ton(const Color(0xFF7E9A62)), 1.7);
      _doerfer(c, b, 420, ton, licht);
      _huegel(c, b, 232, 16, 700, ton(const Color(0xFF6B8A4C)), 3.1);
      _baeume(c, b, 1500, ton);
      c.drawRect(Rect.fromLTWH(0, 262, b, 40), Paint()..color = ton(const Color(0xFF6B5A45)));
      _masten(c, b, 3400, ton);
    }
    _rahmen(c, b);
    c.restore();
  }

  void _huegel(Canvas c, double b, double y, double hoch, double tempo, Color f, double art) {
    final o = weg * tempo, p = Path()..moveTo(0, 300);
    for (var x = 0.0; x <= b + 12; x += 12) {
      final u = (x + o) * 0.012 + art;
      p.lineTo(x, y - hoch * (0.5 + 0.32 * math.sin(u) + 0.18 * math.sin(u * 2.3 + art)));
    }
    c.drawPath(p..lineTo(b + 12, 300)..close(), Paint()..color = f);
  }

  /// Was alle [abstand] steht, mit seiner festen Nummer.
  void _alle(double b, double abstand, double tempo, void Function(double x, int n) male) {
    final o = weg * tempo, erste = ((o - 80) / abstand).floor();
    for (var n = erste; n * abstand - o < b + 80; n++) {
      male(n * abstand - o, n);
    }
  }

  double _los(int n, int was) => (Rng.hashString('$saat $n $was') % 1000) / 1000;

  void _doerfer(Canvas c, double b, double tempo, Color Function(Color) ton, double licht) => _alle(b, 260, tempo, (x, n) {
    if (_los(n, 0) < 0.35) return;
    for (var i = 0; i < 4; i++) {
      final hx = x + i * 26 + _los(n, i) * 8, h = 16 + _los(n, i + 5) * 12, y = 214 - _los(n, 9) * 8;
      c
        ..drawRect(Rect.fromLTWH(hx, y - h, 22, h + 12), Paint()..color = ton(const [Color(0xFFEBD6A6), Color(0xFFE2B673), Color(0xFFF3EDDD)][(n + i) % 3]))
        ..drawPath(Path()..moveTo(hx - 3, y - h)..lineTo(hx + 11, y - h - 13)..lineTo(hx + 25, y - h)..close(), Paint()..color = ton(const Color(0xFF9A4A34)))
        ..drawRect(Rect.fromLTWH(hx + 8, y - h + 6, 6, 7), Paint()..color = licht < 0.5 ? const Color(0xFFFFD27A) : const Color(0xFF6A7F8C));
    }
    if (n.isEven) {
      c
        ..drawRect(Rect.fromLTWH(x + 104, 158, 13, 60), Paint()..color = ton(const Color(0xFFF3EDDD)))
        ..drawPath(Path()..moveTo(x + 101, 158)..lineTo(x + 110.5, 124)..lineTo(x + 120, 158)..close(), Paint()..color = ton(const Color(0xFF5E7C86)));
    }
  });

  void _baeume(Canvas c, double b, double tempo, Color Function(Color) ton) => _alle(b, 66, tempo, (x, n) {
    if (_los(n, 1) < 0.45) return;
    final h = 40 + _los(n, 2) * 34, px = x + _los(n, 3) * 30;
    c.drawRect(Rect.fromLTWH(px - 2.5, 262 - h * 0.5, 5, h * 0.5), Paint()..color = ton(const Color(0xFF4A3322)));
    if (_los(n, 4) < 0.4) {
      c.drawPath(Path()..moveTo(px - 15, 258)..lineTo(px, 262 - h * 1.5)..lineTo(px + 15, 258)..close(), Paint()..color = ton(const Color(0xFF2F5F3C)));
    } else {
      c.drawOval(Rect.fromCenter(center: Offset(px, 262 - h * 0.85), width: 38, height: h * 0.9), Paint()..color = ton(const Color(0xFF4E7D42)));
    }
  });

  void _masten(Canvas c, double b, double tempo, Color Function(Color) ton) {
    final dunkel = Paint()..color = ton(const Color(0xFF2E241C)), draht = Paint()..style = PaintingStyle.stroke..strokeWidth = 1.2..color = dunkel.color;
    _alle(b, 330, tempo, (x, n) {
      c
        ..drawRect(Rect.fromLTWH(x - 3, 96, 6, 200), dunkel)
        ..drawRect(Rect.fromLTWH(x - 20, 108, 40, 4), dunkel)
        ..drawRect(Rect.fromLTWH(x - 15, 122, 30, 4), dunkel);
      for (final (dx, y) in const [(-18.0, 107.0), (18.0, 107.0), (-13.0, 121.0), (13.0, 121.0)]) {
        c.drawPath(Path()..moveTo(x + dx, y)..quadraticBezierTo(x + dx + 165, y + 26, x + dx + 330, y), draht);
      }
    });
  }

  void _meer(Canvas c, double b, Color Function(Color) ton) {
    c.drawRect(Rect.fromLTWH(0, 170, b, 130), Paint()..shader = ui.Gradient.linear(const Offset(0, 170), const Offset(0, 300), [ton(const Color(0xFF8FC4C6)), ton(const Color(0xFF2F6F80))]));
    _huegel(c, b, 178, 14, 40, ton(const Color(0xFF9FB4B0)), 2);
    c.drawRect(Rect.fromLTWH(0, 171, b, 14), Paint()..color = ton(const Color(0xFF8FC4C6)));
    for (final (y, tempo, h) in const [(196.0, 160.0, 5.0), (222.0, 380.0, 8.0), (254.0, 820.0, 13.0)]) {
      final p = Path()..moveTo(0, 300), o = weg * tempo;
      for (var x = 0.0; x <= b + 8; x += 8) {
        p.lineTo(x, y - h * math.pow(math.sin((x + o) * 0.03 + y).abs(), 0.6).toDouble());
      }
      c.drawPath(p..lineTo(b + 8, 300)..close(), Paint()..color = ton(Color.lerp(const Color(0xFF7DB8BE), const Color(0xFF2F6F80), (y - 190) / 64)!));
    }
    _alle(b, 210, 260, (x, n) {
      final y = 60 + _los(n, 0) * 70;
      c.drawPath(Path()..moveTo(x - 14, y - 4)..quadraticBezierTo(x - 6, y - 10, x, y)..quadraticBezierTo(x + 6, y - 10, x + 14, y - 4), Paint()..style = PaintingStyle.stroke..strokeWidth = 2.6..strokeCap = StrokeCap.round..color = ton(const Color(0xFFFFFFFF)));
    });
  }

  /// Holz, Vorhang und Tischchen. Auf dem Schiff ein rundes Bullauge gibt es nicht: Auch die Fähre hat einen Speisesaal.
  void _rahmen(Canvas c, double b) {
    final holz = Paint()..color = const Color(0xFF5A3420), hell = Paint()..color = const Color(0xFF8A5532), stoff = Paint()..color = const Color(0xFF8C2F2A), falte = Paint()..color = const Color(0x44000000);
    c
      ..drawRect(Rect.fromLTWH(0, 0, b, 10), holz)
      ..drawRect(Rect.fromLTWH(0, 276, b, 24), holz)
      ..drawRect(Rect.fromLTWH(0, 274, b, 4), hell)
      ..drawRect(const Rect.fromLTWH(0, 0, 10, 300), holz)
      ..drawRect(Rect.fromLTWH(b - 10, 0, 10, 300), holz);
    for (final links in [true, false]) {
      final x = links ? 10.0 : b - 10, r = links ? 1.0 : -1.0;
      c.drawPath(Path()..moveTo(x, 10)..lineTo(x + r * 62, 10)..quadraticBezierTo(x + r * 54, 120, x + r * 14, 186)..quadraticBezierTo(x + r * 34, 226, x + r * 38, 276)..lineTo(x, 276)..close(), stoff);
      for (final d in const [14.0, 28.0, 44.0]) {
        c.drawPath(Path()..moveTo(x + r * d, 10)..quadraticBezierTo(x + r * d * 0.9, 120, x + r * 10, 186)..lineTo(x + r * 7, 186)..quadraticBezierTo(x + r * (d - 6), 110, x + r * (d - 5), 10)..close(), falte);
      }
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(x + r * 9, 186), width: 22, height: 11), const Radius.circular(4)), Paint()..color = Bahn.gold);
    }
    // Das Klapptischchen mit Tasse und Fahrkarte
    final m = b * 0.5;
    c
      ..drawPath(Path()..moveTo(m - 92, 264)..lineTo(m + 92, 264)..lineTo(m + 104, 278)..lineTo(m - 104, 278)..close(), hell)
      ..drawRect(Rect.fromLTWH(m - 104, 277, 208, 7), Paint()..color = const Color(0xFF6E4126))
      ..drawPath(Path()..moveTo(m + 34, 244)..lineTo(m + 60, 244)..quadraticBezierTo(m + 58, 268, m + 47, 268)..quadraticBezierTo(m + 36, 268, m + 34, 244)..close(), Paint()..color = Bahn.papier)
      ..drawArc(Rect.fromLTWH(m + 54, 247, 14, 13), -1.4, 2.9, false, Paint()..style = PaintingStyle.stroke..strokeWidth = 3..color = Bahn.papier)
      ..drawOval(Rect.fromLTWH(m + 27, 265, 40, 6), Paint()..color = const Color(0xFFE4D8BC))
      ..drawRect(Rect.fromLTWH(m + 36, 250, 22, 3), Paint()..color = Bahn.blau)
      ..drawPath(Path()..moveTo(m - 62, 268)..lineTo(m - 22, 265)..lineTo(m - 18, 273)..lineTo(m - 60, 276)..close(), Paint()..color = const Color(0xFFF6E4B6));
  }

  @override
  bool shouldRepaint(Fensterblick alt) => alt.weg != weg || alt.zeit != zeit;
}
