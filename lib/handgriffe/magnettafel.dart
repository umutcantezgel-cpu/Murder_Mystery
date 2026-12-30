import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../ermittlung/bausteine.dart' show Sprecher;
import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/magnettafel.dart';
import 'bild/mime.dart';
import 'bild/stift.dart' show rastere;
import 'handgriff.dart';
import 'magnettafel_spiel.dart';
import 'rahmen.dart';
import 'zustand.dart';

/// Zettel mit Magneten zurück an ihre Tafel hängen ([MagnettafelSpiel]).
class Magnettafel extends StatefulWidget {
  const Magnettafel({super.key, required this.szene, this.leute, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final Sprecher? Function(String id)? leute;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Magnettafel> createState() => _MagnettafelState();
}

class _MagnettafelState extends HandgriffZustand<Magnettafel> {
  late final _spiel = MagnettafelSpiel(widget.szene);

  /// Für Tests.
  MagnettafelSpiel get spiel => _spiel;
  Tafelplan get plan => _plan!;
  Offset ort(int i) => _ort[i];

  Tafelplan? _plan;
  Size? _groesse;
  double _dichte = 2;
  ui.Image? _raum, _tafel;
  Mime? _wer, _taenzer;
  final _bilder = <int, ui.Image>{};
  Offset _zeiger = Offset.zero;
  bool _begonnen = false, _ende = false;

  /// Wo jeder Zettel gerade zu sehen ist, wie schief und wie groß. Alles gleitet dorthin, wo es hinsoll.
  late final _ort = List.filled(_spiel.zettel.length, Offset.zero), _winkel = List.filled(_spiel.zettel.length, 0.0), _mass = List.filled(_spiel.zettel.length, 1.0);

  /// Wer unten an welcher Stelle liegt.
  late final List<int?> _unten = [..._spiel.boden, for (var i = _spiel.boden.length; i < _spiel.zettel.length; i++) null];
  int? _hand, _zieht, _gewaehlt;
  Offset _griff = Offset.zero;
  double _nein = 0, _freut = 0, _stoss = 0, _da = 0, _ueber = 1;
  Haltung? _von, _letzte;
  String _zuletzt = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? lebe() : null);
  }

  @override
  void dispose() {
    _wegDamit();
    _spiel.dispose();
    super.dispose();
  }

  void _wegDamit() {
    _wer?.dispose();
    _taenzer?.dispose();
    for (final b in [?_raum, ?_tafel, ..._bilder.values]) {
      b.dispose();
    }
    _bilder.clear();
  }

  @override
  Object? get getippt => _spiel.glimmt;

  @override
  Object? dingBei(Offset p) => _gewaehlt != null ? _platzBei(p) : [for (var i = _spiel.zettel.length - 1; i >= 0; i--) if (_trifft(i, p) && !_spiel.haengt(i)) i].firstOrNull;

  @override
  Offset get zeiger => _zeiger;

