import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../../game/scene/palette.dart' show parseHex;
import '../../stil/stil.dart';
import '../querschnitt_spiel.dart';
import 'geraet.dart' show maleHolz, maleText;
import 'mime.dart';
import 'raeume.dart';
import 'stift.dart';

/// Was da aufgeschnitten ist.
enum Hausform {
  haus(dach: 4.4),
  zug(kopf: 1.7, fuss: 2.5),
  lager(kopf: 2.6, fuss: 0.7),
  keller(dach: 2.6),
  schacht(dach: 2.4, spalt: 5.4),
  studio(dach: 2.2),
  verein(dach: 0.6),

  /// Ein Palazzo, bei dem das Wasser vor der Tür steht.
  palazzo(dach: 3.2);

  const Hausform({this.dach = 0, this.kopf = 0.5, this.fuss = 0.5, this.spalt = 0});

  /// Platz über allem, über jedem Zimmer und unter jedem Zimmer, und eine Lücke in der Mitte.
  final double dach, kopf, fuss, spalt;
}

/// Wo die Zimmer liegen und wo die Figuren warten.
class Querschnittplan {
  Querschnittplan(Rect frei, this.g, int raeume, int puppen, this.form) : hoch = g.height > g.width * 0.9 {
    if (hoch) {
      final reihen = puppen > 5 ? 2 : 1, unten = g.height * 0.795, h = reihen == 2 ? 9.0 : 10.5;
      ablage = Rect.fromLTRB(0.8, unten - reihen * h, g.width - 0.8, unten);
      haus = Rect.fromLTRB(0.8, frei.top - 0.8, g.width - 0.8, ablage.top - 0.6);
    } else {
      ablage = Rect.fromLTRB(1.6, math.max(11.4, frei.top), g.width * 0.365, g.height * (puppen > 4 ? 0.64 : 0.62));
      haus = Rect.fromLTRB(g.width * 0.385, math.max(9.4, frei.top - 2), g.width - 10.4, g.height - 0.8);
    }
    final spalten = hoch || raeume <= 4 ? 2 : (raeume > 6 ? 4 : (form == Hausform.zug ? 2 : 3)), reihen = (raeume / spalten).ceil();
    final oben = haus.top + form.dach, h = (haus.bottom - oben - (form == Hausform.zug || form == Hausform.lager ? 0 : 0.6)) / reihen;
    this.reihen = reihen;
    for (var i = 0; i < raeume; i++) {
      final z = i ~/ spalten, n = z == reihen - 1 ? raeume - z * spalten : spalten, s = i % spalten;
      final w = (haus.width - (n > 1 ? form.spalt : 0)) / n;
      var r = Rect.fromLTWH(haus.left + s * w, oben + z * h, w, h);
      if (form.spalt > 0 && n > 1) {
        // Der Schacht läuft gerade durch alle Stockwerke: links davon ein Zimmer, rechts der Rest.
        final links = (haus.width - form.spalt) / spalten, x = haus.left + links + form.spalt, b = (haus.right - x) / (n - 1);
        r = s == 0 ? Rect.fromLTWH(haus.left, r.top, links, h) : Rect.fromLTWH(x + (s - 1) * b, r.top, b, h);
      }
      zellen.add(r);
      innen.add(Rect.fromLTRB(r.left + 0.45, r.top + form.kopf, r.right - 0.45, r.bottom - form.fuss));
    }
    schacht = form.spalt == 0 ? null : Rect.fromLTRB(zellen.first.right, oben, zellen.first.right + form.spalt, haus.bottom - 0.6);
    final i = innen.first;
    u = math.min(i.height / 10.6, i.width / 11.4);
    var best = 0.0, sp = 1;
    for (var s = 1; s <= puppen; s++) {
      final wert = math.min(ablage.width / s / 0.95, ablage.height / (puppen / s).ceil());
      if (wert > best) (best, sp) = (wert, s);
    }
    final zeilen = (puppen / sp).ceil(), w = math.min(ablage.width / sp, best * 1.4), ho = math.min(ablage.height / zeilen, best * 1.15);
    for (var i = 0; i < puppen; i++) {
      final z = i ~/ sp, n = z == zeilen - 1 ? puppen - z * sp : sp;
      warten.add(Rect.fromLTWH(ablage.center.dx + (i % sp - n / 2) * w, ablage.center.dy + (z - zeilen / 2) * ho, w, ho));
    }
  }

