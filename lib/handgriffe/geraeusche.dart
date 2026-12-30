import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../klang/huellen.dart';
import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../stil/stil.dart';
import '../ui/haptics.dart';
import 'abdruck_spiel.dart' show samenAus;
import 'bild/fundstuecke.dart';
import 'bild/geraet.dart';
import 'bild/stift.dart';
import 'bild/untergrund.dart';
import 'frage_auflage.dart';
import 'geraeusche_spiel.dart';
import 'handgriff.dart';
import 'rahmen.dart';
import 'zustand.dart';

/// Der Tisch des Geräuschemachers: herausfinden, womit die Geräusche auf einem
/// Band gemacht sind. Auf dem Schirm liegen beide Wellen übereinander, so geht
/// es auch ohne Ton.
class Geraeusche extends StatefulWidget {
  const Geraeusche({super.key, required this.szene, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Geraeusche> createState() => _GeraeuscheState();
}

/// Was gerade klingt: eine Stelle vom Band oder ein Ding vom Tisch.
typedef _Laut = ({String klang, double tonhoehe, bool band});

class _GeraeuscheState extends HandgriffZustand<Geraeusche> {
  late final GeraeuscheSpiel _spiel = GeraeuscheSpiel(widget.szene);
  _Tisch? _tisch;
  Rect _frei = Rect.zero;
  Size _pixel = Size.zero;
  double _dichte = 1;
  Offset _zeiger = Offset.zero;

  /// Das Ding in der Hand oder zuletzt probiert.
  String? _ding;
  bool _zieht = false, _notizen = false, _begonnen = false;
  _Laut? _laut;
  double _stelle = 0;

  /// Was der Vergleich gerade als falsch zeigt.
  List<int> _falsch = const [];
  Timer? _danach;

  /// Die längste Welle bestimmt den Maßstab des Schirms.
  late final double _fenster = [
    for (final b in _spiel.band) dauerVon(b.klang, b.tonhoehe),
    for (final d in _spiel.dinge) dauerVon(d.klang, d.tonhoehe),
    1.0,
  ].reduce(math.max);

  static double dauerVon(String klang, double tonhoehe) => (huellen[klang]?.$1 ?? 1500) / 1000 / tonhoehe;

  @override
  void initState() {
    super.initState();
    Klang.instanz.musikWeichen(0.05, const Duration(milliseconds: 900));
  }

  @override
  void dispose() {
    _danach?.cancel();
    Klang.instanz
      ..einmalStopp()
      ..musikWeichen(1, const Duration(milliseconds: 1500));
    _tisch?.dispose();
    _spiel.dispose();
    super.dispose();
  }

  @override
  Offset get zeiger => _zeiger;

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_tisch?.pixel == pixel && _frei == frei) return;
    _frei = frei;
    _pixel = pixel;
    _dichte = math.min(dichte, 2);
    _tisch?.dispose();
    _tisch = _Tisch(widget.szene, _spiel, flaeche, _frei, _pixel, einheit, _dichte);
    _zeiger = _tisch!.schirm.center;
  }

  // --- Hören ---------------------------------------------------------------------------

  void _spiele(String klang, double tonhoehe, {required bool band}) {
    if (klang.isEmpty) return;
    Klang.instanz.einmal(klang, laut: band ? 0.85 : 1, tonhoehe: tonhoehe);
    setState(() {
      _laut = (klang: klang, tonhoehe: tonhoehe, band: band);
      _stelle = 0;
    });
    lebe();
  }

  void _hoerBand(int i) {
    final b = _spiel.band[i];
    _spiel.gehe(i);
    _begonnen = true;
    _spiele(b.klang, b.tonhoehe, band: true);
  }

  void _probiere(String id) {
    setState(() => _ding = id);
    if (_spiel.ding(id) case final d?) _spiele(d.klang, d.tonhoehe, band: false);
  }

