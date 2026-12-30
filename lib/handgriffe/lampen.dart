import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'aufgabe.dart';
import 'bild/stift.dart';
import 'bild/untergrund.dart';
import 'handgriff.dart';
import 'lampen_spiel.dart';
import 'rahmen.dart';

/// Grubenlampen aufhängen, bis kein Winkel dunkel bleibt ([LampenSpiel]). Einmal
/// tippen: eine Lampe. Noch einmal: ein Kreidekreuz, hier hängt keine. Ist alles
/// hell, geht jemand mit kleinen Stiefeln vom Eingang zum Ausgang.
class Lampen extends StatefulWidget {
  const Lampen({super.key, required this.szene, required this.onFertig, required this.onZurueck, this.vorher, this.onStand});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;
  final Object? vorher;
  final ValueChanged<Object>? onStand;

  @override
  State<Lampen> createState() => _LampenState();
}

class _LampenState extends AufgabeZustand<Lampen> {
  late final LampenSpiel _spiel = LampenSpiel(widget.szene)..uebernimm(widget.vorher);

  /// Wie hell es auf jedem Feld gerade ist; es wird in Ruhe hell.
  late final List<double> _licht = [for (var f = 0; f < _spiel.felder; f++) _spiel.gang(f) && _spiel.hell(f) ? 1 : 0];
  _Stollenbild? _bild;
  double _schritt = 0;
  int _marke = -1;
  bool _tastatur = false;
  VoidCallback? _danach;

  @override
  Map<String, Object?> get szene => widget.szene;
  @override
  ValueChanged<HandgriffErgebnis> get onFertig => widget.onFertig;
  @override
  VoidCallback get onZurueck => widget.onZurueck;
  @override
  ValueChanged<Object>? get onStand => widget.onStand;
  @override
  Object? get vorher => widget.vorher;
  @override
  Object get stand => _spiel.stand;
  @override
  bool get richtig => _spiel.stimmt;
  @override
  String anleitung(L l) => l.handgriff_lampen_hilfe;
  @override
  void uebernimm() => _spiel.uebernimm(widget.vorher);

  @override
  void dispose() {
    _bild?.dispose();
    super.dispose();
  }

  @override
  void feiere(VoidCallback danach) {
    Haptics.heavy();
    if (_spiel.weg.isEmpty || ruhig) {
      _schritt = _spiel.weg.length * 2.0;
      return danach();
    }
    _danach = danach;
    lebe();
  }

  @override
  bool takt(double dt) {
    var regt = false;
    for (var f = 0; f < _spiel.felder; f++) {
      final ziel = _spiel.gang(f) && _spiel.hell(f) ? 1.0 : 0.0, weit = ziel - _licht[f];
      if (weit.abs() < 0.01 || ruhig) {
        _licht[f] = ziel;
      } else {
        _licht[f] += weit * math.min(1, dt * 7);
        regt = true;
      }
    }
    if (_danach case final d?) {
      final vor = _schritt.floor();
      _schritt = math.min(_spiel.weg.length * 2.0, _schritt + dt * 7);
      if (_schritt.floor() != vor) Klang.instanz.spiele('schritt_stein', laut: 0.3);
      if (_schritt >= _spiel.weg.length * 2) {
        _danach = null;
        d();
      }
      return true;
    }
    return regt;
  }

