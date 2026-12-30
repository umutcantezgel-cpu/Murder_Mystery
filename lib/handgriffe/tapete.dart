import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../stil/stil.dart';
import '../ui/haptics.dart';
import 'bild/stift.dart';
import 'bild/tapeten.dart';
import 'handgriff.dart';
import 'rahmen.dart';
import 'tapete_spiel.dart';
import 'zustand.dart';

/// Dreißig Jahre Tapete, eine nach der anderen von der Wand ziehen ([TapetenSpiel]).
class Tapete extends StatefulWidget {
  const Tapete({super.key, required this.szene, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Tapete> createState() => _TapeteState();
}

/// Ein abgerissenes Stück, das zu Boden segelt: mit [bild] die Vorderseite, sonst die blanke Rückseite.
typedef _Fall = ({Path form, Offset mitte, double seit, double dreht, int? bild});

class _TapeteState extends HandgriffZustand<Tapete> {
  late final spiel = TapetenSpiel(widget.szene);
  late final String _wer = widget.szene.text('wer');
  final _bilder = <ui.Image>[];
  final _orte = <Rect>[];
  final _schrift = <String, TextPainter>{};
  final faellt = <_Fall>[];
  Size? _groesse;
  double _dichte = 1;
  Offset _zeiger = Offset.zero, _griff = Offset.zero;
  bool hoch = false, _zieht = false, _ende = false;

  /// Die Löcher von außen nach innen: Im ersten sieht man die zweite Tapete.
  List<Rect> loch = const [];
  List<Path> rahmen = const [], hell = const [];
  List<Rect> plaetze = const [];
  Rect holz = Rect.zero;

  /// Ein Zettel in der Hand oder angetippt.
  int? hand, gewaehlt;
  Offset _handVersatz = Offset.zero;

  /// Der Zettel, der gerade an die Wand fliegt.
  ({int zettel, int schicht, Rect von, double seit})? fliegt;
  double _ecke = 0, _seitMarke = 0;
  int _falsch = 0, _ritsch = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final a = widget.szene.text('anfang');
      if (a.isNotEmpty) melde(a, wer: _wer.isEmpty ? null : _wer);
      lebe();
    });
  }

  @override
  void dispose() {
    for (final b in _bilder) {
      b.dispose();
    }
    for (final t in _schrift.values) {
      t.dispose();
    }
    spiel.dispose();
    super.dispose();
  }

  @override
  Offset get zeiger => _zeiger;

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel) return;
    _groesse = pixel;
    _dichte = math.min(dichte, 2.0);
    hoch = flaeche.height > flaeche.width * 0.9;
    final n = spiel.schichten.length, z = spiel.zettel.length;
    final Rect r;
    if (hoch) {
      final h = (frei.height * 0.5).clamp(30.0, frei.width * 1.1), spalten = 2, zeilen = (z / spalten).ceil();
      r = Rect.fromLTWH(frei.left + 1, frei.top + 2.4, frei.width - 2, h);
      holz = Rect.fromLTRB(-2, r.bottom + 5, flaeche.width + 2, flaeche.height + 2);
      final o = holz.top + 3.2, b = (frei.width - 2) / spalten, k = math.min(15.0, (frei.bottom - o) / zeilen);
      plaetze = [for (var i = 0; i < z; i++) Rect.fromLTWH(frei.left + (i % spalten) * (b + 2), o + (i ~/ spalten) * k, b, k - 1.8)];
    } else {
      // Auf dem quer gehaltenen Handy ist jede Zeile kostbar: Die Meldung darf kurz vor der Wand stehen.
      final b = frei.width * 0.36, zeilen = (z / 2).ceil(), tief = math.max(frei.bottom, flaeche.height * 0.8), k = (tief - frei.top - 1) / zeilen;
      r = Rect.fromLTRB(frei.left + 2, frei.top + 1.6, frei.right - b - 4, math.max(frei.bottom - 4.4, flaeche.height * 0.87 - 4));
      holz = Rect.fromLTRB(frei.right - b - 2, -2, flaeche.width + 2, flaeche.height + 2);
      plaetze = [for (var i = 0; i < z; i++) Rect.fromLTWH(holz.left + 2.2 + (i % 2) * (b / 2 + 0.2), frei.top + 1 + (i ~/ 2) * k, b / 2 - 1.6, math.min(k - 1.6, 17))];
    }
    // Jedes Loch ist ein Stück kleiner als das davor, so bleibt von jeder Tapete ein Rand stehen.
    final dx = math.min(2.5, r.width * 0.2 / n), dy = math.min(2.3, r.height * 0.2 / n);
    loch = [for (var i = 0; i < n - 1; i++) Rect.fromLTRB(r.left + i * dx * 1.1, r.top + i * dy * 0.86, r.right - i * dx * 1.1, r.bottom - i * dy * 1.5)];
    rahmen = [for (final (i, l) in loch.indexed) Tapeten.riss(l, 11 + i * 5)];
    hell = [for (final (i, l) in loch.indexed) Tapeten.riss(l, 11 + i * 5, mehr: 0.45, grob: 1.15)];
    for (final b in _bilder) {
      b.dispose();
    }
    _bilder.clear();
    _orte.clear();
    for (final (i, s) in spiel.schichten.indexed) {
      final ort = i == 0 ? Offset.zero & flaeche : loch[i - 1].inflate(2);
      _orte.add(ort);
      _bilder.add(
        rastere(ort.size * (einheit * _dichte), (c) {
          c
            ..scale(einheit * _dichte)
            ..translate(-ort.left, -ort.top);
          Tapeten.muster(c, s.muster, ort, farbe: farbeAus(s.farbe), samen: i + 3);
          if (i == 0) _wand(c);
        }),
      );
    }
    for (final t in _schrift.values) {
      t.dispose();
    }
    _schrift.clear();
    _zeiger = r.center;
    if (spiel.lose) {
      spiel.lege(loch[spiel.oben]);
      _ecke = 0;
    }
  }

  /// Täfelung, Leiste und Kerzenlicht.
  void _wand(Canvas c) {
    final st = Stift(c, 1734);
    st.koerper(Path()..addRect(holz), const Color(0xFF6B4630), h: 0.6, glanz: 0.1, tief: 0.3);
    for (var i = 0; i < 26; i++) {
      final y = st.z.zwischen(holz.top, holz.bottom), x = st.z.zwischen(holz.left, holz.right);
      st.linie(hoch ? (Path()..moveTo(x - 9, y)..quadraticBezierTo(x, y + st.z.zwischen(-0.6, 0.6), x + 12, y)) : (Path()..moveTo(x, y - 9)..quadraticBezierTo(x + st.z.zwischen(-0.6, 0.6), y, x, y + 12)), const Color(0x33301A0E), 0.24);
    }
    st.metall(Path()..addRect(hoch ? Rect.fromLTWH(holz.left, holz.top, holz.width, 1.1) : Rect.fromLTWH(holz.left, holz.top, 1.1, holz.height)), const Color(0xFFC79B45), h: 0.3, kante: 0.08);
    c
      ..drawRect(Offset.zero & flaeche, Paint()..shader = ui.Gradient.radial(loch.isEmpty ? flaeche.center(Offset.zero) : loch.first.center, flaeche.longestSide * 0.75, const [Color(0x00000000), Color(0x22100806), Color(0x99100806)], const [0, 0.45, 1]))
      ..drawRect(Rect.fromLTWH(0, 0, flaeche.width, 9), Paint()..shader = ui.Gradient.linear(Offset.zero, const Offset(0, 9), const [Color(0xAA100806), Color(0x00100806)]));
  }

  ui.Image bild(int i) => _bilder[i];
  Rect bildOrt(int i) => _orte[i];

  TextPainter satz(String t, double gross, double breit, {Color f = const Color(0xFF35283C), String? familie, TextAlign wo = TextAlign.center}) => _schrift.putIfAbsent('$t|$gross|$breit|${f.toARGB32()}', () {
    // Passt es nicht hinein, wird die Schrift kleiner.
    return TextPainter(text: TextSpan(text: t, style: TextStyle(fontFamily: familie ?? MSchriftFamilie.papierHand, fontWeight: FontWeight.w700, fontSize: gross, height: 1.02, color: f)), textDirection: TextDirection.ltr, textAlign: wo)..layout(maxWidth: breit);
  });

  TextPainter zettelText(int i) {
    final r = plaetze[i];
    for (var g = 2.9; ; g -= 0.15) {
      final t = satz(spiel.zettel[i].text, g, r.width - 1.8);
      if (t.height <= r.height - 2.8 || g < 1.7) return t;
    }
  }

  /// Hier steckt das Fähnchen der Schicht [i], auf ihrem eigenen Rand.
  Offset fahne(int i) {
    final r = loch.first, n = math.max(1, loch.length - 1), innen = loch[i].bottom, aussen = i == 0 ? innen + 2.4 : loch[i - 1].bottom;
    return Offset(r.left + 6 + i * (r.width - 13) / n, (innen + aussen) / 2 + 0.2);
  }

  Rect get _wandflaeche => loch[math.min(spiel.oben, loch.length - 1)].inflate(4);

  int? _zettelBei(Offset p) {
    for (final (i, r) in plaetze.indexed) {
      if (!spiel.zettel[i].haengt && r.inflate(0.8).contains(p)) return i;
    }
    return null;
  }

  bool _amLappen(Offset p) {
    final b = spiel.bogen;
    if (!spiel.lose || b == null) return false;
    if ((p - b.finger).distance < math.max(8, _griffweite)) return true;
    final f = b.falz, ab = b.ab;
    if (f == null || ab.length < 3) return false;
    return Tapeten.vieleckPfad([for (final x in ab) Tapeten.gespiegelt(x, f)]).contains(p);
  }

  double get _griffweite => 30 / einheit;

  @override
  Object? dingBei(Offset p) => spiel.fertig ? null : (_zettelBei(p) ?? (_amLappen(p) ? 'ecke' : null));

  @override
  void druecke(Offset p) {
    _zeiger = p;
    if (spiel.fertig) return;
    if (_amLappen(p)) {
      _zieht = true;
      _griff = spiel.bogen!.finger - p;
      spiel.fass(p);
    } else if (_zettelBei(p) case final i? when !spiel.lose) {
      hand = i;
      _handVersatz = plaetze[i].center - p;
      Klang.instanz.spiele('hand_blatt', laut: 0.4);
      Haptics.selection();
    }
    lebe();
  }

  @override
  void bewege(Offset p) {
    _zeiger = p;
    if (_zieht && gedrueckt) spiel.zieh(p + _griff);
    if (hand != null || _zieht) lebe();
  }

  Rect handRect() => plaetze[hand!].shift(_zeiger + _handVersatz - plaetze[hand!].center);

  @override
  void lasse(Offset p, {required bool kurz}) {
    if (_zieht) {
      _zieht = false;
      _merke();
      spiel.lass();
    } else if (hand case final i?) {
      hand = null;
      if (kurz) {
        gewaehlt = gewaehlt == i ? null : i;
      } else if (_wandflaeche.contains(p) || _wandflaeche.contains(p + _handVersatz)) {
        _haenge(i, plaetze[i].shift(p + _handVersatz - plaetze[i].center));
      }
    } else if (_wandflaeche.contains(p) && !spiel.fertig && !spiel.ganzUnten) {
      if (gewaehlt case final i? when !spiel.lose) {
        _haenge(i, plaetze[i]);
      } else if (!spiel.lose && kurz) {
        melde(L.of(context).handgriff_tapete_zuerst);
      }
    }
    lebe();
  }

  @override
  void verwerfe() {
    hand = null;
    if (_zieht) spiel.lass();
    _zieht = false;
  }

  void _haenge(int i, Rect von) {
    gewaehlt = null;
    if (spiel.haenge(i)) fliegt = (zettel: i, schicht: spiel.oben, von: von, seit: zeit.value);
    if (!spiel.zettel[i].haengt) _falscher = i;
  }

  int _falscher = 0;

  /// So liegt der Lappen gerade. Reißt er, fällt genau das herunter.
  ({Path form, Offset mitte})? _lappen, _rest;
  void _merke() {
    final b = spiel.bogen, f = b?.falz;
    if (b == null || f == null) return;
    final fest = b.fest;
    _rest = fest.length < 3 ? null : (form: Tapeten.kante(fest, b.feld), mitte: fest.reduce((a, b) => a + b) / fest.length.toDouble());
    final ab = b.ab;
    if (ab.length < 3) return;
    final p = [for (final x in ab) Tapeten.gespiegelt(x, f)];
    _lappen = (form: Tapeten.vieleckPfad(p), mitte: p.reduce((a, b) => a + b) / p.length.toDouble());
  }

  void _laesst({int? ganz}) {
    if (_rest case final r? when ganz != null) faellt.add((form: r.form, mitte: r.mitte, seit: zeit.value, dreht: 0.12, bild: ganz));
    if (_lappen case final l?) faellt.add((form: l.form, mitte: l.mitte, seit: zeit.value, dreht: ganz != null ? 0.2 : (l.mitte.dx < flaeche.width / 2 ? -0.8 : 0.7), bild: null));
    _lappen = _rest = null;
  }

  @override
  bool schritt(double dt) {
    final klang = Klang.instanz, b = spiel.bogen;
    // Die gelöste Ecke rollt sich ein und wartet.
    if (spiel.lose && b != null && !_zieht && b.finger == b.ecken) _ecke = 0.001;
    if (_ecke > 0 && b != null) {
      if (_zieht || _ecke >= 1) {
        _ecke = 0;
      } else {
        _ecke = math.min(1, _ecke + dt * 1.8);
        final hin = b.feld.center - b.ecken, weit = math.min(9.0, hin.distance * 0.4);
        b.finger = b.ecken + hin / hin.distance * weit * Curves.easeOutBack.transform(_ecke);
      }
    }
    _merke();
    for (final was in spiel.schritt(dt)) {
      switch (was) {
        case Tapetending.haengt:
          final n = spiel.oben;
          spiel.lege(loch[n]);
          klang.einmal('szene_reisszwecke', laut: 0.6);
          Haptics.light();
          final s = spiel.schichten[n];
          fliegt ??= (zettel: spiel.zettel.indexWhere((z) => z.schicht == n), schicht: n, von: plaetze[spiel.zettel.indexWhere((z) => z.schicht == n)], seit: zeit.value);
          if (s.gut.isNotEmpty) {
            melde(s.gut, wer: _wer.isEmpty ? null : _wer);
          } else {
            melde(L.of(context).handgriff_tapete_zieh);
          }
          setState(() {});
        case Tapetending.falsch:
          klang.spiele('hand_blatt', laut: 0.6, tonhoehe: 0.8);
          Haptics.heavy();
          final z = spiel.zettel[_falscher], l = widget.szene.worte('falsch'), t = z.falsch.isNotEmpty ? z.falsch : (l.isEmpty ? L.of(context).handgriff_tapete_falsch : l[_falsch++ % l.length]);
          melde(t, wer: z.falsch.isNotEmpty || l.isNotEmpty ? (_wer.isEmpty ? null : _wer) : null);
          setState(() {});
        case Tapetending.ritsch:
          _zieht = false;
          _laesst();
          klang.spiele('kal_abriss', laut: 0.8, tonhoehe: 1.2);
          Haptics.medium();
          final l = widget.szene.worte('gerissen');
          melde(l.isEmpty ? L.of(context).handgriff_tapete_ritsch : l[_ritsch++ % l.length], wer: l.isEmpty || _wer.isEmpty ? null : _wer);
        case Tapetending.ab || Tapetending.blau:
          _zieht = false;
          _laesst(ganz: spiel.oben - 1);
          klang.spiele('kal_abriss', laut: 0.7);
          Haptics.medium();
          zeigeEffekt(loch[spiel.oben - 1].center, funkeln: true);
          if (was == Tapetending.blau && widget.szene.text('fund').isNotEmpty) melde(widget.szene.text('fund'));
          setState(() {});
        case Tapetending.marke:
          _seitMarke = zeit.value;
          klang.einmal('szene_bleistift', laut: 0.6);
          Haptics.selection();
        case Tapetending.geschafft:
          klang.spiele('erfolg', laut: 0.45);
          Haptics.heavy();
          setState(() {});
      }
    }
    faellt.removeWhere((f) => zeit.value - f.seit > 1.5);
    if (fliegt case final f? when zeit.value - f.seit > 2.2) fliegt = null;
    return faellt.isNotEmpty || fliegt != null || _ecke > 0 || _zieht || hand != null || spiel.glimmt != null || gewaehlt != null || spiel.lose || (spiel.ganzUnten && !spiel.fertig) || zeit.value - _seitMarke < 0.9;
  }

  double marke(int i) => i < spiel.gezeigt - 1 ? 1 : (i == spiel.gezeigt - 1 ? ((zeit.value - _seitMarke) / 0.7).clamp(0.0, 1.0) : 0);

  void _tipp() {
    final lose = spiel.lose;
    spiel.tipp();
    if (lose) {
      melde(L.of(context).handgriff_tapete_hilft);
    } else if (!spiel.lose) {
      melde(L.of(context).handgriff_tapete_dieser);
    }
    lebe();
  }

  void _fertig() => widget.szene.text('ende').isEmpty ? widget.onFertig(spiel.ergebnis) : setState(() => _ende = true);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: widget.szene.text('auftrag'),
      stand: '${spiel.oben}/${spiel.schichten.length - 1}',
      onZurueck: widget.onZurueck,
      onTipp: spiel.ganzUnten ? null : _tipp,
      onTaste: verarbeiteTaste,
      meldung: meldung,
      meldungUnten: hoch ? 0.76 : 0.8,
      fertig: spiel.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('tapete-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(spiel.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('tapete-flaeche'), cursor: SystemMouseCursors.click, maler: () => _Maler(this)),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z) : super(repaint: Listenable.merge([z.spiel, z.zeit]));

  final _TapeteState z;

  void _bild(Canvas c, int i) {
    final b = z.bild(i);
    c.drawImageRect(b, Rect.fromLTWH(0, 0, b.width.toDouble(), b.height.toDouble()), z.bildOrt(i), Paint()..filterQuality = FilterQuality.medium);
  }

  /// Das Loch [i] mit der Tapete darunter: erst der helle Kern des gerissenen Papiers, dann das Bild, dann der Schatten der Kante.
  void _loch(Canvas c, int i) {
    c
      ..drawPath(z.hell[i], Paint()..color = Tapeten.kern)
      ..save()
      ..clipPath(z.rahmen[i]);
    _bild(c, i + 1);
    if (i + 1 == z.spiel.schichten.length - 1) _marken(c, z.loch[i]);
    c
      ..drawPath(
        z.rahmen[i].shift(const Offset(-0.5, -0.6)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = const Color(0x77140A04)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.7),
      )
      ..restore();
  }

  void _marken(Canvas c, Rect r) {
    final m = z.spiel.marken;
    if (m.isEmpty) return;
    for (final (i, x) in m.indexed) {
      final f = z.marke(i);
      if (f <= 0) continue;
      final t = z.satz(x.text, 2.6, r.width * 0.6, f: const Color(0xF0F2E9D0), wo: TextAlign.left);
      Tapeten.strich(c, Offset(r.left + r.width * 0.2, r.bottom - r.height * x.hoch), r.width * 0.16, t, f);
    }
  }

  @override
  void paint(Canvas c, Size size) {
    final s = z.spiel, t = z.zeit.value;
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit);
    _bild(c, 0);
    for (var i = 0; i < s.oben; i++) {
      _loch(c, i);
    }
    final b = s.bogen;
    if (b != null && s.lose) {
      final fest = Tapeten.kante(b.fest, b.feld), i = s.oben;
      if (b.frei > 0.001) {
        // Alles außer dem, was noch klebt.
        c
          ..save()
          ..clipPath(Path()..fillType = PathFillType.evenOdd..addRect(b.feld.inflate(6))..addPath(fest, Offset.zero));
        _loch(c, i);
        c
          ..drawPath(
            fest,
            Paint()
              ..color = const Color(0x77140A04)
              ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.9),
          )
          ..restore()
          ..save()
          ..clipPath(z.rahmen[i])
          ..drawPath(fest, Tapeten.kernStrich)
          ..restore();
      }
      Tapeten.lappen(c, b, z.rahmen[i], z.bild(i), z.bildOrt(i));
      if (!z._zieht) {
        // Hier anfassen.
        final f = 0.5 + 0.5 * math.sin(t * 3.4);
        c
          ..drawCircle(b.finger, 1.7 + f * 0.5, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.3..color = Color.fromRGBO(255, 214, 130, 0.5 + 0.4 * f))
          ..drawCircle(b.finger, 0.7, Paint()..color = Color.fromRGBO(255, 224, 160, 0.6 + 0.4 * f));
      }
    }
    for (final f in z.faellt) {
      final u = t - f.seit;
      c
        ..save()
        ..translate(f.mitte.dx + math.sin(u * 5) * 3, f.mitte.dy + 46 * u * u + 6 * u)
        ..rotate(f.dreht * u + 0.2 * math.sin(u * 5))
        ..scale(1, 1 - 0.4 * math.sin(math.min(1.4, u * 1.6)).abs())
        ..translate(-f.mitte.dx, -f.mitte.dy);
      final weg = (1 - (u - 0.8) / 0.7).clamp(0.0, 1.0);
      c
        ..drawPath(f.form.shift(const Offset(0.8, 1.6)), Paint()..color = Color.fromRGBO(16, 8, 4, 0.3 * weg)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.4))
        ..drawPath(f.form, Paint()..color = Tapeten.rueck.withValues(alpha: weg));
      if (f.bild case final i?) {
        final b = z.bild(i), o = z.bildOrt(i), k = b.width / o.width;
        c.drawPath(
          f.form,
          Paint()
            ..color = Color.fromRGBO(255, 255, 255, weg)
            ..filterQuality = FilterQuality.medium
            ..shader = ui.ImageShader(b, TileMode.clamp, TileMode.clamp, (Matrix4.translationValues(o.left, o.top, 0)..scaleByDouble(1 / k, 1 / k, 1, 1)).storage),
        );
      }
      c
        ..drawPath(f.form, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.4..color = Tapeten.kern.withValues(alpha: weg))
        ..restore();
    }
    for (final (i, x) in s.zettel.indexed) {
      if (x.schicht < 0 || !x.haengt) continue;
      final f = z.fliegt, da = f != null && f.zettel == i ? ((t - f.seit - 1.6) / 0.35).clamp(0.0, 1.0) : 1.0;
      Tapeten.faehnchen(c, z.fahne(x.schicht), z.satz(s.schichten[x.schicht].jahr, 2.3, 30), Curves.easeOutBack.transform(da));
    }
    for (var i = 0; i < s.zettel.length; i++) {
      if (s.zettel[i].haengt || i == z.hand) continue;
      _zettel(c, i, z.plaetze[i], t);
    }
    if (z.fliegt case final f?) {
      final u = t - f.seit, ziel = Rect.fromCenter(center: z.loch[f.schicht].center, width: f.von.width, height: f.von.height);
      if (u < 1.75) {
        final hin = Curves.easeOut.transform((u / 0.35).clamp(0.0, 1.0)), weg = Curves.easeIn.transform(((u - 1.35) / 0.4).clamp(0.0, 1.0)), r = Rect.lerp(f.von, ziel, hin)!, o = Offset.lerp(r.center, z.fahne(f.schicht), weg)!, k = 1 - 0.85 * weg;
        c
          ..save()
          ..translate(o.dx, o.dy)
          ..scale(k);
        _zettel(c, f.zettel, Rect.fromCenter(center: Offset.zero, width: r.width, height: r.height), t);
        c.restore();
      }
    }
    if (z.hand case final i?) {
      final r = z.handRect();
      c
        ..save()
        ..translate(r.center.dx, r.center.dy)
        ..rotate(-0.04)
        ..scale(1.05);
      _zettel(c, i, Rect.fromCenter(center: Offset.zero, width: r.width, height: r.height), t, nadel: false);
      c.restore();
    }
    maleEffekte(c, z.effekte, t);
    c.restore();
  }

  void _zettel(Canvas c, int i, Rect r, double t, {bool nadel = true}) {
    final x = z.zettelText(i);
    Tapeten.zettel(c, r, i, leuchtet: z.spiel.glimmt == i || z.gewaehlt == i, hell: 0.5 + 0.5 * math.sin(t * 5), nadel: nadel);
    x.paint(c, Offset(r.center.dx - x.width / 2, r.center.dy - x.height / 2 + 0.6));
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
