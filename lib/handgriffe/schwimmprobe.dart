import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/schwimmzuber.dart';
import 'bild/stift.dart' show rastere;
import 'handgriff.dart';
import 'rahmen.dart';
import 'schwimmprobe_spiel.dart';
import 'zustand.dart';

/// Korken in eine Weste stecken und die Puppe ins Wasser kurbeln ([SchwimmprobeSpiel]), bis sie aufrecht schwimmt.
class SchwimmprobeSzene extends StatefulWidget {
  const SchwimmprobeSzene({super.key, required this.szene, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<SchwimmprobeSzene> createState() => _SchwimmprobeState();
}

class _SchwimmprobeState extends HandgriffZustand<SchwimmprobeSzene> {
  late final spiel = SchwimmprobeSpiel(widget.szene);
  late final String _wer = widget.szene.text('wer');
  ui.Image? _still;
  Size? _groesse;
  Offset _zeiger = Offset.zero, korb = Offset.zero, kurbel = Offset.zero;
  Rect zuber = Rect.zero;
  double k = 1, wasser = 0, haengt = 0, nah = 1.2, _platsch = -9, _dreh = 0;

  /// Der Korken in der Hand, und aus welcher Tasche er kommt (minus eins: aus dem Korb).
  int? hand;
  bool _ende = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final anfang = widget.szene.text('anfang');
      melde(anfang.isNotEmpty ? anfang : spiel.puppe.text, wer: anfang.isEmpty ? _wer : null);
      lebe();
    });
  }

  @override
  void dispose() {
    _still?.dispose();
    spiel.dispose();
    super.dispose();
  }

  @override
  Offset get zeiger => _zeiger;

  bool get hoch => flaeche.height > flaeche.width * 0.9;

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel) return;
    _groesse = pixel;
    final d = math.min(dichte, 2.0), b = flaeche.width, h = flaeche.height;
    if (hoch) {
      k = math.min(b / 46, (frei.bottom - frei.top) / 90);
      final unten = frei.bottom - 16 * k;
      zuber = Rect.fromLTRB(b / 2 - 21 * k, unten - 38 * k, b / 2 + 21 * k, unten);
      korb = Offset(b / 2 - 12 * k, unten + 4.6 * k);
      kurbel = Offset(b / 2 + 13 * k, unten + 5.6 * k);
      nah = 1.22;
    } else {
      k = math.min((h - frei.top) / 71, b / 92);
      final unten = h - 3.4 * k;
      zuber = Rect.fromLTRB(b / 2 - 22 * k, unten - 38 * k, b / 2 + 22 * k, unten);
      korb = Offset(b / 2 - 34 * k, unten - 9.4 * k);
      kurbel = Offset(b / 2 + 34 * k, unten - 12.6 * k);
      nah = 1.12;
    }
    wasser = zuber.top + 4.6 * k;
    haengt = wasser - (hoch ? 17.4 : 15.4) * k;
    _zeiger = Offset(b / 2, haengt);
    _still?.dispose();
    _still = rastere(pixel * d, (c) {
      c.scale(einheit * d);
      Schwimmzuber.still(c, flaeche, zuber, wasser, k, korb, kurbel);
    });
  }

  /// Wo die Puppe gerade ist: Drehpunkt, Neigung, Größe und welcher Punkt der Puppe auf dem Drehpunkt liegt.
  ({Offset o, double w, double gross, Offset mitte}) get lage {
    final t = zeit.value, oben = Offset(flaeche.width / 2, haengt), schwingt = 0.035 * math.sin(t * 1.3);
    final koerper = spiel.koerper;
    if (koerper == null) {
      if (spiel.phase != Schwimmphase.senkt) return (o: oben, w: schwingt, gross: nah, mitte: Offset.zero);
      final f = Curves.easeIn.transform((spiel.seit / SchwimmprobeSpiel.senkzeit).clamp(0.0, 1.0));
      return (o: Offset.lerp(oben, Offset(oben.dx, wasser - 13 * k), f)!, w: schwingt * (1 - f) + 0.07 * f, gross: ui.lerpDouble(nah, 1, f)!, mitte: Offset.zero);
    }
    final mitte = Offset(koerper.mx, koerper.my), im = Offset(oben.dx, wasser + koerper.y * k);
    if (spiel.phase != Schwimmphase.hebt) return (o: im, w: koerper.w, gross: 1, mitte: mitte);
    final f = Curves.easeInOut.transform((spiel.seit / SchwimmprobeSpiel.hebezeit).clamp(0.0, 1.0)), w = math.atan2(math.sin(koerper.w), math.cos(koerper.w));
    return (o: Offset.lerp(im, oben, f)!, w: w * (1 - f) + schwingt * f, gross: ui.lerpDouble(1, nah, f)!, mitte: mitte * (1 - f));
  }

  Offset ort(Offset p) {
    final l = lage, q = (p - l.mitte) * l.gross * k, c = math.cos(l.w), s = math.sin(l.w);
    return l.o + Offset(q.dx * c - q.dy * s, q.dx * s + q.dy * c);
  }

  Offset tasche(int i) => ort(Offset(Schwimmkoerper.taschen[i].$1 * 0.94, Schwimmkoerper.taschen[i].$2 + 0.4));

  int? _tascheBei(Offset p) {
    if (spiel.phase != Schwimmphase.packen && spiel.phase != Schwimmphase.hebt) return null;
    int? best;
    var weit = 3.1 * nah * k;
    for (var i = 0; i < 6; i++) {
      final d = (tasche(i) - p).distance;
      if (d < weit) (best, weit) = (i, d);
    }
    return best;
  }

  bool _korbBei(Offset p) => Rect.fromCenter(center: korb + Offset(0, 2.6 * k), width: 18 * k, height: 15 * k).contains(p);
  bool _kurbelBei(Offset p) => (p - kurbel).distance < 7 * k;

  @override
  Object? dingBei(Offset p) => _tascheBei(p) ?? (_kurbelBei(p) ? 'kurbel' : (_korbBei(p) && spiel.uebrig > 0 ? 'korb' : null));

  @override
  void druecke(Offset p) {
    _zeiger = p;
    if (spiel.geschafft) return;
    if (_kurbelBei(p) || (spiel.phase == Schwimmphase.ergebnis && zuber.contains(p))) {
      if (spiel.phase == Schwimmphase.packen || spiel.phase == Schwimmphase.ergebnis) {
        Klang.instanz.spiele('hand_rad', laut: 0.6);
        Haptics.light();
        setState(() => meldung = null);
        spiel.kurbele();
      }
    } else if (_tascheBei(p) case final i?) {
      if (spiel.korken.contains(i)) hand = i;
    } else if (_korbBei(p) && spiel.uebrig > 0) {
      hand = -1;
      Klang.instanz.spiele('ding_korken', laut: 0.3, tonhoehe: 1.2, spuerbar: false);
    }
    lebe();
  }

  @override
  void bewege(Offset p) {
    _zeiger = p;
    if (hand != null) lebe();
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    final i = _tascheBei(p), h = hand;
    hand = null;
    if (spiel.geschafft) return;
    if (h == null) {
      if (i != null) spiel.stecke(i);
    } else if (kurz) {
      // Angetippt: Aus der Tasche kommt er heraus, aus dem Korb wandert er in die erste freie Tasche.
      final frei = h >= 0 ? h : [for (var i = 0; i < 6; i++) if (!spiel.korken.contains(i)) i].firstOrNull;
      if (frei != null) spiel.stecke(frei);
    } else if (h >= 0) {
      i == null ? spiel.stecke(h) : spiel.trage(h, i);
    } else if (i != null && !spiel.korken.contains(i)) {
      spiel.stecke(i);
    }
    lebe();
  }

  @override
  void verwerfe() => hand = null;

  @override
  bool schritt(double dt) {
    final klang = Klang.instanz, fertig = spiel.fertig;
    if (spiel.phase == Schwimmphase.senkt) _dreh += dt * 7;
    if (spiel.phase == Schwimmphase.hebt) _dreh -= dt * 7;
    for (final was in spiel.schritt(dt)) {
      switch (was) {
        case Schwimmding.korken:
          klang.spiele('ding_korken', laut: 0.5);
        case Schwimmding.heraus:
          klang.spiele('ding_korken', laut: 0.4, tonhoehe: 0.8);
        case Schwimmding.leer:
          melde(L.of(context).handgriff_schwimmprobe_leer);
        case Schwimmding.platsch:
          _platsch = zeit.value;
          klang.spiele('hand_platsch', laut: 0.7);
          Haptics.medium();
        case Schwimmding.blase:
          break;
        case Schwimmding.gut:
          klang.spiele('erfolg', laut: 0.5);
          zeigeEffekt(ort(const Offset(0, -10)), funkeln: true);
          melde(spiel.puppe.gut, wer: _wer);
        case Schwimmding.schlecht:
          klang.spiele('pech', laut: 0.25);
          melde(widget.szene.text(spiel.lage!.name), wer: _wer);
        case Schwimmding.oben:
          klang.spiele('riegel', laut: 0.4);
        case Schwimmding.naechster:
          melde(spiel.puppe.text, wer: _wer);
          setState(() {});
        case Schwimmding.geschafft:
          Haptics.heavy();
          setState(() {});
      }
    }
    if (spiel.fertig && !fertig) setState(() {});
    return true;
  }

  void _tipp() {
    spiel.tipp();
    melde(L.of(context).handgriff_schwimmprobe_tipp);
    lebe();
  }

  void _fertig() => widget.szene.text('ende').isEmpty ? widget.onFertig(spiel.ergebnis) : setState(() => _ende = true);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), g = MediaQuery.sizeOf(context), n = spiel.schwimmer.length;
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: widget.szene.text('auftrag'),
      stand: '${math.min(spiel.stand + 1, n)}/$n',
      onZurueck: widget.onZurueck,
      onTipp: spiel.geschafft ? null : _tipp,
      onTaste: verarbeiteTaste,
      meldung: meldung,
      meldungUnten: g.height > g.width * 0.9 ? 0.78 : 0.82,
      fertig: spiel.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('schwimmprobe-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(spiel.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('schwimmprobe-flaeche'), cursor: SystemMouseCursors.click, maler: () => _Maler(this)),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z) : super(repaint: Listenable.merge([z.spiel, z.zeit]));

  final _SchwimmprobeState z;

  @override
  void paint(Canvas c, Size size) {
    final s = z.spiel, k = z.k, t = z.zeit.value, b = z._still!, l = z.lage, mitte = z.flaeche.width / 2, platsch = t - z._platsch;
    c
      ..drawImageRect(b, Rect.fromLTWH(0, 0, b.width.toDouble(), b.height.toDouble()), Offset.zero & size, Paint()..filterQuality = FilterQuality.medium)
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit);
    Schwimmzuber.wasserHinten(c, z.zuber, z.wasser, k);
    // Das Seil: von oben an den Kopf der Puppe, im Wasser hängt es durch.
    final ring = z.ort(const Offset(0, -14.6)), schlaff = s.koerper != null && s.phase != Schwimmphase.hebt ? 1.0 : 0.0, seil = Path()..moveTo(mitte, -1)..cubicTo(mitte, ring.dy * 0.5, mitte + 7 * k * schlaff, ring.dy - 6 * k * schlaff, ring.dx, ring.dy);
    c
      ..drawPath(seil, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.8 * k..color = const Color(0xFF6B4E2C))
      ..drawPath(seil, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.4 * k..color = const Color(0xFFC9A468));
    final laune = switch (s.phase) {
      Schwimmphase.ergebnis || Schwimmphase.hebt => s.lage == Schwimmlage.gut ? 1.0 : (s.lage == null ? 0.0 : -1.0),
      Schwimmphase.schwimmt => s.seit < 0.9 ? -1.0 : -0.1,
      Schwimmphase.senkt => -0.5,
      Schwimmphase.packen => s.geschafft ? 1.0 : 0.15,
    };
    c
      ..save()
      ..translate(l.o.dx, l.o.dy)
      ..rotate(l.w)
      ..scale(l.gross * k)
      ..translate(-l.mitte.dx, -l.mitte.dy);
    Schwimmzuber.puppe(c, s.puppe, z.hand == null || z.hand! < 0 || !z.gezogen ? s.korken : ({...s.korken}..remove(z.hand)), laune: laune, glimmt: s.phase == Schwimmphase.packen ? s.glimmt : null, t: t);
    c.restore();
    if (s.lage == Schwimmlage.sinkt && s.phase == Schwimmphase.ergebnis) Schwimmzuber.blasen(c, z.ort(const Offset(0, -9)), k, t);
    Schwimmzuber.wasserVorn(c, z.zuber, z.wasser, k, t, (1 - platsch / 2.6).clamp(0.0, 1.0));
    Schwimmzuber.spritzer(c, Offset(mitte, z.wasser), k, platsch / 0.9);
    Schwimmzuber.korb(c, z.korb, s.geschafft ? 0 : s.uebrig - (z.hand == -1 ? 1 : 0), k);
    Schwimmzuber.kurbel(c, z.kurbel, k, z._dreh, bereit: !s.geschafft && (s.phase == Schwimmphase.packen && s.korken.isNotEmpty || s.phase == Schwimmphase.ergebnis && s.lage != Schwimmlage.gut), t: t);
    if (z.hand case final h? when h < 0 || z.gezogen) Schwimmzuber.korkscheibe(c, z._zeiger - Offset(0, z.finger ? 4 * k : 0), 2.3 * k, saat: h + 11);
    maleEffekte(c, z.effekte, t);
    if (z.zeigerSichtbar) maleZeiger(c, z._zeiger, an: z.dingBei(z._zeiger) != null);
    c.restore();
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