  @override
  String? hilf(L l) {
    final gut = _spiel.loesung;
    for (final f in _spiel.lampen) {
      if (gut.contains(f)) continue;
      setState(() => _spiel.marken[f] = LampenSpiel.kreuz);
      return l.handgriff_lampen_weg;
    }
    // Zuerst dort, wo Kreide am Fels steht.
    final fehlt = [for (final f in gut) if (_spiel.marken[f] != LampenSpiel.lampe) f];
    if (fehlt.isEmpty) return null;
    final f = fehlt.firstWhere((f) => _spiel.neben(f).any((g) => (_spiel.striche(g) ?? 0) > 0), orElse: () => fehlt.first);
    setState(() => _spiel.marken[f] = LampenSpiel.lampe);
    Klang.instanz.spiele('streichholz', laut: 0.5);
    if (_spiel.stimmt) WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? pruefe() : null);
    return l.handgriff_lampen_tipp;
  }

  void _tippe(int f) {
    if (ende) return;
    final l = L.of(context);
    if (!_spiel.gang(f)) return melde(_spiel.striche(f) == null ? null : l.handgriff_lampen_kreide, sekunden: 7);
    if (!_spiel.haken(f)) return melde(l.handgriff_lampen_eingang, sekunden: 5);
    setState(() => _spiel.weiter(f));
    final m = _spiel.marken[f];
    Klang.instanz.spiele(switch (m) { LampenSpiel.lampe => 'streichholz', LampenSpiel.kreuz => 'stift', _ => 'tippen' }, laut: 0.5);
    Haptics.light();
    melde(m == LampenSpiel.lampe && _spiel.blendet(f) ? l.handgriff_lampen_blendet : null);
    merke();
    lebe();
    if (_spiel.stimmt) pruefe();
  }

  bool _taste(KeyEvent e) {
    if (ende) return true;
    final k = e.logicalKey, b = _bild;
    if (b == null) return false;
    if (handgriffPfeile.contains(k)) {
      if (e is KeyUpEvent) return true;
      var (x, y) = _spiel.ort(_marke < 0 ? 0 : _marke);
      final d = switch (k) { LogicalKeyboardKey.arrowRight => (1, 0), LogicalKeyboardKey.arrowLeft => (-1, 0), LogicalKeyboardKey.arrowDown => (0, 1), _ => (0, -1) };
      if (_marke >= 0) {
        x = (x + (b.quer ? d.$2 : d.$1)).clamp(0, _spiel.breite - 1);
        y = (y + (b.quer ? d.$1 : d.$2)).clamp(0, _spiel.hoehe - 1);
      }
      setState(() {
        _tastatur = true;
        _marke = _spiel.feld(x, y);
      });
      return true;
    }
    if (handgriffDruck.contains(k)) {
      if (e is KeyDownEvent && _marke >= 0) _tippe(_marke);
      return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return HandgriffRahmen(
      titel: szene.text('titel'),
      auftrag: szene.text('auftrag', anleitung(l)),
      stand: l.handgriff_lampen_dunkel(_spiel.dunkel),
      onZurueck: onZurueck,
      onTipp: ende ? null : tipp,
      onTaste: _taste,
      tasten: HandgriffTaste.waehlen(l),
      werkzeuge: [
        HandgriffWerkzeug(l.handgriff_locken_vorn, Icons.replay_rounded, gewaehlt: false, onTap: () {
          if (ende) return;
          setState(_spiel.vonVorn);
          melde(null);
          merke();
          lebe();
        }),
      ],
      meldung: meldung ?? (_spiel.lampen.isEmpty && !ende ? l.handgriff_lampen_hilfe : null),
      szene: LayoutBuilder(
        builder: (context, box) {
          final s = box.biggest, polster = MediaQuery.paddingOf(context);
          final frei = Rect.fromLTRB(10, polster.top + HandgriffRahmen.oben, s.width - 10, math.max(polster.top + HandgriffRahmen.oben + 200, s.height - polster.bottom - HandgriffRahmen.unten - 38));
          if (_bild?.pixel != s || _bild?.frei != frei) {
            _bild?.dispose();
            _bild = _Stollenbild(_spiel, s, frei, math.min(MediaQuery.devicePixelRatioOf(context), 2));
          }
          final b = _bild!;
          return Stack(
            fit: StackFit.expand,
            children: [
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                excludeFromSemantics: true,
                onTapUp: (d) {
                  final f = b.feldBei(d.localPosition);
                  if (_tastatur) setState(() => _tastatur = false);
                  if (f != null) _tippe(f);
                },
                child: CustomPaint(painter: _LampenMaler(b, licht: [..._licht], marken: _spiel.stand, schritt: _schritt, marke: _tastatur ? _marke : -1)),
              ),
              for (var f = 0; f < _spiel.felder; f++)
                if (_spiel.gang(f) || _spiel.striche(f) != null)
                  Positioned.fromRect(
                    key: ValueKey('feld-$f'),
                    rect: b.kachel(f),
                    child: Semantics(
                      container: true,
                      button: _spiel.haken(f),
                      label: _ansage(l, f),
                      onTap: _spiel.haken(f) ? () => _tippe(f) : null,
                      child: const IgnorePointer(child: SizedBox.expand()),
                    ),
                  ),
            ],
          );
        },
      ),
    );
  }

  String _ansage(L l, int f) {
    final (x, y) = _spiel.ort(f);
    if (_spiel.striche(f) case final n?) return l.handgriff_lampen_ansage_fels(y + 1, x + 1, n);
    final was = switch (_spiel.marken[f]) { LampenSpiel.lampe => 'lampe', LampenSpiel.kreuz => 'kreuz', _ => _spiel.hell(f) ? 'hell' : 'dunkel' };
    return l.handgriff_lampen_ansage(y + 1, x + 1, was);
  }
}

