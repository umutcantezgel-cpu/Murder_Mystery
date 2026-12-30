import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../stil/stil.dart';
import '../ui/haptics.dart';
import 'aufgabe.dart';
import 'bild/stift.dart';
import 'handgriff.dart';
import 'rahmen.dart';
import 'rohrpost_spiel.dart';

/// Büchsen durch die alte Rohrpost schicken ([RohrpostSpiel]). Man sieht in die
/// Wand hinein: Messingrohre, Weichen mit einem Fenster, Körbe mit Schildern.
/// Erst alle Weichen stellen, dann für jede Büchse einmal am Hebel ziehen.
class Rohrpost extends StatefulWidget {
  const Rohrpost({super.key, required this.szene, required this.onFertig, required this.onZurueck, this.vorher, this.onStand});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;
  final Object? vorher;
  final ValueChanged<Object>? onStand;

  @override
  State<Rohrpost> createState() => _RohrpostState();
}

class _RohrpostState extends AufgabeZustand<Rohrpost> {
  late final RohrpostSpiel _spiel = RohrpostSpiel(widget.szene)..uebernimm(widget.vorher);

  /// Wie weit jede Klappe wirklich herum ist; sie schwingt in Ruhe hinüber.
  late final List<double> _klappe = [for (final s in _spiel.jetzt) s.toDouble()];
  _Wandbild? _bild;

  /// Die Büchse im Rohr: welcher Weg, wie weit (0 bis 1), welche Weichen sie schon umgestoßen hat.
  ui.PathMetric? _weg;
  double _wie = 0, _hebel = 0;
  int _durch = 0;

  /// Kurz nach einer falschen Büchse steht noch alles, dann geht es zurück.
  double _zurueck = 0;
  int _marke = -1;
  bool _tastatur = false;

  static const _dauer = 2.35;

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
  bool get beschaeftigt => _weg != null || !_spiel.offen;
  @override
  bool get richtig => _spiel.fertig && _spiel.stimmt;
  @override
  String anleitung(L l) => l.handgriff_rohrpost_hilfe;
  @override
  void uebernimm() => _spiel.uebernimm(widget.vorher);

  @override
  void dispose() {
    _bild?.dispose();
    super.dispose();
  }

  @override
  bool takt(double dt) {
    var regt = false;
    for (final (i, ziel) in _spiel.jetzt.indexed) {
      // Durch die Weichen, die sie schon hinter sich hat, ist die Büchse durch.
      final soll = _weg != null && _spiel.fahrt().weg.take(_durch).any((w) => w.$1 == i) && !_spiel.weichen[i].klemmt ? 1.0 - ziel : ziel.toDouble();
      final weit = soll - _klappe[i];
      if (weit.abs() < 0.01 || ruhig) {
        _klappe[i] = soll;
      } else {
        _klappe[i] += weit * math.min(1, dt * 14);
        regt = true;
      }
    }
    _hebel = math.max(0, _hebel - dt * 1.4);
    if (_zurueck > 0) {
      _zurueck -= dt;
      if (_zurueck <= 0) {
        setState(_spiel.zurueck);
        Klang.instanz.spiele('ruettel', laut: 0.5);
      }
      return true;
    }
    if (_weg != null) {
      _wie = math.min(1, _wie + (ruhig ? dt * 3 : dt / _dauer));
      final durch = _bild?.weichenBis(_spiel.fahrt().weg, _wie) ?? 0;
      if (durch > _durch) {
        _durch = durch;
        Klang.instanz.spiele('rad', laut: 0.5);
        Haptics.light();
      }
      if (_wie >= 1) _da();
      return true;
    }
    return regt || _hebel > 0;
  }

  void _zieh() {
    if (ende || _weg != null || _zurueck > 0 || _spiel.fertig || _bild == null) return;
    melde(null);
    setState(() {
      _hebel = 1;
      _wie = 0;
      _durch = 0;
      _weg = _bild!.fahrt(_spiel.fahrt());
    });
    Haptics.medium();
    Klang.instanz.einmal('szene_rohrpost', laut: 0.8, tonhoehe: 1.32);
    lebe();
  }

