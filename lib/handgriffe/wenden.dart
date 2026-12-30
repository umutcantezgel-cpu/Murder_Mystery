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

/// Karten auf einem Tisch. Man nimmt eine in die Hand und liest sie. Dass man
/// sie umdrehen kann, sagt einem niemand: Der Auftrag fragt nach etwas anderem.
/// Gelöst ist es, wenn jede einmal mit der Rückseite nach oben lag.
class KartenWenden extends StatefulWidget {
  const KartenWenden({super.key, required this.szene, required this.onFertig, required this.onZurueck, this.vorher, this.onStand});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;
  final Object? vorher;
  final ValueChanged<Object>? onStand;

  @override
  State<KartenWenden> createState() => _KartenWendenState();
}

class _Karte {
  _Karte(Map<String, Object?> j) : name = j.text('name'), vorn = j.text('vorn'), hinten = j.text('hinten'), dazu = j.text('dazu'), gesicht = j['gesicht'] != null, tinte = farbeAus(j.text('tinte')), vonHand = (j['hand'] as num?)?.toInt() ?? 0, farbe = farbeAus(j.text('farbe')) ?? const Color(0xFFB9D6EA);

  final String name, vorn, hinten, dazu;
  final Color farbe;
  final Color? tinte;

  /// So viele letzte Zeilen der Rückseite sind mit der Hand geschrieben. Bei −1 ist es die ganze Karte.
  final int vonHand;

  /// Unten auf der Rückseite lacht ein gemaltes Gesicht.
  final bool gesicht;

  /// Halbe Drehungen: gerade liegt die Vorderseite oben.
  double lage = 0, ziel = 0;
  double nah = 0;
  bool gesehen = false;

  bool get zeigtHinten => lage.round().isOdd;
}

class _KartenWendenState extends AufgabeZustand<KartenWenden> {
  late final List<_Karte> _karten = [for (final k in szene.liste('karten')) _Karte(k)];

  /// Welche Karte man in der Hand hält, und wo die Tasten stehen.
  int? _hand;
  int _marke = 0;
  bool _zieht = false, _tastatur = false;
  double _wartet = 0;
  ui.Image? _grund;
  Size? _pixel;

  @override
  void initState() {
    super.initState();
    uebernimm();
    if (_karten.length == 1) _hand = 0;
    lebe();
  }