  static const teil = 0.36;

  final Size g;
  final Hausform form;
  final bool hoch;
  late final Rect haus, ablage;
  late final Rect? schacht;
  late final int reihen;

  /// Jedes Zimmer mit seinen Wänden, und nur das Innere.
  final zellen = <Rect>[], innen = <Rect>[];

  /// Wo die Figuren stehen, bis jemand sie holt.
  final warten = <Rect>[];

  /// Eine Einheit der Zimmer in Einheiten der Fläche.
  late final double u;

  /// Die Tischkante, hinter der jemand in Zimmer [i] sitzt.
  Offset kante(int i) => Offset(innen[i].center.dx, innen[i].bottom - 2.3 * u);
}

class Querschnittmaler {
  Querschnittmaler(this.p, this.s, LookDef? Function(int) look, {required this.dichte}) {
    grund = rastere(p.g * dichte, (c) {
      c.scale(dichte);
      _himmel(c);
      _aussen(c);
    });
    for (final y in {for (final r in p.warten) r.bottom}) {
      final r = Rect.fromLTRB(0, y - 3, p.g.width, y + 0.8);
      regale.add((r, rastere(r.size * dichte, (c) {
        c
          ..scale(dichte)
          ..translate(0, -r.top);
        _regal(c, y);
      })));
    }
    for (final x in s.plaetze) {
      final r = p.innen[x.nr], k = p.kante(x.nr), z = raumbilder[x.raum] ?? raumbilder['tuer']!;
      final q = Rect.fromLTRB((r.left - k.dx) / p.u, (r.top - k.dy) / p.u, (r.right - k.dx) / p.u, (r.bottom - k.dy) / p.u);
      ui.Image male(Raummalerei m) => rastere(r.size * dichte, (c) {
        c
          ..scale(dichte)
          ..clipRect(Offset.zero & r.size)
          ..translate(k.dx - r.left, k.dy - r.top)
          ..scale(p.u);
        m(Stift(c, 11 + x.nr), q);
      });
      hinten.add(male(z.hinten));
      vorn.add(male(z.vorn));
    }
    var k = 0.1 * p.u;
    for (final q in s.puppen) {
      final l = look(q.nr) ?? const LookDef();
      final m = Mime(l, 14 * p.u, math.min(dichte, 15), haut: parseHex(l.skin));
      mimen.add(m);
      k = math.min(k, 7.4 * p.u / (m.masse.schulterY + _rand - m.masse.oben));
    }
    mass = k;
    // In der Ablage dürfen sie nicht größer sein als ihr Platz.
    var a = 1.0;
    for (final (i, m) in mimen.indexed) {
      a = math.min(a, (p.warten[i].height - 2.6) / ((m.masse.schulterY + _rand - m.masse.oben) * k));
      a = math.min(a, p.warten[i].width / ((m.masse.schulter * 2 + 14) * k));
    }
    klein = a;
  }

  static const _rand = 24.0;

  final Querschnittplan p;
  final QuerschnittSpiel s;
  final double dichte;
  late final ui.Image grund;
  /// Die Bretter der Ablage, von oben nach unten.
  final regale = <(Rect, ui.Image)>[];
  final hinten = <ui.Image>[], vorn = <ui.Image>[], mimen = <Mime>[];

  /// So groß ist ein Hundertstel der Büste im Zimmer, und wie viel kleiner sie in der Ablage steht.
  late final double mass, klein;

  void dispose() {
    grund.dispose();
    for (final b in [...hinten, ...vorn, for (final (_, b) in regale) b]) {
      b.dispose();
    }
    for (final m in mimen) {
      m.dispose();
    }
  }

  static void bild(Canvas c, ui.Image i, Rect r, [Paint? f]) => c.drawImageRect(i, Rect.fromLTWH(0, 0, i.width.toDouble(), i.height.toDouble()), r, (f ?? Paint())..filterQuality = FilterQuality.medium);

  /// Wo eine Figur in der Ablage mit dem Fuß steht.
  Offset fuss(int i) => p.warten[i].bottomCenter - const Offset(0, 2.7);

