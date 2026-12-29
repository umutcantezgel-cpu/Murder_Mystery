import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'dinge.dart';
import 'film.dart';
import 'kulissen.dart';
import 'puppen.dart';
import 'schatten.dart';

/// Eine Szene als bewegtes Bild. Die Kulisse wird einmal ausgeschnitten und
/// danach nur noch verschoben; jedes Einzelbild malt die Figuren neu.
class Filmbild {
  Filmbild(this.szene, {this.schaerfe = 2}) {
    _weite = [for (final k in szene.kamera) k.$3, 0.0].reduce(math.max);
  }

  final Szene szene;

  /// Bildpunkte je Einheit der Bühne.
  final double schaerfe;
  late final double _weite;
  final Map<String, List<Image>> _schichten = {};
  final Map<String, Papier> _papier = {};

  void dispose() {
    for (final l in _schichten.values) {
      for (final i in l) {
        i.dispose();
      }
    }
    _schichten.clear();
  }

  Papier papier(double t) => _papier[szene.tonBei(t)] ??= Papier(filmtoene[szene.tonBei(t)]!);

  /// Himmel, ferne, mittlere und nahe Schicht in den Farben von [t].
  List<Image> _schicht(double t) {
    final ton = szene.tonBei(t);
    return _schichten[ton] ??= [
      for (var i = 0; i < 4; i++)
        () {
          final p = papier(t), z = zug(szene.kulisse) > 0;
          final breit = switch (i) { 0 => 400.0, 1 => z ? 1200.0 : 400 + _weite * 400 * _tiefe[1], _ => 400 + _weite * 400 * _tiefe[i] };
          final rec = PictureRecorder(), c = Canvas(rec)..scale(schaerfe);
          c.clipRect(Rect.fromLTWH(0, 0, breit, 300));
          switch (i) {
            case 0:
              maleHimmel(c, szene.kulisse, p);
            case 1:
              maleFern(c, szene.kulisse, p);
            case 2:
              maleMitte(c, szene.kulisse, p);
            case 3:
              maleNah(c, szene.kulisse, p);
          }
          final bild = rec.endRecording();
          final fertig = bild.toImageSync((breit * schaerfe).ceil(), (300 * schaerfe).ceil());
          bild.dispose();
          return fertig;
        }(),
    ];
  }

  static const _tiefe = [0.0, 0.34, 0.66, 1.0];

  /// Schrittlänge in Einheiten, damit niemand über den Boden rutscht.
  static const _schritt = {'geht': 37.0, 'laeuft': 63.0, 'schleicht': 34.0};

