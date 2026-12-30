import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../ermittlung/bausteine.dart' show Sprecher;
import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/mime.dart';
import 'bild/zeichensprache.dart';
import 'handgriff.dart';
import 'rahmen.dart';
import 'zeichensprache_spiel.dart';
import 'zustand.dart';

/// Was der andere gerade tut: Er zeigt es, wartet, nickt, wiegt den Kopf, schüttelt ihn oder freut sich.
enum Zeigerlage { ruht, zeigt, nickt, fast, nein, jubelt }

/// Reden ohne Ton: jemandem mit den eigenen Händen nachmachen, was er zeigt, und dann selbst etwas sagen ([ZeichenspracheSpiel]).
class Zeichensprache extends StatefulWidget {
  const Zeichensprache({super.key, required this.szene, this.leute, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final Sprecher? Function(String id)? leute;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Zeichensprache> createState() => _ZeichenspracheState();
}

class _ZeichenspracheState extends HandgriffZustand<Zeichensprache> {
  late final _spiel = ZeichenspracheSpiel(widget.szene);

  /// Für Tests.
  ZeichenspracheSpiel get spiel => _spiel;
  Zeichenplan get plan => _plan!;
  Offset ortVon(Eigenhand h) => _maler!.vonDir(h.ort);

  /// Wo der Finger sein muss, wenn man eine Hand aus ihrer Karte an [o] gezogen hat, und danach nach [weiter].
  Offset ziel(Handform f, Handort o, bool rechts, [Offset weiter = Offset.zero]) => _maler!.vonDir(_spiel.koerper.griff(f, o, rechts, _spiel.haende[rechts ? 0 : 1].ort).$1 + weiter - _amRand);
  static const _amRand = Offset(0, 5);

  Zeichenplan? _plan;
  Zeichenmaler? _maler;
  Size? _groesse;
  Offset _zeiger = Offset.zero, _griff = Offset.zero;
  bool _begonnen = false, _ende = false;

  /// Welche Hand gerade dran ist, welche man hält und welche Karte man gerade herauszieht.
  late Eigenhand _gewaehlt = _spiel.haende[1];
  Eigenhand? _hand;
  int? _karte;

  Zeigerlage _lage = Zeigerlage.ruht;
  double _seit = 0, _ueber = 1;
  Haltung? _von, _du;

  /// Wie weit jede Hand gerade zugeht.
  final _zu = [0.0, 0.0];

  /// Bis wann die Karte mit der richtigen Form leuchtet.
  double _leuchtet = -1;
  int _falsch = 0, _stempel = 0;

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
  Offset get zeiger => _zeiger;

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel) return;
    _groesse = pixel;
    final p = _plan = Zeichenplan(frei, flaeche, _spiel.formen.length);
    _maler?.dispose();
    final m = _maler = Zeichenmaler(p, _spiel, widget.leute?.call(widget.szene.text('wer'))?.look ?? const LookDef(), dichte: einheit * math.min(dichte, 2.2), ort: widget.szene.text('ort'));
    _spiel.koerper = koerperVon(m.du);
    if (!_begonnen) _zeiger = _weiter;
  }

  Offset get _weiter => _plan!.karten[_spiel.formen.indexOf(_spiel.jetzt.form)].center;

  // --------------------------------------------------------------------- Bild

  Haltung get _haltung {
    final m = _maler!.wer, t = _seit, ziel = switch (_lage) {
      Zeigerlage.ruht => ruhe(m, zeit.value)..miene = _spiel.spricht || _hand != null ? 'runter' : 'ruhig',
      Zeigerlage.zeigt => zeichenhaltung(_spiel.jetzt, t, m),
      Zeigerlage.nickt => ruhe(m, zeit.value)
        ..lid = 0
        ..nick = 1.5 * math.sin(t * 9).abs() * math.max(0, 1 - t / 1.1)
        ..miene = 'froh',
      Zeigerlage.fast => beinahe(m, t),
      Zeigerlage.nein => nein(m, t),
      Zeigerlage.jubelt => zeichenhaltung(zeichenschatz['beifall']!, t, m),
    };
    return _von == null || _ueber >= 1 ? ziel : Haltung.mische(_von!, ziel, Curves.easeInOut.transform(_ueber));
  }