  /// Die Figur [i] mit der Tischkante bei [o]. Mit [sockel] steht sie auf ihrem Holzfuß, sonst sitzt sie im Zimmer.
  void figur(Canvas c, int i, Offset o, double gross, Haltung h, {bool sockel = true, bool leib = true, bool arme = true}) {
    final m = mimen[i], k = mass * gross, b = 100 * k / m.masse.mass, e = o - m.imBild(Offset(50, m.masse.schulterY + _rand), Offset.zero, b);
    if (!sockel) return m.male(c, e, b, h, leib: leib, arme: arme);
    final w = m.masse.schulter * 2 * k;
    c
      ..drawOval(Rect.fromCenter(center: o + Offset(0.3 * gross, 1.0 * gross), width: w * 1.16, height: 1.5 * gross), Paint()..color = const Color(0x59000000))
      ..save()
      ..clipRect(Rect.fromLTRB(o.dx - 20, o.dy - 30, o.dx + 20, o.dy + 0.2 * gross));
    m.male(c, e, b, h);
    c.restore();
    final r = RRect.fromRectAndRadius(Rect.fromCenter(center: o + Offset(0, 0.45 * gross), width: w * 1.06, height: 1.15 * gross), Radius.circular(0.5 * gross));
    c
      ..drawRRect(r, Paint()..shader = ui.Gradient.linear(r.outerRect.topLeft, r.outerRect.bottomLeft, const [Color(0xFFD9A866), Color(0xFF7A4E2A)]))
      ..drawRRect(
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.12
          ..color = const Color(0xFF3A2414),
      );
  }

  Haltung haltung(Puppe q, double t, {bool getragen = false, Offset? blick}) {
    final m = mimen[q.nr];
    if (q.irrt > 0) return nein(m, t);
    if (q.fest) {
      final z = raumbilder[s.plaetze[q.platz].raum] ?? raumbilder['tuer']!, g = s.plaetze[q.platz].geste ?? z.geste;
      return geste(g, (t + q.nr * 0.7) % gestendauer(g), m);
    }
    final h = ruhe(m, t + q.nr);
    return getragen ? (h..miene = 'staunt') : h;
  }

  /// Bei Nacht ist alles blau und fast schwarz. Wo man nur horchen soll, sieht man gar nichts.
  late final _nachts = Paint()..colorFilter = ColorFilter.mode(s.dunkel ? const Color(0xFF0B0E18) : const Color(0xFF2E3958), BlendMode.modulate);

  /// Was hinter der Figur in Zimmer [i] ist: dunkel, und darüber so hell, wie es gerade ist.
  void zimmerbild(Canvas c, int i, double hell, {bool vorne = false}) {
    final b = vorne ? vorn[i] : hinten[i], r = p.innen[i];
    if (hell < 0.995) bild(c, b, r, _nachts);
    if (hell > 0.005) bild(c, b, r, Paint()..color = Color.fromRGBO(0, 0, 0, hell.clamp(0, 1)));
  }

  /// Warmer Schein der Lampe im Zimmer.
  void schein(Canvas c, int i, double hell, double t) {
    if (hell < 0.05) return;
    final r = p.innen[i], z = raumbilder[s.plaetze[i].raum] ?? raumbilder['tuer']!, o = p.kante(i) + z.licht * p.u, g = 9 * p.u * (1 + 0.02 * math.sin(t * 7 + i));
    c
      ..save()
      ..clipRect(r)
      ..drawCircle(
        o,
        g,
        Paint()
          ..blendMode = BlendMode.plus
          ..shader = RadialGradient(colors: [Color.fromRGBO(255, 196, 110, 0.3 * hell), const Color(0x00FFC46E)]).createShader(Rect.fromCircle(center: o, radius: g)),
      )
      ..restore();
  }