  /// Malt den Augenblick [t] (in Schlägen des Films) auf eine Fläche von 400 mal 300.
  void male(Canvas c, double t, {double? sekunde}) {
    final s = sekunde ?? t * 0.5, p = papier(t), kam = szene.kameraBei(t), schichten = _schicht(t);
    c.save();
    c.clipRect(Offset.zero & buehne);
    final gestalten = <(Darsteller, Stand)>[
      for (final d in szene.leute)
        if (t >= d.von && t < d.bis) (d, d.bei(t)),
    ];
    // Nahaufnahme: Der Film schneidet auf ein Gesicht.
    for (final (a, b, wen, g) in szene.nah) {
      if (t < a || t >= b) continue;
      final treffer = gestalten.where((x) => x.$1.id == wen).firstOrNull;
      if (treffer == null) break;
      final (d, st) = treffer;
      final hoehe = d.ding ? 20.0 : 92 * (puppen[d.wer]?.groesse ?? 1) * st.g;
      final m = Offset((st.x - kam) * 400, boden - st.y * 300 - hoehe * (d.dreh(st) ? 0.2 : 1));
      final zoom = g * (1 + 0.04 * ((t - a) / math.max(1, b - a)));
      // Nie über den Rand der Bühne hinaus.
      c.translate((200 + (st.links ? 30 : -30) - m.dx * zoom).clamp(400 - 400 * zoom, 0.0), (138 - m.dy * zoom).clamp(300 - 300 * zoom, 0.0));
      c.scale(zoom);
    }
    final q = Paint()..filterQuality = FilterQuality.medium;
    void schicht(int i, double x) {
      final b = schichten[i], w = b.width / schaerfe;
      c.drawImageRect(b, Rect.fromLTWH(0, 0, b.width.toDouble(), b.height.toDouble()), Rect.fromLTWH(x, 0, w, b.height / schaerfe), q);
    }

    schicht(0, 0);
    final z = zug(szene.kulisse);
    schicht(1, z > 0 ? -((t * z * 400 * (szene.kulisse == 'zug' ? 1 : 0.3)) % 800) : -kam * 400 * _tiefe[1]);
    c.save();
    c.translate(-kam * 400 * (_tiefe[1] + _tiefe[2]) / 2, 0);
    maleBewegt(c, szene.kulisse, p, t);
    c.restore();
    schicht(2, -kam * 400 * _tiefe[2]);
    schicht(3, -kam * 400);
    _wetter(c, t, p, hinten: true);
    for (final vorn in const [false, true]) {
      for (final (d, st) in gestalten) {
        if (d.vorn != vorn) continue;
        final halter = d.gehalten.where((g) => t >= g.$1 && t < g.$2).firstOrNull;
        if (halter != null) continue;
        c.save();
        c.translate((st.x - kam) * 400, boden - st.y * 300);
        if (d.ding) {
          if (st.links) c.scale(-1, 1);
          c.scale(st.g);
          if (st.dreh != 0) c.rotate(st.dreh * math.pi / 180);
          maleDing(c, d.wer, p, t, fahrt: st.fahrt);
        } else {
          _figur(c, d, st, t, p, gestalten);
        }
        c.restore();
      }
    }
    _wetter(c, t, p, hinten: false);
    c.restore();
    _blende(c, t, gestalten, kam);
    _koernung(c, s, p);
  }

  /// Wie weit ein Schatten liegt: 0 steht aufrecht, 1 fällt schräg nach links über den Boden.
  static Float64List _liegt(double f) => Float64List.fromList([1, 0, 0, 0, 1.0 * f, 1 - 0.68 * f, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1]);

  static final Rect _ebene = Rect.fromLTRB(-190, -190, 190, 60);

  void _figur(Canvas c, Darsteller d, Stand st, double t, Papier p, List<(Darsteller, Stand)> alle) {
    // In der Luft wirft niemand einen Schatten vor die eigenen Füße.
    if (szene.wurf && t < d.ohne && !d.schatten && st.y < 0.12) {
      c.save();
      c.transform(_liegt(1));
      c.saveLayer(_ebene, Paint()..color = const Color(0x4D000000));
      _gestalt(c, d, st, t, p, alle);
      c.restore();
      c.restore();
    }
    if (!d.schatten) return _gestalt(c, d, st, t, p, alle);
    c.save();
    c.transform(_liegt(st.flach));
    // Halb durchsichtig, und zwar als Ganzes: Arme und Beine sollen sich nicht abzeichnen.
    c.saveLayer(_ebene, Paint()..color = Color.fromRGBO(0, 0, 0, 0.62 - 0.16 * st.flach));
    _gestalt(c, d, st, t, p, alle);
    c.restore();
    c.restore();
  }

