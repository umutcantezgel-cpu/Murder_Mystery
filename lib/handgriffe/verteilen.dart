import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../ermittlung/bausteine.dart' show Sprecher;
import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/mime.dart' show Haltung;
import 'bild/verteilen.dart';
import 'handgriff.dart';
import 'rahmen.dart';
import 'verteilen_spiel.dart';
import 'zustand.dart';

/// Jedem das Seine in die Hand geben ([VerteilenSpiel]).
class Verteilen extends StatefulWidget {
  const Verteilen({super.key, required this.szene, required this.onFertig, required this.onZurueck, this.leute});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;
  final Sprecher? Function(String id)? leute;

  @override
  State<Verteilen> createState() => _VerteilenState();
}

class _VerteilenState extends HandgriffZustand<Verteilen> {
  late final _spiel = VerteilenSpiel(widget.szene);

  /// Für Tests.
  VerteilenSpiel get spiel => _spiel;
  Verteilplan get plan => _plan!;

  Verteilplan? _plan;
  Verteilmaler? _maler;
  Size? _groesse;
  Offset _zeiger = Offset.zero;
  bool _begonnen = false, _ende = false;

  /// Was man gerade hält, ob es schon vom Tisch ist, und wen man angetippt hat.
  Gabe? _griff;
  Empfaenger? _person;
  bool _zieht = false;
  Offset _von = Offset.zero;

