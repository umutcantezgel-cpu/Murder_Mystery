import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../ermittlung/bausteine.dart' show Sprecher;
import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../stil/stil.dart' show MSchriftFamilie;
import '../ui/haptics.dart';
import '../ui/widgets/portrait.dart';
import 'bild/kanalufer.dart';
import 'bild/statuensaal.dart';
import 'bild/stift.dart' show rastere;
import 'handgriff.dart';
import 'rahmen.dart';
import 'statuen_spiel.dart';
import 'tanz_spiel.dart' show TanzSpiel;
import 'zustand.dart';

/// Wer kann nicht stillstehen ([StatuenSpiel])? Eine Laterne, ein dunkler Saal, lauter gleiche Masken: danebenleuchten, hinsehen, Karten verteilen.
class Statuen extends StatefulWidget {
  const Statuen({super.key, required this.szene, this.leute, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final Sprecher? Function(String id)? leute;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Statuen> createState() => _StatuenState();
}

class _StatuenState extends HandgriffZustand<Statuen> {
  late final spiel = StatuenSpiel(widget.szene);
  final _schrift = <String, TextPainter>{}, _koepfe = <int, ({ui.Image bild, double q, double oben})>{};
  ui.Image? _raum;
  Size? _groesse;
  Offset licht = Offset.zero, _zeiger = Offset.zero;
  double m = 1, g = 1, abstand = 12, _dichte = 1;
  var fuesse = <Offset>[], karten = <Rect>[];

  /// Diese Karte hängt gerade am Finger, und dort liegt er.
  int? zieht;

  /// Mit Tasten: die Karte, auf die der Pfeil zeigt.
  int tastenkarte = 0;
  bool _ende = false, _gemerkt = false;

  @override
  void initState() {
    super.initState();
    Klang.instanz.musikWeichen(0.05, const Duration(milliseconds: 700));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final anfang = widget.szene.text('anfang');
      if (anfang.isNotEmpty) melde(anfang, wer: widget.szene.text('wer'));
      lebe();
    });
  }

  @override
  void dispose() {
    Klang.instanz.musikWeichen(1, const Duration(milliseconds: 1500));
    _raum?.dispose();
    for (final k in _koepfe.values) {
      k.bild.dispose();
    }
    for (final t in _schrift.values) {
      t.dispose();
    }
    spiel.dispose();
    super.dispose();
  }

  @override
  Offset get zeiger => _zeiger;

  bool get hoch => flaeche.height > flaeche.width * 0.9;