/// Maße des Stollens und alles, was stehen bleibt, einmal gerastert.
class _Stollenbild {
  _Stollenbild(this.spiel, this.pixel, this.frei, double dichte) {
    quer = spiel.hoehe != spiel.breite && (frei.width > frei.height) == (spiel.hoehe > spiel.breite);
    final b = quer ? spiel.hoehe : spiel.breite, h = quer ? spiel.breite : spiel.hoehe;
    k = math.min(math.min(frei.width / b, frei.height / h), 74);
    feld = Rect.fromCenter(center: frei.center, width: k * b, height: k * h);
    grund = rastere(pixel * dichte, (c) {
      c.scale(dichte);
      const u = 6.0;
      c
        ..save()
        ..scale(u);
      Untergrund(c, pixel / u, 31, farbe: const Color(0xFF6B5C49)).male('erde');
      c.restore();
      _male(c);
    });
  }

  final LampenSpiel spiel;
  final Size pixel;
  final Rect frei;
  late final bool quer;
  late final double k;
  late final Rect feld;
  late final ui.Image grund;

  int get spalten => quer ? spiel.hoehe : spiel.breite;
  int get reihen => quer ? spiel.breite : spiel.hoehe;

  /// Das Feld in Spalte [x] und Reihe [y], so wie es auf dem Bildschirm liegt.
  int bei(int x, int y) => quer ? spiel.feld(y, x) : spiel.feld(x, y);
  Offset mitte(int f) {
    final (x, y) = spiel.ort(f);
    return feld.topLeft + (quer ? Offset(y + 0.5, x + 0.5) : Offset(x + 0.5, y + 0.5)) * k;
  }

  Rect kachel(int f) => Rect.fromCenter(center: mitte(f), width: k, height: k);
  int? feldBei(Offset o) {
    if (!feld.contains(o)) return null;
    final d = (o - feld.topLeft) / k, a = d.dx.floor(), b = d.dy.floor();
    return a < 0 || b < 0 || a >= spalten || b >= reihen ? null : bei(a, b);
  }

  /// Malt um [m] herum; ein Feld ist dabei zehn Einheiten breit.
  void um(Canvas c, Offset m, int samen, void Function(Stift s) male, {double winkel = 0}) {
    c
      ..save()
      ..translate(m.dx, m.dy)
      ..rotate(winkel)
      ..scale(k / 10);
    male(Stift(c, samen));
    c.restore();
  }

  static const _fels = Color(0xFF77736C);