  /// Ein Zettel mit dem Namen unten im Zimmer.
  void schild(Canvas c, Rect r, String text, {bool oben = false}) {
    if (text.isEmpty) return;
    final h = p.hoch ? 1.75 : 1.8, voll = text.length * h * 0.4 + 1.4, zeilen = voll > r.width - 0.6 ? 2 : 1, w = math.min(r.width - 0.6, text.length * h * 0.5 + 1.4), hoehe = h * (zeilen == 1 ? 1 : 1.75);
    final q = Rect.fromCenter(center: oben ? Offset(r.center.dx, r.top + hoehe / 2 + h * 0.25) : Offset(r.left + w / 2 + 0.3, r.bottom - hoehe / 2 - h * 0.12), width: w, height: hoehe);
    c.drawRRect(RRect.fromRectAndRadius(q, const Radius.circular(0.4)), Paint()..color = oben ? const Color(0xCC14100E) : const Color(0xF2F3E9D0));
    maleText(c, text, q.center, h * 0.74, oben ? const Color(0xFFF6EBD2) : const Color(0xFF2C2118), breite: q.width - 0.4, zeilen: zeilen, zeile: 1);
  }

  /// Schallwellen, die aus dem Zimmer kommen.
  void wellen(Canvas c, int i, double seit) {
    if (seit > 2) return;
    final o = p.innen[i].center;
    c
      ..save()
      ..clipRect(p.zellen[i]);
    for (var k = 0; k < 4; k++) {
      final v = seit - k * 0.28;
      if (v < 0 || v > 1.2) continue;
      final r = 1.5 + v * 8;
      for (final w in const [-0.6, math.pi - 0.6]) {
        c.drawArc(
          Rect.fromCircle(center: o, radius: r),
          w,
          1.2,
          false,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.34
            ..strokeCap = StrokeCap.round
            ..color = Color.fromRGBO(255, 220, 150, 0.8 * (1 - v / 1.2)),
        );
      }
    }
    c.restore();
  }

  // ---------------------------------------------------------------- Drumherum

  void _himmel(Canvas c) {
    final g = p.g;
    final (oben, unten) = switch (p.form) {
      Hausform.haus => (const Color(0xFF141B30), const Color(0xFF3A4663)),
      Hausform.zug => (const Color(0xFF111A30), const Color(0xFF4A5C80)),
      Hausform.lager => (const Color(0xFF241B30), const Color(0xFF7A5A4A)),
      Hausform.keller => (const Color(0xFF15161E), const Color(0xFF2B2A30)),
      Hausform.schacht => (const Color(0xFF181C2C), const Color(0xFF3E4256)),
      Hausform.studio => (const Color(0xFF17171C), const Color(0xFF2C2A2E)),
      Hausform.verein => (const Color(0xFF14202E), const Color(0xFF2F4A44)),
      Hausform.palazzo => (const Color(0xFF141C38), const Color(0xFF3E6076)),
    };
    final s = Stift(c, 3);
    c.drawRect(Offset.zero & g, Paint()..shader = ui.Gradient.linear(Offset.zero, Offset(0, g.height), [oben, unten]));
    if (p.form == Hausform.studio || p.form == Hausform.keller) return;
    for (var i = 0; i < 90; i++) {
      s.kreis(Offset(s.z.zwischen(0, g.width), s.z.zwischen(0, g.height * 0.6)), s.z.zwischen(0.04, 0.13), Color.fromRGBO(255, 246, 220, s.z.zwischen(0.2, 0.8)));
    }
    final m = Offset(p.hoch ? g.width * 0.86 : g.width * 0.95, p.haus.top + 1.4);
    s
      ..hauch(m, 7, const Color(0x59FFF3C8))
      ..kreis(m, 1.7, const Color(0xFFFFF1CC))
      ..kreis(m + const Offset(-0.5, 0.4), 0.3, const Color(0x33A08A5A));
    if (p.form == Hausform.zug) {
      // Berge, an denen er vorbeifährt.
      for (final (y, f) in [(p.haus.top + 7, const Color(0xFF2C3B5C)), (p.haus.top + 12, const Color(0xFF22304C))]) {
        final w = Path()..moveTo(-2, g.height);
        for (var x = -2.0; x < g.width + 8; x += 7) {
          w.lineTo(x, y + s.z.zwischen(-4, 4));
        }
        c.drawPath(w..lineTo(g.width + 8, g.height), Paint()..color = f);
      }
    }
    if (p.form == Hausform.haus) {
      for (var i = 0; i < 7; i++) {
        s.hauch(Offset(s.z.zwischen(0, g.width), p.haus.bottom - s.z.zwischen(-2, 9)), 9, const Color(0x267A8AA8));
      }
    }
  }