  LookDef _look(String feld) => widget.leute?.call(widget.szene.text(feld))?.look ?? const LookDef();

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel) return;
    _groesse = pixel;
    final p = _plan = Tafelplan(frei, flaeche, _spiel.zettel.length, _spiel.boden.length), d = _dichte = math.min(dichte, 2.0);
    if (!_begonnen) _zeiger = p.liegt(0).$1;
    _wegDamit();
    _wer = Mime(_look('wer'), p.breite, einheit * d);
    _taenzer = Mime(_look('tanzt'), p.breite, einheit * d);
    ui.Image bild(void Function(Canvas c) male) => rastere(pixel * d, (c) {
      c.scale(einheit * d);
      male(c);
    });
    _raum = bild((c) => Tafelmaler.raum(c, p, ''));
    _tafel = bild((c) => Tafelmaler.tafel(c, p, [for (final z in _spiel.zettel) (z.um, z.spur)], ''));
    for (var i = 0; i < _ort.length; i++) {
      final (o, w, m) = _soll(i);
      _ort[i] = o;
      _winkel[i] = w;
      _mass[i] = m;
    }
  }

  ui.Image _zettelbild(int i) => _bilder[i] ??= () {
    final g = _plan!.zettel, m = einheit * _dichte * 1.1, z = _spiel.zettel[i];
    return rastere(Size(g.width + 3, g.height + 3) * m, (c) {
      c
        ..scale(m)
        ..translate(g.width / 2 + 1.5, g.height / 2 + 1.5);
      Tafelmaler.zettel(c, g, z.text, z.bild, i);
    });
  }();

  /// Wo Zettel [i] hingehört: in die Hand, an die Tafel oder auf den Boden.
  (Offset, double, double) _soll(int i) {
    final p = _plan!, s = _spiel;
    if (_hand == i) {
      final o = _zeiger + _griff;
      return (_zieht == null ? o : Offset.lerp(o, p.platz(_zieht!).center, 0.8)!, _zieht == null ? 0.05 : 0, 1.04);
    }
    if (s.platz[i] case final n?) {
      final o = p.platz(n).center, r = s.rutsch[i];
      if (r <= 0) return (o, 0, 1);
      // Der falsche rutscht bis zum Boden, der richtige beim Tanzen nur so weit, dass man ihn noch erwischt.
      return n == i ? (o + Offset(0.5 * math.sin(r * 14), r * math.min(p.zettel.height * 1.15, 9)), 0.3 * r * (i.isEven ? 1 : -1), 1) : (o + Offset(0.6 * math.sin(r * 16), math.pow(r, 1.7) * (p.kante - o.dy)), 0.22 * math.sin(r * 9), 1);
    }
    final (o, w) = p.liegt(math.max(0, _unten.indexOf(i)));
    return (o, w + (_gewaehlt == i ? -w : 0), p.unten * (_gewaehlt == i ? 1.08 : 1));
  }

  // ------------------------------------------------------------------- Finger

  bool _trifft(int i, Offset p) {
    final g = _plan!.zettel * _mass[i], d = p - _ort[i], rand = _spiel.tanzt ? 1.4 : 0.6;
    return d.dx.abs() < g.width / 2 + rand && d.dy.abs() < g.height / 2 + rand;
  }

  /// Der freie Platz unter [p], sonst nichts.
  int? _platzBei(Offset p, {double weit = 0.62}) {
    for (var i = 0; i < _spiel.zettel.length; i++) {
      final r = _plan!.platz(i), d = p - r.center;
      if (_spiel.auf(i) == null && d.dx.abs() < r.width * weit && d.dy.abs() < math.max(r.height * weit, 2.6)) return i;
    }
    return null;
  }

  @override
  void druecke(Offset p) {
    _zeiger = p;
    if (!_begonnen) setState(() => _begonnen = true);
    lebe();
    final s = _spiel, n = s.zettel.length;
    if (s.geschafft) return;
    if (s.tanzt) {
      // Was am weitesten unten ist, ist am dringendsten.
      final da = [for (var i = 0; i < n; i++) if (s.platz[i] != null && s.rutsch[i] > 0 && _trifft(i, p)) i]..sort((a, b) => s.rutsch[b].compareTo(s.rutsch[a]));
      if (da.isNotEmpty) return _hoere(s.halte(da.first), da.first);
    }
    for (var i = n - 1; i >= 0; i--) {
      if (!_trifft(i, p) || !s.nimm(i)) continue;
      if (!_unten.contains(i)) _unten[_unten.indexOf(null)] = i;
      _hand = i;
      _griff = finger ? Offset(0, -_plan!.zettel.height * 0.4) : _ort[i] - p;
      Haptics.selection();
      Klang.instanz.spiele('zettel', laut: 0.4, spuerbar: false);
      return;
    }
  }

  @override
  void bewege(Offset p) {
    _zeiger = p;
    lebe();
    if (_hand == null) return;
    final n = gezogen ? _platzBei(p + _griff) : null;
    if (n != _zieht) {
      _zieht = n;
      if (n != null) {
        Haptics.selection();
        Klang.instanz.spiele('hand_beschlag', laut: 0.3, tonhoehe: 1.4, spuerbar: false);
      }
    }
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    final h = _hand, n = _zieht;
    _hand = _zieht = null;
    lebe();
    if (h != null && n != null) return _haenge(h, n);
    if (h != null) {
      _gewaehlt = kurz && _gewaehlt != h ? h : null;
      return;
    }
    // Erst den Zettel antippen, dann den Platz.
    if (_gewaehlt case final g? when kurz) {
      if (_platzBei(p) case final n?) _haenge(g, n);
    }
  }

  @override
  void verwerfe() => _hand = _zieht = null;

  void _haenge(int i, int n) {
    _gewaehlt = null;
    _hoere(_spiel.haenge(i, n), i);
  }

  /// Beim Tanzen hält eine einzige Taste immer den Zettel, der es am nötigsten hat.
  bool _taste(KeyEvent e) {
    if (_spiel.tanzt && handgriffDruck.contains(e.logicalKey)) {
      if (e is KeyDownEvent) _hoere(_spiel.halte(), 0);
      return true;
    }
    return verarbeiteTaste(e);
  }

  void _sagt(String t) => melde(t, wer: widget.szene.text('wer'));

  void _hoere(Tafelding? was, int i) {
    if (was == null) return;
    final l = L.of(context), k = Klang.instanz, s = _spiel, w = widget.szene;
    void klinge(String n, double laut, [double hoehe = 1]) => k.spiele(n, laut: laut, tonhoehe: hoehe, spuerbar: false);
    if (s.platz[i] == i && _unten.contains(i) && was != Tafelding.stoss) _unten[_unten.indexOf(i)] = null;
    switch (was) {
      case Tafelding.sitzt:
        Haptics.light();
        klinge('hand_beschlag', 0.7);
        zeigeEffekt(_plan!.platz(i).center, funkeln: true);
        _freut = 1.3;
        final t = s.zettel[i].gut;
        t.isEmpty || s.tanzt ? melde(null) : _sagt(t);
      case Tafelding.rutscht:
        Haptics.medium();
        klinge('hand_beschlag', 0.5, 0.9);
        klinge('hand_kratzen', 0.4);
        _nein = 1.6;
        final t = s.zettel[i].falsch;
        _sagt(t.isEmpty ? l.handgriff_magnettafel_falsch : t);
      case Tafelding.besetzt:
        klinge('regung_taste', 0.4);
      case Tafelding.liegt:
        Haptics.light();
        klinge('hand_eisen', 0.35, 1.4);
        if (!_unten.contains(i)) _unten[_unten.indexOf(null)] = i;
      case Tafelding.tanz:
        Haptics.light();
        klinge('hand_beschlag', 0.7);
        zeigeEffekt(_plan!.platz(i).center, funkeln: true);
        _sagt(w.text('tanz', l.handgriff_magnettafel_tanz));
      case Tafelding.stoss:
        Haptics.medium();
        _stoss = 1;
        klinge('tisch_kuebel', 0.5, 0.8);
        klinge('hand_beschlag', 0.25, 1.3);
        return;
      case Tafelding.gehalten:
        Haptics.selection();
        klinge('hand_beschlag', 0.45, 1.15);
      case Tafelding.vorbei:
        melde(l.handgriff_magnettafel_noch);
      case Tafelding.fertig:
        Haptics.heavy();
        klinge('erfolg', 0.8);
        _freut = 9;
        final t = w.text('haengt');
        t.isEmpty ? melde(null) : _sagt(t);
        ruheTasten();
    }
    setState(() {});
    lebe();
  }

  void _tipp() {
    if (!_begonnen) setState(() => _begonnen = true);
    final l = L.of(context), s = _spiel, tanzt = s.tanzt, da = s.glimmt, was = s.tipp();
    _hand = _zieht = _gewaehlt = null;
    melde(tanzt ? l.handgriff_magnettafel_tipp_halt : l.handgriff_magnettafel_tipp_paar);
    if (was != null) _hoere(was, da ?? 0);
    setState(() {});
    lebe();
  }

  // ---------------------------------------------------------------- Uhr, Leute

  (String, Haltung) get _wie {
    final m = _wer!, t = zeit.value, s = _spiel;
    if (_freut > 0 && s.geschafft) return ('jubel', jubel(m, t));
    if (s.tanzt) return ('schreck', schlaegtDieHaendeZusammen(m, t));
    if (_nein > 0) return ('nein', nein(m, t));
    if (_freut > 0) return ('froh', ruhe(m, t)..nick = 0.9 * math.sin(t * 9)..miene = 'froh');
    return ('zaehlt', zaehltNach(m, t));
  }

  Haltung get _haltung {
    final (_, h) = _wie;
    return _von == null || _ueber >= 1 ? h : Haltung.mische(_von!, h, Curves.easeInOut.transform(_ueber));
  }

  @override
  bool schritt(double dt) {
    if (_plan == null) return true;
    final s = _spiel, stand = s.stand, tanzte = s.tanzt, zu = s.fertig;
    if (s.schritt(dt) case (final was, final i)) _hoere(was, i);
    _nein = math.max(0, _nein - dt);
    _freut = math.max(0, _freut - dt);
    _stoss = math.max(0, _stoss - dt * 4);
    _da += ((s.tanzt ? 1 : 0) - _da) * (1 - math.exp(-dt * 6));
    for (var i = 0; i < _ort.length; i++) {
      final (o, w, m) = _soll(i);
      final schnell = _hand == i ? 34 : (s.platz[i] != null && s.rutsch[i] > 0 ? 40 : 15), k = 1 - math.exp(-dt * schnell);
      _ort[i] += (o - _ort[i]) * k;
      _winkel[i] += (w - _winkel[i]) * k;
      _mass[i] += (m - _mass[i]) * k;
    }
    final (name, _) = _wie;
    if (name != _zuletzt) {
      _von = _zuletzt.isEmpty ? null : _letzte;
      _ueber = 0;
      _zuletzt = name;
    }
    _ueber = math.min(1, _ueber + dt / 0.24);
    _letzte = _haltung;
    if (stand != s.stand || tanzte != s.tanzt || zu != s.fertig) setState(() {});
    return true;
  }

  void _fertig() => widget.szene.text('ende').isEmpty ? widget.onFertig(_spiel.ergebnis) : setState(() => _ende = true);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), g = MediaQuery.sizeOf(context), s = _spiel;
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: s.geschafft ? '' : (s.tanzt ? l.handgriff_magnettafel_tanz : widget.szene.text('auftrag', l.handgriff_magnettafel_auftrag)),
      stand: '${s.stand} / ${s.zettel.length}',
      onZurueck: widget.onZurueck,
      onTipp: s.geschafft || s.selbst ? null : mitTipp(_tipp),
      onTaste: _taste,
      meldungUnten: g.height > g.width * 0.9 ? null : Tafelplan.teil(g),
      meldung: meldung ?? (_begonnen ? null : widget.szene.text('anfang', l.handgriff_magnettafel_hilfe)),
      fertig: s.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('magnettafel-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(s.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('magnettafel-flaeche'), maler: () => _Maler(this)),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _MagnettafelState z;

  @override
  void paint(Canvas c, Size size) {
    final s = z._spiel, p = z._plan!, t = z.zeit.value, fein = Paint()..filterQuality = FilterQuality.medium, ganz = Offset.zero & (size / z.einheit);
    Rect voll(ui.Image b) => Rect.fromLTWH(0, 0, b.width.toDouble(), b.height.toDouble());
    void bild(ui.Image b) => c.drawImageRect(b, voll(b), ganz, fein);
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit);
    bild(z._raum!);

    // Wer dasteht, steht hinter der Fußleiste und ein wenig hinter der Tafel.
    c
      ..save()
      ..clipRect(Rect.fromLTRB(0, 0, p.g.width, p.kante - 1.4));
    void figur(Mime m, Haltung h, double weg) {
      if (weg.abs() < p.breite * 1.3) m.male(c, Offset(p.steht.dx - p.breite / 2 + weg, p.steht.dy - p.breite * Mime.hoehe * 0.86), p.breite, h);
    }

    figur(z._wer!, z._haltung, p.breite * 1.3 * z._da);
    if (z._da > 0.01) figur(z._taenzer!, tanzt(z._taenzer!, t, (s.tanz / MagnettafelSpiel.takt) % 1), p.breite * 1.3 * (1 - z._da));
    c.restore();

    final stoss = Offset(-math.sin(z._stoss * math.pi * 3) * z._stoss * 0.9, 0);
    c
      ..save()
      ..translate(stoss.dx, 0);
    bild(z._tafel!);
    if (s.glimmt case final i?) _rahmen(c, p.platz(i).inflate(0.5), t);
    if (z._gewaehlt != null || z._hand != null) {
      for (var i = 0; i < s.zettel.length; i++) {
        if (s.auf(i) == null) _rahmen(c, p.platz(i), t, a: z._zieht == i ? 1 : 0.35);
      }
    }
    final hand = z._hand, oben = [for (var i = 0; i < s.zettel.length; i++) if (s.platz[i] != null && i != hand) i]..sort((a, b) => s.rutsch[a].compareTo(s.rutsch[b]));
    for (final i in oben) {
      _zettel(c, i, t, eilig: s.tanzt && s.rutsch[i] > 0);
    }
    c.restore();
    for (var i = 0; i < s.zettel.length; i++) {
      if (s.platz[i] == null && i != hand) _zettel(c, i, t, leuchtet: s.glimmt == i || z._gewaehlt == i);
    }
    if (hand != null) _zettel(c, hand, t, leuchtet: z._zieht != null);
    if (z.zeigerSichtbar && !s.geschafft) maleZeiger(c, z._zeiger, an: z.dingBei(z._zeiger) != null);
    maleEffekte(c, z.effekte, t);
    c.restore();
  }

  void _rahmen(Canvas c, Rect r, double t, {double a = 1}) => c.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(0.5)), Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 0.5
    ..color = Color.fromRGBO(140, 240, 155, a * (0.7 + 0.3 * math.sin(t * 6))));

  void _zettel(Canvas c, int i, double t, {bool leuchtet = false, bool eilig = false}) {
    final b = z._zettelbild(i), g = z._plan!.zettel, m = z._mass[i];
    c
      ..save()
      ..translate(z._ort[i].dx, z._ort[i].dy)
      ..rotate(z._winkel[i])
      ..scale(m);
    if (z._hand == i) c.drawRect(Rect.fromCenter(center: const Offset(0.9, 1.5), width: g.width, height: g.height), Paint()..color = const Color(0x44000000));
    c.drawImageRect(b, Rect.fromLTWH(0, 0, b.width.toDouble(), b.height.toDouble()), Rect.fromCenter(center: Offset.zero, width: g.width + 3, height: g.height + 3), Paint()..filterQuality = FilterQuality.medium);
    if (leuchtet || eilig) {
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: g.width + 0.4, height: g.height + 0.4), const Radius.circular(0.4)), Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = eilig ? 0.8 : 0.6
        ..color = eilig ? Color.fromRGBO(255, 176, 66, 0.7 + 0.3 * math.sin(t * 14)) : const Color(0xDD8CF09B));
    }
    c.restore();
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