  void _da() {
    final b = _spiel.naechste!, l = L.of(context);
    setState(() => _weg = null);
    final gut = _spiel.kommtAn(), wo = _spiel.station(_spiel.angekommen.last);
    if (!gut) {
      fehler++;
      _zurueck = 1.5;
      // Hinter dem Klavier klackt es zweimal, und keiner macht auf.
      Klang.instanz.einmal(wo.still ? 'szene_zweiklack' : 'szene_buechserutscht', laut: 0.8);
      Haptics.heavy();
      return melde(wo.still ? l.handgriff_rohrpost_stumm : l.handgriff_rohrpost_falsch(wo.name), sekunden: 7);
    }
    Haptics.light();
    if (_spiel.fertig) return pruefe();
    if (b.text.isNotEmpty) melde(b.text, sekunden: 5);
  }

  @override
  void feiere(VoidCallback danach) {
    final t = _spiel.buechsen.last.text;
    if (t.isNotEmpty) melde(t);
    Future<void>.delayed(Duration(milliseconds: ruhig || t.isEmpty ? 200 : 2600), () => mounted ? danach() : null);
  }

  @override
  String? hilf(L l) {
    if (_weg != null || _zurueck > 0) return null;
    final i = _spiel.hilf();
    if (i == null) return l.handgriff_rohrpost_stimmt;
    setState(() => _marke = i);
    Klang.instanz.spiele('rad', laut: 0.6);
    return l.handgriff_rohrpost_tipp;
  }

  void _tippe(int i) {
    if (ende || _weg != null || _zurueck > 0) return;
    final l = L.of(context);
    if (_spiel.weichen[i].klemmt) {
      Klang.instanz.spiele('ruettel', laut: 0.4);
      return melde(l.handgriff_rohrpost_klemmt);
    }
    if (!_spiel.offen) {
      Klang.instanz.spiele('ruettel', laut: 0.4);
      return melde(l.handgriff_rohrpost_druck);
    }
    setState(() => _spiel.stelle(i));
    Klang.instanz.spiele('rad', laut: 0.6);
    Haptics.light();
    melde(null);
    merke();
    lebe();
  }

  void _vonVorn() {
    if (ende || _weg != null) return;
    setState(() {
      _zurueck = 0;
      // Erst nur die Büchsen zurück, beim zweiten Mal auch die Weichen.
      _spiel.offen ? _spiel.vonVorn() : _spiel.zurueck();
    });
    melde(null);
    merke();
    lebe();
  }