  @override
  bool schritt(double dt) {
    if (_laut case final l?) {
      _stelle += dt;
      if (_stelle > dauerVon(l.klang, l.tonhoehe) + 0.2) setState(() => _laut = null);
    }
    return _laut != null || _zieht || _falsch.isNotEmpty;
  }

  // --- Finger, Maus, Tasten ---------------------------------------------------------------

  bool get _ruht => _falsch.isNotEmpty || _spiel.phase != BandraetselPhase.zuordnen;

  @override
  void druecke(Offset p) {
    _zeiger = p;
    if (_ruht) return;
    final b = _tisch!, i = b.karten.indexWhere((r) => r.contains(p)), k = b.plaetze.indexWhere((r) => r.contains(p));
    if (i >= 0) {
      Haptics.selection();
      final da = _spiel.gelegt[i];
      // Was schon daliegt, lässt sich wieder wegziehen.
      if (da != null && !_spiel.fest.contains(i)) {
        _ding = da;
        _zieht = true;
      }
      _hoerBand(i);
    } else if (k >= 0) {
      final id = b.kennung(k);
      if (_spiel.gelegt.entries.any((e) => e.value == id && _spiel.fest.contains(e.key)) && id != GeraeuscheSpiel.echt) return _probiere(id);
      Haptics.selection();
      _zieht = true;
      _probiere(id);
    }
    lebe();
  }

  @override
  void bewege(Offset p) => _zeiger = p;

  @override
  void lasse(Offset p, {required bool kurz}) {
    if (!_zieht) return;
    final b = _tisch!, id = _ding, ziel = b.karten.indexWhere((r) => r.inflate(1).contains(p));
    setState(() => _zieht = false);
    if (!gezogen || id == null) return;
    if (ziel >= 0) {
      if (_spiel.gelegt[ziel] != id) _lege(ziel, id);
    } else {
      final alt = _spiel.gelegt.entries.where((e) => e.value == id && e.key == _spiel.stelle).firstOrNull;
      if (alt != null) {
        Klang.instanz.spiele('figur', laut: 0.5);
        _spiel.nimm(alt.key);
      }
    }
  }

  @override
  void verwerfe() => setState(() => _zieht = false);

  void _lege(int i, String id) {
    if (_spiel.fest.contains(i)) return;
    Haptics.light();
    Klang.instanz.spiele('figur', laut: 0.7);
    _spiel.lege(i, id);
    setState(() => _begonnen = true);
  }

  void _hinlegen() {
    final id = _ding, s = _spiel;
    if (id == null) return;
    _lege(s.stelle, id);
    setState(() => _ding = null);
    // Weiter zur nächsten leeren Stelle.
    for (var k = 1; k < s.band.length; k++) {
      final i = (s.stelle + k) % s.band.length;
      if (!s.gelegt.containsKey(i)) return s.gehe(i);
    }
  }

  /// Oben und unten wechselt die Stelle, links und rechts das Ding.
  bool _tastatur(KeyEvent e) {
    final k = e.logicalKey, s = _spiel;
    if (_ruht) return false;
    if (handgriffDruck.contains(k)) {
      if (e is KeyDownEvent) _ding != null && s.gelegt[s.stelle] != _ding ? _hinlegen() : (s.voll ? _vergleiche() : _hoerBand(s.stelle));
      return true;
    }
    if (!handgriffPfeile.contains(k)) return false;
    if (e is! KeyDownEvent) return true;
    final um = k == LogicalKeyboardKey.arrowRight || k == LogicalKeyboardKey.arrowDown ? 1 : -1;
    if (k == LogicalKeyboardKey.arrowUp || k == LogicalKeyboardKey.arrowDown) {
      _hoerBand((s.stelle + um) % s.band.length);
    } else {
      final n = _tisch!.plaetze.length;
      var i = _ding == null ? (um > 0 ? -1 : n) : List.generate(n, _tisch!.kennung).indexOf(_ding!);
      do {
        i = (i + um) % n;
      } while (s.gelegt.entries.any((e) => e.value == _tisch!.kennung(i) && s.fest.contains(e.key)) && _tisch!.kennung(i) != GeraeuscheSpiel.echt && s.fest.length < s.dinge.length);
      _probiere(_tisch!.kennung(i));
    }
    return true;
  }