  void _gestalt(Canvas c, Darsteller d, Stand st, double t, Papier p, List<(Darsteller, Stand)> alle) {
    final puppe = puppen[d.wer] ?? (throw FormatException('Puppe: ${d.wer}'));
    if (st.links) c.scale(-1, 1);
    c.scale(st.g * 1.04);
    double phase(String was) {
      final l = _schritt[was];
      if (l == null || st.fahrt == 0) return t * (was == 'laeuft' ? 1.6 : 1);
      return (st.links ? -st.x : st.x) * 400 / (l * puppe.groesse * st.g);
    }

    var h = haltung(st.was, phase(st.was));
    if (st.misch < 1 && st.vorher != st.was) h = haltung(st.vorher, phase(st.vorher)).zu(h, Curves.weich(st.misch));
    if (st.dreh != 0) h = h.zu(Haltung(rumpf: h.rumpf, kopf: h.kopf, arm: h.arm, ell: h.ell, armH: h.armH, ellH: h.ellH, bein: h.bein, knie: h.knie, beinH: h.beinH, knieH: h.knieH, hoch: h.hoch + 30, dreh: st.dreh), 1);
    final wind = const {'springt', 'faellt', 'fliegt', 'haengt'}.contains(st.was) ? 0.75 : (st.fahrt.abs() * 6).clamp(0.0, 1.0) + (szene.kulisse == 'zug' || szene.kulisse == 'himmel' ? 0.45 : 0);
    final griffe = male_(c, puppe, h, wehen: wind.clamp(0.0, 1.0), zeit: t * 0.5, farbe: d.bunt ? const Color(0xFFE4702C) : const Color(0xFF0A0708));
    for (final (ding, dst) in alle) {
      if (!ding.gehalten.any((g) => g.$3 == d.id && t >= g.$1 && t < g.$2)) continue;
      c.save();
      c.translate(griffe.hand.dx, griffe.hand.dy);
      c.scale(dst.g);
      if (dst.dreh != 0) c.rotate(dst.dreh * math.pi / 180);
      maleDing(c, ding.wer, p, t);
      c.restore();
    }
  }

  void _wetter(Canvas c, double t, Papier p, {required bool hinten}) {
    for (final (was, a, b) in szene.wetter) {
      if (t < a || t >= b) continue;
      final z = math.Random(was.hashCode & 0xfff), n = hinten ? 24 : 16;
      for (var i = 0; i < n; i++) {
        final x0 = z.nextDouble(), y0 = z.nextDouble(), v = 0.6 + z.nextDouble() * 0.8, w = z.nextDouble() * 6.28;
        final f = Paint()..color = (hinten ? p.mitte : p.nah).withValues(alpha: hinten ? 0.6 : 0.85);
        switch (was) {
          case 'regen':
            final y = (y0 + t * v * 0.9) % 1.1 * 300, x = (x0 * 440 - y * 0.16);
            c.drawLine(Offset(x, y), Offset(x - 3, y + 17), f..strokeWidth = hinten ? 0.7 : 1.1);
          case 'schnee':
            final y = (y0 + t * v * 0.09) % 1.05 * 300, x = (x0 * 420 + math.sin(t * 0.7 + w) * 9) % 410;
            c.drawCircle(Offset(x, y), hinten ? 1.3 : 2.1, f..color = p.licht);
          case 'konfetti':
            final y = (y0 + t * v * 0.12) % 1.05 * 300, x = (x0 * 420 + math.sin(t + w) * 12) % 410;
            c.save();
            c.translate(x, y);
            c.rotate(t * v * 2 + w);
            c.drawRect(const Rect.fromLTWH(-2.4, -1.4, 4.8, 2.8), i.isEven ? f : (f..color = p.licht));
            c.restore();
          case 'federn':
            final y = (y0 + t * v * 0.06) % 1.05 * 300, x = (x0 * 420 + math.sin(t * 0.8 + w) * 22) % 410;
            c.save();
            c.translate(x, y);
            c.rotate(math.sin(t * 0.8 + w) * 1.1 + 1.2);
            c.scale(hinten ? 0.4 : 0.6);
            maleDing(c, 'feder', p, t);
            c.restore();
          case 'funken':
            final h = (y0 + t * v * 0.2) % 1.0;
            c.drawCircle(Offset(x0 * 400 + math.sin(t * 2 + w) * 8, 290 - h * 260), 1.6 * (1 - h) + 0.3, f..color = p.licht.withValues(alpha: 1 - h));
          case 'rauch':
            final h = (y0 + t * v * 0.05) % 1.0;
            c.drawCircle(Offset(x0 * 400 + h * 60, 280 - h * 200), 10 + h * 34, f..color = p.mitte.withValues(alpha: 0.1 * (1 - h)));
          case 'voegel':
            // Befreite Stimmen: steigen vom Boden auf und davon.
            final h = ((t - a) * 0.055 * v - y0 * 0.7).clamp(0.0, 1.2);
            if (h <= 0 || h >= 1.2) break;
            c.save();
            c.translate(60 + x0 * 280 + h * 90 * (x0 - 0.3), 250 - h * 270 + math.sin(t + w) * 6);
            c.scale(hinten ? 0.7 : 1.05);
            c.rotate(-0.35);
            maleDing(c, 'vogel', p, t + w);
            c.restore();
        }
      }
    }
  }

