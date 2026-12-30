import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../ermittlung/bausteine.dart' show Sprecher;
import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/krapfen.dart';
import 'bild/mime.dart';
import 'bild/stift.dart' show rastere;
import 'handgriff.dart';
import 'krapfen_spiel.dart';
import 'rahmen.dart';
import 'zustand.dart';

/// Eine Reihe Krapfen aufessen, nur nicht den mit dem Senf ([KrapfenSpiel]).
class KrapfenEssen extends StatefulWidget {
  const KrapfenEssen({super.key, required this.szene, this.leute, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final Sprecher? Function(String id)? leute;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<KrapfenEssen> createState() => _KrapfenEssenState();
}

class _KrapfenEssenState extends HandgriffZustand<KrapfenEssen> {
  late final _spiel = KrapfenSpiel(widget.szene);

  /// Für Tests.
  KrapfenSpiel get spiel => _spiel;
  Krapfenplan get plan => _plan!;

  Krapfenplan? _plan;
  Size? _groesse;
  ui.Image? _raum, _tisch;
  final _bilder = <String, ui.Image>{};
  Mime? _mime;

  Offset _zeiger = Offset.zero;
  bool _begonnen = false, _ende = false;

  /// Welchen man gerade zieht. Der ganz vorn zählt auch.
  int? _zieht;
  Offset _griff = Offset.zero;
  bool _vorn = false;

  late final _ort = List<Offset>.filled(_spiel.reihe.length, Offset.zero), _gross = List<double>.filled(_spiel.reihe.length, 0);
  double _heikel = 0, _lacht = 0, _druck = 0, _kruemel = 9, _da = 1, _geschoben = 0;
  int _liegt = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? lebe() : null);
  }

  @override
  void dispose() {
    _raeume();
    _spiel.dispose();
    super.dispose();
  }

  void _raeume() {
    _raum?.dispose();
    _tisch?.dispose();
    for (final b in _bilder.values) {
      b.dispose();
    }
    _bilder.clear();
    _mime?.dispose();
  }

  @override
  Object? get getippt => _spiel.glimmt;

  @override
  Object? dingBei(Offset p) => _bei(p);

  @override
  Offset get zeiger => _zeiger;