  void _male(Canvas c) {
    // Um den Stollen herum ist Berg.
    final berg = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Offset.zero & pixel)
      ..addRect(feld);
    c.drawPath(berg, Paint()..color = const Color(0xFF45423E));
    um(c, feld.topLeft, 91, (s) {
      final weit = Rect.fromLTRB(-feld.left / k * 10, -feld.top / k * 10, (pixel.width - feld.left) / k * 10, (pixel.height - feld.top) / k * 10), innen = Rect.fromLTWH(0, 0, spalten * 10, reihen * 10);
      final n = (weit.width * weit.height / 46).round().clamp(40, 520);
      for (var i = 0; i < n; i++) {
        final m = Offset(s.z.zwischen(weit.left, weit.right), s.z.zwischen(weit.top, weit.bottom)), r = s.z.zwischen(2.6, 5.4);
        if (innen.inflate(r * 0.72).contains(m)) continue;
        s.koerper(s.klecks(m, r, r * 0.86, ecken: 9, unruhe: 0.16, eckig: true), ton(const Color(0xFF504C47), s.z.zwischen(-0.16, 0.12)), h: 0.7, glanz: 0.14, tief: 0.36);
      }
    });
    // Wo es weitergeht: Bohlen auf dem Boden.
    for (var f = 0; f < spiel.felder; f++) {
      final w = spiel.was(f);
      if (w != 'A' && w != 'Z') continue;
      um(c, mitte(f), f, (s) {
        for (var i = 0; i < 4; i++) {
          s.koerper(eckPfad(Offset(0, -3.6 + i * 2.4), 8.6, 1.9, 0.2), ton(const Color(0xFF8A6238), s.z.zwischen(-0.12, 0.1)), h: 0.3);
        }
        final hoch = w == 'Z';
        s.linie(
          Path()
            ..moveTo(-1.9, hoch ? 0.6 : -0.6)
            ..lineTo(0, hoch ? -1.5 : 1.5)
            ..lineTo(1.9, hoch ? 0.6 : -0.6),
          const Color(0xCCF4ECD8),
          0.6,
        );
      });
    }
    for (var f = 0; f < spiel.felder; f++) {
      if (spiel.gang(f)) continue;
      um(c, mitte(f), f * 7 + 5, (s) {
        final grau = ton(_fels, s.z.zwischen(-0.08, 0.08));
        s.koerper(s.klecks(Offset.zero, 5.5, 5.4, ecken: 13, unruhe: 0.08, eckig: true), grau, h: 0.9, glanz: 0.2, tief: 0.4);
        for (var i = 0; i < 3; i++) {
          s.koerper(s.klecks(Offset(s.z.zwischen(-3.2, 3.2), s.z.zwischen(-3.2, 3.2)), s.z.zwischen(0.9, 1.7), s.z.zwischen(0.8, 1.4), ecken: 7, eckig: true), ton(grau, s.z.zwischen(-0.14, 0.14)), h: 0.3);
        }
      });
    }
    c.drawRect(Offset.zero & pixel, Paint()..shader = ui.Gradient.radial(feld.center, pixel.longestSide * 0.66, const [Color(0x00000000), Color(0x33000000), Color(0xDD020304)], const [0, 0.5, 1]));
  }

  void dispose() => grund.dispose();
}

class _LampenMaler extends CustomPainter {
  _LampenMaler(this.b, {required this.licht, required this.marken, required this.schritt, required this.marke});

  final _Stollenbild b;
  final List<double> licht;
  final List<int> marken;
  final double schritt;
  final int marke;

  LampenSpiel get spiel => b.spiel;
  bool _lampe(int f) => marken[f] == LampenSpiel.lampe;

