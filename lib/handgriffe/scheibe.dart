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
import 'bild/untergrund.dart';
import 'handgriff.dart';
import 'rahmen.dart';

const _abc = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';

/// Rückt jeden Buchstaben um [um] Plätze weiter, alles andere bleibt stehen.
String verschiebe(String text, int um) => String.fromCharCodes([
  for (final c in text.toUpperCase().codeUnits) c >= 65 && c <= 90 ? (c - 65 + um) % 26 + 65 : c,
]);

/// Eine Geheimschrift mit zwei Pappscheiben lesen. Außen steht das Alphabet der
/// Geheimschrift, innen das richtige; beim Drehen wandelt sich der Text mit.
/// `klartext` ist die Lösung, `schluessel` die Zahl der Plätze.
class Geheimscheibe extends StatefulWidget {
  const Geheimscheibe({super.key, required this.szene, required this.onFertig, required this.onZurueck, this.vorher, this.onStand});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;
  final Object? vorher;
  final ValueChanged<Object>? onStand;

  @override
  State<Geheimscheibe> createState() => _GeheimscheibeState();
}

class _GeheimscheibeState extends AufgabeZustand<Geheimscheibe> {
  late final int _schluessel = szene.ganz('schluessel') % 26;
  late final String _geheim = verschiebe(szene.text('klartext'), -_schluessel);

  /// Um wie viele Buchstaben die innere Scheibe gedreht ist und wohin sie rastet.
  late double _lage = _vorher(), _ziel = _lage;
  double _tempo = 0, _glanz = 0;
  bool _dreht = false, _verraten = false;
  Offset _finger = Offset.zero;
  _Scheibenbild? _bild;
  VoidCallback? _danach;

  double _vorher() {
    final v = widget.vorher, i = v is List && v.length == 1 ? v.single : v;
    return i is int ? (i % 26).toDouble() : 0;
  }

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
  String anleitung(L l) => l.handgriff_scheibe_hilfe;
  int get _um => _ziel.round() % 26;
  @override
  Object get stand => [_um];
  @override
  bool get richtig => _um == _schluessel;

  @override
  bool get beschaeftigt => _dreht;

  @override
  void uebernimm() {
    var um = (_vorher().round() - _um) % 26;
    if (um > 13) um -= 26;
    _ziel = _ziel.roundToDouble() + um;
  }

  @override
  void dispose() {
    _bild?.dispose();
    super.dispose();
  }

  @override
  bool takt(double dt) {
    var lebt = _dreht;
    if (!_dreht && _lage != _ziel) {
      final weg = _ziel - _lage, vor = _lage.round();
      _lage = ruhig || weg.abs() < 0.004 ? _ziel : _lage + weg * (1 - math.exp(-dt * 13));
      if (_lage.round() != vor) _klick();
      lebt = true;
    }
    if (ende && _glanz < 1) {
      _glanz = ruhig ? 1 : math.min(1, _glanz + dt / 1.1);
      if (_glanz == 1) _danach?.call();
      lebt = true;
    }
    return lebt;
  }

  void _klick() {
    Haptics.selection();
    Klang.instanz.spiele('tippen', varianten: 3, laut: 0.35, tonhoehe: 0.8);
  }

  void _drehe(int um) {
    if (ende) return;
    _ziel = _ziel.roundToDouble() + um;
    merke();
    lebe();
  }

  @override
  void feiere(VoidCallback danach) {
    _danach = danach;
    Haptics.medium();
    Klang.instanz.spiele('stift', laut: 0.7);
  }

  @override
  String? hilf(L l) {
    if (!_verraten) {
      _verraten = true;
      return l.handgriff_tipp_scheibe(szene.text('klartext').substring(0, 1));
    }
    if (richtig) return null;
    var um = (_schluessel - _um) % 26;
    if (um > 13) um -= 26;
    _ziel = _ziel.roundToDouble() + um;
    return l.handgriff_tipp_scheibe_da;
  }

