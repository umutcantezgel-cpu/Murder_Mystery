import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../stil/stil.dart' show MSchriftFamilie;
import '../ui/haptics.dart';
import 'bild/kanalufer.dart';
import 'bild/stift.dart' show rastere;
import 'handgriff.dart';
import 'rahmen.dart';
import 'zuruf_spiel.dart';
import 'zustand.dart';

/// Mit dem Sprachrohr über den Kanal rufen ([ZurufSpiel]): ein Wort nehmen, halten und Luft holen, in der Windpause loslassen.
class ZurufSzene extends StatefulWidget {
  const ZurufSzene({super.key, required this.szene, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<ZurufSzene> createState() => _ZurufState();
}

class _ZurufState extends HandgriffZustand<ZurufSzene> {
  late final spiel = ZurufSpiel(widget.szene);
  late final String _drueben = widget.szene.text('drueben');
  final _schrift = <String, TextPainter>{};
  ui.Image? _still;
  Size? _groesse;
  Offset _zeiger = Offset.zero, mund = Offset.zero, ohr = Offset.zero, pfahl = Offset.zero;
  double m = 1, ufer = 0, steg = 0, rohrHoch = 10, wimpelHoch = 20;
  var zettel = <Rect>[];
  bool _ende = false;

  @override
  void initState() {
    super.initState();
    Klang.instanz.musikWeichen(0.35, const Duration(milliseconds: 700));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final anfang = widget.szene.text('anfang');
      if (anfang.isNotEmpty) melde(anfang);
      lebe();
    });
  }

  @override
  void dispose() {
    Klang.instanz.musikWeichen(1, const Duration(milliseconds: 1500));
    _still?.dispose();
    for (final t in _schrift.values) {
      t.dispose();
    }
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
    m = (hoch ? math.min(b / 48, h / 104) : math.min(h / 60, b / 100)).clamp(0.5, 1.3);
    ufer = hoch ? frei.top + 19 * m : h * 0.42;
    // Am hochkant gehaltenen Handy liegen die Wörter untereinander, sonst nebeneinander.
    final n = spiel.rufe.map((r) => r.worte.length).reduce(math.max), zb = hoch ? math.min(frei.width * 0.86, 42 * m) : math.min(27 * m, frei.width * 0.3), zh = 6.4 * m, frist = hoch ? frei.bottom - 15 * m : frei.bottom + 0.5 * m;
    zettel = [
      for (var i = 0; i < n; i++)
        hoch
            ? Rect.fromLTWH(b / 2 - zb / 2, frist - (n - i) * (zh + 1.6 * m), zb, zh)
            : Rect.fromCenter(center: Offset(b / 2 + (i - (n - 1) / 2) * (zb + 2.4 * m), frist - zh / 2), width: zb, height: zh),
    ];
    mund = Offset(b / 2, zettel.first.top - 2.4 * m);
    rohrHoch = 14 * m;
    steg = mund.dy - rohrHoch * (hoch ? 0.42 : 0.3);
    ohr = Offset(b * (hoch ? 0.52 : 0.55), ufer - 1.1 * m);
    pfahl = Offset(b * (hoch ? 0.12 : 0.13), steg + 3 * m);
    wimpelHoch = hoch ? (steg - ufer) + 12 * m : steg - h * 0.26;
    _zeiger = mund - Offset(0, rohrHoch / 2);
    for (final t in _schrift.values) {
      t.dispose();
    }
    _schrift.clear();
    _still?.dispose();
    _still = rastere(pixel * d, (c) {
      c.scale(einheit * d);
      Kanalufer.still(c, flaeche, ufer, steg, m);
    });
  }

  /// Ein Wort oder Buchstabe, fertig gesetzt.
  TextPainter satz(String t, double gross, Color f, {String familie = MSchriftFamilie.titel, double? breit}) => _schrift.putIfAbsent('$t|$gross|${f.toARGB32()}|$familie|$breit', () {
    var g = gross;
    while (true) {
      final p = TextPainter(text: TextSpan(text: t, style: TextStyle(fontFamily: familie, fontSize: g, height: 1, color: f, letterSpacing: g * 0.03)), textDirection: TextDirection.ltr, maxLines: 1)..layout();
      if (breit == null || p.width <= breit || g < 0.8) return p;
      p.dispose();
      g *= 0.92;
    }
  });

