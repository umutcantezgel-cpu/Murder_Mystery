import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../ermittlung/bausteine.dart' show Sprecher;
import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/zurueckblaettern.dart';
import 'handgriff.dart';
import 'rahmen.dart';
import 'vorleser.dart';
import 'zurueckblaettern_spiel.dart';
import 'zustand.dart';

/// Im eigenen Notizblock zurückblättern und sich selbst den Kopf drehen ([DamalsSpiel]).
class Zurueckblaettern extends StatefulWidget {
  const Zurueckblaettern({super.key, required this.szene, required this.onFertig, required this.onZurueck, this.leute});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;
  final Sprecher? Function(String id)? leute;

  @override
  State<Zurueckblaettern> createState() => _ZurueckblaetternState();
}

class _ZurueckblaetternState extends HandgriffZustand<Zurueckblaettern> {
  late final _spiel = DamalsSpiel(widget.szene);

  /// Für Tests.
  DamalsSpiel get spiel => _spiel;
  Damalsplan get plan => _plan!;
  Offset ort(String id) => _plan!.ausBuehne(_bei(id).$1);

  Damalsplan? _plan;
  Damalsmaler? _maler;
  Size? _groesse;
  Offset _zeiger = Offset.zero, _druck = Offset.zero;
  bool _begonnen = false, _ende = false, _los = false;

  /// Wohin der Finger den Blick zieht, und wie weit die nächste Seite schon in der Hand ist.
  Offset? _ziel;
  double _zug = 0;
  bool _amBlatt = false;

  /// Die Uhr der Nacht: Beim Zurückblättern läuft sie rückwärts, beim Hinsehen steht sie fast.
  double _nacht = 40, _senkt = 0;
  var _blick = Damalsblick();
  final _leer = Damalsblick();

  /// Was noch zu sagen ist, einer nach dem anderen.
  final _folgt = <(String, String?, bool)>[];
  double _frei = 0;

  @override
  void initState() {
    super.initState();
    Klang.instanz.musikWeichen(0.35, const Duration(milliseconds: 700));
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
    if (_groesse == pixel || _spiel.blaetter.isEmpty) return;
    final erst = _groesse == null, l = L.of(context);
    _groesse = pixel;
    final p = _plan = Damalsplan(frei, flaeche);
    _maler?.dispose();
    _maler = Damalsmaler(p, _spiel, widget.leute?.call('du')?.look ?? const LookDef(), zitat: l.common_zitat);
    if (erst || zeigerSichtbar) _zeiger = _naechstes;
  }

  // ------------------------------------------------------------------- Finger

  (Offset, double) _bei(String id) {
    final b = _spiel.blatt!.bild;
    return id == _spiel.wer ? Damalsplan.wartet(b) : Damalsplan.dinge[b]?[id] ?? (Offset.zero, 0);
  }

  /// Was bei [p] im Bild zu sehen ist.
  String? _dingAn(Offset p) {
    final s = _spiel, plan = _plan!;
    if (s.blatt == null || !plan.bild.inflate(1).contains(p)) return null;
    final o = plan.inBuehne(p), e = Damalsplan.buehneIn(plan.bild).e;
    String? bestes;
    var nah = 1.0;
    for (final id in [s.wer, for (final d in s.blatt!.dinge) d.id]) {
      final (m, r) = _bei(id);
      final d = (o - m).distance / math.max(r, rand / e);
      if (d < nah) (bestes, nah) = (id, d);
    }
    return bestes;
  }

  @override
  Object? dingBei(Offset p) {
    final s = _spiel;
    if (_plan == null) return null;
    if (s.darfBlaettern) return _plan!.seite.inflate(2).contains(p) ? 'blatt' : null;
    final d = _dingAn(p);
    return switch (s.phase) {
      Damalsphase.sucht => d,
      Damalsphase.zieht => d == s.wer && !s.beiIhm ? d : null,
      _ => null,
    };
  }

  @override
  void druecke(Offset p) {
    _zeiger = _druck = p;
    _los = false;
    if (!_begonnen) setState(() => _begonnen = true);
    lebe();
    _amBlatt = _spiel.darfBlaettern;
    if (!_amBlatt) _ziel = _plan!.inBuehne(p);
  }