  // --- Rätsel -------------------------------------------------------------------------------

  void _vergleiche() {
    Klang.instanz.einmalStopp();
    final falsch = _spiel.vergleiche(), l = L.of(context);
    setState(() {
      _laut = null;
      _ding = null;
      _falsch = falsch;
    });
    if (falsch.isEmpty) {
      Haptics.medium();
      Klang.instanz.spiele('rasten', laut: 0.9);
      zeigeEffekt(_tisch!.schirm.center, funkeln: true);
      melde(null);
      return;
    }
    Haptics.light();
    Klang.instanz.spiele('stiftfall', laut: 0.7);
    // Hat das Ding einen eigenen Satz dazu, sagt es ihn.
    final worte = [for (final i in falsch) _spiel.ding(_spiel.gelegt[i] ?? '')?.warum ?? ''].where((w) => w.isNotEmpty);
    melde(worte.isEmpty ? l.handgriff_geraeusch_falsch(falsch.length) : worte.first);
    _danach = Timer(const Duration(milliseconds: 1500), () {
      if (!mounted) return;
      _spiel.raeume(_falsch);
      setState(() => _falsch = const []);
    });
    lebe();
  }

  void _antwort(int i) {
    _spiel.waehle(i);
    if (_spiel.schliesse()) {
      Haptics.medium();
      Klang.instanz.spiele('stempel', laut: 0.8);
    } else {
      Haptics.light();
      Klang.instanz.spiele('stiftfall', laut: 0.7);
    }
  }

  void _tipp() {
    _spiel.tipp();
    Klang.instanz.spiele('figur', laut: 0.6);
    setState(() => _ding = null);
    melde(L.of(context).handgriff_geraeusch_tipp);
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), notizen = widget.szene.worte('notizen'), s = _spiel;
    return ListenableBuilder(
      listenable: s,
      builder: (context, _) => HandgriffRahmen(
        titel: widget.szene.text('titel'),
        auftrag: widget.szene.text('auftrag'),
        stand: l.handgriff_stand(s.fest.length, s.band.length),
        onZurueck: widget.onZurueck,
        onTipp: _ruht ? null : _tipp,
        onTaste: _tastatur,
        tasten: HandgriffTaste.waehlen(l),
        onBlaettern: (um) => _ruht ? null : _hoerBand((s.stelle + um) % s.band.length),
        meldung: meldung ?? (_begonnen ? null : l.handgriff_geraeusch_hilfe),
        werkzeuge: [if (notizen.isNotEmpty) HandgriffWerkzeug(l.handgriff_notizen, Icons.sticky_note_2_outlined, gewaehlt: false, onTap: () => setState(() => _notizen = true))],
        fertig: _ruht
            ? null
            : (_ding != null && s.gelegt[s.stelle] != _ding && !s.fest.contains(s.stelle)
                ? HandgriffFertig(l.handgriff_geraeusch_legen, _hinlegen, schluessel: const Key('geraeusch-legen'))
                : (s.voll ? HandgriffFertig(l.handgriff_geraeusch_vergleich, _vergleiche, schluessel: const Key('geraeusch-vergleich')) : null)),
        auflage: _notizen
            ? HandgriffAuflage(titel: l.handgriff_notizen, zettel: notizen, knopf: l.handgriff_weiter, onKnopf: () => setState(() => _notizen = false))
            : switch (s.phase) {
                BandraetselPhase.frage => FrageAuflage(
                    frage: s.frage,
                    notizen: [for (final b in s.band) (b.text, b.echt ? l.handgriff_geraeusch_echt : (s.ding(s.gelegt[b.nr] ?? '')?.name ?? ''))],
                    onAntwort: _antwort,
                    onTipp: s.tipp,
                    onZurueck: widget.onZurueck),
                BandraetselPhase.geschafft => HandgriffAuflage(titel: l.handgriff_geschafft, text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(s.ergebnis)),
                _ => null,
              },
        szene: spielflaeche(flaechenKey: const Key('geraeusch-flaeche'), cursor: SystemMouseCursors.click, onRad: (d) => _ruht ? null : _hoerBand((s.stelle + (d > 0 ? 1 : -1)) % s.band.length), maler: () => _Maler(this, l)),
      ),
    );
  }
}