  LookDef get _look {
    final a = widget.szene['aussehen'];
    return a is Map ? LookDef.fromJson(a.cast<String, dynamic>()) : widget.leute?.call(widget.szene.text('wer'))?.look ?? const LookDef();
  }

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel) return;
    _groesse = pixel;
    _raeume();
    final p = _plan = Krapfenplan(frei, flaeche, _spiel.reihe.length), k = einheit * math.min(dichte, 2.0), look = _look;
    _raum = rastere(flaeche * k, (c) {
      c.scale(k);
      Krapfenmaler.raum(c, p);
    });
    _tisch = rastere(flaeche * k, (c) {
      c.scale(k);
      Krapfenmaler.tisch(c, p);
    });
    for (final x in _spiel.reihe) {
      _bilder[x.id] ??= Krapfenmaler.bild(x.id, k * p.gross / 10);
    }
    _mime = Mime(look, p.breit, k, haut: Color(0xFF000000 | (int.tryParse(look.skin.replaceFirst('#', ''), radix: 16) ?? 0xE0B89A)));
    for (var i = 0; i < _ort.length; i++) {
      _ort[i] = _soll(i);
      _gross[i] = _spiel.vorn == i ? p.gross : p.klein;
    }
    if (!_begonnen) _zeiger = p.platz(_erster);
  }

  int get _erster => _spiel.senf == 0 ? 1 : 0;
  Offset _soll(int i) => _spiel.vorn == i ? _plan!.serviette : _plan!.platz(i);

  int? _bei(Offset p) {
    final v = _spiel.vorn;
    if (v != null && (p - _plan!.serviette).distance < _plan!.gross * 0.62) return v;
    for (var i = 0; i < _ort.length; i++) {
      if (!_spiel.inDerReihe(i)) continue;
      final d = p - _plan!.platz(i);
      if (d.dx.abs() < _plan!.weite * 0.52 && d.dy.abs() < 6.4) return i;
    }
    return null;
  }

  @override
  void druecke(Offset p) {
    _zeiger = p;
    if (!_begonnen) setState(() => _begonnen = true);
    lebe();
    if (_spiel.scharf != null || _spiel.geschafft) return;
    final i = _bei(p);
    _zieht = i;
    _vorn = i != null && i == _spiel.vorn;
    if (i == null) return;
    _griff = _ort[i] - p;
    _spiel.hand = i;
    if (!_vorn) Haptics.selection();
  }

  @override
  void bewege(Offset p) {
    _zeiger = p;
    if (_zieht == null) {
      // Schon wer mit dem Finger darüberfährt, sieht es jemandem an.
      if (!gedrueckt) _spiel.hand = _bei(p);
      return;
    }
    lebe();
    if (!_vorn || _spiel.bisse[_zieht!] == 0) _ort[_zieht!] = p + _griff;
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    _zeiger = p;
    lebe();
    final i = _zieht;
    _zieht = null;
    _spiel.hand = null;
    if (i == null) {
      // Wer jemanden antippt, bekommt die Hinweise noch einmal.
      if (kurz && p.dy < _plan!.tisch && (p.dx - _plan!.wer).abs() < _plan!.breit * 0.5) melde(widget.szene.text('anfang'));
      return;
    }
    if (_vorn) {
      kurz || (_ort[i] - _plan!.serviette).distance < _plan!.gross * 0.5 ? _hoere(_spiel.beiss(), wer: i) : _hoere(_spiel.leg());
    } else if (kurz || (_ort[i] - _plan!.serviette).distance < _plan!.gross * 0.8 || (_ort[i] - _plan!.platz(i)).distance > 14) {
      if (_spiel.nimm(i) case final was?) {
        _hoere(was, wer: i);
      } else if (_spiel.vorn != null) {
        // Erst aufessen, was angebissen ist.
        melde(L.of(context).handgriff_krapfen_erst);
      }
    }
  }

  @override
  void verwerfe() {
    _zieht = null;
    _spiel.hand = null;
  }

  void _hoere(Krapfending? was, {int? wer}) {
    if (was == null) return;
    final k = Klang.instanz, w = widget.szene;
    void klinge(String n, double laut, [double hoehe = 1]) => k.spiele(n, laut: laut, tonhoehe: hoehe, spuerbar: false);
    void sage(String t) => t.isEmpty ? null : melde(t);
    void bissen() {
      Haptics.light();
      klinge('hand_teig', 0.7, 0.9 + 0.1 * _spiel.gegessen % 3);
      _druck = 1;
      _kruemel = 0;
      _liegt += 5;
    }

    switch (was) {
      case Krapfending.vor || Krapfending.zurueck:
        klinge('regung_seide', 0.4);
      case Krapfending.gebissen:
        bissen();
      case Krapfending.gegessen:
        bissen();
        if (wer != null) sage(_spiel.reihe[wer].text);
      case Krapfending.senf:
        bissen();
        Haptics.heavy();
        klinge('hand_zisch', 0.6);
        klinge('eigen_kicher', 0.9, 1.15);
        sage(w.text('pech'));
      case Krapfending.neu:
        klinge('tisch_blech', 0.5);
        _da = 0;
        _liegt = 0;
        sage(w.text('neu'));
      case Krapfending.uebrig:
        bissen();
        klinge('erfolg', 0.3);
        zeigeEffekt(_plan!.platz(_spiel.senf), funkeln: true);
        sage(w.text('uebrig'));
        ruheTasten();
      case Krapfending.fertig:
        break;
    }
    setState(() {});
    lebe();
  }

  void _tipp() {
    if (!_begonnen) setState(() => _begonnen = true);
    final l = L.of(context), v = _spiel.vorn, war = _spiel.glimmt, was = _spiel.tipp();
    if (was == null && _spiel.glimmt != null) melde(l.handgriff_krapfen_tipp);
    _hoere(was, wer: v ?? war);
    setState(() {});
    lebe();
  }

  @override
  bool schritt(double dt) {
    if (_plan == null) return true;
    final s = _spiel, p = _plan!, zu = s.fertig;
    _hoere(s.schritt(dt));
    double hin(double von, double bis, double je) => von + (bis - von) * (1 - math.exp(-dt * je));
    for (var i = 0; i < _ort.length; i++) {
      final zieht = _zieht == i && !_vorn;
      if (_zieht != i || (_vorn && s.bisse[i] > 0)) _ort[i] = Offset.lerp(_ort[i], _soll(i), 1 - math.exp(-dt * 11))!;
      _gross[i] = hin(_gross[i], s.vorn == i ? p.gross : (zieht ? p.klein * 1.18 : p.klein), 10);
    }
    _heikel = hin(_heikel, s.heikel ? 1 : 0, s.heikel ? 5 : 3);
    _lacht = hin(_lacht, s.scharf != null || s.geschafft ? 1 : 0, 6);
    _druck = hin(_druck, 0, 9);
    _kruemel += dt;
    _da = hin(_da, 1, 4);
    _geschoben = hin(_geschoben, s.geschafft ? 1 : 0, 3);
    if (zu != s.fertig) setState(() {});
    return true;
  }

  void _fertig() => widget.szene.text('ende').isEmpty ? widget.onFertig(_spiel.ergebnis) : setState(() => _ende = true);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), g = MediaQuery.sizeOf(context), s = _spiel;
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: widget.szene.text('auftrag', l.handgriff_krapfen_auftrag),
      stand: '${s.gegessen} / ${s.reihe.length - 1}',
      onZurueck: widget.onZurueck,
      onTipp: s.geschafft ? null : mitTipp(_tipp),
      onTaste: verarbeiteTaste,
      meldungUnten: g.height > g.width * 0.9 ? null : Krapfenplan.teil(g),
      // Die Hinweise bleiben stehen, bis der erste gegessen ist.
      meldung: meldung ?? (s.gegessen == 0 || !_begonnen ? widget.szene.text('anfang', l.handgriff_krapfen_hilfe) : null),
      fertig: s.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('krapfen-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(s.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('krapfen-flaeche'), maler: () => _Maler(this)),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _KrapfenEssenState z;

  static void _ganz(Canvas c, ui.Image b, Size g) => c.drawImageRect(b, Rect.fromLTWH(0, 0, b.width.toDouble(), b.height.toDouble()), Offset.zero & g, Paint()..filterQuality = FilterQuality.medium);

  @override
  void paint(Canvas c, Size size) {
    final s = z._spiel, p = z._plan!, t = z.zeit.value, m = z._mime!, b = p.breit;
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit);
    _ganz(c, z._raum!, p.g);
    // Die Hände liegen auf der Tischkante.
    final o = Offset(p.wer - b / 2, p.tisch - m.imBild(Offset(50, m.masse.schulterY + 24), Offset.zero, b).dy);
    c
      ..save()
      ..clipRect(Rect.fromLTRB(0, 0, p.g.width, p.tisch + 3));
    m.male(c, o, b, Krapfenmaler.miene(m, t, heikel: z._heikel, lacht: z._lacht, staunt: s.geschafft));
    c.restore();
    _ganz(c, z._tisch!, p.g);
    if (z._liegt > 0) Krapfenmaler.kruemel(c, p.serviette + Offset(0, p.gross * 0.1), p.gross, z._liegt, seit: z._kruemel);
    final herein = Offset((1 - z._da) * -p.g.width, 0);
    void einer(int i) {
      final k = s.reihe[i], vorn = s.vorn == i;
      var wo = z._ort[i];
      if (!vorn && z._zieht != i) wo += herein;
      if (s.geschafft) wo += Offset(0, -0.5 * math.sin(t * 5).abs());
      if (s.vorn == i && s.scharf != null) wo += Offset(0.5 * math.sin(t * 38) * math.max(0, 1 - s.scharf! / 1.4), 0);
      Krapfenmaler.krapfen(c, z._bilder[k.id]!, wo, z._gross[i], bisse: s.bisse[i], scharf: i == s.senf, druck: vorn ? z._druck : 0, schatten: z._zieht == i ? 0.6 : 1);
    }

    for (var i = 0; i < s.reihe.length; i++) {
      if (!s.weg(i) && s.vorn != i && z._zieht != i) einer(i);
    }
    if (s.vorn case final v? when z._zieht != v) einer(v);
    if (z._zieht case final v? when !s.weg(v)) einer(v);
    if (s.glimmt case final i?) maleTippRing(c, p.platz(i), t, r: p.klein * 0.7);
    if (!z._begonnen) maleTippRing(c, p.platz(z._erster), t, r: p.klein * 0.7);
    if (s.scharf case final u?) Krapfenmaler.scharf(c, p.g, u);
    if (z.zeigerSichtbar && !s.geschafft) maleZeiger(c, z._zeiger, an: z.dingBei(z._zeiger) != null);
    maleEffekte(c, z.effekte, t);
    c.restore();
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