  @override
  void bewege(Offset p) {
    _zeiger = p;
    lebe();
    final s = _spiel;
    if (_amBlatt && gedrueckt) {
      if (s.darfBlaettern) _zug = ((p.dy - _druck.dy) / (_plan!.seite.height * 0.6)).clamp(0.0, 0.86);
      return;
    }
    if (s.phase == Damalsphase.sucht && (gedrueckt || !finger)) {
      _ziel = _plan!.bild.inflate(2).contains(p) ? _plan!.inBuehne(p) : null;
    } else if (s.phase == Damalsphase.zieht && gedrueckt) {
      final beiIhm = _dingAn(p) == s.wer;
      if (!beiIhm) _los = false;
      _ziel = _los ? null : _plan!.inBuehne(p);
      if (beiIhm && !_los) s.sieh(s.wer, _hoere);
    }
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    final s = _spiel, zug = _zug;
    _zeiger = p;
    lebe();
    if (_amBlatt) {
      _amBlatt = false;
      _zug = 0;
      if (s.darfBlaettern && (zug > 0.16 || kurz || (p - _druck).distance < 0.6)) s.blaettere(_hoere, ab: zug);
      return;
    }
    final d = _dingAn(p);
    if (s.phase == Damalsphase.zieht) _ziel = null;
    if (d != null) s.sieh(d, _hoere);
  }

  @override
  void verwerfe() {
    _amBlatt = false;
    _zug = 0;
    _ziel = null;
  }

  /// Wo es weitergeht.
  Offset get _naechstes {
    final s = _spiel, p = _plan!;
    return switch (s.phase) {
      Damalsphase.sucht => ort((s.blatt!.dinge.where((d) => !d.gesehen).firstOrNull ?? s.blatt!.richtig).id),
      Damalsphase.zieht => ort(s.wer),
      _ => Offset(p.seite.center.dx, p.seite.top + 6),
    };
  }