/// Schirm, Karten und Tisch, ohne alles, was sich bewegt.
class _Tisch {
  _Tisch(this.szene, this.spiel, this.flaeche, this.frei, this.pixel, double u, double dichte) {
    final hoch = frei.height > frei.width, n = spiel.band.length, m = spiel.dinge.length + (spiel.mitEcht ? 1 : 0);
    final Rect kartenfeld, tischfeld;
    if (hoch) {
      schirm = Rect.fromLTWH(frei.left + 1.4, frei.top + 1.4, frei.width - 2.8, frei.height * 0.17);
      kartenfeld = Rect.fromLTRB(frei.left, schirm.bottom + 2.4, frei.right, frei.top + frei.height * (n > 3 ? 0.55 : 0.4));
      tischfeld = Rect.fromLTRB(frei.left, kartenfeld.bottom + 1.6, frei.right, frei.bottom - 3.2);
    } else {
      final mitte = frei.left + frei.width * 0.54;
      schirm = Rect.fromLTRB(frei.left + 1.4, frei.top + 0.6, mitte - 1, frei.top + frei.height * 0.36);
      kartenfeld = Rect.fromLTRB(frei.left, schirm.bottom + 2, mitte, frei.bottom);
      tischfeld = Rect.fromLTRB(mitte + 3, frei.top - 1, frei.right, frei.bottom);
    }
    karten = _raster(kartenfeld, n, 1.9, 3);
    plaetze = _raster(tischfeld, m, 1.05, hoch ? 4 : 5);
    bild = rastere(pixel * dichte, (c) {
      c.scale(u * dichte);
      _male(c, u);
    });
  }

  final Map<String, Object?> szene;
  final GeraeuscheSpiel spiel;
  final Size flaeche, pixel;
  final Rect frei;
  late final Rect schirm;
  late final List<Rect> karten, plaetze;
  late final ui.Image bild;

  String kennung(int platz) => platz < spiel.dinge.length ? spiel.dinge[platz].id : GeraeuscheSpiel.echt;

  /// Teilt [r] in [n] Felder, deren Seiten nahe an [form] liegen.
  static List<Rect> _raster(Rect r, int n, double form, int hoechstens) {
    var spalten = 1, bester = 1e9;
    for (var s = 1; s <= hoechstens; s++) {
      final z = (n / s).ceil(), f = (r.width / s) / (r.height / z), k = (math.log(f / form)).abs() + (s * z - n) * 0.12;
      if (k < bester) {
        bester = k;
        spalten = s;
      }
    }
    final zeilen = (n / spalten).ceil(), b = r.width / spalten, h = r.height / zeilen;
    return [
      for (var i = 0; i < n; i++)
        () {
          final z = i ~/ spalten, inZeile = z == zeilen - 1 ? n - z * spalten : spalten;
          return Rect.fromLTWH(r.left + (r.width - inZeile * b) / 2 + i % spalten * b, r.top + z * h, b, h).deflate(0.6);
        }(),
    ];
  }