  void _aussen(Canvas c) {
    final s = Stift(c, 9), h = p.haus, form = p.form;
    switch (form) {
      case Hausform.haus || Hausform.schacht || Hausform.keller || Hausform.studio || Hausform.verein || Hausform.palazzo:
        final drin = [for (final x in this.s.plaetze) if (!(raumbilder[x.raum]?.draussen ?? false)) p.zellen[x.nr]];
        final putz = switch (form) {
          Hausform.haus => const Color(0xFF7E776C),
          Hausform.schacht => const Color(0xFF9A6A52),
          Hausform.keller => const Color(0xFF6E6A64),
          Hausform.studio => const Color(0xFF4A4C52),
          Hausform.palazzo => const Color(0xFFB4766A),
          _ => const Color(0xFF6A5038),
        };
        // Boden, auf dem alles steht.
        c.drawPath(Stift.weich([Offset(-6, h.bottom - 0.6), Offset(p.g.width * 0.5, h.bottom - 1.6), Offset(p.g.width + 6, h.bottom - 0.6), Offset(p.g.width + 6, p.g.height + 8), Offset(-6, p.g.height + 8)]), Paint()..color = switch (form) {
          Hausform.haus || Hausform.verein => const Color(0xFF24332C),
          Hausform.schacht => const Color(0xFF3A3C48),
          Hausform.palazzo => const Color(0xFF1F4A5C),
          _ => const Color(0xFF232226),
        });
        if (form == Hausform.palazzo) {
          for (var i = 0; i < 26; i++) {
            final o = Offset(s.z.zwischen(0, p.g.width), s.z.zwischen(h.bottom - 0.4, math.max(h.bottom + 0.6, p.g.height)));
            s.strich(o, o + Offset(s.z.zwischen(1, 3.4), 0), const Color(0x44A8E0E4), 0.12);
          }
        }
        final w = Path();
        for (final r in drin) {
          w.addRect(r.inflate(0.25));
        }
        s.schatten(w, h: 1.2, staerke: 0.6);
        c.drawPath(w, Paint()..color = putz);
        if (p.schacht case final r?) c.drawRect(r, Paint()..color = const Color(0xFF14131A));
        // Die Schnittkante ist hell, wie bei einer Zeichnung.
        for (final r in drin) {
          s.linie(Path()..addRect(r.deflate(0.22)), ton(putz, 0.34), 0.42, rund: false);
        }
        _dach(s, drin, form);
        for (final x in this.s.plaetze) {
          if (raumbilder[x.raum]?.draussen ?? false) s.linie(Path()..addRRect(RRect.fromRectAndRadius(p.innen[x.nr].inflate(0.1), const Radius.circular(0.4))), const Color(0xFF3E4A3C), 0.3);
        }
      case Hausform.zug:
        for (var z = 0; z < p.reihen; z++) {
          final r = [for (final (i, q) in p.zellen.indexed) if (i ~/ 2 == z) q].reduce((a, b) => a.expandToInclude(b)), k = Rect.fromLTRB(r.left, r.top + form.kopf - 0.7, r.right, r.bottom - form.fuss + 1);
          final y = r.bottom - 0.5;
          s
            ..strich(Offset(-1, y + 0.36), Offset(p.g.width + 1, y + 0.36), const Color(0xFF8A929C), 0.3)
            ..strich(Offset(-1, y + 0.62), Offset(p.g.width + 1, y + 0.62), const Color(0xFF241F1E), 0.24)
            ..koerper(Path()..addRRect(RRect.fromRectAndCorners(Rect.fromLTRB(k.left - 0.2, r.top + 0.15, k.right + 0.2, k.top + 1.4), topLeft: const Radius.circular(1.6), topRight: const Radius.circular(1.6))), const Color(0xFF5E6670), h: 0.4)
            ..koerper(Path()..addRRect(RRect.fromRectAndRadius(k, const Radius.circular(0.5))), const Color(0xFF274A3E), h: 0.5)
            ..strich(Offset(k.left + 0.4, k.bottom - 0.5), Offset(k.right - 0.4, k.bottom - 0.5), const Color(0xFFD9B45A), 0.2);
          for (final x in [r.left + 4.5, r.left + 8.5, r.right - 8.5, r.right - 4.5]) {
            s
              ..metall(kreisPfad(Offset(x, y - 0.8), 1.15), const Color(0xFF5A6068), h: 0.2)
              ..kreis(Offset(x, y - 0.8), 0.34, const Color(0xFF1C1A1C));
          }
        }
      case Hausform.lager:
        c.drawPath(Stift.weich([Offset(-8, p.g.height * 0.4), Offset(p.g.width * 0.3, h.top + 6), Offset(p.g.width * 0.7, h.top + 11), Offset(p.g.width + 8, h.top + 4), Offset(p.g.width + 8, p.g.height + 9), Offset(-8, p.g.height + 9)]), Paint()..color = const Color(0xFF6A4E3E));
        for (final (i, r) in p.zellen.indexed) {
          final q = p.innen[i], f = ton(const [zeltfarbe, Color(0xFFC98A5A), Color(0xFF9AA07A), Color(0xFFB4A06A), Color(0xFFD8B4A0), Color(0xFFC8C49A), Color(0xFFB9A070), Color(0xFFCBB88C)][i % 8], -0.42);
          final spitze = Offset(q.center.dx, r.top + 0.1);
          s
            ..koerper(vieleck([spitze, Offset(q.right + 0.3, q.top + 0.6), Offset(q.right + 0.4, q.bottom + 0.3), Offset(q.left - 0.4, q.bottom + 0.3), Offset(q.left - 0.3, q.top + 0.6)]), f, h: 0.5)
            ..strich(spitze, Offset(q.left - 0.3, q.top + 0.6), ton(f, 0.35), 0.22)
            ..strich(spitze, Offset(q.right + 0.3, q.top + 0.6), ton(f, -0.3), 0.22)
            ..strich(spitze, spitze - const Offset(0, 1.1), const Color(0xFF2A211B), 0.18)
            ..koerper(vieleck([spitze - const Offset(0, 1.1), spitze + const Offset(1.7, -0.75), spitze - const Offset(0, 0.4)]), const Color(0xFFC0583C), h: 0.1);
        }
    }
  }