  @override
  void paint(Canvas c, Size size) {
    c.drawImageRect(b.grund, Offset.zero & Size(b.grund.width.toDouble(), b.grund.height.toDouble()), Offset.zero & size, Paint()..filterQuality = FilterQuality.medium);
    final k = b.k;
    _dunkelheit(c);
    for (var f = 0; f < spiel.felder; f++) {
      if (spiel.striche(f) case final n?) _kreide(c, f, n);
      // Ein Haken in der Decke, wo etwas hängen darf.
      if (spiel.haken(f) && marken[f] == LampenSpiel.leer) c.drawCircle(b.mitte(f), k * 0.035, Paint()..color = const Color(0x55FFF1CF));
      if (marken[f] == LampenSpiel.kreuz) {
        final m = b.mitte(f), r = k * 0.13, p = Paint()..color = const Color(0xAAF4F0E6)..strokeWidth = k * 0.05..strokeCap = StrokeCap.round;
        c
          ..drawLine(m.translate(-r, -r), m.translate(r, r), p)
          ..drawLine(m.translate(r, -r), m.translate(-r, r), p);
      }
    }
    _stiefel(c);
    // Zwei, die sich blenden: ein grelles Band dazwischen.
    for (var f = 0; f < spiel.felder; f++) {
      if (!_lampe(f)) continue;
      for (final g in spiel.schein[f]) {
        if (g <= f || !_lampe(g)) continue;
        for (final (breit, farbe) in const [(0.34, Color(0x44FF5A3C)), (0.12, Color(0xCCFFB199))]) {
          c.drawLine(b.mitte(f), b.mitte(g), Paint()..color = farbe..strokeWidth = k * breit..strokeCap = StrokeCap.round);
        }
      }
    }
    for (var f = 0; f < spiel.felder; f++) {
      if (_lampe(f)) _geleucht(c, b.mitte(f), spiel.schein[f].any(_lampe));
    }
    if (marke >= 0) {
      c.drawRRect(RRect.fromRectAndRadius(b.kachel(marke).deflate(2), Radius.circular(k * 0.16)), Paint()..style = PaintingStyle.stroke..strokeWidth = 3..color = const Color(0xFFF3EAD6));
    }
  }

  /// Über dem Gang liegt Dunkelheit, die an den Lampen zu warmem Licht wird.
  /// In der Mitte jedes Feldes stimmt der Ton genau, dazwischen läuft er weich.
  void _dunkelheit(Canvas c) {
    double an(int x, int y) {
      if (x < 0 || y < 0 || x >= b.spalten || y >= b.reihen) return 0;
      final f = b.bei(x, y);
      if (spiel.gang(f)) return licht[f];
      return 0.62 * spiel.neben(f).fold(0.0, (m, g) => math.max(m, licht[g]));
    }

    final n = b.spalten + 2, m = b.reihen + 2, orte = Float32List(n * m * 8), farben = Int32List(n * m * 4);
    for (var y = 0; y < m; y++) {
      for (var x = 0; x < n; x++) {
        // Fels sieht man auch im Dunkeln ein wenig.
        final innen = x > 0 && y > 0 && x <= b.spalten && y <= b.reihen, fels = innen && !spiel.gang(b.bei(x - 1, y - 1));
        final farbe = Color.lerp(fels ? const Color(0x8C0B0F1C) : const Color(0xCC060812), const Color(0x2EFFB95E), an(x - 1, y - 1))!.toARGB32(), mitte = b.feld.topLeft + Offset(x - 0.5, y - 0.5) * b.k;
        for (var i = 0; i < 4; i++) {
          final j = ((y * 2 + i ~/ 2) * n * 2 + x * 2 + i % 2);
          orte[j * 2] = mitte.dx + (i.isEven ? -0.3 : 0.3) * b.k;
          orte[j * 2 + 1] = mitte.dy + (i < 2 ? -0.3 : 0.3) * b.k;
          farben[j] = farbe;
        }
      }
    }
    final ecken = Uint16List((n * 2 - 1) * (m * 2 - 1) * 6);
    var e = 0;
    for (var y = 0; y < m * 2 - 1; y++) {
      for (var x = 0; x < n * 2 - 1; x++) {
        final a = y * n * 2 + x, d = a + n * 2;
        for (final p in [a, a + 1, d, a + 1, d + 1, d]) {
          ecken[e++] = p;
        }
      }
    }
    c
      ..save()
      ..clipRect(b.feld)
      ..drawVertices(ui.Vertices.raw(ui.VertexMode.triangles, orte, colors: farben, indices: ecken), BlendMode.dst, Paint())
      ..restore();
  }

