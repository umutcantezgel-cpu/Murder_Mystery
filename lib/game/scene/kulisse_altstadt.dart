import 'dart:math' as math;
import 'dart:ui';

import 'package:mordakte_core/mordakte_core.dart' show Rng;

import '../iso_math.dart';
import 'iso_pen.dart';
import 'palette.dart';

/// Baulücke in einer Häuserzeile: Kachel [x], [y] (links in der Straße nach
/// Süden, hinten in der Straße nach Osten), [breit] Kacheln an der Straße.
/// [ecke]: Auch die Seitenwand ist zu sehen und hat Fenster.
class Bauplatz {
  const Bauplatz(this.x, this.y, this.breit, {this.ost = false, this.ecke = false});

  final int x, y, breit;
  final bool ost, ecke;

  /// Als Farbfeld des Dings: Richtung, Breite, Ecke.
  String get kennung => '${ost ? 'o' : 's'}$breit${ecke ? 'e' : ''}';
}

/// Altstadt bei Regen (Kulisse `altstadt`): Hinter dem Haus laufen zwei Gassen
/// mit Kopfsteinpflaster und Straßenbahnschienen, gegenüber stehen Häuserzeilen
/// mit erleuchteten Fenstern und Läden, dahinter ein Kirchturm. Vorn liegt der
/// Marktplatz. Nur Darstellung.
class Altstadt {
  Altstadt(this.w, this.h, this.pal, {this.schnee = false});

  final int w, h;
  final ScenePalette pal;

  /// Im Winter liegt Schnee auf Dächern und Markt, die Gassen sind geräumt.
  final bool schnee;

  static const _schwarz = Color(0xFF000000);
  static const _warm = Color(0xFFFFC777), _hell = Color(0xFFFFE2A8);
  static const _rahmen = Color(0xFFE6DECB), _schneedecke = Color(0xFFDCE4EE);

  /// Gehweg am Haus bis −2, Fahrbahn −6 bis −3, Gehweg gegenüber −7, Häuser
  /// ab −8: gilt für die Gasse im Norden (y) und im Westen (x).
  static const gehweg = -2, bahnVon = -6, bahnBis = -3, drueben = -7, front = -8;

  late final List<Bauplatz> haeuser = () {
    final l = <Bauplatz>[const Bauplatz(-12, front, 5, ecke: true)];
    const breiten = [5, 4, 4, 5, 3, 4, 5, 4];
    var i = 0;
    for (var x = -2; x < w + 11; i++) {
      final b = breiten[i % breiten.length];
      l.add(Bauplatz(x, front, b));
      x += b;
    }
    i = 2;
    for (var y = -2; y < h + 11; i++) {
      final b = breiten[i % breiten.length];
      l.add(Bauplatz(front, y, b, ost: true));
      y += b;
    }
    return l;
  }();

  // --- Boden -------------------------------------------------------------------

