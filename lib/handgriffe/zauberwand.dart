import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/zauberwand.dart';
import 'handgriff.dart';
import 'rahmen.dart';
import 'zauberwand_spiel.dart';
import 'zustand.dart';

/// Bilderschrift, die mitspielt: ein Zeichen auf ein anderes ziehen und sehen, was die beiden miteinander zu tun haben ([ZauberSpiel]).
class Zauberwand extends StatefulWidget {
  const Zauberwand({super.key, required this.szene, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Zauberwand> createState() => _ZauberwandState();
}

class _ZauberwandState extends HandgriffZustand<Zauberwand> {
  late final _spiel = ZauberSpiel(widget.szene);

  /// Für Tests.
  ZauberSpiel get spiel => _spiel;
  Zauberplan get plan => _plan!;

  Zauberplan? _plan;
  Zaubermaler? _maler;
  Size? _groesse;
  Offset _zeiger = Offset.zero, _druck = Offset.zero;
  bool _zieht = false, _ende = false, _geuebt = false;
  double _weg = 0;
  int _stumm = 0;

  /// Was mit den Tasten schon versucht wurde.
  final _probiert = <(String, String)>{};
  (String, String)? _paar;

  @override
  void initState() {
    super.initState();
    Klang.instanz.musikWeichen(0.4, const Duration(milliseconds: 700));
    WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? lebe() : null);
  }

  @override
  void dispose() {
    Klang.instanz.musikWeichen(1, const Duration(milliseconds: 1200));
    _maler?.dispose();
    _spiel.dispose();
    super.dispose();
  }

  @override
  Offset get zeiger => _zeiger;

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel || _spiel.zeichen.isEmpty) return;
    final erst = _groesse == null;
    _groesse = pixel;
    final p = _plan = Zauberplan(frei, flaeche, _spiel.zeichen);
    _maler?.dispose();
    _maler = Zaubermaler(p, _spiel, dichte: math.min(einheit * math.min(dichte, 2.2), 2400 / flaeche.longestSide));
    if (erst) _zeiger = p.wand.center;
  }

  // ------------------------------------------------------------------- Finger

  Offset get _schwebt => zeigerSichtbar ? _zeiger : _zeiger - Offset(0, _plan!.hoch ? 4 : 2);

  int? _bei(Offset p, [double weit = 0.62]) {
    final q = _plan!;
    int? da;
    var nah = q.zelle * weit;
    for (final (i, r) in q.orte.indexed) {
      if (_spiel.zeichen[i].weg || (_zieht && i == _spiel.hand)) continue;
      final d = (r.center - p).distance;
      if (d < nah) (nah, da) = (d, i);
    }
    return da;
  }

  @override
  void druecke(Offset p) {
    _zeiger = _druck = p;
    _weg = 0;
    lebe();
  }

  @override
  void bewege(Offset p) {
    final von = _zeiger;
    _zeiger = p;
    lebe();
    if (!gedrueckt || _spiel.fertig || _zieht) return;
    _weg += (p - von).distance;
    if (_weg < 0.8) return;
    if (_bei(_druck) case final i?) {
      _spiel.nimm(i, _hoere);
      _zieht = true;
    }
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    _zeiger = p;
    lebe();
    final s = _spiel;
    if (s.fertig) return;
    if (_zieht) {
      final h = s.hand, i = _bei(_schwebt, 0.8) ?? _bei(p);
      _zieht = false;
      if (h == null) return;
      return i == null ? s.legeHin(_hoere) : s.ziehe(h, i, _hoere);
    }
    final i = _bei(p);
    if (i == null) return s.legeHin(_hoere);
    if (s.hand case final h?) _paar = (s.zeichen[h].bild, s.zeichen[i].bild);
    s.tippe(i, _hoere);
  }

  @override
  void verwerfe() {
    if (_zieht) _spiel.legeHin(_hoere);
    _zieht = false;
  }

  /// Nur mit Tasten: erst zu etwas, das sich nehmen lässt, dann reihum zu allem, worauf man es noch nicht gezogen hat.
  void _folge() {
    if (!zeigerSichtbar) return;
    final s = _spiel, q = _plan!;
    if (s.fertig) return;
    final h = s.hand;
    if (h == null) {
      final n = s.naechstes;
      if (n != null) _zeiger = q.orte[n.$2 ?? n.$3].center;
      return;
    }
    final offen = [
      for (final (i, z) in s.zeichen.indexed)
        if (i != h && !z.weg && z.bild != s.zeichen[h].bild && !_probiert.contains((s.zeichen[h].bild, z.bild))) i,
    ];
    double weit(int i) => (q.orte[i].center - q.orte[h].center).distance;
    if (offen.isNotEmpty) {
      _zeiger = q.orte[offen.reduce((a, b) => weit(b) < weit(a) ? b : a)].center;
    } else if (s.naechstes case final n?) {
      _zeiger = q.orte[n.$3].center;
    }
  }

  bool _tastatur(KeyEvent e) {
    if (e is KeyDownEvent && !zeigerSichtbar && handgriffDruck.contains(e.logicalKey)) {
      setState(() => zeigerSichtbar = true);
      _folge();
    }
    return verarbeiteTaste(e);
  }

  // -------------------------------------------------------------------- Klang

  void _klinge(String n, double laut, [double hoehe = 1, int nach = 0]) => Klang.instanz.spiele(n, laut: laut, tonhoehe: hoehe, nach: Duration(milliseconds: nach), spuerbar: false);

  void _toene(String bild) {
    switch (bild) {
      case 'zwiebel_klein':
        _klinge('hand_messer', 0.55);
      case 'auge_weint':
        _klinge('hand_platsch', 0.25, 1.5, 200);
      case 'haende_mehl':
        _klinge('hand_koerner', 0.5, 1.2);
      case 'haende_wasser' || 'topf_voll':
        _klinge('hand_giesst', 0.5);
      case 'haende_beides' || 'teig':
        _klinge('hand_teig', 0.6);
      case 'ofen_brot':
        _klinge('tuer', 0.3, 1.3);
        _klinge('hand_feuer', 0.35, 1, 300);
      case 'ofen_aus':
        _klinge('tuer', 0.3, 1.4);
        _klinge('hand_zisch', 0.4, 1, 260);
      case 'ofen_sand':
        _klinge('tuer', 0.3, 1.4);
        _klinge('hand_koerner', 0.6, 0.8, 450);
      case 'bluete':
        _klinge('regung_seide', 0.5);
      case 'bein_tritt':
        _klinge('hand_tuch', 0.4, 1.3);
      case 'korb_voll':
        _klinge('regung_stoff', 0.5);
      case 'korb_tanzt':
        _klinge('hand_schellen', 0.4);
      case 'schilf_hoch':
        _klinge('hand_pinsel', 0.5);
      case 'sonne_weg':
        _klinge('hand_rad', 0.4, 0.8);
      case 'brot_krume' || 'mund_kaut':
        _klinge('hand_spaene', 0.4);
      case 'tuer':
        _klinge('klopfen', 0.5);
      case 'tuer_auf':
        _klinge('klopfen', 0.5);
        _klinge('tuer', 0.4, 1, 350);
      default:
        _klinge('regung_glas', 0.2);
    }
  }

  void _hoere(Zaubersagt was) {
    final l = L.of(context), s = _spiel;
    switch (was) {
      case Zaubersagt.nimmt:
        Haptics.selection();
        _klinge('hand_kratzen', 0.35, 1.2);
        _folge();
      case Zaubersagt.legt:
        _klinge('knopf', 0.2, 0.7);
        _folge();
      case Zaubersagt.passt:
        Haptics.medium();
        _geuebt = true;
        _toene(s.zeichen[s.ziel].bild);
        final r = s.regel!;
        if (r.zeile > 0 && r.getan == r.mal) _klinge('stift', 0.4, 1, 350);
        if (r.text.isNotEmpty) melde(r.text);
        ruheTasten();
        _folge();
      case Zaubersagt.nichts:
        Haptics.light();
        _geuebt = true;
        _klinge('knopf', 0.3, 0.6);
        final alle = [for (final x in widget.szene.liste('stumm')) x.text('text')];
        if (_paar case final p?) _probiert.add(p);
        melde(alle.isEmpty ? l.handgriff_zauberwand_nichts : alle[_stumm++ % alle.length]);
        _folge();
      case Zaubersagt.ansehen:
        Haptics.selection();
        _klinge('hand_kratzen', 0.2, 1.5);
        melde(s.zeichen[s.ziel].text);
        _folge();
      case Zaubersagt.tipp:
        _klinge('regung_glas', 0.3, 1.3);
        melde(s.naechstes?.$2 == null ? l.handgriff_zauberwand_tippen : l.handgriff_zauberwand_tipp);
      case Zaubersagt.geschafft:
        Haptics.medium();
        _klinge('erfolg', 0.4);
        ruheTasten();
    }
  }

  void _tipp() {
    _zieht = false;
    _spiel.tipp(_hoere);
    setState(() {});
    lebe();
  }

  // ---------------------------------------------------------------------- Uhr

  @override
  bool schritt(double dt) {
    final s = _spiel;
    if (_plan == null || s.zeichen.isEmpty) return true;
    (int, bool) merke() => (s.erledigt, s.seitEnde > 1.8);
    final vorher = merke();
    s.schritt(dt, _hoere);
    if (vorher != merke()) setState(() {});
    return true;
  }

  void _fertig() {
    if (widget.szene.text('ende').isEmpty) return widget.onFertig(_spiel.ergebnis);
    setState(() => _ende = true);
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), g = MediaQuery.sizeOf(context), s = _spiel;
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: widget.szene.text('auftrag', l.handgriff_zauberwand_auftrag),
      onZurueck: widget.onZurueck,
      onTipp: s.fertig ? null : _tipp,
      onTaste: _tastatur,
      stand: '${s.erledigt}/${s.zeilen.length}',
      meldungUnten: g.height > g.width * 0.9 ? null : Zauberplan.teil,
      meldung: meldung ?? (_geuebt || s.fertig ? null : l.handgriff_zauberwand_anfang),
      fertig: s.fertig && s.seitEnde > 1.8 ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('zauberwand-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(s.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('zauberwand-flaeche'), maler: () => _Maler(this)),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _ZauberwandState z;

  @override
  void paint(Canvas c, Size size) {
    final s = z._spiel, t = z.zeit.value;
    if (s.zeichen.isEmpty || z._maler == null) return;
    final m = z._maler!, zieht = z._zieht && s.hand != null;
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit)
      ..drawImageRect(m.grund, Offset.zero & Size(m.grund.width.toDouble(), m.grund.height.toDouble()), Offset.zero & z._plan!.g, Paint()..filterQuality = FilterQuality.medium);
    m
      ..wand(c, t, zieht: zieht ? z._schwebt : null, ueber: zieht ? z._bei(z._schwebt, 0.8) : null)
      ..heft(c, t);
    if (zieht) m.inDerHand(c, t, z._schwebt);
    maleEffekte(c, z.effekte, t);
    if (z.zeigerSichtbar) maleZeiger(c, z._zeiger);
    c.restore();
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