  bool _taste(KeyEvent e) {
    if (ende) return e.logicalKey != LogicalKeyboardKey.escape;
    final k = e.logicalKey, b = _bild;
    if (b == null) return false;
    if (handgriffPfeile.contains(k)) {
      if (e is KeyUpEvent) return true;
      final r = switch (k) { LogicalKeyboardKey.arrowRight => const Offset(1, 0), LogicalKeyboardKey.arrowLeft => const Offset(-1, 0), LogicalKeyboardKey.arrowDown => const Offset(0, 1), _ => const Offset(0, -1) };
      setState(() {
        _tastatur = true;
        _marke = _marke < 0 ? 0 : (b.nachbar(_marke, r) ?? _marke);
      });
      return true;
    }
    if (handgriffDruck.contains(k)) {
      if (e is KeyDownEvent) _marke < 0 ? _zieh() : _tippe(_marke);
      return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), an = _spiel.angekommen.length;
    return HandgriffRahmen(
      titel: szene.text('titel'),
      auftrag: szene.text('auftrag', anleitung(l)),
      stand: l.handgriff_rohrpost_stand(math.min(an + (_weg == null ? 0 : 1), _spiel.buechsen.length), _spiel.buechsen.length),
      onZurueck: onZurueck,
      onTipp: ende ? null : tipp,
      onTaste: _taste,
      tasten: HandgriffTaste.waehlen(l),
      werkzeuge: [HandgriffWerkzeug(l.handgriff_locken_vorn, Icons.replay_rounded, gewaehlt: false, onTap: _vonVorn)],
      fertig: ende || _spiel.fertig ? null : HandgriffFertig(l.handgriff_rohrpost_hebel, _zieh, schluessel: const Key('rohrpost-hebel')),
      meldung: meldung ?? (_spiel.offen && _weg == null && !ende ? l.handgriff_rohrpost_hilfe : null),
      leiste: _Laufzettel(_spiel, unterwegs: _weg != null),
      szene: LayoutBuilder(
        builder: (context, box) {
          final s = box.biggest, polster = MediaQuery.paddingOf(context);
          final oben = polster.top + HandgriffRahmen.oben, frei = Rect.fromLTRB(14, oben, s.width - 14, math.max(oben + 220, s.height - polster.bottom - HandgriffRahmen.unten - 84));
          if (_bild?.pixel != s || _bild?.frei != frei) {
            _bild?.dispose();
            _bild = _Wandbild(_spiel, s, frei, math.min(MediaQuery.devicePixelRatioOf(context), 2), DefaultTextStyle.of(context).style.fontFamily);
            // Ein neues Fenster mitten in der Fahrt: Der Weg liegt jetzt woanders.
            if (_weg != null) _weg = _bild!.fahrt(_spiel.fahrt());
          }
          final b = _bild!;
          return Stack(
            fit: StackFit.expand,
            children: [
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                excludeFromSemantics: true,
                onTapUp: (d) {
                  if (_tastatur) setState(() => _tastatur = false);
                  if (b.hebel.inflate(12).contains(d.localPosition)) return _zieh();
                  final i = b.weicheBei(d.localPosition);
                  if (i != null) _tippe(i);
                },
                child: CustomPaint(
                  painter: _RohrpostMaler(b, klappe: [..._klappe], an: [..._spiel.angekommen], weg: _weg, wie: _wie, hebel: _hebel, marke: _tastatur || tipps > 0 && _marke >= 0 ? _marke : -1, zurueck: _zurueck > 0),
                ),
              ),
              for (final (i, w) in _spiel.weichen.indexed)
                Positioned.fromRect(
                  key: ValueKey('weiche-$i'),
                  rect: Rect.fromCircle(center: b.punkt(w.ort), radius: math.max(22, b.r * 1.5)),
                  child: Semantics(
                    container: true,
                    button: !w.klemmt,
                    label: l.handgriff_rohrpost_ansage(i + 1, _spiel.jetzt[i] == 0 ? 'links' : 'rechts'),
                    onTap: () => _tippe(i),
                    child: const IgnorePointer(child: SizedBox.expand()),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// Unter der Wand: welche Büchsen wohin sollen, der Reihe nach.
class _Laufzettel extends StatelessWidget {
  const _Laufzettel(this.spiel, {required this.unterwegs});

  final RohrpostSpiel spiel;
  final bool unterwegs;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context), schrift = MSchrift.von(context), an = spiel.angekommen.length;
    return Padding(
      padding: const EdgeInsets.only(bottom: MMass.s8),
      child: SizedBox(
        height: 44,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          shrinkWrap: true,
          padding: const EdgeInsets.symmetric(horizontal: MMass.s12),
          itemCount: spiel.buechsen.length,
          separatorBuilder: (_, _) => const SizedBox(width: MMass.s8),
          itemBuilder: (context, i) {
            final b = spiel.buechsen[i], da = i < an, jetzt = i == an, gut = da && spiel.angekommen[i] == b.nach;
            final wohin = b.offen && !da ? '?' : spiel.station(da ? spiel.angekommen[i] : b.nach).name;
            return DecoratedBox(
              decoration: BoxDecoration(
                color: jetzt ? f.akzent.withValues(alpha: 0.28) : const Color(0x99120E10),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: jetzt ? f.akzentHell : (da ? (gut ? const Color(0xFF8FC08A) : const Color(0xFFE07A5C)) : const Color(0x55F3EAD6))),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: MMass.s12, vertical: 4),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${i + 1}. ${b.name}', textScaler: TextScaler.noScaling, style: schrift.leise.copyWith(fontSize: 12.5, height: 1.1, color: f.papier.withValues(alpha: 0.8))),
                    Text(wohin, textScaler: TextScaler.noScaling, style: schrift.text.copyWith(fontSize: 14.5, height: 1.15, color: f.papier)),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Maße der Wand und alles, was stehen bleibt, einmal gerastert.
class _Wandbild {
  _Wandbild(this.spiel, this.pixel, this.frei, double dichte, this.schrift) {
    // Am PC wird die Wand breiter, aber nicht so breit wie das Fenster.
    final b = math.min(frei.width, frei.height * 1.7);
    feld = Rect.fromCenter(center: frei.center, width: b, height: frei.height);
    r = math.min(feld.width * 0.036, feld.height * 0.034).clamp(9, 22).toDouble();
    grund = rastere(pixel * dichte, (c) {
      c.scale(dichte);
      _male(c);
    });
  }

  final RohrpostSpiel spiel;
  final Size pixel;
  final Rect frei;
  final String? schrift;
  late final Rect feld;

  /// Halbmesser einer Weiche; alles andere richtet sich danach.
  late final double r;
  late final ui.Image grund;

  Offset punkt(Punkt p) => feld.topLeft + Offset(p.$1 / 100 * feld.width, p.$2 / 100 * feld.height);

  Offset get _start => punkt((spiel.weichen.first.ort.$1, 100));
  Rect get hebel => Rect.fromCenter(center: _start.translate(r * 3.4, -r * 0.6), width: r * 3, height: r * 5);

  Punkt _ort(String id) => spiel.weichen.where((w) => w.id == id).firstOrNull?.ort ?? spiel.station(id).ort;

  /// Das Rohr hinter einer Weiche, als weich gebogener Weg.
  List<Offset> _ecken(int i, int seite) {
    final w = spiel.weichen[i], hin = w.nach(seite);
    return [for (final p in rohrweg(w.ort, _ort(hin), w.ueber(seite))) punkt(p)];
  }

  Path _gebogen(List<Offset> p) {
    final aus = Path()..moveTo(p.first.dx, p.first.dy);
    for (var i = 1; i < p.length; i++) {
      if (i == p.length - 1) {
        aus.lineTo(p[i].dx, p[i].dy);
        break;
      }
      final a = p[i] - p[i - 1], b = p[i + 1] - p[i], bogen = math.min(r * 1.5, math.min(a.distance, b.distance) / 2);
      if (bogen < 0.5) continue;
      final von = p[i] - a / a.distance * bogen, bis = p[i] + b / b.distance * bogen;
      aus
        ..lineTo(von.dx, von.dy)
        ..quadraticBezierTo(p[i].dx, p[i].dy, bis.dx, bis.dy);
    }
    return aus;
  }

  /// Der ganze Weg einer Büchse vom Hebel bis in den Korb.
  ui.PathMetric fahrt(({List<(int, int)> weg, String ziel}) f) {
    final p = [_start];
    for (final (i, seite) in f.weg) {
      final e = _ecken(i, seite);
      p.addAll(e);
    }
    final ohne = [p.first, for (var i = 1; i < p.length; i++) if ((p[i] - p[i - 1]).distance > 1) p[i]];
    return _gebogen(ohne).computeMetrics().first;
  }

  /// Durch wie viele Weichen die Büchse bei [wie] schon ist.
  int weichenBis(List<(int, int)> weg, double wie) {
    var lang = (_start - punkt(spiel.weichen[weg.first.$1].ort)).distance;
    final ab = <double>[lang];
    for (final (i, seite) in weg) {
      final e = _ecken(i, seite);
      for (var k = 1; k < e.length; k++) {
        lang += (e[k] - e[k - 1]).distance;
      }
      ab.add(lang);
    }
    return ab.take(weg.length).where((a) => (a + r * 1.6) / lang <= wie).length;
  }

  int? weicheBei(Offset o) {
    int? gut;
    var nah = math.max(26.0, r * 2);
    for (final (i, w) in spiel.weichen.indexed) {
      final d = (punkt(w.ort) - o).distance;
      if (d < nah) {
        nah = d;
        gut = i;
      }
    }
    return gut;
  }

  /// Die nächste Weiche in Richtung [d].
  int? nachbar(int von, Offset d) {
    int? gut;
    var best = double.infinity;
    for (final (i, w) in spiel.weichen.indexed) {
      final o = punkt(w.ort) - punkt(spiel.weichen[von].ort), vor = o.dx * d.dx + o.dy * d.dy, quer = (o.dx * d.dy - o.dy * d.dx).abs();
      if (i == von || vor <= 1) continue;
      final kosten = vor + quer * 2;
      if (kosten < best) {
        best = kosten;
        gut = i;
      }
    }
    return gut;
  }

  static const _messing = Color(0xFFC09A48);

  void _male(Canvas c) {
    final ganz = Offset.zero & pixel, s = Stift(c, 23);
    // Die offene Wand: Ziegel in Reihen, dahinter Mörtel.
    c.drawRect(ganz, Paint()..color = const Color(0xFF2A221E));
    final zh = r * 1.55, zb = r * 4.1;
    for (var y = 0; y * zh < pixel.height; y++) {
      for (var x = -1; x * zb < pixel.width; x++) {
        final b = Rect.fromLTWH(x * zb + (y.isOdd ? zb / 2 : 0) + 1, y * zh + 1, zb - 2.4, zh - 2.4);
        final f = ton(const Color(0xFF6E4334), s.z.zwischen(-0.34, 0.06));
        c
          ..drawRRect(RRect.fromRectAndRadius(b, const Radius.circular(2)), Paint()..color = f)
          ..drawLine(b.topLeft, b.topRight, Paint()..color = const Color(0x22FFE6C8)..strokeWidth = 1);
      }
    }
    // Links und rechts ist noch Tapete dran, abgerissen.
    for (final links in [true, false]) {
      final rand = links ? feld.left - r * 0.6 : feld.right + r * 0.6, aussen = links ? 0.0 : pixel.width;
      if ((rand - aussen).abs() < 4) continue;
      final p = Path()..moveTo(aussen, 0);
      for (var y = 0.0; y <= pixel.height; y += r) {
        p.lineTo(rand + s.z.zwischen(-r * 0.5, r * 0.35), y);
      }
      p
        ..lineTo(aussen, pixel.height)
        ..close();
      s.koerper(p, const Color(0xFF5B6A5C), h: 4, glanz: 0.05, tief: 0.1, kante: 1.2);
      c
        ..save()
        ..clipPath(p);
      for (var x = links ? 0.0 : rand - r; x < (links ? rand + r : pixel.width); x += r * 2.2) {
        for (var y = 0.0; y < pixel.height; y += r * 2.6) {
          c.drawCircle(Offset(x + ((y / (r * 2.6)).round().isOdd ? r * 1.1 : 0), y), r * 0.26, Paint()..color = const Color(0x22F3EAD6));
        }
      }
      c.restore();
    }
    // Zwei Balken, wo oben ein Stockwerk aufhört.
    for (final y in const [0.33, 0.69]) {
      final b = Rect.fromLTWH(feld.left - r, feld.top + feld.height * y - r * 0.8, feld.width + r * 2, r * 1.6);
      s.koerper(Path()..addRect(b), const Color(0xFF4A3424), h: 3, glanz: 0.1, tief: 0.25, kante: 1);
      for (var i = 0; i < 4; i++) {
        final yy = b.top + b.height * (0.2 + i * 0.2);
        c.drawLine(Offset(b.left, yy), Offset(b.right, yy + s.z.zwischen(-1.5, 1.5)), Paint()..color = const Color(0x33160C06)..strokeWidth = 1);
      }
    }
    c.drawRect(ganz, Paint()..shader = ui.Gradient.radial(feld.center, pixel.longestSide * 0.62, const [Color(0x22000000), Color(0x66050304), Color(0xD9050304)], const [0, 0.55, 1]));

    // Die Rohre, erst alle Schatten, dann das Messing.
    final rohre = <Path>[Path()..moveTo(_start.dx, _start.dy + r * 2)..lineTo(punkt(spiel.weichen.first.ort).dx, punkt(spiel.weichen.first.ort).dy)];
    for (var i = 0; i < spiel.weichen.length; i++) {
      for (final seite in [0, 1]) {
        rohre.add(_gebogen(_ecken(i, seite)));
      }
    }
    for (final p in rohre) {
      c.drawPath(p.shift(Offset(r * 0.3, r * 0.45)), Paint()..style = PaintingStyle.stroke..strokeWidth = r * 1.05..color = const Color(0x99080504)..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.28));
    }
    for (final p in rohre) {
      s
        ..linie(p, ton(_messing, -0.62), r * 1.06, rund: false)
        ..linie(p, ton(_messing, -0.28), r * 0.88, rund: false)
        ..linie(p.shift(Offset(-r * 0.08, -r * 0.1)), _messing, r * 0.5, rund: false)
        ..linie(p.shift(Offset(-r * 0.16, -r * 0.2)), ton(_messing, 0.55).withValues(alpha: 0.75), r * 0.13, rund: false);
      // Schellen halten das Rohr alle paar Handbreit an der Wand.
      for (final m in p.computeMetrics()) {
        for (var a = r * 3.4; a < m.length - r * 2.4; a += r * 5.4) {
          final t = m.getTangentForOffset(a)!, n = Offset(-t.vector.dy, t.vector.dx);
          s
            ..strich(t.position - n * r * 0.72, t.position + n * r * 0.72, ton(_messing, -0.5), r * 0.42)
            ..strich(t.position - n * r * 0.68 + Offset(-r * 0.06, -r * 0.06), t.position + n * r * 0.3, ton(_messing, 0.12), r * 0.2);
        }
      }
    }
    for (final st in spiel.stationen) {
      _station(c, s, st);
    }
  }

  /// Glocke und Korb am Ende eines Rohrs, darüber ein Schild aus Emaille.
  void _station(Canvas c, Stift s, Station st) {
    final o = punkt(st.ort);
    final trichter = Path()
      ..moveTo(o.dx - r * 0.55, o.dy + r * 0.9)
      ..quadraticBezierTo(o.dx - r * 0.6, o.dy, o.dx - r * 1.15, o.dy - r * 0.35)
      ..lineTo(o.dx + r * 1.15, o.dy - r * 0.35)
      ..quadraticBezierTo(o.dx + r * 0.6, o.dy, o.dx + r * 0.55, o.dy + r * 0.9)
      ..close();
    s.koerper(trichter, st.still ? const Color(0xFF6F6A5C) : _messing, h: r * 0.25, glanz: 0.35, tief: 0.4, kante: 1);
    s.kreis(o.translate(0, -r * 0.32), r * 0.12, const Color(0x00000000));
    c.drawOval(Rect.fromCenter(center: o.translate(0, -r * 0.36), width: r * 2.2, height: r * 0.5), Paint()..color = const Color(0xFF17100B));
    if (st.still) return;
    schild(c, st, const Color(0xFFF1E8D2));
  }

  void schild(Canvas c, Station st, Color farbe) {
    final o = punkt(st.ort), breit = math.min(feld.width * 0.21, r * 9.5);
    final t = TextPainter(
      text: TextSpan(text: st.name, style: TextStyle(fontFamily: schrift, fontSize: (r * 0.92).clamp(10.5, 17), height: 1.05, fontWeight: FontWeight.w600, color: const Color(0xFF2B211A))),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
      maxLines: 2,
    )..layout(maxWidth: breit);
    final b = Rect.fromCenter(center: Offset(o.dx.clamp(t.width / 2 + 12, pixel.width - t.width / 2 - 12), o.dy - r * 1.9 - t.height / 2), width: t.width + r * 0.9, height: t.height + r * 0.5);
    final p = Path()..addRRect(RRect.fromRectAndRadius(b, Radius.circular(r * 0.22)));
    Stift(c, 5).koerper(p, farbe, h: r * 0.16, glanz: 0.2, tief: 0.12, kante: 1.2);
    c.drawRRect(RRect.fromRectAndRadius(b.deflate(2), Radius.circular(r * 0.16)), Paint()..style = PaintingStyle.stroke..strokeWidth = 0.9..color = const Color(0x882B4C6B));
    t
      ..paint(c, b.center - Offset(t.width / 2, t.height / 2))
      ..dispose();
  }

  void dispose() => grund.dispose();
}

class _RohrpostMaler extends CustomPainter {
  _RohrpostMaler(this.b, {required this.klappe, required this.an, required this.weg, required this.wie, required this.hebel, required this.marke, required this.zurueck});

  final _Wandbild b;
  final List<double> klappe;
  final List<String> an;
  final ui.PathMetric? weg;
  final double wie, hebel;
  final int marke;
  final bool zurueck;

  @override
  void paint(Canvas c, Size size) {
    c.drawImageRect(b.grund, Offset.zero & Size(b.grund.width.toDouble(), b.grund.height.toDouble()), Offset.zero & size, Paint()..filterQuality = FilterQuality.medium);
    final s = Stift(c, 7), r = b.r;
    if (weg case final m?) {
      // Man sieht sie nicht, man sieht, wo das Rohr zittert: ein heller Fleck, der läuft.
      final t = m.getTangentForOffset(m.length * wie);
      if (t != null) {
        for (var i = 5; i >= 1; i--) {
          final h = m.getTangentForOffset(math.max(0, m.length * wie - i * r * 1.1));
          if (h != null) c.drawCircle(h.position, r * (0.62 - i * 0.07), Paint()..color = const Color(0xFFFFE9B0).withValues(alpha: 0.26 - i * 0.04));
        }
        c
          ..drawCircle(t.position, r * 1.9, Paint()..shader = ui.Gradient.radial(t.position, r * 1.9, const [Color(0x88FFE2A0), Color(0x00FFD98A)]))
          ..save()
          ..translate(t.position.dx, t.position.dy)
          ..rotate(-t.angle);
        _buechse(c, Offset.zero);
        c.restore();
      }
    }
    for (final (i, w) in b.spiel.weichen.indexed) {
      _weiche(s, c, b.punkt(w.ort), klappe[i], w.klemmt, i == marke);
    }
    // Was angekommen ist, liegt im Korb.
    final voll = <String, int>{};
    for (final (k, wo) in an.indexed) {
      final st = b.spiel.station(wo), n = voll[wo] = (voll[wo] ?? 0) + 1, falsch = wo != b.spiel.buechsen[k].nach;
      if (st.still) b.schild(c, st, const Color(0xFFE9C46A));
      _buechse(c, b.punkt(st.ort).translate((n - 1.5) * r * 0.5, -r * (0.55 + (n - 1) * 0.35)), falsch: falsch);
    }
    _hebel(s, c);
  }

  /// Messinghülse mit zwei Kappen aus Filz.
  void _buechse(Canvas c, Offset o, {bool falsch = false}) {
    final r = b.r, s = Stift(c, 11);
    s
      ..koerper(eckPfad(o, r * 1.5, r * 0.74, r * 0.2), falsch ? const Color(0xFFD0694A) : const Color(0xFFE2BC62), h: r * 0.12, glanz: 0.45, tief: 0.3, kante: 0.8)
      ..koerper(eckPfad(o.translate(-r * 0.72, 0), r * 0.3, r * 0.82, r * 0.12), const Color(0xFF7A2E33), h: 0, kante: 0.6)
      ..koerper(eckPfad(o.translate(r * 0.72, 0), r * 0.3, r * 0.82, r * 0.12), const Color(0xFF7A2E33), h: 0, kante: 0.6);
  }

  /// Dose mit Fenster: Das helle Stück Rohr darin zeigt, wohin es geht.
  void _weiche(Stift s, Canvas c, Offset o, double seite, bool klemmt, bool marke) {
    final r = b.r;
    if (marke) c.drawCircle(o, r * 1.62, Paint()..style = PaintingStyle.stroke..strokeWidth = 3..color = const Color(0xFFF3EAD6));
    s
      ..koerper(kreisPfad(o, r * 1.24), klemmt ? const Color(0xFF7D5138) : const Color(0xFFA58342), h: r * 0.3, glanz: 0.3, tief: 0.35, kante: 1)
      ..koerper(kreisPfad(o, r * 0.96), const Color(0xFF15100D), h: 0, glanz: 0.04, kante: 0.8);
    c
      ..save()
      ..clipPath(kreisPfad(o, r * 0.94))
      ..translate(o.dx, o.dy);
    // Zwischen links (0) und rechts (1) steht die Klappe kurz senkrecht.
    final x = (seite * 2 - 1).clamp(-1.0, 1.0);
    final bogen = Path()
      ..moveTo(0, r * 1.1)
      ..cubicTo(0, r * 0.35, x * r * 0.1, -r * 0.02, x * r * 1.1, -r * 0.02 - (1 - x.abs()) * r);
    s
      ..linie(bogen, const Color(0xFFFFE3A0), r * 0.62, rund: false)
      ..linie(bogen, klemmt ? const Color(0xFFB98A63) : const Color(0xFFF4CC6C), r * 0.42, rund: false)
      ..strich(Offset(-x * r * 0.62, -r * 0.34), Offset(-x * r * 0.62, r * 0.34), const Color(0xFF6B6259), r * 0.16);
    c.restore();
    if (klemmt) {
      for (final (dx, dy) in const [(-0.8, -0.75), (0.86, 0.6), (0.3, -1.05), (-0.95, 0.5)]) {
        c.drawCircle(o.translate(dx * r, dy * r), r * 0.2, Paint()..color = const Color(0xCC9A4E24));
      }
    }
    c.drawArc(Rect.fromCircle(center: o, radius: r * 0.8), math.pi * 1.08, 0.7, false, Paint()..style = PaintingStyle.stroke..strokeWidth = r * 0.09..strokeCap = StrokeCap.round..color = const Color(0x88FFFFFF));
  }

  /// Der Hebel neben dem untersten Rohr. Gezogen liegt er unten.
  void _hebel(Stift s, Canvas c) {
    final r = b.r, h = b.hebel, fuss = Offset(h.center.dx, h.bottom - r), winkel = ui.lerpDouble(-0.5, 0.85, Curves.easeOut.transform(hebel))!;
    final kopf = fuss + Offset(math.sin(winkel), -math.cos(winkel)) * r * 3;
    s
      ..koerper(eckPfad(fuss.translate(0, r * 0.4), r * 2.2, r * 1.2, r * 0.25), const Color(0xFF3B3F45), h: r * 0.25, glanz: 0.2, kante: 1)
      ..strich(fuss, kopf, const Color(0xFF23262A), r * 0.5)
      ..strich(fuss.translate(-r * 0.05, 0), kopf.translate(-r * 0.05, 0), const Color(0xFF9AA3AB), r * 0.26)
      ..koerper(kreisPfad(kopf, r * 0.62), const Color(0xFFB2372F), h: r * 0.25, glanz: 0.45, tief: 0.35, kante: 0.8);
  }

  @override
  bool shouldRepaint(_RohrpostMaler alt) {
    if (alt.b != b || alt.weg != weg || alt.wie != wie || alt.hebel != hebel || alt.marke != marke || alt.an.length != an.length || alt.zurueck != zurueck) return true;
    for (var i = 0; i < klappe.length; i++) {
      if (alt.klappe[i] != klappe[i]) return true;
    }
    return false;
  }
}