  void _wechsle(Zeigerlage l) {
    if (_maler != null) _von = _haltung;
    _ueber = _seit = 0;
    _lage = l;
  }

  /// Wie man selbst gerade in der Scheibe aussieht.
  Haltung _ich(double t) {
    final m = _maler!.du, s = _spiel, h = ruhe(m, t);
    for (final e in s.haende) {
      final i = e.rechts ? 1 : 0;
      if (e.form == null) continue;
      final o = e.haelt ?? s.koerper.stelle(e.form, e.ort, e.rechts, s.andere(e).ort, r: 26);
      // Unten in der Hand hält man nur hin, sonst dreht sie sich so, wie es an der Stelle passt.
      final unter = s.jetzt.unter != null && e.form == s.jetzt.unter && s.andere(e).form == s.jetzt.form && s.jetzt.form != s.jetzt.unter;
      final w = unter ? (e.rechts ? -1.5 : 1.5) : (e.ruht || o == null ? freierWinkel(e.form!, e.rechts) : s.koerper.griff(e.form!, o, e.rechts, s.andere(e).ort).$2);
      final hand = unter && e.form == Handform.flach ? Hand.flach.mit(w: w, d: e.rechts ? 1 : -1) : handBild(e.form!, w: w, zu: _zu[i], rechts: e.rechts, t: t, lebt: e == _hand && s.jetzt.zug == Handzug.wackeln);
      final ort = e.ort + Offset(e.ort.dx > 50 ? -3 * _zu[i] : 3 * _zu[i], 0), arm = o == Handort.oben ? const Offset(0.95, 0.35) : const Offset(0.85, 0.5);
      if (e.rechts) {
        h
          ..b = ort
          ..hb = hand
          ..eb = arm;
      } else {
        h
          ..a = ort
          ..ha = hand
          ..ea = arm;
      }
    }
    return h
      ..lid = t % 4.3 > 4.18 ? 1 : 0
      ..miene = s.geschafft ? 'froh' : (_hand == null ? 'ruhig' : 'hoch');
  }

  // ------------------------------------------------------------------- Finger

  int? _karteBei(Offset p) {
    final i = _plan!.karten.indexWhere((r) => r.inflate(0.5).contains(p));
    return i < 0 ? null : i;
  }

  /// Welche Hand die Form von Karte [i] annimmt, wenn man sie herauszieht: die auf dieser Seite. Braucht man beide, ist die zweite dran, sobald die erste etwas tut.
  Eigenhand handFuer(int i) {
    final s = _spiel, seite = s.haende[_plan!.karten[i].center.dx > _plan!.scheibe.center.dx ? 1 : 0], andere = s.andere(seite);
    if (s.jetzt.beide || s.jetzt.unter != null) return seite.form != null && andere.form == null ? andere : seite;
    return seite.form == null && andere.form != null ? andere : seite;
  }

  Eigenhand? _handBei(Offset p) {
    final o = _maler!.zuDir(p);
    Eigenhand? beste;
    var nah = 15.0;
    for (final h in _spiel.haende) {
      final d = math.min((h.ort - o).distance, (h.ort + Offset(0, h.form == null || h.ruht ? -4 : 0) - o).distance);
      if (d < nah) (beste, nah) = (h, d);
    }
    return beste;
  }

  void _beginne() {
    if (_begonnen) return;
    setState(() => _begonnen = true);
  }

  @override
  void druecke(Offset p) {
    _zeiger = p;
    _beginne();
    lebe();
    _karte = _karteBei(p);
    if (_karte != null) return;
    final m = _maler!;
    if (_plan!.scheibe.inflate(1).contains(p)) {
      final h = _handBei(p);
      if (h == null) return;
      _hand = _gewaehlt = h;
      _griff = h.ort - m.zuDir(p);
      _hoere(_spiel.fasse(h));
      return;
    }
    if (_plan!.buehne.contains(p) && _spiel.frei) {
      Haptics.selection();
      if (_spiel.spricht) return _tipp();
      _wechsle(Zeigerlage.zeigt);
    }
  }