  void _male(Canvas c, double u) {
    final f = Offset.zero & flaeche;
    Untergrund(c, flaeche, 71, farbe: farbeAus(szene.text('grundfarbe'))).male(szene.text('grund', 'schreibtisch'));
    final s = Stift(c, 37), gehaeuse = schirm.inflate(2.1);
    maleBlech(s, Path()..addRRect(RRect.fromRectAndRadius(gehaeuse, const Radius.circular(1.6))), farbeAus(szene.text('farbe')) ?? const Color(0xFF6F7F7A), h: 1);
    for (final o in [gehaeuse.topLeft + const Offset(1, 1), gehaeuse.topRight + const Offset(-1, 1), gehaeuse.bottomLeft + const Offset(1, -1), gehaeuse.bottomRight + const Offset(-1, -1)]) {
      maleSchraube(s, o, 0.4);
    }
    for (final r in karten) {
      s.papier(Path()..addRRect(RRect.fromRectAndRadius(r, const Radius.circular(0.5))), const Color(0xFFEDE1C6), h: 0.6, fasern: 40);
    }
    c.drawRect(f, Paint()..shader = ui.Gradient.radial(Offset(f.center.dx, frei.center.dy), f.longestSide * 0.7, const [Color(0x1CFFD9A0), Color(0x14000000), Color(0xB3000000)], const [0, 0.55, 1]));
  }

  void dispose() => bild.dispose();
}

class _Maler extends CustomPainter {
  _Maler(this.z, this.l) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _GeraeuscheState z;
  final L l;

  static const _gruen = Color(0xFF7DFFB2), _bernstein = Color(0xFFFFC95E), _tinte = Color(0xFF2E241B), _rost = Color(0xFF9A3B22);

