import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/dienst.dart';
import 'bild/stift.dart' show rastere;
import 'dienst_spiel.dart';
import 'handgriff.dart';
import 'rahmen.dart';
import 'vorleser.dart';
import 'zustand.dart';

/// Den Abend eines Butlers mit seinen eigenen Handschuhen nachgehen, Zeile für Zeile ([DienstSpiel]).
class Dienstabend extends StatefulWidget {
  const Dienstabend({super.key, required this.szene, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Dienstabend> createState() => _DienstabendState();
}

class _DienstabendState extends HandgriffZustand<Dienstabend> {
  late final _spiel = DienstSpiel(widget.szene);

  /// Für Tests.
  DienstSpiel get spiel => _spiel;
  Dienstaufteilung get plan => _plan!;

  Dienstaufteilung? _plan;
  Size? _groesse;
  double _dichte = 2;
  double _grad = 2;
  ui.Image? _blatt, _uhr;
  final _zimmer = <Dienstmotiv, ui.Image>{};
  final _bleistift = <int, ui.Image>{}, _tinte = <int, ui.Image>{};

  /// Wo jede Zeile gerade steht, in Zeilen von oben.
  late final _lage = {for (final (k, i) in _spiel.blatt.indexed) i: k.toDouble()};
  late double _stunde = _spiel.zeile.stunde - 0.4;
  Offset _zeiger = Offset.zero;
  int? _gedrueckt, _wackelt;
  bool _begonnen = false, _ende = false;
  double _blende = 0, _wackel = 0, _schlag = 9, _schwung = 0, _licht = 0, _ruhe = 0, _ticks = 0;

  static const _dunkel = 0.34;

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
    for (final b in [?_blatt, ?_uhr, ..._zimmer.values, ..._bleistift.values, ..._tinte.values]) {
      b.dispose();
    }
    _zimmer.clear();
    _bleistift.clear();
    _tinte.clear();
  }

  @override
  Offset get zeiger => _zeiger;

  /// Wer leise gehen muss, geht auch mit den Pfeiltasten nicht zu schnell.
  @override
  double get tastenTempo => _spiel.phase != Dienstphase.tun ? 46 : (_spiel.griff is Traegt && (_spiel.griff as Traegt).leise ? 16 : 34) * _plan!.mass;

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel) return;
    _groesse = pixel;
    final p = _plan = Dienstaufteilung(frei, flaeche, _spiel.zeilen.length), d = _dichte = math.min(dichte, 2.0);
    if (!_begonnen) _zeiger = p.platz(0);
    _wegDamit();
    _blatt = rastere(pixel * d, (c) {
      c.scale(einheit * d);
      Dienstmaler.blatt(c, p);
    });
    _uhr = _raum(Dienstmaler.uhrgrund);
    _grad = Dienstmaler.schriftgrad(p.zeile, [for (final z in _spiel.zeilen) z.text]);
  }

  ui.Image _raum(void Function(Canvas c) male) {
    final p = _plan!, k = einheit * _dichte;
    return rastere(p.buehne.size * k, (c) {
      c
        ..scale(k)
        ..translate(p.ecke.dx - p.buehne.left, p.ecke.dy - p.buehne.top)
        ..scale(p.mass);
      male(c);
    });
  }

  ui.Image _zimmerBild(Dienstmotiv m) => _zimmer[m] ??= _raum((c) => Dienstmaler.zimmer(c, m));

  ui.Image _zeile(int i, bool tinte) => (tinte ? _tinte : _bleistift)[i] ??= () {
    final g = _plan!.zeile, k = einheit * _dichte * 1.1, z = _spiel.zeilen[i];
    return rastere(g * k, (c) {
      c
        ..scale(k)
        ..translate(g.width / 2, g.height / 2);
      Dienstmaler.zeile(c, g, z.um, z.text, grad: _grad, tinte: tinte, zittert: z.motiv == Dienstmotiv.donner);
    });
  }();

  // ------------------------------------------------------------------ Finger

  bool get _waehlbar => _spiel.phase == Dienstphase.waehlen || _spiel.phase == Dienstphase.schauen;

  int? _zeileBei(Offset p) {
    final a = _plan!;
    if (!a.blatt.contains(p)) return null;
    final k = ((p.dy - a.blatt.top - a.kopf) / a.zeile.height).floor();
    return k < 0 || k >= _spiel.zeilen.length ? null : _spiel.blatt[k];
  }

  @override
  void druecke(Offset p) {
    _zeiger = p;
    if (!_begonnen) setState(() => _begonnen = true);
    _ruhe = 0;
    lebe();
    if (_waehlbar) {
      _gedrueckt = _zeileBei(p);
    } else {
      _hoere(_spiel.druecke(_plan!.insZimmer(p)));
    }
  }

  @override
  void bewege(Offset p) {
    _zeiger = p;
    if (_spiel.phase == Dienstphase.tun && gedrueckt) {
      _ruhe = 0;
      _hoere(_spiel.bewege(_plan!.insZimmer(p)));
    }
    lebe();
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    final g = _gedrueckt;
    _gedrueckt = null;
    if (_waehlbar) {
      if (g != null && _zeileBei(p) == g) _nimm(g);
    } else {
      _spiel.lasse();
    }
    lebe();
  }

  @override
  void verwerfe() {
    _gedrueckt = null;
    _spiel.lasse();
  }

  void _nimm(int i) {
    final was = _spiel.nimm(i);
    if (was == Dienstding.frueh) {
      _wackelt = i;
      _wackel = 1;
      Haptics.medium();
      Klang.instanz.spiele('regung_uhr', laut: 0.7);
      final t = _spiel.zeilen[i].frueh;
      melde(t.isEmpty ? L.of(context).handgriff_dienst_frueh : t);
    } else {
      _hoere(was);
    }
  }

  /// Ein Zimmer geht auf. Wer mit Tasten spielt, hat die Hand gleich an der richtigen Stelle.
  void _greifbar() {
    _ruhe = 0;
    if (zeigerSichtbar) _zeiger = _plan!.ausZimmer(_wink);
  }

  /// Wo man anfassen soll, in Zimmereinheiten.
  Offset get _wink => switch (_spiel.griff) {
    Traegt() || Weckt() => _spiel.ort!,
    Reibt(:final wo) || Klopft(:final wo) => wo.center,
    Wartet() => const Offset(30, 28),
  };

  void _hoere(Dienstding? was) {
    if (was == null) return;
    final l = L.of(context), z = _spiel.zeile, m = z.motiv, k = Klang.instanz;
    void klinge(String n, double laut, [double hoehe = 1]) => k.spiele(n, laut: laut, tonhoehe: hoehe, spuerbar: false);
    switch (was) {
      case Dienstding.frueh:
        break;
      case Dienstding.los:
        Haptics.light();
        klinge('blatt', 0.5);
        _blende = 1;
        _schlag = 9;
        _schwung = _licht = 0;
        melde(null);
        Vorleser.lies(context, z.text);
        _greifbar();
      case Dienstding.rastet:
        Haptics.selection();
        m == Dienstmotiv.loeffel ? klinge('regung_geschirr', 0.35, 0.95 + (_spiel.t * 12).floor() * 0.03) : klinge('gang_leder', 0.22);
      case Dienstding.schlag:
        _schlag = 0;
        Haptics.medium();
        klinge(m == Dienstmotiv.klopfen ? 'klopfen' : 'regung_stoff', 0.7, 0.95 + (_spiel.schlaege % 3) * 0.04);
      case Dienstding.ziel:
        Haptics.light();
        klinge('lampen_an', 0.5);
      case Dienstding.nie:
        Haptics.medium();
        klinge('regung_seide', 0.5);
        melde(z.nie.isEmpty ? l.handgriff_dienst_nie : z.nie);
      case Dienstding.klirrt:
        Haptics.medium();
        klinge('eigen_schluessel', 0.7);
        _schwung = _licht = 1;
        melde(widget.szene.text('klirrt', l.handgriff_dienst_klirrt));
      case Dienstding.weiter:
        Haptics.light();
        klinge(switch (m) { Dienstmotiv.tee => 'hand_porzellan', Dienstmotiv.silber => 'hand_tuch', _ => 'regung_stoff' }, 0.45);
        _greifbar();
        setState(() {});
      case Dienstding.getan:
        Haptics.medium();
        if (m == Dienstmotiv.klopfen) {
          _schlag = 0;
          klinge('klopfen', 0.7);
        }
        klinge(switch (m) {
          Dienstmotiv.tee => 'ding_tasse',
          Dienstmotiv.lampen => 'lampen_an',
          Dienstmotiv.silber || Dienstmotiv.loeffel => 'regung_geschirr',
          Dienstmotiv.kissen => 'hand_feuer',
          _ => 'feder',
        }, 0.45);
        if (m == Dienstmotiv.klopfen || m == Dienstmotiv.donner) ruheTasten();
        melde(z.gut.isEmpty ? null : z.gut);
    }
    setState(() {});
    lebe();
  }

  void _tipp() {
    if (!_begonnen) setState(() => _begonnen = true);
    final l = L.of(context), tut = _spiel.phase == Dienstphase.tun, was = _spiel.tipp();
    if (tut) {
      melde(l.handgriff_dienst_tipp_tun);
    } else if (was == null) {
      melde(l.handgriff_dienst_tipp_zeile);
    }
    _hoere(was);
    setState(() {});
    lebe();
  }

  String _hinweis(L l) => switch (_spiel.griff) {
    Traegt(leise: true) => l.handgriff_dienst_leise,
    Traegt() => l.handgriff_dienst_tragen,
    Reibt() => l.handgriff_dienst_reiben,
    Klopft() => _spiel.motiv == Dienstmotiv.klopfen ? l.handgriff_dienst_klopfen : l.handgriff_dienst_schuetteln,
    Wartet() => _spiel.motiv == Dienstmotiv.tee ? l.handgriff_dienst_giessen : l.handgriff_dienst_warten,
    Weckt() => l.handgriff_dienst_lampen,
  };

  // ---------------------------------------------------------------------- Uhr

  @override
  bool schritt(double dt) {
    final p = _plan;
    if (p == null) return true;
    final ruhig = MediaQuery.disableAnimationsOf(context), phase = _spiel.phase, war = _spiel.t, zu = _spiel.fertig;
    _hoere(_spiel.schritt(dt));
    final m = _spiel.motiv;
    if (phase == Dienstphase.tun && m == Dienstmotiv.donner) {
      // Es tickt noch, bis zum Donner.
      if (war < 0.86 && (_spiel.t * 9).floor() > (war * 9).floor()) Klang.instanz.spiele('regung_uhr', laut: 0.5, tonhoehe: (_spiel.t * 9).floor().isEven ? 1 : 0.9, spuerbar: false);
      if (war < 0.64 && _spiel.t >= 0.64) Klang.instanz.spiele('donner', laut: 0.35, tonhoehe: 0.8);
      if (war < 0.86 && _spiel.t >= 0.86) Klang.instanz.spiele('donner', laut: 1);
    }
    if (phase == Dienstphase.tun && m == Dienstmotiv.silber && _spiel.griffnummer == 0 && _spiel.t > war) streicht();
    if (phase != _spiel.phase) {
      if (_spiel.phase == Dienstphase.waehlen || _spiel.geschafft) _blende = 1;
      if (_spiel.phase == Dienstphase.waehlen && zeigerSichtbar) _zeiger = p.platz(_spiel.nummer.toDouble());
      if (_spiel.geschafft) Klang.instanz.spiele('erfolg', laut: 0.35);
      setState(() {});
    }
    if (zu != _spiel.fertig) setState(() {});
    // Die Zeiger holen auf, solange man die Uhr sieht.
    final soll = _spiel.zeile.stunde;
    if (_begonnen && _spiel.phase == Dienstphase.waehlen && _stunde < soll) {
      final alt = _stunde;
      _stunde = ruhig ? soll : math.min(soll, _stunde + dt * math.max(0.12, (soll - _stunde) * 2.4));
      _ticks += _stunde - alt;
      if (_ticks > 0.08) {
        _ticks = 0;
        Klang.instanz.spiele('regung_uhr', laut: 0.3, spuerbar: false);
      }
    }
    _blende = math.max(0, _blende - dt / _dunkel);
    _wackel = math.max(0, _wackel - dt * 2.2);
    _schwung = math.max(0, _schwung - dt * 0.9);
    _licht = math.max(0, _licht - dt * 0.6);
    _schlag += dt;
    _ruhe += dt;
    for (final (k, i) in _spiel.blatt.indexed) {
      _lage[i] = ruhig ? k.toDouble() : _lage[i]! + (k - _lage[i]!) * (1 - math.exp(-dt * 9));
    }
    return true;
  }

  Handschuhe get _schuhe {
    double hat(Dienstmotiv m) {
      final i = _spiel.zeilen.indexWhere((z) => z.motiv == m);
      return i >= 0 && (i < _spiel.nummer || i == _spiel.nummer && _spiel.phase == Dienstphase.schauen) ? 1 : 0;
    }

    // Zum Anklopfen hat er ein neues Paar an.
    if (_spiel.motiv == Dienstmotiv.klopfen && _spiel.phase != Dienstphase.waehlen) return const Handschuhe(neu: 1);
    return Handschuhe(tee: hat(Dienstmotiv.tee), tinte: hat(Dienstmotiv.donner), wachs: hat(Dienstmotiv.silber));
  }

  void _fertig() => widget.szene.text('ende').isEmpty ? widget.onFertig(_spiel.ergebnis) : setState(() => _ende = true);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), n = _spiel.zeilen.length, g = MediaQuery.sizeOf(context);
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: _spiel.phase == Dienstphase.tun ? _hinweis(l) : widget.szene.text('auftrag', l.handgriff_dienst_auftrag),
      stand: '${_spiel.nummer + (_spiel.phase == Dienstphase.schauen ? 1 : 0)} / $n',
      onZurueck: widget.onZurueck,
      onTipp: _spiel.geschafft || _spiel.phase == Dienstphase.schauen || _spiel.selbst ? null : _tipp,
      onTaste: verarbeiteTaste,
      meldungUnten: g.height > g.width * 0.9 ? null : Dienstaufteilung.teil(g),
      meldung: meldung ?? (_begonnen ? null : widget.szene.text('anfang', l.handgriff_dienst_hilfe)),
      fertig: _spiel.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('dienst-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(_spiel.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('dienst-flaeche'), maler: () => _Maler(this)),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _DienstabendState z;

  @override
  void paint(Canvas c, Size size) {
    final s = z._spiel, p = z._plan!, t = z.zeit.value, fein = Paint()..filterQuality = FilterQuality.medium;
    Rect voll(ui.Image b) => Rect.fromLTWH(0, 0, b.width.toDouble(), b.height.toDouble());
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..drawImageRect(z._blatt!, voll(z._blatt!), Offset.zero & size, fein)
      ..scale(z.einheit);
    _zeilen(c, p, t);

    final tut = s.phase == Dienstphase.tun || s.phase == Dienstphase.schauen || s.geschafft, bild = tut ? z._zimmerBild(s.motiv) : z._uhr!, ruhig = MediaQuery.disableAnimationsOf(z.context);
    c
      ..save()
      ..clipRect(p.buehne)
      ..drawImageRect(bild, voll(bild), p.buehne, fein)
      ..translate(p.ecke.dx, p.ecke.dy)
      ..scale(p.mass);
    final stand = Dienststand(
      griff: s.griffnummer,
      t: s.t,
      zeit: ruhig ? 0.6 : t,
      ort: s.phase == Dienstphase.tun ? s.ort : null,
      hand: s.selbst && s.griff is Reibt ? Offset(30 + 16 * math.sin(t * 9), 37) : s.hand,
      greift: s.greift || s.selbst,
      brennt: s.brennt,
      schlaege: s.schlaege,
      schlag: z._schlag,
      schwung: z._schwung,
      licht: z._licht,
      schau: s.phase == Dienstphase.schauen ? math.max(0.001, (s.seit / DienstSpiel.schauzeit).clamp(0.0, 1.0)) : (s.geschafft ? 1 : 0),
      schuhe: z._schuhe,
    );
    if (tut) {
      Dienstmaler.dinge(c, s.motiv, stand);
      if (s.phase == Dienstphase.tun && !s.greift && !s.selbst && z._ruhe > 0.5) _winke(c, s, t);
      if (s.phase == Dienstphase.tun && s.greift && s.griff is Traegt) Dienstmaler.ziel(c, (s.griff as Traegt).nach, t);
    } else {
      Dienstmaler.uhr(c, z._stunde, stand);
    }
    if (z._blende > 0) c.drawRect(Dienstmaler.raum.inflate(12), Paint()..color = Color.fromRGBO(7, 6, 11, z._blende));
    c.restore();
    c.drawLine(p.hoch ? p.buehne.bottomLeft : p.buehne.topRight, p.buehne.bottomRight, Paint()
      ..strokeWidth = 0.9
      ..color = const Color(0xFF1B1210));
    if (z.zeigerSichtbar && !s.geschafft) maleZeiger(c, z._zeiger);
    maleEffekte(c, z.effekte, t);
    c.restore();
  }

  void _winke(Canvas c, DienstSpiel s, double t) {
    final g = s.griff;
    if (g is Traegt && !z.gedrueckt) {
      // Ein paar Punkte zeigen den Weg.
      final u = (z._ruhe % 1.8) / 1.8;
      for (var i = 0; i < 6; i++) {
        final k = u - i * 0.05;
        if (k > 0 && k < 1) c.drawCircle(Offset.lerp(s.ort, g.nach, Curves.easeInOut.transform(k))!, 0.9 - i * 0.1, Paint()..color = Color.fromRGBO(150, 240, 165, 0.7 * (1 - i / 6)));
      }
    }
    Dienstmaler.ring(c, z._wink, t);
  }

  void _zeilen(Canvas c, Dienstaufteilung p, double t) {
    final s = z._spiel, g = p.zeile, waehlt = s.phase == Dienstphase.waehlen;
    Dienstmaler.kopf(c, p, '${z.widget.szene.text('kopf')}, ${s.zeile.um}');
    for (final i in s.stapel) {
      final fertig = i < s.nummer || i == s.nummer && s.phase == Dienstphase.schauen, dran = i == s.nummer && s.phase == Dienstphase.tun, m = p.platz(z._lage[i]!), r = Rect.fromCenter(center: Offset.zero, width: g.width, height: g.height);
      c
        ..save()
        ..translate(m.dx + (z._wackelt == i ? math.sin(t * 40) * z._wackel * 0.9 : 0), m.dy);
      final unter = waehlt && !fertig && (z._gedrueckt == i || z.zeigerSichtbar && z._zeileBei(z._zeiger) == i);
      if (dran || unter || s.glimmt == i) {
        c.drawRRect(RRect.fromRectAndRadius(r.deflate(0.2), const Radius.circular(0.6)), Paint()..color = s.glimmt == i ? Color.fromRGBO(110, 200, 130, 0.35 + 0.15 * math.sin(t * 5)) : (dran ? const Color(0x55F0C860) : const Color(0x336A7A98)));
      }
      final b = z._zeile(i, fertig);
      // Die Tinte läuft von links nach rechts über das Blatt.
      final u = i == s.nummer && s.phase == Dienstphase.schauen ? (s.seit / 0.9).clamp(0.0, 1.0) : 1.0, quelle = Rect.fromLTWH(0, 0, b.width.toDouble(), b.height.toDouble());
      if (u < 1) {
        final alt = z._zeile(i, false);
        c.drawImageRect(alt, quelle, r, Paint()..filterQuality = FilterQuality.medium);
      }
      c
        ..clipRect(Rect.fromLTWH(r.left, r.top, r.width * u, r.height))
        ..drawImageRect(b, quelle, r, Paint()
          ..filterQuality = FilterQuality.medium
          ..color = Color.fromRGBO(0, 0, 0, fertig || waehlt || dran ? 1 : 0.45))
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