  void _bewege(PointerMoveEvent e) {
    final b = _bild;
    if (!_dreht || b == null) return;
    final alt = _finger - b.mitte, neu = e.localPosition - b.mitte;
    _finger = e.localPosition;
    if (alt.distance < 8 || neu.distance < 8) return;
    var w = neu.direction - alt.direction;
    if (w > math.pi) w -= 2 * math.pi;
    if (w < -math.pi) w += 2 * math.pi;
    final vor = _lage.round(), um = -w / (2 * math.pi) * 26;
    _lage += um;
    _tempo = _tempo * 0.6 + um * 0.4;
    if (_lage.round() != vor) _klick();
    lebe();
  }

  void _lasse() {
    if (!_dreht) return;
    _dreht = false;
    _ziel = (_lage + _tempo * 4).roundToDouble();
    merke();
    lebe();
  }

  bool _taste(KeyEvent e) {
    if (ende) return true;
    final k = e.logicalKey;
    if (handgriffPfeile.contains(k)) {
      if (e is! KeyUpEvent) _drehe(k == LogicalKeyboardKey.arrowRight || k == LogicalKeyboardKey.arrowDown ? 1 : -1);
      return true;
    }
    if (handgriffDruck.contains(k)) {
      if (e is KeyDownEvent) pruefe();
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
      onZurueck: onZurueck,
      onTipp: ende ? null : tipp,
      onTaste: _taste,
      tasten: [HandgriffTaste(l.handgriff_tasten_drehen), HandgriffTaste.druck(l.handgriff_wand_pruefen.toLowerCase())],
      meldung: meldung,
      fertig: ende ? null : HandgriffFertig(l.handgriff_wand_pruefen, pruefe, schluessel: const Key('handgriff-pruefen')),
      szene: LayoutBuilder(
        builder: (context, box) {
          final s = box.biggest, polster = MediaQuery.paddingOf(context), scaler = MediaQuery.textScalerOf(context), quer = s.width >= 900 && s.width > s.height;
          final texte = szene.worte('text');
          final oben = polster.top + HandgriffRahmen.oben + math.max(0.0, scaler.scale(14) - 14) * 2.6, unten = s.height - polster.bottom - HandgriffRahmen.unten;
          final b = quer ? math.min(560.0, s.width * 0.42) : math.min(s.width - 32, 560.0), links = quer ? s.width * 0.05 : (s.width - b) / 2;
          final blatt = texte.isEmpty ? 0.0 : AufgabenBlatt.hoehe(texte, const [], b, scaler, gross: quer);
          final streifen = _Streifen(_geheim, b - 36, (quer ? 1.25 : 1) * math.min(scaler.scale(10) / 10, 1.4));
          final y = oben + (blatt > 0 ? blatt + 16 : 0), unterkante = y + streifen.hoehe + 32;
          final rest = quer ? Rect.fromLTRB(links + b + 24, oben - 20, s.width - 130, unten + 60) : Rect.fromLTRB(8, unterkante + 12, s.width - 8, math.max(unterkante + 180, unten - 4));
          final r = math.min(rest.width, rest.height) / 2 - 4;
          if (_bild?.pixel != s || _bild?.r != r || _bild?.mitte != rest.center) {
            _bild?.dispose();
            _bild = _Scheibenbild(szene, s, rest.center, r, math.min(MediaQuery.devicePixelRatioOf(context), 2));
          }
          final bild = _bild!;
          return Stack(
            fit: StackFit.expand,
            children: [
              Listener(
                behavior: HitTestBehavior.opaque,
                onPointerDown: (e) {
                  if (ende || (e.localPosition - bild.mitte).distance > bild.r + 10) return;
                  _finger = e.localPosition;
                  _tempo = 0;
                  _dreht = true;
                },
                onPointerMove: _bewege,
                onPointerUp: (_) => _lasse(),
                onPointerCancel: (_) => _lasse(),
                onPointerSignal: (e) => nimmRad(e, (e) => _drehe(e.scrollDelta.dy > 0 ? 1 : -1)),
                child: CustomPaint(painter: _ScheibenMaler(this, bild), size: Size.infinite),
              ),
              if (blatt > 0) Positioned(left: links, top: oben, width: b, height: blatt, child: IgnorePointer(child: AufgabenBlatt(texte, const [], gross: quer))),
              Positioned(
                left: links,
                top: y,
                width: b,
                height: streifen.hoehe + 32,
                child: Semantics(
                  container: true,
                  slider: true,
                  liveRegion: true,
                  label: l.handgriff_scheibe,
                  value: verschiebe(_geheim, _um),
                  increasedValue: verschiebe(_geheim, _um + 1),
                  decreasedValue: verschiebe(_geheim, _um - 1),
                  onIncrease: () => _drehe(1),
                  onDecrease: () => _drehe(-1),
                  child: IgnorePointer(child: CustomPaint(painter: _StreifenMaler(streifen, _lage, _glanz))),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

const _tinte = Color(0xFF26314F), _geheimTinte = Color(0xFF8A2F28);

/// Der Text in Zellen, Wort für Wort umgebrochen.
class _Streifen {
  _Streifen(String geheim, double breite, double mass) {
    final worte = geheim.split(' '), laengstes = worte.fold(1, (m, w) => math.max(m, w.length));
    zelle = math.min(16.5 * mass, breite / laengstes);
    final platz = (breite / zelle).floor();
    var x = 0, y = 0;
    for (final w in worte) {
      if (x > 0 && x + w.length > platz) {
        x = 0;
        y++;
      }
      for (final (i, z) in w.split('').indexed) {
        zeichen.add((z, x + i, y));
      }
      x += w.length + 1;
    }
    zeile = zelle * 3.1;
    hoehe = (y + 1) * zeile;
  }

  final zeichen = <(String, int, int)>[];
  late final double zelle, zeile, hoehe;
}

TextPainter _wort(String t, double groesse, Color f, {bool fett = false}) => TextPainter(
  text: TextSpan(text: t, style: MDruckSchrift.maschine.copyWith(fontSize: groesse, height: 1, color: f, fontWeight: fett ? FontWeight.w700 : FontWeight.w400)),
  textDirection: TextDirection.ltr,
)..layout();

/// Papierstreifen: klein und rot die Geheimschrift, darunter, was die Scheibe daraus macht.
class _StreifenMaler extends CustomPainter {
  _StreifenMaler(this.s, this.lage, this.glanz);

  final _Streifen s;
  final double lage, glanz;

  @override
  void paint(Canvas c, Size g) {
    final r = Offset.zero & g;
    c
      ..drawRect(r.shift(const Offset(2, 4)), Paint()..color = const Color(0x77080402)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4))
      ..drawRect(r, Paint()..shader = const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFFBF6E6), Color(0xFFEFE4C8)]).createShader(r));
    final um = lage.round(), weg = (lage - um).abs(), klapp = math.cos(weg * math.pi).clamp(0.08, 1.0);
    final klein = {for (final z in _abc.split('')) z: _wort(z, s.zelle * 0.82, _geheimTinte)};
    final gross = {for (final (i, z) in _abc.split('').indexed) z: _wort(_abc[(i + um) % 26], s.zelle * 1.36, Color.lerp(_tinte, const Color(0xFF14224A), glanz)!, fett: glanz > 0)};
    final n = s.zeichen.length;
    for (final (i, (z, x, y)) in s.zeichen.indexed) {
      final m = Offset(18 + (x + 0.5) * s.zelle, 16 + y * s.zeile);
      final k = klein[z], q = gross[z];
      if (k == null || q == null) continue;
      k.paint(c, m + Offset(-k.width / 2, 0));
      // Beim Drehen klappt jeder Buchstabe um; am Ende läuft ein Glanz über den Satz.
      final welle = glanz > 0 && glanz < 1 ? math.max(0.0, 1 - ((glanz * 1.3 - i / n) * 5 - 0.6).abs()) : 0.0;
      if (welle > 0) c.drawCircle(m + Offset(0, s.zelle * 1.75), s.zelle * 1.3, Paint()..color = const Color(0xFFFFC95E).withValues(alpha: welle * 0.55)..maskFilter = MaskFilter.blur(BlurStyle.normal, s.zelle * 0.5));
      c
        ..save()
        ..translate(m.dx, m.dy + s.zelle * 1.75)
        ..scale(1 + welle * 0.16, klapp + welle * 0.16);
      q.paint(c, Offset(-q.width / 2, -q.height / 2));
      c
        ..restore()
        ..drawLine(m + Offset(-s.zelle * 0.4, s.zelle * 2.52), m + Offset(s.zelle * 0.4, s.zelle * 2.52), Paint()..strokeWidth = 0.8..color = const Color(0x55604830));
    }
    for (final p in [...klein.values, ...gross.values]) {
      p.dispose();
    }
  }

  @override
  bool shouldRepaint(_StreifenMaler alt) => alt.lage != lage || alt.glanz != glanz || alt.s.zelle != s.zelle || alt.s.hoehe != s.hoehe;
}

/// Tisch und Scheiben, einmal gerastert.
class _Scheibenbild {
  _Scheibenbild(Map<String, Object?> szene, this.pixel, this.mitte, this.r, double dichte) {
    tisch = rastere(pixel * dichte, (c) {
      const u = 6.0;
      c.scale(dichte * u);
      final g = pixel / u;
      Untergrund(c, g, 77, farbe: farbeAus(szene.text('grundfarbe'))).male(szene.text('grund', 'schreibtisch'));
      c.drawRect(Offset.zero & g, Paint()..shader = const RadialGradient(center: Alignment(-0.05, 0.05), radius: 1.1, colors: [Color(0x00000000), Color(0x33080402), Color(0xC7050302)], stops: [0.3, 0.62, 1]).createShader(Offset.zero & g));
    });
    aussen = _scheibe(dichte, r, const Color(0xFFC09A63), _geheimTinte, r * 0.86, r * 0.105, 21);
    innen = _scheibe(dichte, r * 0.735, const Color(0xFFF1E6CC), _tinte, r * 0.62, r * 0.12, 22);
  }

  final Size pixel;
  final Offset mitte;
  final double r;
  late final ui.Image tisch, aussen, innen;

  static ui.Image _scheibe(double dichte, double r, Color pappe, Color tinte, double buchstabenR, double groesse, int samen) => rastere(Size.square((r + 4) * 2) * dichte, (c) {
    c
      ..scale(dichte)
      ..translate(r + 4, r + 4);
    final z = MaterialZufall(samen), rand = Path();
    // Mit der Schere ausgeschnitten, also nicht ganz rund.
    for (var i = 0; i <= 90; i++) {
      final w = i * math.pi / 45, d = r - (i % 90 == 0 ? 0.6 : z.zwischen(0, 1.5));
      i == 0 ? rand.moveTo(d, 0) : rand.lineTo(math.cos(w) * d, math.sin(w) * d);
    }
    final feld = Rect.fromCircle(center: Offset.zero, radius: r);
    c
      ..drawPath(rand, Paint()..color = ton(pappe, -0.4))
      ..drawPath(rand.shift(const Offset(-0.7, -1.2)), Paint()..shader = LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [ton(pappe, 0.24), pappe, ton(pappe, -0.12)]).createShader(feld))
      ..save()
      ..clipPath(rand);
    for (var i = 0; i < 420; i++) {
      final o = Offset(z.zwischen(-r, r), z.zwischen(-r, r));
      c.drawLine(o, o + Offset(z.zwischen(-7, 7), z.zwischen(-7, 7)), Paint()..strokeWidth = 0.7..color = i.isEven ? const Color(0x1C5A3A16) : const Color(0x24FFFFFF));
    }
    c.restore();
    final linie = Paint()..style = PaintingStyle.stroke..strokeWidth = 1..color = tinte.withValues(alpha: 0.45);
    c.drawCircle(Offset.zero, r - 5, linie);
    for (var i = 0; i < 26; i++) {
      final p = _wort(_abc[i], groesse, tinte);
      c
        ..save()
        ..rotate(i * math.pi / 13 + z.zwischen(-0.012, 0.012));
      p.paint(c, Offset(-p.width / 2, -buchstabenR - p.height / 2));
      c
        ..rotate(math.pi / 26)
        ..drawLine(Offset(0, -r + 5), Offset(0, -buchstabenR + groesse * 0.72), linie)
        ..restore();
      p.dispose();
    }
  });

  void dispose() {
    tisch.dispose();
    aussen.dispose();
    innen.dispose();
  }
}

class _ScheibenMaler extends CustomPainter {
  _ScheibenMaler(this.z, this.b);

  final _GeheimscheibeState z;
  final _Scheibenbild b;

  @override
  void paint(Canvas c, Size g) {
    void bild(ui.Image i, Rect r) => c.drawImageRect(i, Rect.fromLTWH(0, 0, i.width.toDouble(), i.height.toDouble()), r, Paint()..filterQuality = FilterQuality.medium);
    final r = b.r, ri = r * 0.735;
    bild(b.tisch, Offset.zero & g);
    final ruck = z.ruhig || z.ende ? 0.0 : math.sin(z.stoss * 46) * 0.03 * math.exp(-z.stoss * 8);
    c
      ..save()
      ..translate(b.mitte.dx, b.mitte.dy)
      ..drawCircle(const Offset(5, 9), r, Paint()..color = const Color(0x99050201)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10));
    bild(b.aussen, Rect.fromCircle(center: Offset.zero, radius: r + 4));
    c.drawCircle(const Offset(2, 4), ri, Paint()..color = const Color(0x77201004)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5));
    c
      ..save()
      ..rotate(-z._lage * math.pi / 13 + ruck);
    bild(b.innen, Rect.fromCircle(center: Offset.zero, radius: ri + 4));
    // Ein Pfeil im Kreis zeigt: Diese Scheibe dreht sich.
    final p = Paint()..style = PaintingStyle.stroke..strokeWidth = r * 0.018..strokeCap = StrokeCap.round..color = const Color(0x6626314F), k = r * 0.36;
    c.drawArc(Rect.fromCircle(center: Offset.zero, radius: k), -2.6, 2.1, false, p);
    for (final (w, d) in const [(-2.6, -1.0), (-0.5, 1.0)]) {
      final o = Offset(math.cos(w), math.sin(w)) * k, t = Offset(-math.sin(w), math.cos(w)) * d * r * 0.07, q = Offset(math.cos(w), math.sin(w)) * r * 0.045;
      c
        ..drawLine(o, o - t + q, p)
        ..drawLine(o, o - t - q, p);
    }
    c.restore();
    // Musterklammer in der Mitte.
    final kopf = Rect.fromCircle(center: Offset.zero, radius: r * 0.062);
    c
      ..drawCircle(const Offset(1.5, 3), r * 0.064, Paint()..color = const Color(0x88201004)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2))
      ..drawCircle(Offset.zero, r * 0.062, Paint()..shader = const RadialGradient(center: Alignment(-0.4, -0.5), colors: [Color(0xFFFFF0C2), Color(0xFFC79A3F), Color(0xFF6E4A14)], stops: [0, 0.5, 1]).createShader(kopf))
      ..restore();
  }

  @override
  bool shouldRepaint(_ScheibenMaler alt) => true;
}