  void _folge() {
    if (zeigerSichtbar && !_spiel.geschafft) _zeiger = _naechstes;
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

  void _dingKlang(double laut) {
    switch (_spiel.blatt?.richtig.id) {
      case 'teller':
        _klinge('hand_porzellan', 0.7 * laut, 1.1);
        _klinge('regung_geschirr', 0.6 * laut, 1, 140);
      case 'stiefel':
        _klinge('hand_platsch', 0.5 * laut, 0.8);
        _klinge('hand_tropfen', 0.5 * laut, 0.9, 260);
      case 'tasche':
        _klinge('spule', 0.5 * laut, 1.1);
      case 'block':
        _klinge('stift', 0.7 * laut);
        _klinge('hand_blatt', 0.4 * laut, 1.1, 200);
    }
  }

  void _sagDanach(String t, {String? wer, bool zeigt = false}) => t.isEmpty ? null : _folgt.add((t, wer, zeigt));

  void _hoere(Damalssagt was) {
    final l = L.of(context), s = _spiel, b = s.blatt;
    switch (was) {
      case Damalssagt.blaettert:
        Haptics.medium();
        _folgt.clear();
        melde(null);
        ruheTasten();
        _ziel = null;
        _klinge('blatt', 0.6, 0.86);
        _klinge('hand_blatt', 0.45, 0.8, 260);
      case Damalssagt.da:
        _blick = Damalsblick();
        _senkt = 0;
        _klinge('hand_blatt', 0.35);
        _frei = zeit.value;
        _sagDanach(b!.sagt, wer: s.wer);
        if (s.nr == 0) _sagDanach(widget.szene.text('suche', l.handgriff_zurueckblaettern_suche), zeigt: true);
        _folge();
      case Damalssagt.ansehen:
        Haptics.selection();
        _klinge('regung_stoff', 0.35);
        _folgt.clear();
        melde(s.zuletzt!.text.isEmpty ? null : s.zuletzt!.text);
        ruheTasten();
        _folge();
      case Damalssagt.dochNicht:
        Haptics.light();
        _klinge('regung_stoff', 0.35, 0.8);
        _folgt.clear();
        melde(widget.szene.text('nicht', l.handgriff_zurueckblaettern_nicht));
        ruheTasten();
        _folge();
      case Damalssagt.richtig:
        Haptics.medium();
        _folgt.clear();
        melde(null);
        _blick.ruft = 1;
        _dingKlang(1);
        _klinge('stift', 0.5, 0.95, 420);
        _frei = zeit.value + 0.5;
        _sagDanach(b!.notiz);
        if (s.nr == 0) _sagDanach(widget.szene.text('ziehe', l.handgriff_zurueckblaettern_ziehe), zeigt: true);
        _ziel = null;
        ruheTasten();
        _folge();
      case Damalssagt.dreht:
        Haptics.selection();
        _klinge('regung_stoff', 0.45, 0.9);
        _klinge('tuer', 0.22, 1.25, 260);
      case Damalssagt.ruft:
        Haptics.heavy();
        _folgt.clear();
        _los = true;
        _ziel = null;
        _blick.ruft = 1;
        _senkt = 1.6;
        _dingKlang(1);
        melde(b!.ruft[s.rufe - 1]);
        ruheTasten();
        _folge();
      case Damalssagt.offen:
        Haptics.medium();
        _folgt.clear();
        melde(null);
        _ziel = null;
        _klinge('tuer', 0.4, 0.92);
        for (final (i, n) in const [57, 64, 69, 73].indexed) {
          Klang.instanz.taste(n + (s.nr.isOdd ? 0 : -2), art: 'klavier', laut: 0.26, nach: Duration(milliseconds: 200 + i * 170));
        }
        _klinge('stift', 0.4, 1.1, 700);
        _frei = zeit.value + 0.7;
        _sagDanach(b!.dort);
        ruheTasten();
        _folge();
      case Damalssagt.tipp:
        _klinge('blatt', 0.35);
        _folge();
      case Damalssagt.geschafft:
        ruheTasten();
        for (var i = 0; i < 4; i++) {
          _klinge('hand_blatt', 0.4, 0.9 + i * 0.06, i * 130);
        }
        _klinge('erfolg', 0.4, 1, 900);
    }
  }

  void _tipp() {
    _begonnen = true;
    _spiel.tipp(_hoere);
    setState(() {});
    lebe();
  }

  // ---------------------------------------------------------------------- Uhr

  static const _zuEnde = 1.5;

  void _rede() {
    if (_folgt.isEmpty || zeit.value < _frei) return;
    final (t, wer, zeigt) = _folgt.removeAt(0);
    if (zeigt) {
      _frei = zeit.value + 3;
      return melde(t, wer: wer);
    }
    _frei = zeit.value + math.max(1.2, (Vorleser.lies(context, t, wer: wer)?.inMilliseconds ?? 0) / 1000 + 0.35);
  }

  double _winkelZu(Offset o) => (o - Damalsplan.kopf(_spiel.blatt!.bild)).direction;

  @override
  bool schritt(double dt) {
    final s = _spiel, v = _blick;
    if (_plan == null || _maler == null) return true;
    (Damalsphase, int, int, bool) merke() => (s.phase, s.nr, s.erledigt, s.geschafft && s.seit > _zuEnde);
    final vorher = merke();
    double weich(double k) => 1 - math.exp(-dt * k);
    s.schritt(dt, _hoere);
    _rede();
    final blaettert = s.phase == Damalsphase.blaettert || _zug > 0;
    _nacht += dt * switch (s.phase) {
      _ when blaettert => -7.0,
      Damalsphase.sucht => 0.1 + 1.1 * math.exp(-s.seit * 1.1),
      Damalsphase.zieht => 0.1 + v.ruft,
      Damalsphase.offen => 0.05,
      _ => 0.4,
    };
    v.ruft = math.max(0, v.ruft - dt * 0.75);
    _senkt = math.max(0, _senkt - dt);
    if (s.blatt != null && s.phase != Damalsphase.blaettert) {
      final dort = _bei(s.wer).$1, ziel = _ziel;
      final o = switch (s.phase) {
        Damalsphase.sucht => ziel ?? (s.blick == null ? null : _bei(s.blick!).$1),
        Damalsphase.zieht => s.beiIhm ? dort : _bei(s.blatt!.richtig.id).$1,
        _ => dort,
      };
      if (o != null) {
        var w = _winkelZu(o);
        // Der Kopf gibt nach, aber nur halb.
        if (s.phase == Damalsphase.zieht && !s.beiIhm && ziel != null) w += _kurz(_winkelZu(ziel) - w) * 0.55;
        v.winkel += _kurz(w - v.winkel) * weich(v.ruft > 0.8 ? 15 : 8);
        final c = math.cos(v.winkel);
        if (c.abs() > 0.12) v.seite += ((c < 0 ? -1.0 : 1.0) - v.seite) * weich(12);
      }
      v
        ..licht += ((o == null ? 0.0 : 1.0) - v.licht) * weich(6)
        ..dunkel += ((s.phase == Damalsphase.offen ? 0.34 : (v.licht > 0.3 ? 0.74 : 0.6)) - v.dunkel) * weich(3)
        ..hebt += ((_senkt > 0 ? 0.0 : (s.phase == Damalsphase.sucht && s.seit > 7 ? 0.45 : 1.0)) - v.hebt) * weich(5)
        ..tuer += (s.tuer - v.tuer) * weich(s.tuer < v.tuer ? 9 : 3.4);
    }
    if (vorher != merke()) setState(() {});
    return true;
  }

  static double _kurz(double w) => math.atan2(math.sin(w), math.cos(w));

  void _fertig() => widget.szene.text('ende').isEmpty ? widget.onFertig(_spiel.ergebnis) : setState(() => _ende = true);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), g = MediaQuery.sizeOf(context), s = _spiel;
    final sonst = switch (s.phase) {
      Damalsphase.zu => widget.szene.text('anfang', l.handgriff_zurueckblaettern_anfang),
      Damalsphase.sucht when s.nr > 0 => widget.szene.text('suche', l.handgriff_zurueckblaettern_suche),
      Damalsphase.zieht when s.nr > 0 && !s.beiIhm => widget.szene.text('ziehe', l.handgriff_zurueckblaettern_ziehe),
      Damalsphase.offen when !s.letztes => l.handgriff_zurueckblaettern_weiter,
      _ => null,
    };
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: widget.szene.text('auftrag', l.handgriff_zurueckblaettern_auftrag),
      onZurueck: widget.onZurueck,
      onTipp: s.geschafft ? null : _tipp,
      onTaste: _tastatur,
      stand: '${s.erledigt}/${s.blaetter.length}',
      meldungUnten: g.height > g.width * 0.9 ? null : 0.62,
      meldung: meldung ?? sonst,
      fertig: s.geschafft && s.seit > _zuEnde ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('zurueckblaettern-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(s.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('zurueckblaettern-flaeche'), maler: () => _Maler(this)),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _ZurueckblaetternState z;

  @override
  void paint(Canvas c, Size size) {
    if (z._maler == null) return;
    final s = z._spiel, p = z._plan!, m = z._maler!, t = z.zeit.value, n = z._nacht, roll = s.phase == Damalsphase.blaettert ? s.roll : z._zug;
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit)
      ..drawPicture(m.tisch);
    if (s.geschafft) {
      m.alleVier(c, s.seit, t, n);
    } else {
      final b = s.blatt;
      final stift = b == null ? null : m.seite(c, b, z._blick, t, n);
      if (b == null) m.heute(c, z.widget.szene.text('heute'));
      if (s.darfBlaettern && roll == 0 && (s.phase == Damalsphase.zu || s.seit > 1.6)) m.lasche(c, t);
      if (roll > 0 && s.nr + 1 < s.blaetter.length) m.herum(c, roll, (c) => m.seite(c, s.blaetter[s.nr + 1], z._leer, t, n));
      m.spirale(c);
      if (stift != null) m.feder(c, stift, t);
      if (s.glimmt case final id? when b != null) {
        final (o, r) = z._bei(id);
        maleTippRing(c, p.ausBuehne(o), t, r: r * Damalsplan.buehneIn(p.bild).e);
      } else if (s.phase == Damalsphase.zieht && !s.beiIhm && s.nr == 0 && s.seit > 2) {
        maleTippRing(c, p.ausBuehne(z._bei(s.wer).$1), t, r: 5);
      }
    }
    maleEffekte(c, z.effekte, t);
    if (z.zeigerSichtbar) maleZeiger(c, z._zeiger, an: z.dingBei(z._zeiger) != null);
    c.restore();
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