  /// Kopfstein auf einer Kachel: kleine Steine in Bögen, nass und ungleich. Die Bögen gehen über je vier Kacheln, [spalte]
  /// sagt, welche davon es ist.
  static void kopfstein(Canvas c, int spalte, Rng rng, Color a, Color b) {
    final p = Paint();
    for (var j = 0; j < 5; j++) {
      for (var i = 0; i < 4; i++) {
        final u = (i + (j.isEven ? 0.0 : 0.5)) / 4;
        final bogen = 0.09 * math.sin(((spalte + u) % 4) / 4 * math.pi);
        final m = Offset(u + 0.125, (j + 0.5) / 5 - bogen + 0.05);
        final r = Rect.fromCenter(center: m, width: 0.2 + rng.nextDouble() * 0.03, height: 0.155 + rng.nextDouble() * 0.025);
        final ton = mix(a, b, rng.nextDouble());
        p.color = withAlpha(shade(b, -0.5), 0.55);
        c.drawRRect(RRect.fromRectAndRadius(r.shift(const Offset(0.014, 0.018)), const Radius.circular(0.05)), p);
        p.color = shade(ton, (rng.nextDouble() - 0.5) * 0.3);
        c.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(0.055)), p);
        // Nasser Glanz auf der Seite zum Licht.
        if (rng.chance(0.3)) {
          p.color = withAlpha(const Color(0xFFC6D2DC), 0.1 + rng.nextDouble() * 0.16);
          c.drawOval(Rect.fromCenter(center: m.translate(-0.03, -0.03), width: 0.1, height: 0.05), p);
        }
      }
    }
  }

  /// Gehwegplatten, zwei auf eine Kachel.
  static void platten(Canvas c, Rng rng, Color a, Color b) {
    final fuge = Paint()
      ..color = withAlpha(_schwarz, 0.32)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.022;
    for (var j = 0; j < 2; j++) {
      for (var i = 0; i < 2; i++) {
        final r = Rect.fromLTWH(i * 0.5, j * 0.5, 0.5, 0.5);
        c.drawRect(r, Paint()..color = withAlpha(shade(rng.chance(0.5) ? a : b, (rng.nextDouble() - 0.5) * 0.24), 0.75));
        c.drawRect(r, fuge);
      }
    }
  }

  /// Schienen, Bordsteine, Pfützen und der Widerschein der Fenster.
  void male(Canvas c, List<({double x, double y, double z, Color farbe})> spiegel, double weit) {
    final x1 = w + weit, y1 = h + weit;
    // Straßenbahn: Sie biegt von der einen Gasse in die andere.
    Path gleis(double s) {
      const r = 2.6;
      final m = (bahnVon + bahnBis + 1) / 2 + s;
      return Path()
        ..moveTo(x1, m)
        ..lineTo(m + r, m)
        ..arcToPoint(Offset(m, m + r), radius: const Radius.circular(r), clockwise: false)
        ..lineTo(m, y1);
    }

    for (final s in const [-0.62, 0.62]) {
      final weg = gleis(s);
      Paint strich(Color f, double b) => Paint()
        ..color = f
        ..style = PaintingStyle.stroke
        ..strokeWidth = b;
      c
        ..drawPath(weg, strich(const Color(0xCC1A1B1F), 0.17))
        ..drawPath(weg, strich(const Color(0xFF6E757D), 0.075))
        ..drawPath(weg.shift(const Offset(-0.015, -0.015)), strich(const Color(0xCCD3DCE4), 0.024));
    }
    // Bordsteine; an der Kreuzung bleibt die Bahn frei.
    final stein = Paint()..color = mix(const Color(0xFF8D8A84), pal.fog, 0.12);
    final rinne = Paint()..color = withAlpha(_schwarz, 0.4);
    void bord(double a0, double b0, double a1, double b1, Offset ri) {
      final r = Rect.fromLTRB(a0, b0, a1, b1);
      c
        ..drawRect(r.shift(ri * 0.11), rinne)
        ..drawRect(r, stein);
    }

    const innen = bahnBis + 1.0, aussen = bahnVon + 0.0;
    bord(innen, innen, x1, innen + 0.13, const Offset(0, -1));
    bord(innen, innen, innen + 0.13, y1, const Offset(-1, 0));
    bord(innen - 0.0, aussen - 0.13, x1, aussen, const Offset(0, 1));
    bord(aussen - 0.13, innen, aussen, y1, const Offset(1, 0));
    // Gullydeckel.
    for (final (x, y) in [(6.5, bahnBis + 0.62), (w - 3.5, bahnBis + 0.62), (bahnBis + 0.62, h * 0.5)]) {
      c.drawOval(Rect.fromCenter(center: Offset(x, y), width: 0.62, height: 0.62), Paint()..color = const Color(0xFF1D1F23));
      for (var i = -2; i <= 2; i++) {
        c.drawLine(Offset(x - 0.2, y + i * 0.1), Offset(x + 0.2, y + i * 0.1), Paint()
          ..color = const Color(0xFF555B63)
          ..strokeWidth = 0.04);
      }
    }
    // Pfützen.
    final rng = Rng(0x706675);
    if (schnee) {
      for (final quer in const [false, true]) {
        _schneewall(c, rng, innen + 0.4, quer ? y1 : x1, innen, -1, quer: quer);
        _schneewall(c, rng, innen, quer ? y1 : x1, aussen, 1, quer: quer);
      }
    }
    for (var i = 0; i < (schnee ? 0 : 46); i++) {
      final quer = i % 3;
      final o = switch (quer) {
        0 => Offset(-2 + rng.nextDouble() * (w + 10), bahnVon + 0.4 + rng.nextDouble() * 3.2),
        1 => Offset(bahnVon + 0.4 + rng.nextDouble() * 3.2, -2 + rng.nextDouble() * (h + 10)),
        _ => rng.chance(0.55) ? Offset(rng.nextDouble() * (w + 9), h + 1.5 + rng.nextDouble() * 8) : Offset(w + 1.5 + rng.nextDouble() * 8, rng.nextDouble() * (h + 9)),
      };
      final rx = 0.35 + rng.nextDouble() * 0.6, ry = rx * (0.4 + rng.nextDouble() * 0.3);
      c.save();
      c.translate(o.dx, o.dy);
      c.rotate(rng.nextDouble() * 0.9 - 0.45);
      final rand = Rect.fromCenter(center: Offset.zero, width: rx * 2, height: ry * 2);
      c
        ..drawOval(rand.inflate(0.05), Paint()..color = withAlpha(_schwarz, 0.2))
        ..drawOval(rand, Paint()..shader = Gradient.linear(rand.topLeft, rand.bottomRight, const [Color(0xB3657C90), Color(0xA62E3A48)]))
        ..drawOval(Rect.fromCenter(center: Offset(-rx * 0.25, -ry * 0.3), width: rx * 0.9, height: ry * 0.34), Paint()..color = const Color(0x66D3E1EC))
        ..drawArc(rand.deflate(0.03), 0.3, 1.9, false, Paint()
          ..color = const Color(0x55DCE8F0)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.025);
      c.restore();
    }
    // Was leuchtet, steht als Streifen im nassen Pflaster davor.
    for (final s in spiegel) {
      if (schnee && math.min(s.x, s.y) > gehweg + 1) continue;
      final fern = s.z * Iso.unitZ / (2 * Iso.halfH);
      weicherFleck(c, Offset(s.x + fern * 0.62, s.y + fern * 0.62), 0.55 + fern * 0.62, 0.3, math.pi / 4, s.farbe, 0.3);
      weicherFleck(c, Offset(s.x + fern * 0.8, s.y + fern * 0.8), 0.3 + fern * 0.3, 0.1, math.pi / 4, _hell, 0.34);
    }
  }

  /// Im Winter liegt statt der Pfützen Schnee am Bordstein, den der Pflug zur Seite geschoben hat.
  void _schneewall(Canvas c, Rng rng, double von, double bis, double kante, double seite, {required bool quer}) {
    Offset punkt(double a, double b) => quer ? Offset(kante + b * seite, a) : Offset(a, kante + b * seite);
    for (var a = von + rng.nextDouble(); a < bis;) {
      final lang = 2.2 + rng.nextDouble() * 4.5, dick = 0.2 + rng.nextDouble() * 0.16, welle = rng.nextDouble() * 6;
      Path wall(double anteil) => Path()
        ..addPolygon([
          punkt(a, 0),
          for (var k = 0; k <= 24; k++)
            if (k / 24 case final t)
              punkt(a + lang * t, dick * anteil * math.pow(math.sin(t * math.pi), 0.45) * (0.8 + 0.16 * math.sin(t * lang * 3.1 + welle) + 0.1 * math.sin(t * lang * 7.3 + welle * 2))),
          punkt(a + lang, 0),
        ], true);
      c
        ..drawPath(wall(1.28), Paint()..color = withAlpha(_schwarz, 0.22))
        ..drawPath(wall(1), Paint()..color = const Color(0xFFB9C7DA))
        ..drawPath(wall(0.62), Paint()..color = const Color(0xFFE6EDF5));
      a += lang + 0.3 + rng.nextDouble() * 1.4;
    }
  }

  // --- Häuser ------------------------------------------------------------------

  static const _putz = [Color(0xFFC9A66B), Color(0xFFB5705A), Color(0xFF7D9482), Color(0xFF8492A6), Color(0xFFD1C2A2), Color(0xFFA98BA0)];
  static const _laden = [Color(0xFF2F5D4C), Color(0xFF7A2E33), Color(0xFF2E4C6D), Color(0xFF8A5A24), Color(0xFF5A4468)];

  /// Höhe der Traufe für das Haus mit [samen]; die Zeile soll unruhig sein.
  static double traufe(int samen) => 1.2 + 0.98 * (2 + (samen >> 3) % 2);

  /// Höchster Punkt des Hauses samt Schornstein.
  static double hoehe(int samen, int breit) {
    final art = samen % 7;
    return traufe(samen) + (art == 0 || art == 3 || art > 4 ? breit * 0.52 + 0.3 : 1.15 + 0.65);
  }

  /// Leuchtet der Laden im Erdgeschoss?
  static bool offen(int samen) => (samen >> 5) % 5 < 3;

  /// Ein Haus der Zeile: Laden oder Hauseingang unten, darüber zwei oder drei
  /// Stockwerke, Giebel oder Traufe zur Straße.
  void stadthaus(IsoPen pen, Rng rng, int samen, {required int breit, required bool ecke, double tief = 3.6}) {
    final c = pen.c;
    final u0 = pen.east ? 1.0 - breit : 0.0, u1 = u0 + breit;
    const v1 = 1.0;
    final v0 = v1 - tief;
    final seite = pen.sideU(u0, u1), aus = pen.east ? -1.0 : 1.0;
    final ht = traufe(samen), stock = ((ht - 1.2) / 0.98).round();
    final art = samen % 7; // 0,1 Fachwerk · 2,3,4 Putz · 5,6 Backstein
    final fachwerk = art < 2, ziegel = art > 4, giebel = art == 0 || art == 3 || art > 4;
    final wand = mix(
      fachwerk ? const Color(0xFFDCCFB2) : ziegel ? const Color(0xFF8E4B3A) : _putz[rng.nextInt(_putz.length)],
      pal.fog,
      0.16,
    );
    final vorn = pen.east ? shade(wand, -0.2) : wand, neben = pen.east ? shade(wand, -0.02) : shade(wand, -0.36);
    final pfannen = mix(rng.chance(0.65) ? const Color(0xFF7C3F31) : const Color(0xFF4A4C55), pal.fog, 0.12);
    final dach = schnee ? mix(pfannen, _schneedecke, 0.84) : pfannen;
    final reihe = withAlpha(schnee ? pfannen : shade(dach, -0.6), schnee ? 0.22 : 0.45);
    final mitte = (u0 + u1) / 2, gh = giebel ? breit * 0.52 : 1.15;

    // Seitenwand mit Brandmauer.
    pen.onSide(seite, () {
      final r = Rect.fromLTRB(v0, 0, v1, ht);
      c.drawRect(r, Paint()..shader = Gradient.linear(r.topLeft, r.bottomLeft, [shade(neben, -0.35), neben]));
      if (!giebel) {
        c.drawPath(Path()..addPolygon([Offset(v0, ht), Offset(v1, ht), Offset((v0 + v1) / 2, ht + gh)], true), Paint()..color = neben);
      }
      if (ecke) {
        for (var s = 0; s <= stock; s++) {
          for (var i = 0; i < (tief / 1.2).round(); i++) {
            _fenster(c, v0 + 0.65 + i * 1.15, s == 0 ? 0.36 : 1.42 + (s - 1) * 0.98, 0.52, 0.6, rng, wand: neben, dunkler: pen.east ? 0 : 0.15);
          }
        }
      } else {
        _brandmauer(c, v0, v1, ht, samen, neben, ziegel: ziegel);
      }
    });

    // Dach.
    if (giebel) {
      final tiefe = seite + aus * 0.16, fall = gh / (breit / 2);
      final traufkante = ht - fall * 0.16;
      final flaeche = [pen.p(mitte, v0, ht + gh), pen.p(mitte, v1 - 0.06, ht + gh), pen.p(tiefe, v1 - 0.06, traufkante), pen.p(tiefe, v0, traufkante)];
      pen.poly(flaeche, pen.fill(shade(dach, pen.east ? 0.08 : -0.16)));
      for (var i = 1; i < 9; i++) {
        final t = i / 9, u = mitte + (tiefe - mitte) * t, z = ht + gh + (traufkante - ht - gh) * t;
        c.drawLine(pen.p(u, v0, z), pen.p(u, v1 - 0.06, z), pen.stroke(reihe, 0.9));
      }
      c.drawLine(flaeche[0], flaeche[1], pen.stroke(shade(dach, 0.3), 1.6));
    } else {
      const ue = 0.2;
      final first = (v0 + v1) / 2, fall = gh / (v1 - first);
      final unten = ht - fall * ue;
      final l = u0 - (pen.east ? 0.1 : 0.0), r = u1 + (pen.east ? 0.0 : 0.1);
      pen.poly([pen.p(l, first, ht + gh), pen.p(r, first, ht + gh), pen.p(r, v1 + ue, unten), pen.p(l, v1 + ue, unten)], pen.fill(shade(dach, pen.east ? -0.14 : 0.08)));
      for (var i = 1; i < 10; i++) {
        final t = i / 10, v = first + (v1 + ue - first) * t, z = ht + gh - fall * (v - first);
        c.drawLine(pen.p(l, v, z), pen.p(r, v, z), pen.stroke(reihe, 0.9));
      }
      // Nasse Ziegel fangen einzelne Lichter.
      for (var i = 0; i < 12; i++) {
        final v = first + rng.nextDouble() * (v1 - first), u = u0 + rng.nextDouble() * (breit - 0.4), z = ht + gh - fall * (v - first);
        c.drawLine(pen.p(u, v, z), pen.p(u + 0.22, v, z), pen.stroke(withAlpha(shade(dach, 0.5), 0.5), 1.1));
      }
      c.drawLine(pen.p(l, first, ht + gh), pen.p(r, first, ht + gh), pen.stroke(shade(dach, 0.32), 1.6));
      // Gauben mit kleinem Giebel.
      for (var i = 0; i < breit ~/ 2; i++) {
        final u = u0 + breit * (i + 0.5) / (breit ~/ 2), v = v1 - 0.42, zu = ht + gh - fall * (v - first);
        pen.box(u - 0.3, v - 0.55, u + 0.3, v, zu - 0.02, zu + 0.52, wand);
        pen.onFront(v, () => _fenster(c, u, zu + 0.08, 0.34, 0.36, rng, wand: vorn, schmuck: false));
        pen.poly([pen.p(u - 0.36, v + 0.04, zu + 0.5), pen.p(u + 0.36, v + 0.04, zu + 0.5), pen.p(u, v + 0.04, zu + 0.78)], pen.fill(shade(vorn, -0.1)));
        final s = u + aus * 0.38;
        pen.poly([pen.p(u, v + 0.06, zu + 0.8), pen.p(s, v + 0.06, zu + 0.48), pen.p(s, v - 0.62, zu + 0.48), pen.p(u, v - 0.62, zu + 0.8)], pen.fill(shade(dach, -0.2)));
        c.drawLine(pen.p(u - aus * 0.38, v + 0.06, zu + 0.48), pen.p(u, v + 0.06, zu + 0.8), pen.stroke(shade(dach, 0.2), 1.6));
        c.drawLine(pen.p(u, v + 0.06, zu + 0.8), pen.p(s, v + 0.06, zu + 0.48), pen.stroke(shade(dach, 0.2), 1.6));
      }
    }
    // Schornstein auf dem First.
    final ku = giebel ? mitte + aus * 0.3 : u0 + breit * (0.25 + rng.nextDouble() * 0.5), kv = giebel ? -1.4 : (v0 + v1) / 2 + 0.1;
    final kz = ht + gh - (giebel ? 0.3 : 0.2);
    pen.box(ku - 0.16, kv - 0.16, ku + 0.16, kv + 0.16, kz, kz + 0.75, mix(const Color(0xFF7A4B3C), pal.fog, 0.15));
    pen.box(ku - 0.2, kv - 0.2, ku + 0.2, kv + 0.2, kz + 0.72, kz + 0.82, const Color(0xFF4A4440));

    // Fassade.
    pen.onFront(v1, () {
      final umriss = Path()..moveTo(u0, 0)..lineTo(u0, ht);
      if (giebel && ziegel) {
        // Treppengiebel.
        const stufen = 5;
        for (var i = 0; i < stufen; i++) {
          final u = u0 + breit / 2 * i / stufen, z = ht + (gh + 0.22) * (i + 1) / stufen;
          umriss..lineTo(u, z)..lineTo(u0 + breit / 2 * (i + 1) / stufen - (i == stufen - 1 ? 0.24 : 0), z);
        }
        for (var i = stufen - 1; i >= 0; i--) {
          final z = ht + (gh + 0.22) * (i + 1) / stufen;
          umriss..lineTo(u1 - breit / 2 * (i + 1) / stufen + (i == stufen - 1 ? 0.24 : 0), z)..lineTo(u1 - breit / 2 * i / stufen, z);
        }
      } else if (giebel) {
        umriss.lineTo(mitte, ht + gh);
      }
      umriss..lineTo(u1, ht)..lineTo(u1, 0)..close();
      c.drawPath(umriss, Paint()..shader = Gradient.linear(Offset(0, 0), Offset(0, ht + gh), [shade(vorn, -0.42), vorn, shade(vorn, 0.06)], const [0, 0.35, 1]));
      c.save();
      c.clipPath(umriss);
      if (ziegel) _mauerwerk(c, u0, u1, ht + gh, vorn, rng);
      if (!ziegel && !fachwerk) {
        // Putzflecken und Eckquader.
        for (var i = 0; i < 7; i++) {
          weicherFleck(c, Offset(u0 + rng.nextDouble() * breit, rng.nextDouble() * ht), 0.5, 0.3, 0, shade(vorn, rng.chance(0.5) ? 0.18 : -0.25), 0.35);
        }
        final quader = Paint()..color = shade(vorn, 0.2);
        for (var z = 0.0; z < ht; z += 0.3) {
          final lang = (z / 0.3).round().isEven ? 0.26 : 0.17;
          c.drawRect(Rect.fromLTRB(u0, z + 0.02, u0 + lang, z + 0.27), quader);
          c.drawRect(Rect.fromLTRB(u1 - lang, z + 0.02, u1, z + 0.27), quader);
        }
      }
      c.restore();
      // Fenster der Stockwerke, dazu das Gebälk.
      final zahl = breit <= 3 ? 2 : breit == 4 ? 3 : 4, feld = breit / zahl;
      final laeden = !fachwerk && rng.chance(0.55) ? _laden[rng.nextInt(_laden.length)] : null;
      if (fachwerk) _gebaelk(c, u0, u1, ht, stock, zahl, giebel ? gh : 0, shade(const Color(0xFF4A2F22), pen.east ? -0.12 : 0));
      for (var s = 0; s < stock; s++) {
        for (var i = 0; i < zahl; i++) {
          _fenster(c, u0 + feld * (i + 0.5), 1.42 + s * 0.98, 0.46, 0.6, rng, wand: vorn, laeden: laeden, dunkler: pen.east ? 0.08 : 0);
        }
      }
      if (giebel) {
        _fenster(c, mitte, ht + gh * 0.16, 0.42, 0.5, rng, wand: vorn, laeden: null);
        if (breit > 3) c.drawCircle(Offset(mitte, ht + gh * 0.66), 0.13, Paint()..color = const Color(0xFF1B2229));
      }
      if (!fachwerk) {
        // Gesimse.
        final sims = Paint()..color = shade(vorn, 0.28), drunter = Paint()..color = withAlpha(_schwarz, 0.28);
        for (final z in [1.2, if (!giebel) ht - 0.09]) {
          c
            ..drawRect(Rect.fromLTRB(u0, z - 0.06, u1, z), drunter)
            ..drawRect(Rect.fromLTRB(u0 - 0.03, z, u1 + 0.03, z + 0.08), sims);
        }
      }
      if (giebel && !ziegel) {
        final kante = Paint()
          ..color = shade(dach, 0.18)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.09;
        c.drawPath(Path()..moveTo(u0 - 0.12, ht - 0.1)..lineTo(mitte, ht + gh + 0.03)..lineTo(u1 + 0.12, ht - 0.1), kante);
      }
    });
    _erdgeschoss(pen, rng, samen, u0, breit, vorn);
  }

  /// Eine Seitenwand ohne Nachbarn: Lagen und Flecken im Stein, ein Fallrohr, dazu Efeu, ein verblasstes Wandbild,
  /// kleine Treppenfenster oder abgeplatzter Putz. Man sieht sie, sobald sich das Haus davor gesenkt hat.
  void _brandmauer(Canvas c, double v0, double v1, double ht, int samen, Color f, {required bool ziegel}) {
    final rng = Rng(samen * 6151 + 29), b = v1 - v0;
    final stein = mix(const Color(0xFF7D6553), f, 0.4), feld = Rect.fromLTRB(v0, 0, v1, ht);
    c
      ..save()
      ..clipRect(feld);
    for (var i = 0; i < 6; i++) {
      weicherFleck(c, Offset(v0 + rng.nextDouble() * b, rng.nextDouble() * ht), 0.7, 0.4, 0, shade(f, rng.chance(0.5) ? 0.2 : -0.3), 0.3);
    }
    c.restore();
    void steine(Rect wo, Color farbe, int zahl) {
      final fuge = Paint()
        ..color = withAlpha(shade(farbe, 0.45), 0.3)
        ..strokeWidth = 0.014;
      for (var z = (wo.top / 0.13).ceil() * 0.13; z < wo.bottom; z += 0.13) {
        c.drawLine(Offset(wo.left, z), Offset(wo.right, z), fuge);
      }
      for (var i = 0; i < zahl; i++) {
        final lage = ((wo.top + rng.nextDouble() * wo.height) / 0.13).floor(), v = wo.left + (rng.nextDouble() * (wo.width - 0.3) / 0.28).floor() * 0.28 + (lage.isEven ? 0 : 0.14);
        c.drawRect(Rect.fromLTWH(v, lage * 0.13 + 0.012, 0.268, 0.108), Paint()..color = withAlpha(shade(farbe, rng.chance(0.5) ? 0.3 : -0.35), 0.4));
      }
    }

    if (ziegel) {
      steine(feld, f, (b * ht * 3.4).round());
    } else {
      // Unten, wo es feucht ist, ist der Putz vom Stein gefallen.
      for (var i = 0; i < 2; i++) {
        final m = Offset(v0 + b * (0.2 + 0.55 * rng.nextDouble()), i == 0 ? 0.35 : ht * (0.35 + rng.nextDouble() * 0.4)), r = 0.35 + rng.nextDouble() * 0.35, p = Path();
        for (var k = 0; k < 11; k++) {
          final o = m + Offset.fromDirection(k * 2 * math.pi / 11, r * (0.7 + rng.nextDouble() * 0.5)).scale(1, 0.62);
          k == 0 ? p.moveTo(o.dx, o.dy) : p.lineTo(o.dx, o.dy);
        }
        p.close();
        c
          ..drawPath(p, Paint()..color = stein)
          ..save()
          ..clipPath(p)
          ..clipRect(feld);
        steine(Rect.fromCenter(center: m, width: r * 2.6, height: r * 1.8), stein, 9);
        c
          ..restore()
          ..drawPath(p, Paint()..color = withAlpha(shade(f, 0.35), 0.5)..style = PaintingStyle.stroke..strokeWidth = 0.03);
      }
    }
    switch ((samen ~/ 7) % 4) {
      case 0: // Efeu, von unten her dicht und oben licht
        final wurzel = v0 + b * (0.3 + rng.nextDouble() * 0.35), hoch = ht * (0.62 + rng.nextDouble() * 0.3);
        for (final (dunkler, zahl) in const [(-0.4, 120), (-0.08, 130), (0.2, 80)]) {
          final gruen = mix(shade(const Color(0xFF44683A), dunkler), pal.fog, 0.14);
          for (var i = 0; i < zahl; i++) {
            final t = rng.nextDouble(), z = math.pow(t, 1.15) * hoch, v = wurzel + math.sin(z * 1.7 + samen) * 0.22 + (rng.nextDouble() + rng.nextDouble() - 1) * b * (0.44 - 0.27 * t);
            if (v < v0 + 0.08 || v > v1 - 0.3) continue;
            c.drawOval(Rect.fromCenter(center: Offset(v, z + 0.05), width: 0.21 - 0.06 * t, height: 0.18 - 0.05 * t), Paint()..color = schnee && dunkler > 0.2 && i.isEven ? withAlpha(_schneedecke, 0.85) : gruen);
          }
        }
      case 1: // ein Wandbild aus besseren Tagen
        final breite = math.min(b * 0.62, 2.6), r = Rect.fromLTWH(v0 + (b - breite) * 0.45, 1.35, breite, math.min(breite * 0.78, ht - 1.75));
        final grund = mix(const Color(0xFFE2CFA2), f, 0.42), farbe = mix(const [Color(0xFF8E2F2B), Color(0xFF2F5A6A), Color(0xFF3D5C3A)][samen % 3], f, 0.28);
        final p = Paint()..color = farbe, rand = Paint()..color = farbe..style = PaintingStyle.stroke..strokeWidth = 0.07..strokeCap = StrokeCap.round;
        c
          ..drawRect(r, Paint()..color = grund)
          ..drawRect(r.deflate(0.1), rand);
        _wandbild(c, r.center, r.shortestSide * 0.32, (samen ~/ 28) % 4, p, rand, grund);
        // Regen und Sonne haben daran genagt.
        for (var i = 0; i < 9; i++) {
          weicherFleck(c, Offset(r.left + rng.nextDouble() * r.width, r.top + rng.nextDouble() * r.height), 0.32, 0.2, 0, f, 0.55);
        }
      case 2: // das Treppenhaus
        for (var i = 0; 0.95 + i * 0.98 < ht - 0.5; i++) {
          _fenster(c, v0 + b * 0.42, 0.95 + i * 0.98, 0.32, 0.42, rng, wand: f, dunkler: 0.12, schmuck: false);
        }
    }
    // Fallrohr mit Schellen.
    final rohr = mix(const Color(0xFF56625F), f, 0.2), x = v1 - 0.2;
    c
      ..drawRect(Rect.fromLTRB(x - 0.07, 0.1, x + 0.06, ht), Paint()..color = withAlpha(_schwarz, 0.22))
      ..drawRect(Rect.fromLTRB(x - 0.04, 0.1, x + 0.04, ht), Paint()..color = rohr)
      ..drawRect(Rect.fromLTRB(x - 0.025, 0.1, x - 0.005, ht), Paint()..color = shade(rohr, 0.35));
    for (var z = 0.5; z < ht; z += 0.9) {
      c.drawRect(Rect.fromLTRB(x - 0.065, z, x + 0.065, z + 0.05), Paint()..color = shade(rohr, -0.35));
    }
  }

  /// Was auf der Mauer einmal gemalt war: Schirm, Tasse, Schlüssel oder Fisch. Lesen kann man daran nichts mehr.
  void _wandbild(Canvas c, Offset m, double r, int was, Paint p, Paint linie, Color grund) {
    switch (was) {
      case 0:
        c
          ..drawPath(
            Path()
              ..moveTo(m.dx - r, m.dy)
              ..arcToPoint(Offset(m.dx + r, m.dy), radius: Radius.circular(r))
              ..quadraticBezierTo(m.dx + r * 0.66, m.dy + r * 0.24, m.dx + r * 0.33, m.dy)
              ..quadraticBezierTo(m.dx, m.dy + r * 0.24, m.dx - r * 0.33, m.dy)
              ..quadraticBezierTo(m.dx - r * 0.66, m.dy + r * 0.24, m.dx - r, m.dy)
              ..close(),
            p,
          )
          ..drawPath(Path()..moveTo(m.dx, m.dy)..lineTo(m.dx, m.dy - r * 0.85)..arcToPoint(Offset(m.dx + r * 0.34, m.dy - r * 0.85), radius: Radius.circular(r * 0.17)), linie);
      case 1:
        c
          ..drawPath(Path()..moveTo(m.dx - r * 0.7, m.dy + r * 0.25)..lineTo(m.dx + r * 0.7, m.dy + r * 0.25)..quadraticBezierTo(m.dx + r * 0.6, m.dy - r * 0.7, m.dx, m.dy - r * 0.7)..quadraticBezierTo(m.dx - r * 0.6, m.dy - r * 0.7, m.dx - r * 0.7, m.dy + r * 0.25)..close(), p)
          ..drawOval(Rect.fromCenter(center: m.translate(r * 0.82, -r * 0.12), width: r * 0.5, height: r * 0.44), linie)
          ..drawOval(Rect.fromCenter(center: m.translate(0, -r * 0.84), width: r * 2.1, height: r * 0.2), p);
        for (final x in const [-0.3, 0.0, 0.3]) {
          c.drawPath(Path()..moveTo(m.dx + x * r, m.dy + r * 0.42)..quadraticBezierTo(m.dx + (x + 0.16) * r, m.dy + r * 0.62, m.dx + x * r, m.dy + r * 0.8)..quadraticBezierTo(m.dx + (x - 0.16) * r, m.dy + r * 0.95, m.dx + x * r, m.dy + r * 1.1), linie);
        }
      case 2:
        c
          ..drawCircle(m.translate(-r * 0.75, 0), r * 0.42, p)
          ..drawCircle(m.translate(-r * 0.75, 0), r * 0.19, Paint()..color = grund)
          ..drawRect(Rect.fromLTRB(m.dx - r * 0.4, m.dy - r * 0.09, m.dx + r * 1.05, m.dy + r * 0.09), p)
          ..drawRect(Rect.fromLTRB(m.dx + r * 0.86, m.dy - r * 0.44, m.dx + r * 1.05, m.dy), p)
          ..drawRect(Rect.fromLTRB(m.dx + r * 0.52, m.dy - r * 0.34, m.dx + r * 0.7, m.dy), p);
      default:
        c
          ..drawPath(Path()..moveTo(m.dx - r, m.dy)..quadraticBezierTo(m.dx - r * 0.2, m.dy + r * 0.75, m.dx + r * 0.62, m.dy)..quadraticBezierTo(m.dx - r * 0.2, m.dy - r * 0.75, m.dx - r, m.dy)..close(), p)
          ..drawPath(Path()..addPolygon([m.translate(r * 0.5, 0), m.translate(r * 1.05, r * 0.42), m.translate(r * 1.05, -r * 0.42)], true), p)
          ..drawCircle(m.translate(-r * 0.62, r * 0.1), r * 0.08, Paint()..color = grund);
    }
  }

  void _mauerwerk(Canvas c, double u0, double u1, double hoch, Color f, Rng rng) {
    final fuge = Paint()
      ..color = withAlpha(shade(f, 0.45), 0.3)
      ..strokeWidth = 0.014;
    var lage = 0;
    for (var z = 0.0; z < hoch; z += 0.13, lage++) {
      c.drawLine(Offset(u0, z), Offset(u1, z), fuge);
      for (var u = u0 + (lage.isEven ? 0.0 : 0.14); u < u1; u += 0.28) {
        c.drawLine(Offset(u, z), Offset(u, z + 0.13), fuge);
        if (rng.chance(0.12)) c.drawRect(Rect.fromLTWH(u, z, 0.28, 0.13), Paint()..color = withAlpha(shade(f, rng.chance(0.5) ? 0.3 : -0.35), 0.4));
      }
    }
  }

  void _gebaelk(Canvas c, double u0, double u1, double ht, int stock, int zahl, double gh, Color holz) {
    final p = Paint()
      ..color = holz
      ..strokeWidth = 0.1
      ..strokeCap = StrokeCap.butt;
    final feld = (u1 - u0) / zahl;
    for (var s = 0; s <= stock; s++) {
      final z = 1.22 + s * 0.98;
      c.drawLine(Offset(u0, z), Offset(u1, z), p..strokeWidth = 0.13);
      if (s == stock) break;
      p.strokeWidth = 0.09;
      for (var i = 0; i <= zahl; i++) {
        final u = (u0 + feld * i).clamp(u0 + 0.05, u1 - 0.05);
        c.drawLine(Offset(u, z), Offset(u, z + 0.98), p);
      }
      // Streben in den Ecken, Brüstungskreuze darunter.
      for (final (a, b) in [(u0 + 0.05, u0 + feld * 0.22), (u1 - 0.05, u1 - feld * 0.22)]) {
        c.drawLine(Offset(a, z + 0.92), Offset(b, z + 0.06), p);
      }
      c.drawLine(Offset(u0, z + 0.17), Offset(u1, z + 0.17), p..strokeWidth = 0.05);
    }
    if (gh > 0) {
      final m = (u0 + u1) / 2;
      p.strokeWidth = 0.09;
      c.drawLine(Offset(m - (u1 - u0) * 0.24, ht + gh * 0.52), Offset(m + (u1 - u0) * 0.24, ht + gh * 0.52), p);
      for (final s in const [-1.0, 1.0]) {
        c.drawLine(Offset(m + s * 0.36, ht), Offset(m + s * 0.36, ht + gh * 0.52), p);
        c.drawLine(Offset(m + s * (u1 - u0) * 0.38, ht), Offset(m + s * 0.4, ht + gh * 0.44), p);
        c.drawLine(Offset(m, ht + gh * 0.95), Offset(m + s * 0.3, ht + gh * 0.52), p);
      }
    }
  }

  /// Sprossenfenster um [u], Unterkante [z]: dunkel, warm erleuchtet oder mit
  /// flimmerndem Fernseher; manchmal sitzt eine Katze davor.
  void _fenster(Canvas c, double u, double z, double b, double h, Rng rng, {required Color wand, Color? laeden, double dunkler = 0, bool schmuck = true}) {
    final wahl = rng.nextDouble();
    final licht = wahl < 0.36, blau = wahl > 0.94;
    final r = Rect.fromLTRB(u - b / 2, z, u + b / 2, z + h);
    final rahmen = shade(_rahmen, -0.12 - dunkler);
    c.drawRect(r.inflate(0.05), Paint()..color = rahmen);
    if (licht || blau) {
      final f = licht ? shade(_warm, -dunkler * 0.5) : const Color(0xFF86B4D6);
      c.drawRect(r, Paint()..shader = Gradient.linear(r.topLeft, r.bottomLeft, [shade(f, -0.2), licht ? _hell : shade(f, 0.2)]));
      // Vorhänge.
      final stoff = Paint()..color = withAlpha(shade(licht ? const Color(0xFFD08A4A) : const Color(0xFF4A6A86), -0.1), 0.75);
      final t = 0.12 + rng.nextDouble() * 0.1;
      c
        ..drawRect(Rect.fromLTRB(r.left, z, r.left + b * t, z + h), stoff)
        ..drawRect(Rect.fromLTRB(r.right - b * t, z, r.right, z + h), stoff);
    } else {
      c.drawRect(r, Paint()..shader = Gradient.linear(r.topLeft, r.bottomRight, const [Color(0xFF1C242D), Color(0xFF364451)]));
      c.drawPath(
        Path()..addPolygon([Offset(r.left + b * 0.1, z + h * 0.45), Offset(r.left + b * 0.45, z + h * 0.95), Offset(r.left + b * 0.62, z + h * 0.95), Offset(r.left + b * 0.2, z + h * 0.35)], true),
        Paint()..color = const Color(0x2EC4D6E4),
      );
    }
    if (schmuck) {
      final was = rng.nextDouble();
      final schatten = Paint()..color = licht || blau ? const Color(0xE62A1D18) : const Color(0xFF10151A);
      if (was < 0.07) {
        // Katze auf der Fensterbank.
        final o = Offset(u + b * 0.12, z);
        c
          ..drawOval(Rect.fromCenter(center: o.translate(0, 0.1), width: 0.17, height: 0.22), schatten)
          ..drawCircle(o.translate(-0.02, 0.24), 0.06, schatten)
          ..drawPath(Path()..addPolygon([o.translate(-0.08, 0.26), o.translate(-0.065, 0.34), o.translate(-0.025, 0.29), o.translate(0.02, 0.34), o.translate(0.04, 0.26)], true), schatten);
      } else if (was < 0.3) {
        // Blumenkasten.
        c.drawRect(Rect.fromLTRB(r.left - 0.02, z - 0.13, r.right + 0.02, z - 0.03), Paint()..color = const Color(0xFF5E4030));
        for (var i = 0; i < 6; i++) {
          final o = Offset(r.left + b * (i + 0.5) / 6, z + 0.01 + rng.nextDouble() * 0.05);
          c
            ..drawCircle(o, 0.06, Paint()..color = const Color(0xFF3E6238))
            ..drawCircle(o.translate(0.01, 0.03), 0.032, Paint()..color = i.isEven ? const Color(0xFFCF5A52) : const Color(0xFFE2A8B8));
        }
      }
    }
    final sprosse = Paint()
      ..color = rahmen
      ..strokeWidth = 0.035;
    c
      ..drawLine(Offset(u, z), Offset(u, z + h), sprosse)
      ..drawLine(Offset(r.left, z + h * 0.62), Offset(r.right, z + h * 0.62), sprosse)
      ..drawRect(Rect.fromLTRB(r.left - 0.08, z - 0.09, r.right + 0.08, z - 0.03), Paint()..color = shade(rahmen, 0.1));
    if (laeden case final f?) {
      final farbe = shade(f, 0.12 - dunkler), fuge = Paint()
        ..color = withAlpha(_schwarz, 0.35)
        ..strokeWidth = 0.014;
      for (final x in [r.left - 0.05 - b * 0.4, r.right + 0.05]) {
        c.drawRect(Rect.fromLTWH(x, z - 0.02, b * 0.4, h + 0.04), Paint()..color = farbe);
        for (var i = 1; i < 6; i++) {
          c.drawLine(Offset(x + 0.02, z + h * i / 6), Offset(x + b * 0.4 - 0.02, z + h * i / 6), fuge);
        }
      }
    }
  }

  /// Haustür, daneben Schaufenster mit Markise oder zwei Fenster.
  void _erdgeschoss(IsoPen pen, Rng rng, int samen, double u0, int breit, Color wand) {
    final c = pen.c;
    const v = 1.0;
    final laden = (samen >> 5) % 5 < 4, an = offen(samen), farbe = _laden[(samen >> 9) % _laden.length];
    final tuerLinks = (samen >> 12).isEven;
    final tu = tuerLinks ? u0 + 0.62 : u0 + breit - 0.62;
    pen.onFront(v, () {
      c.drawRect(Rect.fromLTRB(u0, 0, u0 + breit, 0.16), Paint()..color = shade(wand, -0.5));
      // Tür mit Oberlicht und Stufe.
      final t = Rect.fromLTRB(tu - 0.27, 0.06, tu + 0.27, 1.0);
      c
        ..drawRect(t.inflate(0.07), Paint()..color = shade(_rahmen, -0.25))
        ..drawRect(t, Paint()..color = shade(farbe, -0.15))
        ..drawRect(Rect.fromLTRB(tu - 0.21, 0.78, tu + 0.21, 0.94), Paint()..color = an ? _warm : const Color(0xFF242E38))
        ..drawRect(Rect.fromLTRB(tu - 0.19, 0.16, tu - 0.03, 0.7), Paint()..color = shade(farbe, -0.4))
        ..drawRect(Rect.fromLTRB(tu + 0.03, 0.16, tu + 0.19, 0.7), Paint()..color = shade(farbe, -0.4))
        ..drawCircle(Offset(tu + 0.21, 0.46), 0.025, Paint()..color = const Color(0xFFD9B25A));
    });
    pen.box(tu - 0.36, v, tu + 0.36, v + 0.22, 0, 0.07, const Color(0xFF7B7770));
    final a = tuerLinks ? u0 + 1.2 : u0 + 0.28, b = tuerLinks ? u0 + breit - 0.28 : u0 + breit - 1.2;
    if (!laden) {
      pen.onFront(v, () {
        for (final u in breit > 3 ? [a + (b - a) * 0.25, a + (b - a) * 0.75] : [(a + b) / 2]) {
          _fenster(c, u, 0.42, 0.5, 0.56, rng, wand: wand);
        }
      });
      return;
    }
    pen.onFront(v, () {
      final r = Rect.fromLTRB(a, 0.26, b, 0.94);
      c
        ..drawRect(Rect.fromLTRB(a - 0.08, 0.14, b + 0.08, 1.14), Paint()..color = shade(farbe, 0.02))
        ..drawRect(r, Paint()..shader = Gradient.linear(r.topLeft, r.bottomLeft, an ? [shade(_warm, -0.3), _hell] : const [Color(0xFF1B232B), Color(0xFF33404C)]));
      _auslage(c, r, rng, samen % 4, an);
      final sprosse = Paint()
        ..color = shade(farbe, 0.1)
        ..strokeWidth = 0.045;
      for (var i = 1; i < 3; i++) {
        c.drawLine(Offset(a + (b - a) * i / 3, r.top), Offset(a + (b - a) * i / 3, r.bottom), sprosse);
      }
      if (!an) {
        c.drawPath(Path()..addPolygon([Offset(a + 0.15, r.top), Offset(a + 0.7, r.bottom), Offset(a + 1.0, r.bottom), Offset(a + 0.45, r.top)], true), Paint()..color = const Color(0x22C4D6E4));
      }
    });
    // Gestreifte Markise.
    const vor = 0.62, oben = 1.12, unten = 0.86;
    final n = math.max(6, ((b - a) / 0.24).round());
    for (var i = 0; i < n; i++) {
      final l = a - 0.1 + (b - a + 0.2) * i / n, r = a - 0.1 + (b - a + 0.2) * (i + 1) / n;
      final f = i.isEven ? shade(farbe, 0.22) : const Color(0xFFD9D0BC);
      pen.poly([pen.p(l, v, oben), pen.p(r, v, oben), pen.p(r, v + vor, unten), pen.p(l, v + vor, unten)], pen.fill(pen.east ? shade(f, -0.2) : f));
      pen.poly([pen.p(l, v + vor, unten), pen.p(r, v + vor, unten), pen.p((l + r) / 2, v + vor, unten - 0.12)], pen.fill(shade(f, -0.22)));
    }
    // Ausleger mit goldenem Zeichen, ohne Schrift.
    final su = tuerLinks ? b + 0.12 : a - 0.12;
    c
      ..drawLine(pen.p(su, v, 1.5), pen.p(su, v + 0.7, 1.5), pen.stroke(const Color(0xFF23252A), 1.8))
      ..drawLine(pen.p(su, v, 1.25), pen.p(su, v + 0.45, 1.5), pen.stroke(const Color(0xFF23252A), 1.1));
    final m = pen.p(su, v + 0.56, 1.26);
    c
      ..drawLine(pen.p(su, v + 0.56, 1.5), m.translate(0, -7), pen.stroke(const Color(0xFF23252A), 1))
      ..drawOval(Rect.fromCenter(center: m, width: 12, height: 15), pen.fill(const Color(0xFF8C6A2C)))
      ..drawOval(Rect.fromCenter(center: m.translate(-0.6, -0.4), width: 9.6, height: 12.4), pen.fill(const Color(0xFFE2BC62)));
    _zunftzeichen(c, m, samen % 4);
    if (an) weicherFleck(c, pen.p((a + b) / 2, v + 0.75, 0), 34.0 * breit / 2, 17, pen.east ? -0.46 : 0.46, _warm, 0.34);
  }

  /// Was im Schaufenster liegt: Brot, Bücher, Hüte oder Blumen.
  void _auslage(Canvas c, Rect r, Rng rng, int sorte, bool an) {
    final d = an ? 0.0 : -0.45;
    c.drawRect(Rect.fromLTRB(r.left, r.top, r.right, r.top + 0.07), Paint()..color = shade(const Color(0xFF7A5636), d));
    final n = ((r.width) / 0.3).floor();
    for (var i = 0; i < n; i++) {
      final u = r.left + r.width * (i + 0.5) / n, z = r.top + 0.07;
      switch (sorte) {
        case 0:
          c
            ..drawOval(Rect.fromCenter(center: Offset(u, z + 0.08), width: 0.26, height: 0.16), Paint()..color = shade(const Color(0xFFB87333), d))
            ..drawOval(Rect.fromCenter(center: Offset(u - 0.02, z + 0.1), width: 0.16, height: 0.07), Paint()..color = shade(const Color(0xFFE0A45C), d));
          if (i.isOdd) c.drawOval(Rect.fromCenter(center: Offset(u, z + 0.22), width: 0.2, height: 0.12), Paint()..color = shade(const Color(0xFFC98A48), d));
        case 1:
          var x = u - 0.12;
          for (var k = 0; k < 4; k++) {
            final b = 0.045 + rng.nextDouble() * 0.03, h = 0.2 + rng.nextDouble() * 0.12;
            c.drawRect(Rect.fromLTWH(x, z, b, h), Paint()..color = shade(_laden[rng.nextInt(_laden.length)], 0.2 + d));
            x += b + 0.004;
          }
        case 2:
          c
            ..drawRect(Rect.fromCenter(center: Offset(u, z + 0.09), width: 0.025, height: 0.18), Paint()..color = shade(const Color(0xFF6B5138), d))
            ..drawOval(Rect.fromCenter(center: Offset(u, z + 0.19), width: 0.27, height: 0.06), Paint()..color = shade(_laden[i % _laden.length], 0.1 + d))
            ..drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(u, z + 0.26), width: 0.15, height: 0.14), const Radius.circular(0.05)), Paint()..color = shade(_laden[i % _laden.length], 0.16 + d));
        default:
          c.drawRect(Rect.fromCenter(center: Offset(u, z + 0.06), width: 0.13, height: 0.12), Paint()..color = shade(const Color(0xFFA7603E), d));
          for (var k = 0; k < 5; k++) {
            final o = Offset(u + (rng.nextDouble() - 0.5) * 0.2, z + 0.16 + rng.nextDouble() * 0.16);
            c
              ..drawCircle(o, 0.05, Paint()..color = shade(const Color(0xFF4F7A44), d))
              ..drawCircle(o.translate(0.01, 0.02), 0.028, Paint()..color = shade(const [Color(0xFFE0708A), Color(0xFFF0C24E), Color(0xFFB98AD6)][k % 3], d));
          }
      }
    }
  }

  void _zunftzeichen(Canvas c, Offset m, int sorte) {
    final p = Paint()
      ..color = const Color(0xFF4A3214)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3
      ..strokeCap = StrokeCap.round;
    switch (sorte) {
      case 0: // Brezel
        c
          ..drawOval(Rect.fromCenter(center: m.translate(-1.7, 0.4), width: 3.4, height: 4), p)
          ..drawOval(Rect.fromCenter(center: m.translate(1.7, 0.4), width: 3.4, height: 4), p)
          ..drawLine(m.translate(-2.6, -2.4), m.translate(1.6, 2.6), p)
          ..drawLine(m.translate(2.6, -2.4), m.translate(-1.6, 2.6), p);
      case 1: // Buch
        c
          ..drawPath(Path()..moveTo(m.dx - 3.4, m.dy - 2)..quadraticBezierTo(m.dx - 1.6, m.dy - 3, m.dx, m.dy - 1.6)..quadraticBezierTo(m.dx + 1.6, m.dy - 3, m.dx + 3.4, m.dy - 2)..lineTo(m.dx + 3.4, m.dy + 2.4)..quadraticBezierTo(m.dx + 1.6, m.dy + 1.4, m.dx, m.dy + 2.8)..quadraticBezierTo(m.dx - 1.6, m.dy + 1.4, m.dx - 3.4, m.dy + 2.4)..close(), p)
          ..drawLine(m.translate(0, -1.6), m.translate(0, 2.8), p);
      case 2: // Hut
        c
          ..drawLine(m.translate(-3.6, 1.8), m.translate(3.6, 1.8), p)
          ..drawRect(Rect.fromLTRB(m.dx - 2, m.dy - 2.6, m.dx + 2, m.dy + 1.6), Paint()..color = const Color(0xFF4A3214));
      default: // Blume
        for (var i = 0; i < 5; i++) {
          final a = i * math.pi * 0.4 - math.pi / 2;
          c.drawCircle(m.translate(math.cos(a) * 2.3, math.sin(a) * 2.5), 1.5, p);
        }
    }
  }

  /// Kirchturm hinter den Dächern: Schallöffnungen im Licht, spitzer Helm.
  void kirchturm(IsoPen pen, Rng rng) {
    final c = pen.c;
    final stein = mix(const Color(0xFF8B8276), pal.fog, 0.22), kupfer = mix(const Color(0xFF4F7F70), pal.fog, 0.2);
    const a = -1.2, b = 1.2, z = 6.4;
    pen.box(a, a, b, b, 0, z, stein);
    for (final sued in const [true, false]) {
      void ebene() {
        final fuge = Paint()
          ..color = withAlpha(_schwarz, 0.14)
          ..strokeWidth = 0.02;
        for (var i = 1; i < 26; i++) {
          c.drawLine(Offset(a, i * 0.25), Offset(b, i * 0.25), fuge);
        }
        final hell = Paint()..color = withAlpha(shade(stein, sued ? 0.25 : -0.15), 0.9);
        for (final u in const [a + 0.12, b - 0.12]) {
          c.drawRect(Rect.fromCenter(center: Offset(u, z / 2), width: 0.24, height: z), hell);
        }
        for (final h in const [4.3, 6.3]) {
          c.drawRect(Rect.fromLTRB(a - 0.06, h, b + 0.06, h + 0.12), hell);
        }
        // Zwei Schallöffnungen mit Lamellen.
        for (final u in const [-0.42, 0.42]) {
          final bogen = Path()
            ..moveTo(u - 0.24, 4.75)
            ..lineTo(u - 0.24, 5.6)
            ..arcToPoint(Offset(u + 0.24, 5.6), radius: const Radius.circular(0.24), clockwise: false)
            ..lineTo(u + 0.24, 4.75)
            ..close();
          c.drawPath(bogen, Paint()..color = sued ? _warm : shade(_warm, -0.25));
          for (var i = 0; i < 6; i++) {
            c.drawLine(Offset(u - 0.24, 4.85 + i * 0.15), Offset(u + 0.24, 4.85 + i * 0.15), Paint()
              ..color = const Color(0xCC33271E)
              ..strokeWidth = 0.05);
          }
        }
        // Rosette.
        c
          ..drawCircle(const Offset(0, 3.5), 0.46, hell)
          ..drawCircle(const Offset(0, 3.5), 0.38, Paint()..color = const Color(0xFF2B3A52));
        for (var i = 0; i < 8; i++) {
          final w = i * math.pi / 4;
          c.drawCircle(Offset(math.cos(w) * 0.23, 3.5 + math.sin(w) * 0.23), 0.085, Paint()..color = const [Color(0xFFE0A24A), Color(0xFF6FA6D0), Color(0xFFC75B52), Color(0xFF7FB58A)][i % 4]);
        }
        c.drawCircle(const Offset(0, 3.5), 0.09, Paint()..color = _hell);
        c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(-0.12, 1.5, 0.12, 2.4), const Radius.circular(0.12)), Paint()..color = const Color(0xFF1C242C));
      }

      sued ? pen.onFront(b, ebene) : pen.onSide(b, ebene);
    }
    // Helm.
    const d = 1.36, spitz = 10.6;
    final s = pen.p(0, 0, spitz);
    pen.poly([pen.p(-d, d, z), pen.p(d, d, z), s], pen.fill(schnee ? mix(kupfer, _schneedecke, 0.7) : shade(kupfer, 0.12)));
    pen.poly([pen.p(d, d, z), pen.p(d, -d, z), s], pen.fill(schnee ? mix(shade(kupfer, -0.26), _schneedecke, 0.4) : shade(kupfer, -0.26)));
    for (var i = 1; i < 5; i++) {
      c.drawLine(pen.p(-d + 2 * d * i / 5, d, z), s, pen.stroke(withAlpha(shade(kupfer, -0.5), 0.4), 0.9));
      c.drawLine(pen.p(d, d - 2 * d * i / 5, z), s, pen.stroke(withAlpha(shade(kupfer, -0.6), 0.4), 0.9));
    }
    const gold = Color(0xFFE0B65A);
    c
      ..drawLine(s, s.translate(0, -17), pen.stroke(gold, 1.8))
      ..drawCircle(s.translate(0, -3), 2.6, pen.fill(gold));
    // Wetterhahn.
    final hahn = s.translate(0, -17);
    c.drawPath(Path()..addPolygon([hahn.translate(-7, -1), hahn.translate(-6, -7), hahn.translate(-2, -3), hahn.translate(3, -4), hahn.translate(4, -8), hahn.translate(7, -7), hahn.translate(5, 0), hahn.translate(-2, 1)], true), pen.fill(gold));
  }

  // --- Marktplatz ----------------------------------------------------------------

  /// Litfaßsäule mit bunten Plakaten, ohne Schrift.
  void litfass(IsoPen pen, Rng rng) {
    final c = pen.c;
    pen.oval(0.62, 0.64, 0, 0.52, pen.fill(withAlpha(_schwarz, 0.34)));
    pen.cylinder(0.5, 0.5, 0.47, 0, 0.16, const Color(0xFF5D5A55));
    pen.cylinder(0.5, 0.5, 0.42, 0.16, 1.42, const Color(0xFFB9AD94));
    final unten = pen.p(0.5, 0.5, 0.16), hoch = 1.26 * Iso.unitZ;
    final br = 0.42 * IsoPen.rx;
    c.save();
    c.clipRect(Rect.fromLTRB(unten.dx - br, unten.dy - hoch - 6, unten.dx + br, unten.dy + 12));
    const f = [Color(0xFFB8453A), Color(0xFF2E5F7E), Color(0xFFD9A441), Color(0xFF3F7A5C), Color(0xFFE4D6B4), Color(0xFF7A4B80)];
    for (var i = 0; i < 6; i++) {
      final w0 = -1.0 + (i % 3) * 0.68, w1 = w0 + 0.62;
      final z0 = 5.0 + (i ~/ 3) * 24, z1 = z0 + 20;
      Offset q(double t, double z) => unten.translate(math.sin(t * 1.35) * br, math.cos(t * 1.35) * br * 0.5 - z);
      final farbe = f[(i + rng.nextInt(2)) % f.length];
      c.drawPath(Path()..addPolygon([q(w0, z0), q((w0 + w1) / 2, z0), q(w1, z0), q(w1, z1), q((w0 + w1) / 2, z1), q(w0, z1)], true), pen.fill(shade(farbe, w0 > 0.2 ? -0.3 : 0)));
      final m = q((w0 + w1) / 2, (z0 + z1) / 2);
      c.drawCircle(m.translate(0, -1), 3.4, pen.fill(withAlpha(shade(farbe, 0.5), 0.85)));
      c.drawLine(q(w0 + 0.12, z0 + 3.4), q(w1 - 0.12, z0 + 3.4), pen.stroke(withAlpha(const Color(0xFFF2E7CC), 0.8), 1));
    }
    c.restore();
    pen.cylinder(0.5, 0.5, 0.5, 1.42, 1.5, const Color(0xFF3B5E50));
    pen.cylinder(0.5, 0.5, 0.46, 1.5, 1.74, const Color(0xFF3B5E50), rTop: 0.12);
    c.drawCircle(pen.p(0.5, 0.5, 1.8), 2.8, pen.fill(const Color(0xFFC7A24E)));
  }

  /// Marktbrunnen, gut zwei Kacheln breit, das Wasser von unten beleuchtet.
  void brunnen(IsoPen pen) {
    final c = pen.c;
    final stein = mix(const Color(0xFF9A9388), pal.fog, 0.14);
    weicherFleck(c, pen.p(0.5, 0.6, 0), 74, 36, 0, _schwarz, 0.5);
    pen.cylinder(0.5, 0.5, 1.12, 0, 0.12, shade(stein, -0.2));
    pen.cylinder(0.5, 0.5, 1.0, 0.12, 0.46, stein);
    final rand = pen.groundOval(0.5, 0.5, 0.46, 0.86);
    c
      ..drawOval(rand, Paint()..shader = Gradient.radial(rand.center, rand.width / 2, const [Color(0xFFBFE4EC), Color(0xFF4E8DA0), Color(0xFF1E4352)], const [0, 0.45, 1]))
      ..drawOval(rand.deflate(9), pen.stroke(const Color(0x66E8F6FA), 1))
      ..drawOval(rand.deflate(17), pen.stroke(const Color(0x55E8F6FA), 1));
    pen.cylinder(0.5, 0.5, 0.17, 0.42, 1.0, stein, rTop: 0.12);
    pen.cylinder(0.5, 0.5, 0.2, 0.98, 1.12, shade(stein, 0.06), rTop: 0.44);
    final schale = pen.groundOval(0.5, 0.5, 1.12, 0.38);
    c.drawOval(schale, pen.fill(const Color(0xFF74AEBE)));
    pen.cylinder(0.5, 0.5, 0.09, 1.1, 1.42, stein, rTop: 0.07);
    pen.sphere(0.5, 0.5, 1.5, 0.12, shade(stein, 0.1));
    // Wasserfäden über den Rand der Schale.
    for (var i = 0; i < 9; i++) {
      final a = i * math.pi / 8, x = math.cos(a), y = math.sin(a);
      final o = schale.center.translate(x * schale.width / 2, y * schale.height / 2);
      c.drawPath(Path()..moveTo(o.dx, o.dy)..quadraticBezierTo(o.dx + x * 5, o.dy + 2, o.dx + x * 6, o.dy + 25 + y * 3), pen.stroke(const Color(0x99D9F0F6), 1.2));
    }
  }

  /// Niedrige Platzleuchte mit zwei Kugeln.
  void kandelaber(IsoPen pen) {
    final c = pen.c;
    const eisen = Color(0xFF2A2D33);
    pen.oval(0.56, 0.58, 0, 0.2, pen.fill(withAlpha(_schwarz, 0.36)));
    pen.cylinder(0.5, 0.5, 0.12, 0, 0.22, eisen, rTop: 0.07);
    c.drawLine(pen.p(0.5, 0.5, 0.2), pen.p(0.5, 0.5, 1.62), pen.stroke(eisen, 2.6));
    final m = pen.p(0.5, 0.5, 1.5);
    for (final s in const [-1.0, 1.0]) {
      final k = m.translate(s * 9.5, -7);
      c
        ..drawPath(Path()..moveTo(m.dx, m.dy + 2)..quadraticBezierTo(m.dx + s * 9, m.dy + 4, k.dx, k.dy + 4), pen.stroke(eisen, 1.8))
        ..drawCircle(k, 5.2, Paint()..shader = Gradient.radial(k.translate(-1.2, -1.4), 6, const [Color(0xFFFFF8E2), Color(0xFFFFD995), Color(0xFFD99F52)], const [0, 0.55, 1]))
        ..drawRect(Rect.fromCenter(center: k.translate(0, 5.2), width: 5, height: 1.8), pen.fill(eisen));
    }
    c.drawCircle(pen.p(0.5, 0.5, 1.68), 2.2, pen.fill(const Color(0xFFC7A24E)));
  }

  /// Marktstand mit gestreiftem Dach und Kisten, für die Nacht verhängt.
  void marktstand(IsoPen pen, Rng rng) {
    final c = pen.c;
    final farbe = _laden[rng.nextInt(_laden.length)];
    weicherFleck(c, pen.p(0.2, 0.6, 0), 58, 26, 0, _schwarz, 0.45);
    const holz = Color(0xFF6D4C32);
    for (final (u, v) in const [(-0.55, 0.12), (0.95, 0.12)]) {
      pen.box(u - 0.04, v - 0.04, u + 0.04, v + 0.04, 0, 1.3, holz);
    }
    pen.box(-0.6, 0.2, 1.0, 0.8, 0, 0.5, holz);
    for (var i = 1; i < 9; i++) {
      c.drawLine(pen.p(-0.6 + 0.178 * i, 0.8, 0), pen.p(-0.6 + 0.178 * i, 0.8, 0.5), pen.stroke(const Color(0x55000000), 0.9));
    }
    pen.topRect(-0.64, 0.16, 1.04, 0.84, 0.52, pen.fill(const Color(0xFF8A6442)));
    for (var i = 0; i < 4; i++) {
      final u = -0.42 + i * 0.4;
      pen.box(u - 0.15, 0.32, u + 0.15, 0.68, 0.52, 0.64, const Color(0xFFA57C4E));
      for (var k = 0; k < 6; k++) {
        c.drawCircle(pen.p(u - 0.1 + (k % 3) * 0.1, 0.42 + (k ~/ 3) * 0.16, 0.69), 2.5, pen.fill(const [Color(0xFFC94A3C), Color(0xFFE0A33A), Color(0xFF6E9A48), Color(0xFFD9783A)][i]));
      }
    }
    for (final (u, v) in const [(-0.55, 0.9), (0.95, 0.9)]) {
      pen.box(u - 0.04, v - 0.04, u + 0.04, v + 0.04, 0, 1.12, holz);
    }
    const n = 9;
    for (var i = 0; i < n; i++) {
      final l = -0.72 + 1.84 * i / n, r = -0.72 + 1.84 * (i + 1) / n;
      final f = i.isEven ? shade(farbe, 0.24) : const Color(0xFFDCD3BF);
      pen.poly([pen.p(l, 0, 1.36), pen.p(r, 0, 1.36), pen.p(r, 1.05, 1.1), pen.p(l, 1.05, 1.1)], pen.fill(f));
      pen.poly([pen.p(l, 1.05, 1.1), pen.p(r, 1.05, 1.1), pen.p(r, 1.05, 1.01), pen.p((l + r) / 2, 1.05, 0.95), pen.p(l, 1.05, 1.01)], pen.fill(shade(f, -0.24)));
    }
    pen.poly([pen.p(1.12, 0, 1.36), pen.p(1.12, 1.05, 1.1), pen.p(1.12, 1.05, 1.02), pen.p(1.12, 0, 1.28)], pen.fill(shade(farbe, -0.3)));
    if (schnee) {
      // Schnee auf dem Dach, nach vorn abgerutscht.
      Offset d(double u, double v) => pen.p(u, v, 1.39 - v * 0.248);
      final kante = [for (var i = 0; i <= 14; i++) d(1.12 - 1.84 * i / 14, 0.62 + 0.12 * math.sin(i * 1.9 + farbe.r * 9) + 0.06 * math.sin(i * 4.1))];
      pen.poly([d(-0.72, -0.02), d(1.12, -0.02), ...kante], pen.fill(_schneedecke));
      c.drawPath(Path()..addPolygon(kante, false), pen.stroke(const Color(0x66829AB4), 1.6));
    }
  }

  /// Sitzbank aus Latten mit eisernen Füßen.
  void bank(IsoPen pen) {
    pen.oval(0.5, 0.62, 0, 0.42, pen.fill(withAlpha(_schwarz, 0.3)));
    const eisen = Color(0xFF26292E), holz = Color(0xFF7D5836);
    for (final u in const [-0.12, 0.98]) {
      pen.box(u, 0.3, u + 0.06, 0.74, 0, 0.3, eisen);
      pen.box(u, 0.3, u + 0.06, 0.36, 0.3, 0.66, eisen);
    }
    for (var i = 0; i < 3; i++) {
      pen.box(-0.18, 0.4 + i * 0.12, 1.1, 0.49 + i * 0.12, 0.3, 0.34, holz);
    }
    for (var i = 0; i < 2; i++) {
      pen.box(-0.18, 0.3, 1.1, 0.34, 0.44 + i * 0.13, 0.53 + i * 0.13, shade(holz, 0.08));
    }
    if (schnee) {
      pen.box(-0.14, 0.42, 0.42, 0.7, 0.34, 0.38, _schneedecke);
      pen.box(-0.18, 0.3, 1.1, 0.345, 0.66, 0.7, _schneedecke);
    }
  }

  /// Poller mit hängender Kette zum nächsten
  /// ([nach]: `s` läuft nach Osten, `o` nach Süden, sonst hängt keine).
  void poller(IsoPen pen, {String? nach}) {
    final c = pen.c;
    pen.oval(0.56, 0.58, 0, 0.14, pen.fill(withAlpha(_schwarz, 0.35)));
    final a = pen.p(0.5, 0.5, 0.46), b = nach == 's' ? pen.p(1.5, 0.5, 0.46) : pen.p(0.5, 1.5, 0.46);
    if (nach != null) {
      c.drawPath(Path()..moveTo(a.dx, a.dy)..quadraticBezierTo((a.dx + b.dx) / 2, (a.dy + b.dy) / 2 + 15, b.dx, b.dy), Paint()
        ..color = const Color(0xFF3C4046)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5);
    }
    pen.cylinder(0.5, 0.5, 0.11, 0, 0.1, const Color(0xFF2B2E33));
    pen.cylinder(0.5, 0.5, 0.075, 0.1, 0.48, const Color(0xFF363A41));
    pen.sphere(0.5, 0.5, 0.54, 0.1, const Color(0xFF454A52));
  }

  /// Buchs im Kübel.
  void kuebel(IsoPen pen, Rng rng) {
    pen.oval(0.58, 0.6, 0, 0.34, pen.fill(withAlpha(_schwarz, 0.35)));
    pen.cylinder(0.5, 0.5, 0.24, 0, 0.36, const Color(0xFF9A5B3E), rTop: 0.3);
    pen.laub(0.5, 0.5, 0.66, 0.34, mix(const Color(0xFF3F6A3C), pal.fog, 0.1), rng);
  }

  /// Zwei Fahrräder am Bügel.
  void raeder(IsoPen pen, Rng rng) {
    final c = pen.c;
    pen.oval(0.5, 0.6, 0, 0.4, pen.fill(withAlpha(_schwarz, 0.28)));
    for (final (i, v) in const [0.32, 0.66].indexed) {
      final f = _laden[rng.nextInt(_laden.length)];
      pen.onFront(v, () {
        final rad = Paint()
          ..color = const Color(0xFF17191D)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.05;
        final speiche = Paint()
          ..color = const Color(0x88B8BEC6)
          ..strokeWidth = 0.012;
        for (final u in const [0.12, 0.92]) {
          c.drawCircle(Offset(u, 0.27), 0.25, rad);
          for (var k = 0; k < 6; k++) {
            final a = k * math.pi / 6;
            c.drawLine(Offset(u - math.cos(a) * 0.23, 0.27 - math.sin(a) * 0.23), Offset(u + math.cos(a) * 0.23, 0.27 + math.sin(a) * 0.23), speiche);
          }
        }
        final rahmen = Paint()
          ..color = shade(f, 0.3)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.055
          ..strokeJoin = StrokeJoin.round;
        c
          ..drawPath(Path()..moveTo(0.12, 0.27)..lineTo(0.34, 0.58)..lineTo(0.8, 0.6)..lineTo(0.47, 0.27)..close(), rahmen)
          ..drawLine(const Offset(0.47, 0.27), const Offset(0.32, 0.66), rahmen)
          ..drawLine(const Offset(0.92, 0.27), const Offset(0.78, 0.74), rahmen)
          ..drawLine(const Offset(0.68, 0.76), const Offset(0.86, 0.73), rad)
          ..drawOval(Rect.fromCenter(center: const Offset(0.31, 0.69), width: 0.2, height: 0.07), Paint()..color = const Color(0xFF3A2A1E));
        if (i == 1) {
          c.drawRect(const Rect.fromLTRB(0.86, 0.5, 1.12, 0.7), Paint()..color = const Color(0xFFA67B4A));
        }
      });
    }
  }
}