  /// Irisblende am Anfang und am Ende.
  void _blende(Canvas c, double t, List<(Darsteller, Stand)> da, double kam) {
    final l = szene.laenge;
    double? auf;
    var m = const Offset(200, 160);
    // Der Film steht, bis die erste Note fällt: Ein Guckloch ist da schon offen, damit niemand vor Schwarz sitzt.
    if (t < 2) auf = 0.27 * Curves.weich((t / 3 + 4 / 3).clamp(0.0, 1.0)) + 0.73 * Curves.weich((t / 2).clamp(0.0, 1.0));
    if (t > l - 4) {
      auf = 1 - Curves.weich(((t - l + 4) / 3.4).clamp(0.0, 1.0));
      final wer = da.where((x) => x.$1.id == szene.blende).firstOrNull;
      // Wer schon hinausgelaufen ist, nach dem schaut sie noch bis zum Rand.
      if (wer != null) m = Offset(((wer.$2.x - kam) * 400).clamp(26.0, 374.0), boden - wer.$2.y * 300 - (wer.$1.ding ? 10 : 88 * (puppen[wer.$1.wer]?.groesse ?? 1) * wer.$2.g));
      // Kurz vor dem Schluss hält sie noch einmal inne.
      if (wer != null) auf = math.max(auf, t < l - 0.9 ? 0.085 : 0);
    }
    if (auf == null || auf >= 1) return;
    c.drawPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(Offset.zero & buehne)
          ..addOval(Rect.fromCircle(center: m, radius: auf * 330)),
        Paint()..color = const Color(0xFF0A0708));
  }

  static final Paint _rand = Paint()..shader = Gradient.radial(const Offset(200, 150), 262, const [Color(0x00000000), Color(0x00000000), Color(0x8C000000)], const [0, 0.62, 1]);

  /// Kratzer, Staub und Flackern: Der Film ist schon oft gelaufen.
  void _koernung(Canvas c, double s, Papier p) {
    final bild = (s * 16).floor(), z = math.Random(bild * 7919 + 13);
    c.drawRect(Offset.zero & buehne, _rand);
    final flackern = z.nextDouble();
    if (flackern > 0.6) c.drawRect(Offset.zero & buehne, Paint()..color = Color.fromRGBO(0, 0, 0, (flackern - 0.6) * 0.16));
    // Ein Kratzer bleibt eine Weile und wandert.
    final lang = math.Random(bild ~/ 14);
    if (lang.nextDouble() < 0.5) {
      final x = lang.nextDouble() * 400 + z.nextDouble() * 1.6;
      c.drawLine(Offset(x, 0), Offset(x + 1, 300), Paint()..color = p.licht.withValues(alpha: 0.34)..strokeWidth = 0.7);
    }
    for (var i = 0; i < 3; i++) {
      if (z.nextDouble() > 0.5) continue;
      final o = Offset(z.nextDouble() * 400, z.nextDouble() * 300);
      c.drawOval(Rect.fromCenter(center: o, width: 1 + z.nextDouble() * 2.6, height: 1 + z.nextDouble() * 2), Paint()..color = z.nextBool() ? p.licht.withValues(alpha: 0.6) : const Color(0x99000000));
    }
  }
}

extension on Darsteller {
  bool dreh(Stand st) => st.was == 'liegt' || st.dreh.abs() > 45;
}

/// Weiche Übergänge, ohne dafür Flutter zu brauchen.
abstract final class Curves {
  static double weich(double t) => t * t * (3 - 2 * t);
}

/// `male` aus `schatten.dart`, damit [Filmbild.male] so heißen darf.
Griffe male_(Canvas c, Puppe f, Haltung h, {double wehen = 0, double zeit = 0, required Color farbe}) => male(c, f, h, wehen: wehen, zeit: zeit, farbe: farbe);