  int? _zettelBei(Offset p) {
    for (final (i, r) in zettel.indexed) {
      if (i < spiel.ruf.worte.length && r.inflate(0.8 * m).contains(p)) return i;
    }
    return null;
  }

  void _atme() {
    if (spiel.waehlbar && spiel.wahl == null) {
      melde(L.of(context).handgriff_zuruf_waehle);
      return;
    }
    spiel.atme();
  }

  @override
  void druecke(Offset p) {
    _zeiger = p;
    if (spiel.phase == Zurufphase.echo) {
      spiel.weiter();
    } else if (_zettelBei(p) case final i?) {
      if (i != spiel.wahl && !spiel.vergeblich.contains(i)) Klang.instanz.spiele('zettel', laut: 0.5);
      spiel.waehle(i);
      if (spiel.wahl == i) _atme();
    } else {
      _atme();
    }
    lebe();
  }

  @override
  void bewege(Offset p) => _zeiger = p;

  @override
  void lasse(Offset p, {required bool kurz}) {
    final vorher = spiel.phase == Zurufphase.luft;
    spiel.rufeHinueber();
    if (vorher && spiel.phase == Zurufphase.waehlen && spiel.stand == 0 && spiel.fehler == 0) melde(L.of(context).handgriff_zuruf_halten);
  }

  @override
  void verwerfe() => spiel.lassNach();

  /// Mit Tasten: links und rechts (oder hoch und runter) nehmen ein Wort, die Leertaste ist die Lunge.
  @override
  bool verarbeiteTaste(KeyEvent e) {
    final k = e.logicalKey;
    if (handgriffPfeile.contains(k)) {
      if (e is KeyDownEvent && spiel.waehlbar) {
        finger = false;
        final n = spiel.ruf.worte.length, vor = k == LogicalKeyboardKey.arrowRight || k == LogicalKeyboardKey.arrowDown;
        var i = spiel.wahl ?? (vor ? -1 : n);
        for (var x = 0; x < n; x++) {
          i = (i + (vor ? 1 : -1)) % n;
          if (!spiel.vergeblich.contains(i)) break;
        }
        Klang.instanz.spiele('zettel', laut: 0.4);
        spiel.waehle(i);
        lebe();
      }
      return true;
    }
    if (handgriffDruck.contains(k)) {
      if (e is KeyDownEvent) {
        finger = false;
        spiel.phase == Zurufphase.echo ? spiel.weiter() : _atme();
        lebe();
      } else if (e is KeyUpEvent) {
        spiel.rufeHinueber();
      }
      return true;
    }
    return super.verarbeiteTaste(e);
  }

  @override
  bool schritt(double dt) {
    final l = L.of(context), klang = Klang.instanz, fertig = spiel.fertig;
    for (final (was, i) in spiel.schritt(dt)) {
      switch (was) {
        case Zurufereignis.boe:
          klang.spiele('butler_boe', laut: 0.5, spuerbar: false);
        case Zurufereignis.still:
          break;
        case Zurufereignis.luft:
          klang.spiele('hand_zisch', laut: 0.3, tonhoehe: 0.7, spuerbar: false);
        case Zurufereignis.voll:
          Haptics.medium();
        case Zurufereignis.ausgeatmet:
          melde(l.handgriff_zuruf_luft);
        case Zurufereignis.ruf:
          klang.spiele('szene_brueckenruf', laut: spiel.leise ? 0.2 : 0.6);
          Haptics.heavy();
          setState(() => meldung = null);
        case Zurufereignis.platsch:
          klang.spiele('hand_platsch', laut: 0.35, tonhoehe: 1.1 + 0.08 * (i % 4), spuerbar: false);
        case Zurufereignis.verweht:
          melde(widget.szene.text('verweht'), wer: _drueben);
        case Zurufereignis.leise:
          melde(l.handgriff_zuruf_leise);
        case Zurufereignis.falsch:
          klang.spiele('szene_brueckenruf', laut: 0.16, tonhoehe: 0.8, spuerbar: false);
          melde(spiel.ruf.worte[i].echo, wer: _drueben);
        case Zurufereignis.verstanden:
          klang.spiele('szene_brueckenruf', laut: 0.2, tonhoehe: 0.8, spuerbar: false);
          zeigeEffekt(ohr - Offset(0, 9 * m), funkeln: true);
          melde(spiel.ruf.antwort, wer: _drueben);
          Haptics.medium();
        case Zurufereignis.weiter:
          klang.spiele('karte', laut: 0.6);
          setState(() {});
        case Zurufereignis.geschafft:
          Haptics.heavy();
          setState(() {});
      }
    }
    if (spiel.fertig && !fertig) setState(() {});
    return true;
  }