  void _dach(Stift s, List<Rect> drin, Hausform form) {
    final h = p.haus, oben = h.top + form.dach, erste = [for (final r in drin) if ((r.top - oben).abs() < 0.1) r];
    if (erste.isEmpty) return;
    final l = erste.first.left, r = erste.last.right;
    switch (form) {
      case Hausform.haus:
        for (final x in [l + (r - l) * 0.22, l + (r - l) * 0.74]) {
          s.koerper(_eck(x - 1.1, h.top - 0.2, x + 1.1, oben), const Color(0xFF6E5048), h: 0.3);
          s.koerper(_eck(x - 1.4, h.top - 0.6, x + 1.4, h.top + 0.1), const Color(0xFF8A6A5E), h: 0.2);
        }
        final d = vieleck([Offset(l - 1.2, oben + 0.2), Offset(l + 3.2, h.top + 0.9), Offset(r - 3.2, h.top + 0.9), Offset(r + 1.2, oben + 0.2)]);
        s.koerper(d, const Color(0xFF3E4654), h: 0.5);
        s.c
          ..save()
          ..clipPath(d);
        for (var y = h.top + 1.5, k = 0; y < oben + 0.4; y += 0.85, k++) {
          s.strich(Offset(l - 2, y), Offset(r + 2, y), const Color(0x66141820), 0.12);
          for (var x = l - 2 + (k.isEven ? 0 : 0.8); x < r + 2; x += 1.6) {
            s.strich(Offset(x, y - 0.85), Offset(x, y), const Color(0x4D141820), 0.1);
          }
        }
        s.c.restore();
      case Hausform.keller:
        for (var x = l; x < r - 0.6; x += 3) {
          s.koerper(_eck(x, h.top + 0.2, math.min(x + 1.8, r), oben), const Color(0xFF7A756C), h: 0.3);
        }
        s.koerper(_eck(l - 0.3, oben - 1, r + 0.3, oben + 0.2), const Color(0xFF8A857C), h: 0.3);
      case Hausform.schacht:
        s
          ..koerper(_eck(l - 0.6, oben - 0.9, r + 0.6, oben + 0.2), const Color(0xFF6A4A3E), h: 0.3)
          ..koerper(_eck(p.schacht!.left - 0.6, h.top - 0.3, p.schacht!.right + 0.6, oben), const Color(0xFF7E5646), h: 0.3)
          ..linie(kreisPfad(Offset(p.schacht!.center.dx, h.top + 0.9), 0.8), const Color(0xFF2A2420), 0.3);
        for (final x in [l + 3, r - 3]) {
          s
            ..strich(Offset(x, oben - 0.9), Offset(x, h.top - 0.4), const Color(0xFF2A2420), 0.18)
            ..strich(Offset(x - 1, h.top), Offset(x + 1, h.top), const Color(0xFF2A2420), 0.18);
        }
      case Hausform.studio:
        s.metall(_eck(l - 0.4, h.top + 0.4, r + 0.4, h.top + 0.9), const Color(0xFF7A7E84));
        for (var x = l + 2.5; x < r; x += 6) {
          s
            ..koerper(vieleck([Offset(x - 0.6, h.top + 0.9), Offset(x + 0.6, h.top + 0.9), Offset(x + 1, oben - 0.1), Offset(x - 1, oben - 0.1)]), const Color(0xFF3A3C42), h: 0.2)
            ..hauch(Offset(x, oben), 1.4, const Color(0x80FFF0B8));
        }
      case Hausform.palazzo:
        // Flaches Ziegeldach, ein Gesims mit Zinnen wie Spitzen, zwei Trichterschornsteine und ein Fähnchen.
        for (final x in [l + (r - l) * 0.2, l + (r - l) * 0.8]) {
          s
            ..koerper(_eck(x - 0.7, h.top + 0.6, x + 0.7, oben), const Color(0xFF9A5E52), h: 0.3)
            ..koerper(vieleck([Offset(x - 1.7, h.top - 0.6), Offset(x + 1.7, h.top - 0.6), Offset(x + 0.8, h.top + 0.9), Offset(x - 0.8, h.top + 0.9)]), const Color(0xFFB4766A), h: 0.3);
        }
        s
          ..koerper(vieleck([Offset(l - 0.8, oben), Offset(l + 2.4, h.top + 1.3), Offset(r - 2.4, h.top + 1.3), Offset(r + 0.8, oben)]), const Color(0xFFA2543A), h: 0.4)
          ..koerper(_eck(l - 0.7, oben - 0.7, r + 0.7, oben + 0.25), const Color(0xFFE8DEC8), h: 0.3);
        for (var x = l + 0.4; x < r; x += 1.7) {
          s.koerper(vieleck([Offset(x - 0.4, oben - 0.6), Offset(x, oben - 1.9), Offset(x + 0.4, oben - 0.6)]), const Color(0xFFF1E9D8), h: 0.12, kante: 0.05);
        }
        final m = (l + r) / 2;
        s
          ..strich(Offset(m, h.top + 1.4), Offset(m, h.top - 1.4), const Color(0xFFD2A24A), 0.2)
          ..koerper(vieleck([Offset(m, h.top - 1.4), Offset(m + 3.4, h.top - 1), Offset(m + 2.4, h.top - 0.4), Offset(m + 3.4, h.top + 0.2), Offset(m, h.top + 0.2)]), const Color(0xFFB2403A), h: 0.15)
          ..kreis(Offset(m + 1.2, h.top - 0.6), 0.34, const Color(0xFFE2B23E));
      case _:
        break;
    }
  }

  static Path _eck(double l, double o, double r, double u) => Path()..addRect(Rect.fromLTRB(l, o, r, u));

  /// Das Brett, auf dem die Figuren warten.
  void _regal(Canvas c, double y) {
    final s = Stift(c, 21), reihe = [for (final r in p.warten) if (r.bottom == y) r], l = p.hoch ? -1.0 : reihe.first.left - 1, re = p.hoch ? p.g.width + 1 : reihe.last.right + 1;
      maleHolz(s, Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTRB(l, y - 2.5, re, y + 0.1), const Radius.circular(0.3))), const Color(0xFF6E4A30), h: 0.5);
    for (final q in this.s.puppen) {
      final r = p.warten[q.nr];
      if (q.name.isEmpty || r.bottom != y) continue;
      maleText(c, q.name, Offset(r.center.dx, r.bottom - 0.72), 1.36, const Color(0xFFF6E7C8), breite: r.width - 0.3, zeilen: 1, schrift: MSchriftFamilie.ui);
    }
  }
}