  @override
  void bewege(Offset p) {
    _zeiger = p;
    if (!gedrueckt) return;
    lebe();
    final m = _maler!;
    if (_karte case final i? when gezogen && _spiel.frei) {
      // Aus der Karte wird die Hand, die dort drüben gerade nichts zu tun hat.
      final h = handFuer(i);
      _karte = null;
      _hand = _gewaehlt = h;
      _griff = _amRand;
      _spiel
        ..waehle(h, _spiel.formen[i])
        ..fasse(h);
      h.tipps = 0;
      Haptics.selection();
      _klinge('hand_kiste', 0.3, 1.4);
    }
    if (_hand case final h? when gezogen || (m.zuDir(p) + _griff - h.ort).distance > 1.4) _hoere(_spiel.ziehe(h, _begrenzt(h, m.zuDir(p) + _griff)));
  }

  /// Weiter als bis zum Rand der Scheibe reicht kein Arm, und auf der anderen Seite noch weniger weit.
  Offset _begrenzt(Eigenhand h, Offset o) => Offset(o.dx.clamp(h.rechts ? 22 : 4, h.rechts ? 96 : 78), o.dy.clamp(18, _spiel.koerper.schulter + 30));

  @override
  void lasse(Offset p, {required bool kurz}) {
    _zeiger = p;
    lebe();
    final h = _hand, i = _karte;
    _hand = null;
    _karte = null;
    if (i != null) {
      if (!_spiel.frei) return;
      Haptics.selection();
      _klinge('hand_kiste', 0.3, 1.4);
      _spiel.waehle(_gewaehlt, _spiel.formen[i]);
      return;
    }
    if (h != null) return _hoere(_spiel.lasse(h));
    if (!kurz || !_plan!.scheibe.contains(p) || _gewaehlt.form == null || !_spiel.frei) return;
    // Nur hingetippt: Die Hand geht von allein dorthin.
    _spiel.schicke(_gewaehlt, _begrenzt(_gewaehlt, _maler!.zuDir(p)));
    _klinge('hand_kiste', 0.25, 1.5);
  }

  @override
  void verwerfe() {
    if (_hand case final h?) _spiel.lasse(h);
    _hand = null;
    _karte = null;
  }

  bool _tastatur(KeyEvent e) {
    if (e is KeyDownEvent && !zeigerSichtbar && handgriffDruck.contains(e.logicalKey)) {
      setState(() => zeigerSichtbar = true);
      _zeiger = _weiter;
    }
    return verarbeiteTaste(e);
  }

  // -------------------------------------------------------------------- Klang

  void _klinge(String n, double laut, [double hoehe = 1]) => Klang.instanz.spiele(n, laut: laut, tonhoehe: hoehe, spuerbar: false);

  /// Was zu der Bewegung fehlt.
  String _zug(L l) => switch (_spiel.jetzt.zug) {
    Handzug.tippen => l.handgriff_zeichensprache_tippen,
    Handzug.huepfen => l.handgriff_zeichensprache_huepfen,
    Handzug.still => l.handgriff_zeichensprache_still,
    Handzug.wackeln => l.handgriff_zeichensprache_wackeln,
    Handzug.weg => l.handgriff_zeichensprache_weg,
    Handzug.hoch => l.handgriff_zeichensprache_hoch,
    Handzug.kreis => l.handgriff_zeichensprache_kreis,
  };