  @override
  void paint(Canvas c, Size size) {
    final b = z._tisch!, s = z._spiel;
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit)
      ..drawImageRect(b.bild, Offset.zero & Size(b.bild.width.toDouble(), b.bild.height.toDouble()), Offset.zero & z.flaeche, Paint()..filterQuality = FilterQuality.medium);
    maleSchirm(c, b.schirm, (c) => _wellen(c, b.schirm, s));
    for (final (i, r) in b.karten.indexed) {
      _karte(c, r, s, i);
    }
    for (final (i, r) in b.plaetze.indexed) {
      _platz(c, r, s, b.kennung(i));
    }
    if (z._zieht && z.gezogen && z._ding != null) {
      final g = b.plaetze.first.shortestSide * 0.62;
      _dingBild(c, z._ding!, z._zeiger - Offset(0, z.finger ? 30 / z.einheit : 0), g, g);
    }
    maleEffekte(c, z.effekte, z.zeit.value);
    c.restore();
  }

  /// Oben das Band, unten das Ding. Beide im selben Maßstab: Ist es dasselbe
  /// Geräusch, liegen Berge und Täler übereinander.
  void _wellen(Canvas c, Rect r, GeraeuscheSpiel s) {
    final b = s.band[s.stelle], d = s.ding(z._ding ?? s.gelegt[s.stelle] ?? ''), gross = math.max(1.7, 11 / z.einheit);
    void welle(String klang, double tonhoehe, double mitte, Color f, bool spielt) {
      final h = huellen[klang];
      if (h == null) return;
      final breit = r.width * _GeraeuscheState.dauerVon(klang, tonhoehe) / z._fenster, hub = r.height * 0.21, p = Path(), n = (breit * 5).round();
      for (var i = 0; i <= n; i++) {
        final q = i / n, x = q * 63, j = x.floor().clamp(0, 62), a = h.$2.codeUnitAt(j) - 48, e = h.$2.codeUnitAt(j + 1) - 48, hoehe = (a + (e - a) * (x - j)) / 9;
        final o = Offset(r.left + breit * q, mitte + hub * hoehe * (i.isEven ? 1 : -1) * (0.72 + 0.28 * math.sin(i * 2.3)));
        i == 0 ? p.moveTo(o.dx, o.dy) : p.lineTo(o.dx, o.dy);
      }
      leuchtspur(c, p, f, breite: 0.2);
      if (spielt) {
        final x = r.left + breit * (z._stelle / _GeraeuscheState.dauerVon(klang, tonhoehe)).clamp(0.0, 1.0);
        c.drawLine(Offset(x, mitte - r.height * 0.24), Offset(x, mitte + r.height * 0.24), Paint()..strokeWidth = 0.4..color = const Color(0xFFFFFFFF));
      }
    }

    c.drawLine(r.centerLeft, r.centerRight, Paint()..strokeWidth = 0.14..color = const Color(0x809CFFC8));
    final lo = r.top + r.height * 0.26, lu = r.top + r.height * 0.74;
    welle(b.klang, b.tonhoehe, lo, _gruen, z._laut?.band == true);
    if (d != null) welle(d.klang, d.tonhoehe, lu, _bernstein, z._laut?.band == false);
    _schild(c, l.handgriff_geraeusch_band, Offset(r.right - 1, r.top + 0.8), gross, _gruen);
    _schild(c, d?.name ?? l.handgriff_geraeusch_tisch, Offset(r.right - 1, r.center.dy + 0.8), gross, _bernstein);
  }

  /// Rechtsbündig.
  void _schild(Canvas c, String t, Offset o, double gross, Color f) {
    final p = TextPainter(text: TextSpan(text: t, style: TextStyle(fontFamily: MSchriftFamilie.ui, fontSize: 30, height: 1.1, fontWeight: FontWeight.w700, color: f)), textDirection: TextDirection.ltr)..layout();
    final k = gross / 30;
    c
      ..save()
      ..translate(o.dx - p.width * k, o.dy)
      ..scale(k)
      ..drawRRect(RRect.fromRectAndRadius(Rect.fromLTRB(-10, -4, p.width + 10, p.height + 4), const Radius.circular(8)), Paint()..color = const Color(0xCC06140F));
    p.paint(c, Offset.zero);
    c.restore();
    p.dispose();
  }

  void _karte(Canvas c, Rect r, GeraeuscheSpiel s, int i) {
    final b = s.band[i], da = s.gelegt[i], fest = s.fest.contains(i), falsch = z._falsch.contains(i), an = s.stelle == i && !fest || s.stelle == i && s.fest.length == s.band.length;
    final feld = Rect.fromLTWH(r.left + 0.9, r.top + 0.9, math.min(r.height - 1.8, r.width * 0.4), r.height - 1.8);
    c.drawRRect(RRect.fromRectAndRadius(feld, const Radius.circular(0.5)), Paint()..color = da == null ? const Color(0x26000000) : const Color(0x33FFFFFF));
    if (da == null) {
      maleText(c, '?', feld.center, math.min(feld.height * 0.5, 6), const Color(0x662E241B), schrift: MSchriftFamilie.titel);
    } else if (!(z._zieht && z.gezogen && z._ding == da)) {
      _dingBild(c, da, feld.center, feld.width * 0.86, feld.height * 0.86);
    }
    final t = Rect.fromLTRB(feld.right + 1, r.top + 0.8, r.right - 0.8, r.bottom - 0.8);
    var g = math.max(1.8, 14.5 / z.einheit);
    // Lange Wörter bestimmen die Größe mit.
    final lang = b.text.split(' ').fold(0, (m, w) => math.max(m, w.length));
    g = math.min(g, t.width / math.max(5, lang) * 1.72);
    maleText(c, b.text, t.center, g, _tinte, breite: t.width, zeilen: math.max(2, (t.height / (g * 1.15)).floor()), zeile: 1.12, schrift: MSchriftFamilie.erzaehlung);
    final rr = RRect.fromRectAndRadius(r, const Radius.circular(0.5));
    if (fest) {
      final o = r.topRight + const Offset(-1.1, 1.1);
      c
        ..drawCircle(o, 1, Paint()..color = const Color(0xFF2F8A55))
        ..drawPath(Path()..moveTo(o.dx - 0.45, o.dy)..lineTo(o.dx - 0.1, o.dy + 0.38)..lineTo(o.dx + 0.5, o.dy - 0.4), Paint()..style = PaintingStyle.stroke..strokeWidth = 0.26..color = const Color(0xFFFFFFFF));
    }
    if (falsch) c.drawRRect(rr, Paint()..color = Color.fromRGBO(200, 55, 45, 0.22 + 0.12 * math.sin(z.zeit.value * 12)));
    if (an || falsch) c.drawRRect(rr.inflate(0.35), Paint()..style = PaintingStyle.stroke..strokeWidth = 0.55..color = falsch ? _rost : gold);
  }

  void _platz(Canvas c, Rect r, GeraeuscheSpiel s, String id) {
    final echt = id == GeraeuscheSpiel.echt, weg = !echt && s.vergeben(id), an = z._ding == id, g = math.min(math.max(1.7, 12.5 / z.einheit), r.height * 0.16), bild = Rect.fromLTRB(r.left, r.top, r.right, r.bottom - g * 2.5);
    if (an) {
      c.drawOval(Rect.fromCenter(center: bild.center, width: bild.width * 1.05, height: bild.height * 1.1), Paint()..blendMode = BlendMode.plus..shader = ui.Gradient.radial(bild.center, bild.longestSide * 0.55, const [Color(0x66FFD682), Color(0x00FFD682)]));
    }
    if (weg || z._zieht && z.gezogen && an) {
      c.drawOval(Rect.fromCenter(center: bild.center, width: bild.width * 0.6, height: bild.height * 0.5), Paint()..color = const Color(0x33000000));
    } else {
      final klingt = an && z._laut?.band == false, w = klingt ? 0.05 * math.sin(z.zeit.value * 34) * (1 - (z._stelle * 1.2).clamp(0, 1)) : 0.0;
      _dingBild(c, id, bild.center, bild.width * 0.84, bild.height * 0.84, dreh: w);
    }
    final name = echt ? l.handgriff_geraeusch_echt : s.ding(id)!.name;
    maleText(c, name, Offset(r.center.dx + 0.12, r.bottom - g * 1.2 + 0.16), g, const Color(0xCC000000), breite: r.width, zeilen: 2, zeile: 1.1);
    maleText(c, name, Offset(r.center.dx, r.bottom - g * 1.2), g, an ? gold : (weg ? const Color(0x99F3EAD6) : kreide), breite: r.width, zeilen: 2, zeile: 1.1);
  }

  void _dingBild(Canvas c, String id, Offset m, double b, double h, {double dreh = 0}) {
    c
      ..save()
      ..translate(m.dx, m.dy)
      ..rotate(dreh);
    if (id == GeraeuscheSpiel.echt) {
      final g = math.min(b, h * 1.3);
      Stift(c, 5).papier(eckPfad(Offset.zero, g, g * 0.68, 0.4), const Color(0xFFF7EFD9), h: 0.6);
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: g * 0.84, height: g * 0.52), const Radius.circular(0.4)), Paint()..style = PaintingStyle.stroke..strokeWidth = g * 0.035..color = const Color(0xFF2F8A55));
      c.drawPath(Path()..moveTo(-g * 0.17, 0)..lineTo(-g * 0.04, g * 0.13)..lineTo(g * 0.19, -g * 0.15), Paint()..style = PaintingStyle.stroke..strokeCap = StrokeCap.round..strokeWidth = g * 0.07..color = const Color(0xFF2F8A55));
    } else {
      final was = z._spiel.ding(id)!.was, f = fundstuecke[was] ?? fundstuecke['knopf']!;
      // Lange, schmale Sachen liegen schräg.
      final schmal = f.breite / f.hoehe > 2.6, w = schmal ? -0.5 : 0.0, breite = schmal ? f.breite * 0.88 + f.hoehe * 0.48 : f.breite, hoehe = schmal ? f.breite * 0.48 + f.hoehe * 0.88 : f.hoehe;
      c
        ..rotate(w)
        ..scale(math.min(b / breite, h / hoehe));
      maleFundstueck(c, was, samenAus(id));
    }
    c.restore();
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