  /// Wo jedes Ding gerade ist, wie groß und wie weit gehoben.
  final _orte = <Offset>[], _mass = <double>[], _heben = <double>[];
  final _haltung = <Haltung?>[];
  String _zeile = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? lebe() : null);
  }

  @override
  void dispose() {
    _maler?.dispose();
    _spiel.dispose();
    super.dispose();
  }

  @override
  Object? get getippt => _spiel.glimmt;

  @override
  Object? dingBei(Offset p) => _dingBei(p) ?? _personBei(p);

  @override
  Offset get zeiger => _zeiger;

  LookDef? _look(int i) {
    final j = widget.szene.liste('leute')[i];
    final sonst = widget.leute?.call('${j['wer']}')?.look;
    // Was hier steht, geht vor: Beim Frühstück trägt niemand einen Zylinder.
    return j['look'] == null ? sonst : LookDef.fromJson({...?sonst?.toJson(), ...(j['look']! as Map).cast<String, dynamic>()});
  }

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel) return;
    _groesse = pixel;
    final p = _plan = Verteilplan(frei, flaeche, _spiel.leute.length, _spiel.dinge.length);
    _maler?.dispose();
    _maler = Verteilmaler(p, _spiel, _look, dichte: math.min(einheit * math.min(dichte, 2.4), 2600 / flaeche.longestSide));
    _haltung
      ..clear()
      ..addAll([for (final _ in _spiel.leute) null]);
    _orte.clear();
    _mass.clear();
    _heben.clear();
    for (final d in _spiel.dinge) {
      final (o, k) = _ruheort(d);
      _orte.add(o);
      _mass.add(k);
      _heben.add(0);
    }
    if (!_begonnen) _zeiger = _weiter;
  }

  (Offset, double) _ruheort(Gabe d) => switch (d.bei) {
    null => (_plan!.dingplaetze[d.nr].center + (d.drin.isNotEmpty && !d.haube ? Offset(0, _plan!.dingplaetze[d.nr].height * 0.06) : Offset.zero), 1),
    final q => _maler!.inDerHand(d, q),
  };

  Offset get _weiter => _spiel.liegen.isNotEmpty ? _plan!.dingplaetze[_spiel.liegen.first.nr].center : _plan!.plaetze.last.center;

  // ------------------------------------------------------------------- Finger

  Gabe? _dingBei(Offset p) => _spiel.liegen.where((d) => _plan!.dingplaetze[d.nr].contains(p)).firstOrNull;
  Empfaenger? _personBei(Offset p) => _spiel.leute.where((q) => _plan!.plaetze[q.nr].contains(p)).firstOrNull;

  @override
  void druecke(Offset p) {
    _zeiger = p;
    if (!_begonnen) setState(() => _begonnen = true);
    lebe();
    if (_spiel.geschafft) return;
    _von = p;
    _zieht = false;
    _griff = _dingBei(p);
    _person = _griff == null ? _personBei(p) : null;
  }

  @override
  void bewege(Offset p) {
    _zeiger = p;
    lebe();
    final d = _griff;
    if (!gedrueckt || d == null || _zieht || (p - _von).distance < 1.4) return;
    _zieht = true;
    Haptics.selection();
    _klinge(_papier(d) ? 'hand_blatt' : 'hand_tuch', 0.5, 1.1);
    _sag(d.offen && d.text.isNotEmpty ? d.text : d.name, null);
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    _zeiger = p;
    lebe();
    final d = _griff, q = _person, zog = _zieht;
    _griff = null;
    _person = null;
    _zieht = false;
    if (d != null) {
      if (!zog) return _hoere(_spiel.oeffne(d), d);
      final wer = _personBei(p) ?? _personBei(_orte[d.nr]);
      if (wer != null) return _hoere(_spiel.gib(d, wer), d);
      _klinge(_papier(d) ? 'hand_blatt' : 'hand_kiste', 0.3, 0.9);
      return;
    }
    if (q != null && _plan!.plaetze[q.nr].inflate(1).contains(p)) _hoere(_spiel.zeige(q));
  }

  @override
  void verwerfe() {
    _griff = null;
    _person = null;
    _zieht = false;
  }

  /// Wer nur mit der Tastatur spielt, hat den Zeiger gleich dort, wo es weitergeht.
  bool _tastatur(KeyEvent e) {
    if (e is KeyDownEvent && !zeigerSichtbar && handgriffDruck.contains(e.logicalKey)) {
      setState(() => zeigerSichtbar = true);
      _zeiger = _weiter;
    }
    return verarbeiteTaste(e);
  }

  // -------------------------------------------------------------------- Klang

  bool _papier(Gabe d) => const {'zettel', 'brief', 'kuvert', 'postkarte', 'karte', 'halbblatt', 'notentuch', 'telegramm', 'umschlag', 'blatt', 'papiere', 'quittung'}.contains(d.bild);

  void _klinge(String n, double laut, [double hoehe = 1, int nach = 0]) => Klang.instanz.spiele(n, laut: laut, tonhoehe: hoehe, nach: Duration(milliseconds: nach), spuerbar: false);

  void _sag(String t, String? wer) => melde(t.isEmpty ? null : t, wer: t.isEmpty ? null : wer);

  void _hoere(Verteilding? was, [Gabe? d]) {
    if (was == null) return;
    final l = L.of(context), s = _spiel, q = s.zuletzt;
    // Wer nicht da ist, sagt auch nichts.
    final wer = q == null || q.stuhl ? null : q.wer;
    switch (was) {
      case Verteilding.auf:
        final g = d ?? s.dinge.lastWhere((d) => d.offen);
        Haptics.light();
        g.haube ? _klinge('hand_eisen', 0.35, 1.5) : _klinge(_papier(g) ? 'hand_blatt' : 'hand_kiste', 0.5, 1.15);
        _sag(g.text.isEmpty ? g.name : g.text, null);
      case Verteilding.passt:
        final n = s.dinge.length - s.liegen.length;
        Haptics.medium();
        _klinge('regung_stoff', 0.6);
        Klang.instanz.taste(const [60, 64, 67, 69, 72, 76, 79, 84][math.min(n - 1, 7)], art: 'klavier', laut: 0.32, nach: const Duration(milliseconds: 160));
        if (s.geschafft) {
          ruheTasten();
          _klinge('erfolg', 0.45, 1, 700);
        }
        _sag(q!.dank, wer);
      case Verteilding.nein:
        Haptics.light();
        _klinge('regung_taste', 0.4, 0.7);
        _sag(q!.nein.isNotEmpty ? q.nein : widget.szene.text('falsch', l.handgriff_verteilen_falsch), q.nein.isNotEmpty ? wer : null);
      case Verteilding.redet:
        Haptics.selection();
        if (q!.stuhl) _klinge('hand_kiste', 0.3);
        _sag(q.vor.isEmpty ? q.name : q.vor, q.vor.isEmpty ? null : wer);
      case Verteilding.frage:
        _zeile = widget.szene.text('frage', s.phase == Verteilphase.bleibt ? l.handgriff_verteilen_bleibt : l.handgriff_verteilen_frage);
        _sag(_zeile, null);
      case Verteilding.hat:
        Haptics.light();
        _klinge('regung_taste', 0.4, 0.7);
        _sag(l.handgriff_verteilen_hat, null);
      case Verteilding.geschafft:
        Haptics.medium();
        ruheTasten();
        _klinge('regung_fuss', 0.5);
        _klinge('erfolg', 0.45, 1, 600);
        _sag(q!.dank, wer);
      case Verteilding.umgedreht:
        Haptics.medium();
        ruheTasten();
        _klinge('hand_blatt', 0.6);
        _klinge('erfolg', 0.45, 1, 700);
        _sag(widget.szene.text('rest', l.handgriff_verteilen_rest), null);
      case Verteilding.fertig:
        break;
    }
    setState(() {});
    lebe();
  }

  void _tipp() {
    _begonnen = true;
    final d = _spiel.glimmt;
    _hoere(_spiel.tipp(), d);
    setState(() {});
    lebe();
  }

  // ---------------------------------------------------------------------- Uhr

  @override
  bool schritt(double dt) {
    final s = _spiel, m = _maler, p = _plan;
    if (p == null || m == null) return true;
    double weich(double v) => 1 - math.exp(-dt * v);
    s.schritt(dt, _hoere);
    final gezeigt = _griff != null && _zieht ? _orte[_griff!.nr] : null, bei = gezeigt == null ? null : _personBei(_zeiger) ?? _personBei(gezeigt);
    for (final d in s.dinge) {
      final i = d.nr, haelt = _griff == d && _zieht;
      final (o, k) = haelt ? (_zeiger + Offset(0, finger ? -m.dinge[i].aussen.height * 0.35 : 0), bei == null ? 1.12 : 0.74) : _ruheort(d);
      _orte[i] = Offset.lerp(_orte[i], o, weich(haelt ? 30 : 9))!;
      _mass[i] += (k - _mass[i]) * weich(10);
      _heben[i] += ((haelt ? 1 : 0) - _heben[i]) * weich(12);
    }
    for (final q in s.leute) {
      if (q.stuhl) continue;
      final h = m.haltung(q.nr, zeit.value, ding: gezeigt, nah: bei == q), alt = _haltung[q.nr];
      _haltung[q.nr] = alt == null ? h : (Haltung.mische(alt, h, weich(9))..miene = h.miene..mund = h.mund..lid = h.lid);
    }
    return true;
  }

  void _fertig() => widget.szene.text('ende').isEmpty ? widget.onFertig(_spiel.ergebnis) : setState(() => _ende = true);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), g = MediaQuery.sizeOf(context), s = _spiel;
    final zeile = !_begonnen ? widget.szene.text('anfang', l.handgriff_verteilen_hilfe) : (s.geschafft ? '' : _zeile);
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: widget.szene.text('auftrag', l.handgriff_verteilen_auftrag),
      onZurueck: widget.onZurueck,
      onTipp: s.geschafft ? null : mitTipp(_tipp),
      onTaste: _tastatur,
      meldungUnten: g.height > g.width * 0.9 ? null : Verteilplan.teil,
      meldung: meldung ?? (zeile.isEmpty ? null : zeile),
      fertig: s.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('verteilen-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(s.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('verteilen-flaeche'), maler: () => _Maler(this)),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _VerteilenState z;

  @override
  void paint(Canvas c, Size size) {
    final s = z._spiel, p = z._plan!, m = z._maler!, t = z.zeit.value, puls = 0.5 + 0.5 * math.sin(t * 4);
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit);
    Verteilmaler.bild(c, m.grund, Offset.zero & p.g);
    Haltung haltung(int i) => z._haltung[i] ?? m.haltung(i, t);
    for (final (k, brett) in p.bretter.indexed) {
      final reihe = [for (final q in s.leute) if ((p.plaetze[q.nr].bottom - brett.bottom).abs() < 0.1) q];
      // Erst die Leute, dann das Brett davor, dann ihre Hände und was sie halten.
      c
        ..save()
        ..clipRect(Rect.fromLTRB(0, k == 0 ? 0 : p.bretter[k - 1].top - 3, p.g.width, brett.top + 0.6));
      for (final q in reihe) {
        final r = p.plaetze[q.nr];
        if (s.glimmtBei == q) c.drawOval(r.inflate(2), Paint()..shader = RadialGradient(colors: [Color.fromRGBO(255, 210, 120, 0.4 + 0.4 * puls), const Color(0x00FFD278)]).createShader(r.inflate(2)));
        if (m.mimen[q.nr] case final w?) {
          final (o, b) = m.sitz[q.nr];
          w.male(c, o, b, haltung(q.nr), arme: false);
        } else {
          Verteilmaler.bild(c, m.stuhl!, r);
        }
      }
      c.restore();
      Verteilmaler.bild(c, m.bretter[k], Rect.fromLTWH(brett.left, brett.top - 0.2, brett.width, brett.height + 1.4));
      for (final q in reihe) {
        for (final d in q.hat) {
          m.ding(c, d, z._orte[d.nr], z._mass[d.nr]);
        }
        if (m.mimen[q.nr] case final w?) {
          final (o, b) = m.sitz[q.nr];
          w.male(c, o, b, haltung(q.nr), leib: false);
        }
      }
    }
    for (final d in s.liegen) {
      if (z._griff != d) m.ding(c, d, z._orte[d.nr], z._mass[d.nr], heben: z._heben[d.nr], glimmt: s.glimmt == d ? 0.4 + 0.6 * puls : 0);
    }
    if (z._griff case final d?) m.ding(c, d, z._orte[d.nr], z._mass[d.nr], heben: z._heben[d.nr]);
    if (!z._begonnen && s.liegen.isNotEmpty) maleTippRing(c, p.dingplaetze[s.liegen.first.nr].center, t, r: 5);
    maleEffekte(c, z.effekte, t);
    if (z.zeigerSichtbar) maleZeiger(c, z._zeiger, an: z.dingBei(z._zeiger) != null);
    c.restore();
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