  @override
  void dispose() {
    _grund?.dispose();
    super.dispose();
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
  Object get stand => [for (final k in _karten) k.gesehen ? 1 : 0];
  @override
  bool get richtig => _karten.every((k) => k.gesehen);
  @override
  bool get bereit => richtig;
  @override
  bool get beschaeftigt => _zieht;
  @override
  String anleitung(L l) => l.handgriff_wenden_hilfe;

  @override
  void uebernimm() {
    final v = widget.vorher;
    if (v is! List || v.length != _karten.length) return;
    for (final (i, k) in _karten.indexed) {
      if (v[i] == 1 && !k.gesehen) {
        k
          ..gesehen = true
          ..lage = 1
          ..ziel = 1;
      }
    }
  }

  @override
  bool takt(double dt) {
    var lebt = _zieht;
    for (final (i, k) in _karten.indexed) {
      final nah = i == _hand ? 1.0 : 0.0;
      if (k.nah != nah) {
        k.nah = ruhig ? nah : k.nah + (nah - k.nah) * (1 - math.exp(-dt * 11));
        if ((k.nah - nah).abs() < 0.003) k.nah = nah;
        lebt = true;
      }
      if (_zieht && i == _hand) continue;
      if (k.lage != k.ziel) {
        k.lage = ruhig || (k.ziel - k.lage).abs() < 0.003 ? k.ziel : k.lage + (k.ziel - k.lage) * (1 - math.exp(-dt * 9));
        lebt = true;
      }
      if (k.zeigtHinten && !k.gesehen) _entdeckt(k);
    }
    // Wer eine Karte lange hält, dem hebt sich einmal kurz die Kante.
    if (_hand case final h? when !_karten[h].gesehen && !_zieht && !ruhig) {
      _wartet += dt;
      lebt = true;
    }
    return lebt;
  }

  void _entdeckt(_Karte k) {
    k.gesehen = true;
    Haptics.heavy();
    Klang.instanz.spiele('siegel', laut: 0.5);
    merke();
    setState(() {});
  }

  /// Wie weit sich die Kante gerade von allein hebt.
  double _wackeln(int i) {
    if (i != _hand || _zieht || _karten[i].gesehen || _wartet < 7) return 0;
    final t = (_wartet - 7) % 5;
    return t < 1.1 ? math.sin(t / 1.1 * math.pi) * 0.11 : 0;
  }

  void _nimm(int? i) {
    if (ende) return;
    setState(() {
      _hand = i;
      if (i != null) _marke = i;
      _wartet = 0;
    });
    Haptics.light();
    Klang.instanz.spiele('karte', laut: 0.5);
    lebe();
  }

  void _drehe(int um) {
    final h = _hand;
    if (h == null || ende) return;
    final k = _karten[h];
    k.ziel = k.ziel.roundToDouble() + um;
    Klang.instanz.spiele('blatt', laut: 0.7);
    lebe();
  }

  void _tippe(int i) {
    if (_hand != i) return _nimm(i);
    // Wer es einmal weiß, darf tippen. Vorher rührt sich die Karte nur ein wenig.
    if (_karten.any((k) => k.gesehen)) return _drehe(1);
    setState(() => _wartet = 7);
    lebe();
  }

  bool _taste(KeyEvent e) {
    final k = e.logicalKey;
    if (handgriffPfeile.contains(k)) {
      if (e is KeyUpEvent) return true;
      final um = k == LogicalKeyboardKey.arrowRight || k == LogicalKeyboardKey.arrowDown ? 1 : -1;
      setState(() => _tastatur = true);
      _hand == null ? setState(() => _marke = (_marke + um).clamp(0, _karten.length - 1)) : _drehe(um);
      return true;
    }
    if (handgriffDruck.contains(k)) {
      if (e is KeyDownEvent) {
        setState(() => _tastatur = true);
        _nimm(_hand == null ? _marke : (_karten.length == 1 ? 0 : null));
      }
      return true;
    }
    return false;
  }

  @override
  String? hilf(L l) {
    final i = _karten.indexWhere((k) => !k.gesehen);
    if (i < 0) return null;
    setState(() => _hand = i);
    _karten[i].ziel = 1;
    return l.handgriff_wenden_tipp;
  }

  Widget _seite(_Karte k, double breite, bool hinten) {
    final zeilen = (hinten ? k.hinten : k.vorn).split('\n'), hoehe = breite / 1.55;
    final getippt = k.vonHand < 0 ? 0 : zeilen.length - (hinten ? math.min(k.vonHand, zeilen.length) : 0);
    final maschine = MDruckSchrift.maschine.copyWith(fontSize: 21, height: 1.45, color: const Color(0xFF27486B)), hand = MDruckSchrift.hand.copyWith(fontSize: 29, height: 1.35, color: k.tinte ?? const Color(0xFF1C1A20));
    return CustomPaint(
      size: Size(breite, hoehe),
      painter: _KartenMaler(k.farbe, hinten, zettel: k.vonHand < 0, gesicht: k.gesicht),
      child: SizedBox(
        width: breite,
        height: hoehe,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: breite * 0.085, vertical: breite * 0.07),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: SizedBox(
              width: 400,
              child: Text.rich(
                TextSpan(children: [
                  for (final (i, z) in zeilen.indexed) TextSpan(text: i == zeilen.length - 1 ? z : '$z\n', style: i < getippt ? maschine : hand),
                ]),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), gesehen = _karten.where((k) => k.gesehen).length, h = _hand;
    return HandgriffRahmen(
      titel: szene.text('titel'),
      auftrag: szene.text('auftrag', anleitung(l)),
      // Vorher verriete eine Zahl, dass hier noch etwas zu holen ist.
      stand: gesehen == 0 || _karten.length == 1 ? null : l.handgriff_stand(gesehen, _karten.length),
      onZurueck: () => h == null || _karten.length == 1 ? onZurueck() : _nimm(null),
      onTipp: ende || richtig ? null : tipp,
      onTaste: _taste,
      tasten: _hand == null ? HandgriffTaste.waehlen(l) : [HandgriffTaste(l.handgriff_tasten_drehen), HandgriffTaste.druck(l.handgriff_tasten_druecken('').trim())],
      meldung: meldung ?? (h != null && !_karten[h].zeigtHinten && _karten[h].dazu.isNotEmpty ? _karten[h].dazu : (h == null && gesehen == 0 ? l.handgriff_wenden_hilfe : null)),
      fertig: ende || !richtig ? null : HandgriffFertig(l.handgriff_weiter, pruefe, schluessel: const Key('handgriff-pruefen')),
      szene: LayoutBuilder(
        builder: (context, box) {
          final s = box.biggest, polster = MediaQuery.paddingOf(context), scaler = MediaQuery.textScalerOf(context), dichte = math.min(MediaQuery.devicePixelRatioOf(context), 2.0);
          if (_pixel != s) {
            _grund?.dispose();
            _pixel = s;
            _grund = rastere(s * dichte, (c) {
              const u = 6.0;
              c.scale(dichte * u);
              Untergrund(c, s / u, 23, farbe: farbeAus(szene.text('grundfarbe'))).male(szene.text('grund', 'dielen'));
              c.drawRect(Offset.zero & s / u, Paint()..shader = const RadialGradient(radius: 0.9, colors: [Color(0x22FFD9A0), Color(0x55080402), Color(0xDD050302)], stops: [0, 0.6, 1]).createShader(Offset.zero & s / u));
            });
          }
          final oben = polster.top + HandgriffRahmen.oben + math.max(0.0, scaler.scale(14) - 14) * 2.6, unten = s.height - polster.bottom - HandgriffRahmen.unten - 44;
          final frei = Rect.fromLTRB(16, oben, s.width - 16, unten), n = _karten.length;
          // So viele Spalten, dass die Karten möglichst groß werden.
          var spalten = 1, breite = 0.0;
          for (var c = 1; c <= n; c++) {
            final zeilen = (n / c).ceil(), b = math.min((frei.width - (c - 1) * 18) / c, (frei.height / zeilen - 34) * 1.55);
            if (b > breite) (spalten, breite) = (c, b);
          }
          breite = math.min(breite, 300);
          final gross = math.min(math.min(s.width - 32, 560.0), frei.height * 1.5), zeilen = (n / spalten).ceil(), hoch = breite / 1.55 + 34;
          Rect heim(int i) {
            final z = i ~/ spalten, inZeile = math.min(spalten, n - z * spalten);
            return Rect.fromCenter(
              center: Offset(frei.center.dx + (i % spalten - (inZeile - 1) / 2) * (breite + 18), frei.center.dy + (z - (zeilen - 1) / 2) * hoch - 12),
              width: breite,
              height: breite / 1.55,
            );
          }

          final reihe = [for (var i = 0; i < n; i++) if (i != h) i, ?h];
          return Stack(
            fit: StackFit.expand,
            children: [
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: h == null || n == 1 ? null : () => _nimm(null),
                child: RawImage(image: _grund, fit: BoxFit.fill),
              ),
              for (final i in reihe)
                if (_karten[i] case final k)
                  Builder(
                    key: ValueKey('karte-$i'),
                    builder: (context) {
                      final a = heim(i), t = Curves.easeOut.transform(k.nah), r = Rect.lerp(a, Rect.fromCenter(center: frei.center, width: gross, height: gross / 1.55), t)!;
                      final winkel = (k.lage + _wackeln(i)) * math.pi, hinten = k.zeigtHinten, schief = (i * 37 % 7 - 3) * 0.012 * (1 - t);
                      return Positioned(
                        left: r.left,
                        top: r.top,
                        width: r.width,
                        child: Opacity(
                          opacity: h != null && h != i ? 0.35 + 0.65 * (1 - _karten[h].nah) : 1,
                          child: Column(
                            children: [
                              Semantics(
                                container: true,
                                button: true,
                                selected: i == h,
                                label: '${k.name}: ${hinten ? k.hinten : k.vorn}',
                                excludeSemantics: true,
                                onTap: () => _tippe(i),
                                onIncrease: i == h ? () => _drehe(1) : null,
                                child: GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () => _tippe(i),
                                  onHorizontalDragStart: ende
                                      ? null
                                      : (_) {
                                          if (h != i) _nimm(i);
                                          setState(() => _zieht = true);
                                          lebe();
                                        },
                                  onHorizontalDragUpdate: (d) => setState(() => k.lage += d.delta.dx / (r.width * 0.85)),
                                  onHorizontalDragEnd: (d) {
                                    k.ziel = (k.lage + (d.primaryVelocity ?? 0) / 2600).roundToDouble();
                                    Klang.instanz.spiele('blatt', laut: 0.7);
                                    setState(() => _zieht = false);
                                    lebe();
                                  },
                                  onHorizontalDragCancel: () => setState(() => _zieht = false),
                                  child: Transform(
                                    alignment: Alignment.center,
                                    transform: Matrix4.identity()
                                      ..setEntry(3, 2, 0.0011)
                                      ..rotateZ(schief)
                                      ..rotateY(winkel),
                                    child: hinten ? Transform(alignment: Alignment.center, transform: Matrix4.rotationY(math.pi), child: _seite(k, r.width, true)) : _seite(k, r.width, false),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 7),
                              if (k.name.isNotEmpty)
                                DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: const Color(0xD9120D0A),
                                    borderRadius: BorderRadius.circular(6),
                                    border: _tastatur && h == null && _marke == i ? Border.all(color: const Color(0xFFF3EAD6), width: 1.6) : null,
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    child: FittedBox(fit: BoxFit.scaleDown, child: Text(k.name, maxLines: 1, style: MSchrift.von(context).leise.copyWith(fontSize: 13, color: const Color(0xFFF3EAD6)))),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
            ],
          );
        },
      ),
    );
  }
}

/// Karton mit Struktur, auf der Vorderseite ein kleiner Stern. Ein [zettel] ist liniert und hat keinen.
class _KartenMaler extends CustomPainter {
  const _KartenMaler(this.farbe, this.hinten, {this.zettel = false, this.gesicht = false});

  final Color farbe;
  final bool hinten, zettel, gesicht;

  @override
  void paint(Canvas c, Size g) {
    final r = RRect.fromRectAndRadius(Offset.zero & g, Radius.circular(g.width * 0.012));
    c
      ..drawRRect(r.shift(Offset(g.width * 0.008, g.width * 0.02)), Paint()..color = const Color(0x88050302)..maskFilter = MaskFilter.blur(BlurStyle.normal, g.width * 0.018))
      ..drawRRect(r, Paint()..shader = ui.Gradient.linear(Offset.zero, Offset(g.width, g.height), [ton(farbe, 0.14), ton(farbe, hinten ? -0.06 : -0.02)]))
      ..drawRRect(r.deflate(g.width * 0.03), Paint()..style = PaintingStyle.stroke..strokeWidth = g.width * 0.0035..color = const Color(0x5527486B));
    // Was auf der anderen Seite getippt ist, drückt sich ganz leicht durch.
    for (var z = 0; z < (zettel ? 0 : 3); z++) {
      final y = g.height * (0.74 + z * 0.055);
      for (var i = 0; i < 26 - z * 5; i++) {
        final x = g.width * (0.2 + i * 0.024 + z * 0.05);
        if ((i * 7 + z * 3) % 6 == 0) continue;
        c.drawCircle(Offset(x, y), g.width * 0.0028, Paint()..color = const Color(0x16102030));
      }
    }
    if (zettel) {
      for (var y = 0.2; y < 0.95; y += 0.125) {
        c.drawLine(Offset(g.width * 0.06, g.height * y), Offset(g.width * 0.94, g.height * y), Paint()..strokeWidth = g.width * 0.002..color = const Color(0x3327486B));
      }
    }
    if (hinten && gesicht) {
      final o = Offset(g.width * 0.84, g.height * 0.78), q = g.width * 0.055;
      final stift = Paint()..style = PaintingStyle.stroke..strokeCap = StrokeCap.round..strokeWidth = g.width * 0.005..color = const Color(0xCC26324A);
      c
        ..drawArc(Rect.fromCenter(center: o, width: q * 2, height: q * 1.9), 0.3, math.pi * 2 - 0.1, false, stift)
        ..drawArc(Rect.fromCenter(center: o + Offset(0, q * 0.1), width: q * 1.1, height: q), 0.25, math.pi - 0.5, false, stift)
        ..drawCircle(o + Offset(-q * 0.35, -q * 0.28), q * 0.07, stift)
        ..drawCircle(o + Offset(q * 0.35, -q * 0.28), q * 0.07, stift)
        // Der Einstich der Reißzwecke, mitten hindurch.
        ..drawCircle(o + Offset(0, -q * 0.02), q * 0.09, Paint()..color = const Color(0xAA050302));
    }
    if (hinten || zettel) return;
    final m = Offset(g.width / 2, g.height * 0.145), q = g.width * 0.026, stern = Path();
    for (var i = 0; i < 10; i++) {
      final o = m + Offset.fromDirection(-math.pi / 2 + i * math.pi / 5, i.isEven ? q : q * 0.42);
      i == 0 ? stern.moveTo(o.dx, o.dy) : stern.lineTo(o.dx, o.dy);
    }
    c.drawPath(stern..close(), Paint()..color = const Color(0xFFC79A3F));
  }

  @override
  bool shouldRepaint(_KartenMaler alt) => alt.farbe != farbe || alt.hinten != hinten || alt.zettel != zettel || alt.gesicht != gesicht;
}