  void _hoere(Zeichending? was) {
    if (was == null) return;
    final l = L.of(context), s = _spiel;
    switch (was) {
      case Zeichending.klapp:
        Haptics.selection();
        _klinge('regung_taste', 0.3, 1.5);
        return;
      case Zeichending.form || Zeichending.stelle || Zeichending.zug || Zeichending.beide:
        Haptics.light();
        _klinge('regung_taste', 0.35, 0.8);
        _wechsle(Zeigerlage.fast);
        melde(switch (was) { Zeichending.form => l.handgriff_zeichensprache_form, Zeichending.stelle => l.handgriff_zeichensprache_stelle, Zeichending.beide => l.handgriff_zeichensprache_beide, _ => _zug(l) });
      case Zeichending.unsinn || Zeichending.anderes:
        Haptics.light();
        _klinge('regung_taste', 0.4, 0.7);
        _wechsle(Zeigerlage.nein);
        final f = widget.szene.worte('falsch');
        melde(was == Zeichending.anderes ? l.handgriff_zeichensprache_anderes : (f.isEmpty ? l.handgriff_zeichensprache_unsinn : f[_falsch++ % f.length]));
      case Zeichending.gut:
        Haptics.medium();
        final w = s.worte[s.wort], n = s.stelle;
        Klang.instanz.taste(const [60, 64, 67, 69, 72, 76, 79][math.min(n, 6)], art: 'klavier', laut: 0.34);
        zeigeEffekt(_maler!.vonDir(_hand?.ort ?? _gewaehlt.ort), funkeln: true);
        _wechsle(s.geschafft ? Zeigerlage.jubelt : Zeigerlage.nickt);
        final t = s.spricht ? w.da : w.text;
        melde(t.isEmpty ? null : t);
        if (s.geschafft) ruheTasten();
      case Zeichending.alle:
        _klinge('karte', 0.6);
        melde(widget.szene.text('danach', l.handgriff_zeichensprache_danach));
      case Zeichending.geschafft:
        _klinge('erfolg', 0.45);
        final t = widget.szene.text('ganz');
        if (t.isNotEmpty) melde(t);
    }
    setState(() {});
    lebe();
  }

  void _tipp() {
    _beginne();
    if (!_spiel.frei) return;
    final l = L.of(context), n = _spiel.tipp();
    _leuchtet = zeit.value + 4;
    switch (n) {
      case 1:
        _wechsle(Zeigerlage.zeigt);
        melde(l.handgriff_zeichensprache_schau);
      case 2:
        melde(l.handgriff_zeichensprache_finger);
      case 3:
        melde(_zug(l));
      case _:
        _hoere(Zeichending.gut);
    }
    setState(() {});
    lebe();
  }

  // ---------------------------------------------------------------------- Uhr

  @override
  bool schritt(double dt) {
    final m = _maler, s = _spiel;
    if (m == null) return true;
    final n = s.stelle, sprach = s.spricht;
    s.schritt(dt, _hoere, gefasst: _hand);
    if (n != s.stelle || sprach != s.spricht) {
      _hand = null;
      _gewaehlt = s.haende[1];
      _wechsle(Zeigerlage.ruht);
      _seit = sprach == s.spricht ? 0.6 : 0;
      setState(() {});
    }
    _seit += dt;
    _ueber = math.min(1, _ueber + dt / 0.26);
    switch (_lage) {
      case Zeigerlage.ruht:
        if (!s.spricht && _seit > 1.1 && s.frei) _wechsle(Zeigerlage.zeigt);
      case Zeigerlage.zeigt:
        if (_seit > zeichendauer) _wechsle(Zeigerlage.ruht);
      case Zeigerlage.nickt || Zeigerlage.fast || Zeigerlage.nein:
        if (_seit > 1.3) _wechsle(Zeigerlage.ruht);
      case Zeigerlage.jubelt:
        break;
    }
    double weich(double v) => 1 - math.exp(-dt * v);
    for (final h in s.haende) {
      final i = h.rechts ? 1 : 0;
      _zu[i] += ((h == _hand && !gezogen && h.form != null && !h.ruht ? 1 : 0) - _zu[i]) * weich(18);
    }
    final ich = _ich(zeit.value);
    _du = _du == null ? ich : (Haltung.mische(_du!, ich, weich(_hand == null ? 11 : 26))..miene = ich.miene..lid = ich.lid);
    // Beim Lernen stempelt der Block mit, was schon stimmt.
    var stempel = 0;
    if (!s.spricht) {
      final h = s.formPasst(_gewaehlt) ? _gewaehlt : s.haende.firstWhere(s.formPasst, orElse: () => _gewaehlt);
      if (s.formPasst(h)) stempel |= 1;
      if (s.formPasst(h) && !h.ruht && s.ortPasst(h) && s.nebenPasst(h)) stempel |= 2;
      if (s.pause > 0) stempel = 7;
    }
    _stempel = stempel;
    return true;
  }