  void _tipp() {
    spiel.tipp();
    melde(spiel.tipps.isEven ? L.of(context).handgriff_zuruf_trocken : L.of(context).handgriff_zuruf_still);
    lebe();
  }

  void _fertig() => widget.szene.text('ende').isEmpty ? widget.onFertig(spiel.ergebnis) : setState(() => _ende = true);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), g = MediaQuery.sizeOf(context), n = spiel.rufe.length;
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: spiel.ruf.frage,
      stand: '${math.min(spiel.stand + 1, n)}/$n',
      onZurueck: widget.onZurueck,
      onTipp: spiel.geschafft ? null : _tipp,
      onTaste: verarbeiteTaste,
      meldung: meldung,
      meldungUnten: g.height > g.width * 0.9 ? null : 0.8,
      fertig: spiel.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('zuruf-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(spiel.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('zuruf-flaeche'), cursor: SystemMouseCursors.click, maler: () => _Maler(this)),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z) : super(repaint: Listenable.merge([z.spiel, z.zeit]));

  final _ZurufState z;

  @override
  void paint(Canvas c, Size size) {
    final s = z.spiel, m = z.m, t = z.zeit.value, b = z._still!, wind = s.wind, echo = s.phase == Zurufphase.echo && !s.leise;
    c
      ..drawImageRect(b, Rect.fromLTWH(0, 0, b.width.toDouble(), b.height.toDouble()), Offset.zero & size, Paint()..filterQuality = FilterQuality.medium)
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit);
    c
      ..save()
      ..clipRect(Rect.fromLTRB(0, z.ufer + m, z.flaeche.width, z.steg - 0.4 * m));
    Kanalufer.wasser(c, z.flaeche, z.ufer, z.steg, m, t, wind);
    c.restore();
    Kanalufer.leute(c, z.ohr, m * (z.hoch ? 1.05 : 1.15), t, ruft: echo ? (1 - ((s.seit - 3.4) / 0.4).clamp(0.0, 1.0)) * (s.seit / 0.2).clamp(0.0, 1.0) : 0, lauscht: s.phase == Zurufphase.flug || (s.phase == Zurufphase.echo && s.leise) ? 1 : 0);
    Kanalufer.wind(c, z.flaeche, z.pfahl, z.wimpelHoch, m, t, wind);
    final wort = s.wort;
    Kanalufer.rohr(c, z.mund, z.rohrHoch, m, luft: s.phase == Zurufphase.luft ? s.luft : 0, ruft: s.phase == Zurufphase.flug ? (s.seit / 0.5).clamp(0.0, 1.0) : 0, bereit: wort != null, t: t);
    if (wort != null && s.phase == Zurufphase.flug) _buchstaben(c, wort);
    if (wort != null && s.phase == Zurufphase.waehlen || wort != null && s.phase == Zurufphase.luft) _amRohr(c, wort);
    _worte(c);
    maleEffekte(c, z.effekte, t);
    c.restore();
  }

  /// Das gewählte Wort sitzt schon auf dem Trichter. Je mehr Luft, desto größer.
  void _amRohr(Canvas c, Rufwort w) {
    final m = z.m, s = z.spiel, voll = s.phase == Zurufphase.luft ? s.luft : 0.0, p = z.satz(w.text, 2.6 * m, const Color(0xFFFFE9B8), breit: z.rohrHoch * 1.5), o = z.mund - Offset(0, z.rohrHoch + (2.4 + voll) * m);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(1 + 0.25 * voll);
    p.paint(c, Offset(-p.width / 2, -p.height / 2));
    c.restore();
    if (s.phase == Zurufphase.luft) {
      // Wie voll die Lunge ist, und ab wo es reicht.
      final r = Rect.fromCenter(center: z.mund, width: 6.4 * m, height: 3.4 * m), reicht = s.luft >= ZurufSpiel.genugLuft, f = reicht ? (s.stuermt ? const Color(0xFFFFC35C) : const Color(0xFF9BE58A)) : const Color(0xFFE8DCC4);
      c
        ..drawOval(r, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.4 * m..color = const Color(0x55000000))
        ..drawArc(r, -math.pi / 2, s.luft * 2 * math.pi, false, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.7 * m..strokeCap = StrokeCap.round..color = f);
    }
  }

  void _buchstaben(Canvas c, Rufwort w) {
    final m = z.m, s = z.spiel, von = z.mund - Offset(0, z.rohrHoch + 1.5 * m), nach = z.ohr - Offset(0, 8 * m), n = w.text.length;
    for (var i = 0; i < n; i++) {
      if (w.text[i] == ' ') continue;
      final f = s.flug(i), ab = s.faelltBei(i);
      if (f <= 0) continue;
      Offset bahn(double f) => Offset.lerp(von, nach, f)! + Offset((i - (n - 1) / 2) * 2.6 * m * (1 - 0.72 * f), -math.sin(f * math.pi) * (z.hoch ? 5 : 7) * m + math.sin(f * 9 + i) * 0.4 * m);
      var o = bahn(f), gross = ui.lerpDouble(5.2, 1.7, f)! * m, alpha = 1.0, dreh = math.sin(f * 7 + i) * 0.12;
      if (s.verweht) {
        // Der Wind nimmt sie alle mit.
        final k = Curves.easeIn.transform(((f - 0.2) / 0.8).clamp(0.0, 1.0));
        o += Offset(k * z.flaeche.width * 0.8, -k * (6 + i % 3 * 4) * m);
        dreh += k * (4 + i);
        alpha = 1 - k;
      } else if (ab != null && f > ab) {
        final k = (f - ab) / 0.12, von = bahn(ab), unten = Offset(von.dx, ui.lerpDouble(z.steg, z.ufer, 0.25 + 0.6 * ab)!);
        gross = ui.lerpDouble(5.2, 1.7, ab)! * m;
        if (k >= 1) {
          Kanalufer.platsch(c, unten, m * (1.3 - ab * 0.6), (k - 1) / 3.2);
          continue;
        }
        o = Offset.lerp(von, unten, k * k)!;
        dreh += k * 1.4;
      }
      final p = z.satz(w.text[i], 5.2 * m, ab != null && f > ab ? const Color(0xFFA9C7DA) : const Color(0xFFFFE3A0));
      if (alpha <= 0) continue;
      c
        ..save()
        ..translate(o.dx, o.dy)
        ..rotate(dreh)
        ..scale(gross / (5.2 * m));
      if (alpha < 1) c.saveLayer(Rect.fromCenter(center: Offset.zero, width: p.width * 2, height: p.height * 2), Paint()..color = Color.fromRGBO(0, 0, 0, alpha));
      c.drawCircle(Offset.zero, p.height * 0.6, Paint()..color = const Color(0x33FFC25E)..maskFilter = MaskFilter.blur(BlurStyle.normal, 1.6 * m));
      p.paint(c, Offset(-p.width / 2, -p.height / 2));
      if (alpha < 1) c.restore();
      c.restore();
    }
  }

  void _worte(Canvas c) {
    final s = z.spiel, m = z.m;
    if (s.geschafft) return;
    for (final (i, w) in s.ruf.worte.indexed) {
      final r = z.zettel[i], aus = s.vergeblich.contains(i), gewaehlt = s.wahl == i;
      Kanalufer.zettel(c, gewaehlt ? r.shift(Offset(0, -0.6 * m)) : r, m, gewaehlt: gewaehlt, aus: aus, saat: i + s.stand * 3);
      final p = z.satz(w.text, 3 * m, aus ? const Color(0x883A2E22) : const Color(0xFF2E2014), breit: r.width - 3 * m), o = r.center + Offset(-p.width / 2, -p.height / 2 - (gewaehlt ? 0.6 * m : 0));
      p.paint(c, o);
      if (aus) c.drawLine(Offset(r.center.dx - p.width / 2 - m, r.center.dy + 0.3 * m), Offset(r.center.dx + p.width / 2 + m, r.center.dy - 0.4 * m), Paint()..strokeWidth = 0.4 * m..strokeCap = StrokeCap.round..color = const Color(0xCC8A2E22));
    }
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