  /// Kreidestriche am Fels. Stimmt es, leuchten sie golden, sind es zu viele Lampen, rot.
  void _kreide(Canvas c, int f, int n) {
    final da = spiel.neben(f).where(_lampe).length, m = b.mitte(f), k = b.k;
    final farbe = da == n && (n > 0 || spiel.neben(f).every((g) => !spiel.gang(g) || licht[g] > 0.5)) ? const Color(0xFFFFD77A) : (da > n ? const Color(0xFFFF7A5C) : const Color(0xFFF6F2E8));
    final p = Paint()..color = farbe..strokeWidth = k * 0.075..strokeCap = StrokeCap.round..style = PaintingStyle.stroke;
    if (n == 0) {
      c.drawArc(Rect.fromCircle(center: m, radius: k * 0.19), 0.4, 6.0, false, p);
      return;
    }
    for (var i = 0; i < n; i++) {
      final x = (i - (n - 1) / 2) * k * 0.17, schief = ((f * 13 + i * 7) % 5 - 2) * k * 0.012;
      c.drawLine(m.translate(x + schief, -k * 0.2), m.translate(x - schief, k * 0.2), p);
    }
  }

  void _geleucht(Canvas c, Offset m, bool blendet) {
    final r = b.k * 0.75;
    c.drawCircle(m, r, Paint()..shader = ui.Gradient.radial(m, r, [blendet ? const Color(0x99FF9A78) : const Color(0x99FFE2A0), const Color(0x00FFD98A)]));
    b.um(c, m, 3, (s) {
      const messing = Color(0xFFC8A24A);
      s
        ..linie(Path()..addArc(Rect.fromCenter(center: const Offset(0, -2.7), width: 2.2, height: 2.6), math.pi, math.pi), const Color(0xFF8E979D), 0.35)
        ..koerper(eckPfad(const Offset(0, 0.4), 2.7, 3.4, 0.5), blendet ? const Color(0xFFFFC2A8) : const Color(0xFFFFE9B0), h: 0.3)
        ..koerper(ovalPfad(const Offset(0, 0.7), 0.65, 1.1), const Color(0xFFFFFBEA), h: 0, kante: 0)
        ..koerper(eckPfad(const Offset(0, 2.5), 3.7, 1.3, 0.35), messing, h: 0.4, glanz: 0.4)
        ..koerper(
          Path()
            ..moveTo(-1.9, -1.2)
            ..lineTo(-0.9, -2.8)
            ..lineTo(0.9, -2.8)
            ..lineTo(1.9, -1.2)
            ..close(),
          messing,
          h: 0.3,
          glanz: 0.4,
        );
      for (final x in const [-1.25, 1.25]) {
        s.strich(Offset(x, -1.1), Offset(x, 2), const Color(0xFF8A6A28), 0.22);
      }
    });
  }

  /// Kleine Stiefelabdrücke vom Eingang zum Ausgang, erst wenn alles hell ist.
  void _stiefel(Canvas c) {
    for (var i = 0; i < schritt.floor() && i < spiel.weg.length * 2; i++) {
      final j = i ~/ 2, hier = b.mitte(spiel.weg[j]), nach = b.mitte(spiel.weg[math.min(j + 1, spiel.weg.length - 1)]), vor = b.mitte(spiel.weg[math.max(j - 1, 0)]);
      final r = j + 1 < spiel.weg.length ? nach - hier : hier - vor, w = math.atan2(r.dy, r.dx), seite = i.isEven ? 1.0 : -1.0;
      final m = hier + r * (i.isEven ? 0.0 : 0.5) + Offset(-math.sin(w), math.cos(w)) * seite * b.k * 0.09;
      if (i == spiel.weg.length * 2 - 1) continue;
      b.um(c, m, i, winkel: w, (s) {
        const f = Color(0xB3281C12);
        s.c
          ..drawOval(Rect.fromCenter(center: const Offset(0.5, 0), width: 1.7, height: 1.05), Paint()..color = f)
          ..drawOval(Rect.fromCenter(center: const Offset(-0.9, 0), width: 0.9, height: 0.85), Paint()..color = f);
      });
    }
  }

  @override
  bool shouldRepaint(_LampenMaler alt) {
    if (alt.b != b || alt.schritt != schritt || alt.marke != marke) return true;
    for (var f = 0; f < licht.length; f++) {
      if (alt.licht[f] != licht[f] || alt.marken[f] != marken[f]) return true;
    }
    return false;
  }
}