  void _fertig() => widget.szene.text('ende').isEmpty ? widget.onFertig(_spiel.ergebnis) : setState(() => _ende = true);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), g = MediaQuery.sizeOf(context), s = _spiel;
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: widget.szene.text('auftrag', l.handgriff_zeichensprache_auftrag),
      onZurueck: widget.onZurueck,
      onTipp: s.geschafft ? null : _tipp,
      onTaste: _tastatur,
      meldungUnten: g.height > g.width * 0.9 ? null : Zeichenplan.teil,
      meldung: meldung ?? (_begonnen ? null : widget.szene.text('anfang', l.handgriff_zeichensprache_hilfe)),
      fertig: s.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('zeichensprache-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(s.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('zeichensprache-flaeche'), maler: () => _Maler(this)),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _ZeichenspracheState z;

  @override
  void paint(Canvas c, Size size) {
    final s = z._spiel, p = z._plan!, m = z._maler!, t = z.zeit.value, puls = 0.5 + 0.5 * math.sin(t * 4);
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit);
    Zeichenmaler.bild(c, m.grund, Offset.zero & p.g);
    c
      ..save()
      ..clipRect(p.hoch ? Rect.fromLTRB(0, 0, p.g.width, p.buehne.bottom - 1.7) : Offset.zero & p.g);
    m.wer.male(c, p.ecke, p.breite, z._haltung);
    c.restore();
    m.block(c, t, z._stempel);
    // Man selbst in der Scheibe.
    c
      ..save()
      ..clipRRect(RRect.fromRectAndRadius(p.scheibe, const Radius.circular(0.6)));
    if (z._du case final h?) {
      if (!s.geschafft && s.frei) {
        final o = m.vonDir(z._gewaehlt.ort + const Offset(0, -4)), r = p.breiteDu * 0.17;
        c.drawCircle(o, r, Paint()..shader = RadialGradient(colors: [Color.fromRGBO(255, 222, 150, 0.22 + 0.14 * puls), const Color(0x00FFDE96)]).createShader(Rect.fromCircle(center: o, radius: r)));
      }
      m.du.male(c, p.eckeDu, p.breiteDu, h);
    }
    c.restore();
    Zeichenmaler.bild(c, m.glanz, p.scheibe);
    for (final (i, r) in p.karten.indexed) {
      final f = s.formen[i], zieht = z._karte == i, da = z._gewaehlt.form == f, hell = z._leuchtet > t && s.stufe > 0 && (f == s.jetzt.form || f == s.jetzt.unter);
      Zeichenmaler.bild(c, m.karten[i], (zieht ? r.inflate(0.4) : r).inflate(1));
      if (da || hell || z.zeigerSichtbar && r.contains(z._zeiger)) {
        c.drawRRect(
          RRect.fromRectAndRadius(r.inflate(0.2), const Radius.circular(1.7)),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = hell ? 0.5 + 0.3 * puls : 0.4
            ..color = Color.fromRGBO(255, 214, 130, hell ? 0.6 + 0.4 * puls : 0.85),
        );
      }
    }
    if (s.stufe == 2 && z._leuchtet > t && s.frei) maleTippRing(c, m.vonDir(s.koerper.ort(s.jetzt.ort, true, s.haende[0].ort)), t, r: p.breiteDu * 0.16);
    maleEffekte(c, z.effekte, t);
    if (z.zeigerSichtbar) maleZeiger(c, z._zeiger);
    c.restore();
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