  /// Der Kegel der Laterne: so breit wie eine Gestalt, so hoch auch.
  double get rx => abstand * 0.72;
  double get ry => Statuensaal.hoehe * g * 0.62;

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel) return;
    _groesse = pixel;
    // Auf einem quer gehaltenen Handy ist wenig Höhe: Dort rückt alles bis an die Zeilen heran.
    final flach = pixel.height < 520 && pixel.width > pixel.height, oben = flach ? math.min(frei.top, 58 / einheit) : frei.top;
    final d = _dichte = math.min(dichte, 2.0), b = flaeche.width, h = flaeche.height, n = spiel.statuen.length, k = spiel.karten.length;
    m = (hoch ? math.min(b / 48, h / 104) : math.min(h / 58, b / 100)).clamp(0.5, 1.4);
    // Die Karten: am hochkant gehaltenen Handy zwei nebeneinander, sonst alle in einer Reihe.
    final spalten = hoch ? 2 : k, zeilen = (k / spalten).ceil(), kb = math.min((frei.width - (spalten - 1) * 2 * m) / spalten, hoch ? 30 * m : 26 * m), kh = (flach ? 6.6 : 7.6) * m, unten = hoch ? frei.bottom - 15 * m : (flach ? h - 66 / einheit : frei.bottom + 1 * m);
    karten = [
      for (var i = 0; i < k; i++)
        Rect.fromCenter(
          center: Offset(b / 2 + (i % spalten - ((i ~/ spalten == zeilen - 1 ? k - (zeilen - 1) * spalten : spalten) - 1) / 2) * (kb + 2 * m), unten - (zeilen - 1 - i ~/ spalten) * (kh + 1.6 * m) - kh / 2),
          width: kb,
          height: kh,
        ),
    ];
    final platz = karten.first.top - (flach ? 0.6 : 3) * m;
    double boden;
    double? stufe;
    if (hoch) {
      final hinten = n ~/ 2, vorn = n - hinten, y1 = oben + (platz - oben) * 0.47, y2 = platz - 3 * m;
      abstand = math.min(frei.width / vorn, 13.5 * m);
      g = math.min(abstand / 13.4, (y2 - y1) / 31);
      stufe = y1 + 3.4 * g;
      boden = y1 - 4 * g;
      fuesse = [
        for (var i = 0; i < hinten; i++) Offset(b / 2 + (i - (hinten - 1) / 2) * abstand, y1),
        for (var i = 0; i < vorn; i++) Offset(b / 2 + (i - (vorn - 1) / 2) * abstand, y2),
      ];
    } else {
      abstand = math.min((frei.width - 2 * m) / n, 15 * m);
      g = math.min(abstand / 13.2, (platz - oben) / 32);
      boden = platz - 9 * g;
      // Sie stehen in einem flachen Bogen.
      fuesse = [for (var i = 0; i < n; i++) Offset(b / 2 + (i - (n - 1) / 2) * abstand, platz - 4.4 * g + 2.4 * g * math.pow((i - (n - 1) / 2) / ((n - 1) / 2), 2))];
    }
    licht = _zeiger = Offset(b / 2, fuesse.last.dy - 14 * g);
    for (final t in _schrift.values) {
      t.dispose();
    }
    _schrift.clear();
    for (final x in _koepfe.values) {
      x.bild.dispose();
    }
    _koepfe.clear();
    _raum?.dispose();
    _raum = rastere(pixel * d, (c) {
      c.scale(einheit * d);
      Statuensaal.raum(c, flaeche, boden, m, stufe: stufe);
    });
  }

  /// Der echte Kopf unter der Maske, gezeichnet, sobald ihn jemand zeigt.
  ({ui.Image bild, double q, double oben}) kopf(int i) => _koepfe.putIfAbsent(i, () {
    final s = spiel.statuen[i], look = widget.leute?.call(s.id)?.look ?? LookDef(hair: '#${s.haar}', skin: '#${s.haut}', gender: i.isEven ? 'w' : 'm');
    final px = math.min(420.0, 26 * g * einheit * _dichte), p = PortraitPainter(look: look, background: false, fein: true, stimmung: PortraitStimmung.freundlich), a = p.masse(px);
    return (bild: rastere(Size(px, px), (c) => p.maleTeil(c, Size(px, px), kopf: true)), q: 0.2 / a.mass, oben: a.hoch + (a.kinn - 50) * a.mass);
  });

  TextPainter satz(String t, double gross, Color f, {String familie = MSchriftFamilie.titel, double? breit}) => _schrift.putIfAbsent('$t|$gross|${f.toARGB32()}|$familie|$breit', () {
    var g = gross;
    while (true) {
      final p = TextPainter(text: TextSpan(text: t, style: TextStyle(fontFamily: familie, fontSize: g, height: 1, color: f)), textDirection: TextDirection.ltr, maxLines: 1)..layout();
      if (breit == null || p.width <= breit || g < 0.8) return p;
      p.dispose();
      g *= 0.94;
    }
  });

  double _weit(int i) {
    final o = fuesse[i] - Offset(0, 14 * g) - licht;
    return Offset(o.dx / rx, o.dy / ry).distance;
  }

  int? figurBei(Offset p) {
    for (final (i, f) in fuesse.indexed) {
      if (Rect.fromLTRB(f.dx - abstand / 2, f.dy - 30 * g, f.dx + abstand / 2, f.dy + 4 * g).contains(p)) return i;
    }
    return null;
  }

  int? karteBei(Offset p) {
    for (final (k, r) in karten.indexed) {
      if (r.inflate(0.8 * m).contains(p)) return k;
    }
    return null;
  }

  @override
  void druecke(Offset p) {
    final k = karteBei(p);
    zieht = k != null && !spiel.erkannt.contains(spiel.karten[k]) ? k : null;
    _fuehre(p);
    lebe();
  }

  @override
  void bewege(Offset p) => _fuehre(p);

  void _fuehre(Offset p) {
    _zeiger = p;
    // Über den Karten bleibt die Laterne, wo sie war.
    if (zieht == null && p.dy < karten.first.top - 1.5 * m) licht = p;
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    final k = zieht, i = figurBei(p);
    zieht = null;
    if (k != null) {
      if (i != null) {
        spiel
          ..figur = null
          ..karte = k
          ..waehleFigur(i);
      } else if (kurz) {
        Klang.instanz.spiele('zettel', laut: 0.5);
        spiel.waehleKarte(k);
      }
    } else if (kurz && i != null) {
      _nimm(i);
    }
    lebe();
  }

  void _nimm(int i) {
    Klang.instanz.spiele('stift', laut: 0.5);
    spiel.waehleFigur(i);
    if (spiel.figur != null && !_gemerkt) {
      _gemerkt = true;
      melde(L.of(context).handgriff_statuen_wer);
    }
  }

  @override
  void verwerfe() => zieht = null;

  /// Mit Tasten: Die Pfeile führen die Laterne, bis jemand gewählt ist. Dann nehmen sie eine Karte, hoch lässt wieder los.
  @override
  bool verarbeiteTaste(KeyEvent e) {
    if (spiel.figur == null) return super.verarbeiteTaste(e);
    final k = e.logicalKey;
    if (handgriffPfeile.contains(k)) {
      if (e is KeyDownEvent) {
        finger = false;
        if (k == LogicalKeyboardKey.arrowUp) {
          spiel.waehleFigur(spiel.figur!);
        } else {
          _naechsteKarte(k == LogicalKeyboardKey.arrowLeft ? -1 : 1);
          Klang.instanz.spiele('zettel', laut: 0.4);
        }
        ruheTasten();
        lebe();
      }
      return true;
    }
    if (handgriffDruck.contains(k)) {
      if (e is KeyDownEvent) {
        if (spiel.erkannt.contains(spiel.karten[tastenkarte])) _naechsteKarte(1);
        spiel.waehleKarte(tastenkarte);
        lebe();
      }
      return true;
    }
    return super.verarbeiteTaste(e);
  }

  void _naechsteKarte(int weiter) {
    for (var x = 0; x < spiel.karten.length; x++) {
      tastenkarte = (tastenkarte + weiter) % spiel.karten.length;
      if (!spiel.erkannt.contains(spiel.karten[tastenkarte])) return;
    }
  }

  double _lage(int i) => ((fuesse[i].dx / flaeche.width) * 2 - 1) * 0.8;

  static const _laute = {
    Regung.wippt: ('stock', 0.3, 1.5),
    Regung.niest: ('szene_niesen', 0.4, 1.0),
    Regung.kichert: ('eigen_kicher', 0.4, 1.0),
    Regung.knistert: ('folie', 0.4, 1.0),
    Regung.kratzt: ('hand_kratzen', 0.35, 1.2),
    Regung.nickt: ('eigen_seufzt', 0.35, 0.8),
    Regung.schwankt: ('diele', 0.35, 0.9),
    Regung.schielt: ('regung_seide', 0.35, 1.0),
  };

  @override
  bool schritt(double dt) {
    final klang = Klang.instanz, fertig = spiel.fertig;
    for (final (was, i) in spiel.schritt(dt, _weit)) {
      switch (was) {
        case Statuenereignis.schlag:
          if (spiel.geschafft) break;
          klang.taste(TanzSpiel.bass(i), art: 'spieluhr', laut: i % 3 == 0 ? 0.2 : 0.1);
          if (i % 24 < 12) klang.taste(TanzSpiel.ton(i), art: 'spieluhr', laut: 0.16, nach: const Duration(milliseconds: 30));
        case Statuenereignis.regung:
          final (name, laut, ton) = _laute[spiel.statuen[i].art]!;
          klang.spiele(name, laut: laut, tonhoehe: ton, lage: _lage(i), spuerbar: false);
          if (spiel.statuen[i].art == Regung.wippt) {
            for (var k = 1; k < 3; k++) {
              klang.spiele(name, laut: laut, tonhoehe: ton, lage: _lage(i), spuerbar: false, nach: Duration(milliseconds: 520 * k));
            }
          }
        case Statuenereignis.erstarrt:
          Haptics.selection();
        case Statuenereignis.richtig:
          klang.spiele('erfolg', laut: 0.5);
          Haptics.medium();
          zeigeEffekt(fuesse[i] - Offset(0, 22 * g), funkeln: true);
          melde(spiel.statuen[i].gut, wer: spiel.statuen[i].id);
          setState(() {});
        case Statuenereignis.falsch:
          klang.spiele('pech', laut: 0.3);
          Haptics.heavy();
          melde(spiel.statuen[i].irrtum, wer: spiel.statuen[i].id);
        case Statuenereignis.geschafft:
          klang.spiele('lampen_an', laut: 0.6, nach: const Duration(milliseconds: 500));
          Haptics.heavy();
          setState(() {});
      }
    }
    if (spiel.fertig && !fertig) setState(() {});
    return true;
  }

  void _tipp() {
    spiel.tipp();
    melde(spiel.tipps.isEven ? L.of(context).handgriff_statuen_karte : L.of(context).handgriff_statuen_daneben);
    if (spiel.verraet case final i?) {
      // Die Laterne rückt so weit weg, dass man ihn im Dämmerlicht sieht.
      final f = fuesse[i];
      licht = _zeiger = Offset(f.dx + (f.dx < flaeche.width / 2 ? 1.6 : -1.6) * rx, f.dy - 14 * g);
    }
    lebe();
  }

  void _fertig() => widget.szene.text('ende').isEmpty ? widget.onFertig(spiel.ergebnis) : setState(() => _ende = true);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = MediaQuery.sizeOf(context);
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: widget.szene.text('auftrag'),
      stand: '${spiel.erkannt.length}/${spiel.karten.length}',
      onZurueck: widget.onZurueck,
      onTipp: spiel.geschafft ? null : _tipp,
      onTaste: verarbeiteTaste,
      meldung: meldung,
      meldungUnten: s.height > s.width * 0.9 ? null : 0.8,
      fertig: spiel.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('statuen-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(spiel.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('statuen-flaeche'), cursor: SystemMouseCursors.click, maler: () => _Maler(this)),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z) : super(repaint: Listenable.merge([z.spiel, z.zeit]));

  final _StatuenState z;

  @override
  void paint(Canvas c, Size size) {
    final s = z.spiel, t = z.zeit.value, b = z._raum!, an = s.geschafft ? Curves.easeInOut.transform(((s.seitEnde - 0.5) / 1.1).clamp(0.0, 1.0)) : 0.0;
    c
      ..drawImageRect(b, Rect.fromLTWH(0, 0, b.width.toDouble(), b.height.toDouble()), Offset.zero & size, Paint()..filterQuality = FilterQuality.medium)
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit);
    for (final (i, x) in s.statuen.indexed) {
      final f = z.fuesse[i], da = s.erkannt.contains(i);
      final hebt = da ? (s.hebt == i ? (s.seitHebt / 0.7).clamp(0.0, 1.0) : 1.0) : (s.hebt == i ? math.min(s.seitHebt / 0.7, (StatuenSpiel.zeigt - s.seitHebt) / 0.7).clamp(0.0, 1.0) : 0.0);
      c
        ..save()
        ..translate(f.dx, f.dy)
        ..scale(z.g);
      Statuensaal.gestalt(c, i, t, art: x.art, regt: s.regung[i], hebt: hebt, gewaehlt: s.figur == i, kopf: hebt > 0 ? (c) => _kopf(c, z.kopf(i)) : null);
      c.restore();
    }
    Statuensaal.dunkel(c, z.flaeche, z.licht, z.rx, z.ry, 1 - an);
    // Wer erkannt ist, den vergisst das Dunkel nicht: Der Name steht mit Kreide auf dem Umhang.
    for (final (i, x) in s.statuen.indexed) {
      final da = s.erkannt.contains(i);
      if (!da && !s.gesehen.contains(i)) continue;
      final p = z.satz(x.name, 3.1 * z.g, Statuensaal.kreide.withValues(alpha: da ? 0.95 : 0.5), familie: MSchriftFamilie.papierHand, breit: 10.4 * z.g);
      p.paint(c, z.fuesse[i] + Offset(-p.width / 2, -7.6 * z.g));
    }
    if (s.figur case final i?) _ring(c, z.fuesse[i], t);
    if (!s.geschafft) _karten(c, t);
    maleEffekte(c, z.effekte, t);
    c.restore();
  }

  void _ring(Canvas c, Offset f, double t) => c.drawOval(
    Rect.fromCenter(center: f + Offset(0, 0.3 * z.g), width: 17 * z.g * 0.8, height: 4.4 * z.g),
    Paint()..style = PaintingStyle.stroke..strokeWidth = 0.5 * z.g..color = Color.fromRGBO(255, 224, 150, 0.7 + 0.3 * math.sin(t * 6)),
  );

  void _kopf(Canvas c, ({ui.Image bild, double q, double oben}) k) {
    final b = 100 * k.q, q = Offset.zero & Size(k.bild.width.toDouble(), k.bild.height.toDouble());
    c.drawImageRect(k.bild, q, Rect.fromLTWH(-b / 2, 0.6 - k.oben * k.q, b, b), Paint()..filterQuality = FilterQuality.medium);
  }

  void _karten(Canvas c, double t) {
    final s = z.spiel, m = z.m;
    for (final (k, r) in z.karten.indexed) {
      final x = s.statuen[s.karten[k]], aus = s.erkannt.contains(s.karten[k]), taste = s.figur != null && !z.finger && z.zeigerSichtbar && z.tastenkarte == k, gewaehlt = !aus && (s.karte == k || z.zieht == k || taste || (s.tipps.isEven && s.verraet == s.karten[k]));
      final o = z.zieht == k && z.gezogen ? z._zeiger - r.center : Offset(0, gewaehlt ? -0.6 * m : 0), q = r.shift(o);
      Kanalufer.zettel(c, q, m, gewaehlt: gewaehlt, aus: aus, saat: k);
      final name = z.satz(x.name, 3 * m, aus ? const Color(0x883A2E22) : const Color(0xFF2E2014), breit: r.width - 3 * m), was = z.satz(x.merkmal, 1.9 * m, aus ? const Color(0x663A2E22) : const Color(0xFF6B5236), familie: MSchriftFamilie.papierHand, breit: r.width - 2.4 * m);
      name.paint(c, Offset(q.center.dx - name.width / 2, q.top + 1 * m));
      was.paint(c, Offset(q.center.dx - was.width / 2, q.bottom - 1 * m - was.height));
      if (aus) c.drawLine(Offset(q.center.dx - name.width / 2 - m, q.top + 2.7 * m), Offset(q.center.dx + name.width / 2 + m, q.top + 2.2 * m), Paint()..strokeWidth = 0.35 * m..strokeCap = StrokeCap.round..color = const Color(0xCC3E6B35));
    }
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
