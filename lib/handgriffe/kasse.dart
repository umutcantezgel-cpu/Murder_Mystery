import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../ermittlung/bausteine.dart' show Sprecher;
import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/stift.dart' show rastere;
import 'bild/zaehltisch.dart';
import 'handgriff.dart';
import 'kasse_spiel.dart';
import 'rahmen.dart';
import 'zustand.dart';

/// Geld zählen am Tisch der Kassenwartin ([KasseSpiel]).
class Kasse extends StatefulWidget {
  const Kasse({super.key, required this.szene, this.leute, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final Sprecher? Function(String id)? leute;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Kasse> createState() => _KasseState();
}

/// Ein Weg von hier nach da, für eine Münze.
class _Flug {
  _Flug(this.stueck, this.ort, this.dreh);

  final Kassenstueck stueck;
  Offset ort, von = Offset.zero, nach = Offset.zero;
  double dreh, warte = 0, t = 1, dauer = 0.4, gross = 1;

  /// In welcher Lage sie in ihrer Rinne liegt, von unten gezählt.
  int lage = 0;
  bool klirrt = false;

  void los(Offset wohin, {double nachher = 0, required double sekunden}) {
    von = ort;
    nach = wohin;
    warte = nachher;
    dauer = sekunden;
    t = 0;
    klirrt = true;
  }
}

/// Ein Geräuschwort, das gerade verfliegt.
class _Laut {
  _Laut(this.wort, this.ort, {required this.metall});
  final String wort;
  final Offset ort;
  final bool metall;
  double alter = 0;
}

class _KasseState extends HandgriffZustand<Kasse> {
  late final _spiel = KasseSpiel(widget.szene);

  /// Für Tests.
  KasseSpiel get spiel => _spiel;
  Kassenplan get plan => _plan!;
  Offset ortVon(Kassenstueck s) => _fluege.firstWhere((f) => f.stueck == s).ort;
  bool get still => _fluege.every((f) => f.t >= 1) && _raeumt == null;

  Kassenplan? _plan;
  ui.Image? _tisch, _brett, _gang;
  List<ui.Image> _muenzen = [];
  final _toepfe = <(int, bool), ui.Image>{};
  ui.Image? _sohle;
  String _sohlenArt = '';
  Size? _groesse;
  double _dichte = 2, _k = 10;
  Offset _zeiger = Offset.zero;
  bool _begonnen = false, _ende = false, _wischt = false;
  int _falsch = 0;

  var _fluege = <_Flug>[];
  double _scheppert = 0;

  /// Seit wann das Urteil steht; dann räumt sich der Tisch.
  double? _raeumt;

  // Im Gang.
  double _lauf = 0;
  int _tritt = 0;
  final _laute = <_Laut>[];

  /// Welche Münze jemand mit sich herumträgt: die, die in einem Häufchen fehlt.
  int get _fehlt => _spiel.haufen.map((h) => h.abweichung < 0 ? h.falsch : null).nonNulls.firstOrNull ?? 6;

  // Unter der Sohle.
  double _gezeigt = 0, _ab = 0;
  Offset _griff = Offset.zero, _zug = Offset.zero, _federt = Offset.zero;
  bool _zieht = false;

  /// So lange dauert ein Schritt, und so schnell geht es voran.
  static const _schrittdauer = 0.46;
  static const _luft = 3.4;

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
    for (final b in [?_tisch, ?_brett, ?_gang, ?_sohle, ..._muenzen, ..._toepfe.values]) {
      b.dispose();
    }
    _toepfe.clear();
    _sohle = null;
    _sohlenArt = '';
  }

  @override
  Offset get zeiger => _zeiger;

  bool get _amTisch => _spiel.phase == Kassenphase.waehlen || _spiel.phase == Kassenphase.zaehlen || _spiel.geschafft && _spiel.gaenger.isEmpty;

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel) return;
    final alt = _plan;
    _groesse = pixel;
    final p = _plan = Kassenplan(frei, flaeche, _spiel.haufen.length), d = _dichte = math.min(dichte, 2.0);
    p.personen = math.max(1, _spiel.gaenger.length);
    _zeiger = p.topfOrt(0);
    _wegDamit();
    final ganz = Offset.zero & flaeche;
    _tisch = rastere(pixel * d, (c) {
      c.scale(einheit * d);
      Zaehltisch.tisch(c, ganz, p);
    });
    _k = einheit * d * p.m;
    _brett = rastere(const Size(60, 44) * _k, (c) {
      c
        ..scale(_k)
        ..translate(30, 22);
      Zaehltisch.brett(c);
    });
    _muenzen = [
      for (var i = 0; i < muenzsorten.length; i++)
        rastere(const Size.square(2 * _luft) * _k, (c) {
          c
            ..scale(_k)
            ..translate(_luft, _luft);
          Zaehltisch.muenze(c, i);
        }),
    ];
    _gang = _spiel.gaenger.isEmpty
        ? null
        : rastere(pixel * d, (c) {
            c.scale(einheit * d);
            Zaehltisch.gang(c, p, ganz);
          });
    // Nach dem Drehen liegt alles wieder an seinem Platz.
    if (alt != null && _spiel.offen != null) _lege();
  }

  void _lege() {
    final p = _plan!, h = _spiel.offen!, streu = p.streue(h.stuecke.length, 7 + h.stuecke.length);
    for (final (i, f) in _fluege.indexed) {
      f
        ..t = 1
        ..warte = 0
        ..ort = !f.stueck.weg
            ? streu[i]
            : f.stueck.rinne < 0
            ? p.schale
            : p.inRinne(f.stueck.rinne, f.lage);
    }
  }

  ui.Image _topf(int i, bool leer) => _toepfe[(i, leer)] ??= rastere(const Size(16, 20) * einheit * _dichte * _plan!.topf, (c) {
    c
      ..scale(einheit * _dichte * _plan!.topf)
      ..translate(8, 10);
    Zaehltisch.behaelter(c, _spiel.haufen[i].worin, leer: leer, samen: i);
  });

  ui.Image _sohleVon(String art) {
    if (_sohlenArt != art) {
      _sohle?.dispose();
      _sohlenArt = art;
      final k = einheit * _dichte * _plan!.sohleMass;
      _sohle = rastere(const Size(26, 58) * k, (c) {
        c
          ..scale(k)
          ..translate(13, 29);
        Zaehltisch.sohle(c, art);
      });
    }
    return _sohle!;
  }

  // --- Tisch ---------------------------------------------------------------------------------

  void _oeffne(int i) {
    if (!_spiel.oeffne(i)) return;
    final p = _plan!, h = _spiel.offen!, streu = p.streue(h.stuecke.length, 7 + h.stuecke.length), z = math.Random(h.stuecke.length);
    _fluege = [
      for (final (k, s) in h.stuecke.indexed) _Flug(s, p.topfOrt(i), z.nextDouble() * 1.2 - 0.6)..los(streu[k], nachher: k * 0.025, sekunden: 0.34 + z.nextDouble() * 0.16),
    ];
    Haptics.medium();
    Klang.instanz
      ..spiele('eigen_kleingeld', laut: 0.8)
      ..spiele('muenze', laut: 0.5, nach: const Duration(milliseconds: 420), spuerbar: false);
    if (h.text.isNotEmpty) melde(h.text);
    setState(() {});
  }

  /// Wischt weg, was auf dem Strich von [a] nach [b] liegt.
  void _wische(Offset a, Offset b) {
    final p = _plan!, weit = zeigerSichtbar ? 2.8 : 1.4, strecke = b - a, l = strecke.distanceSquared;
    for (final f in _fluege) {
      if (f.stueck.weg || f.t < 1) continue;
      final t = l == 0 ? 0.0 : (((f.ort - a).dx * strecke.dx + (f.ort - a).dy * strecke.dy) / l).clamp(0.0, 1.0);
      if ((f.ort - (a + strecke * t)).distance > 2.6 * p.m + weit) continue;
      _nimm(f);
    }
  }

  void _nimm(_Flug f) {
    final p = _plan!, h = _spiel.offen!, i = f.stueck.rinne;
    f.lage = i < 0 ? 0 : h.liegt(i);
    if (!_spiel.wische(f.stueck)) return;
    f.los(i < 0 ? p.schale : p.inRinne(i, f.lage), sekunden: 0.3);
    Haptics.selection();
    if (i < 0) {
      if (h.fund.isNotEmpty) melde(h.fund);
    } else if (h.sortiert && meldung == null) {
      melde(L.of(context).handgriff_kasse_vergleiche);
    }
    if (h.sortiert) setState(() {});
  }

  void _urteile(int? rinne) {
    final h = _spiel.offen, l = L.of(context);
    if (h == null || !h.sortiert || _raeumt != null) return;
    if (_spiel.urteile(rinne)) {
      _raeumt = 0;
      final stimmt = rinne == null;
      Haptics.heavy();
      Klang.instanz.spiele('stempel', laut: 0.6);
      zeigeEffekt(stimmt ? _plan!.brett : _plan!.inRinne(rinne, h.ist[rinne]), funkeln: true);
      melde(h.gut.isNotEmpty ? h.gut : stimmt ? l.handgriff_kasse_gut : (h.abweichung < 0 ? l.handgriff_kasse_zuwenig : l.handgriff_kasse_zuviel)(Zaehltisch.wert(rinne)));
    } else {
      Haptics.light();
      Klang.instanz.spiele('ruettel', laut: 0.35);
      final f = widget.szene.worte('falsch');
      melde(rinne != null ? l.handgriff_kasse_rinne_stimmt(Zaehltisch.wert(rinne)) : f.isEmpty ? l.handgriff_kasse_falsch : f[_falsch++ % f.length]);
    }
    setState(() {});
    lebe();
  }

  void _raeume() {
    final p = _plan!, i = _spiel.haufen.indexOf(_spiel.offen!);
    for (final (k, f) in _fluege.indexed) {
      f.los(p.topfOrt(i), nachher: k * 0.012, sekunden: 0.3);
    }
    Klang.instanz.spiele('eigen_kleingeld', laut: 0.45);
  }

  // --- Gang ----------------------------------------------------------------------------------

  void _lassGehen(int i) {
    if (_spiel.geht == _spiel.gaenger[i]) return;
    _spiel.lassGehen(i);
    _lauf = 0;
    _tritt = 0;
    _laute.clear();
    Haptics.selection();
    melde(null);
    setState(() {});
  }

  /// Wo der Gehende gerade ist, wohin er schaut und welcher Schritt es ist.
  ({Offset ort, double blick, double geht}) _gang_() {
    final p = _plan!, i = _spiel.gaenger.indexOf(_spiel.geht!), start = p.steht(i);
    const vor = 0.7;
    if (_lauf < vor) {
      final t = _lauf / vor;
      return (ort: Offset(start.dx, ui.lerpDouble(start.dy, p.laufhoehe, t)!), blick: math.pi / 4, geht: 1);
    }
    // Hin und her auf dem Läufer.
    final breit = p.frei.width - 12, tempo = p.hoch ? 13.0 : 17.0, x0 = start.dx - p.frei.left - 6;
    var x = (x0 + (_lauf - vor) * tempo) % (2 * breit);
    final rechts = x < breit;
    if (!rechts) x = 2 * breit - x;
    return (ort: Offset(p.frei.left + 6 + x, p.laufhoehe), blick: rechts ? -math.pi / 4 : math.pi * 3 / 4, geht: 1);
  }

  void _tritt_() {
    final g = _spiel.geht!, o = _gang_(), k = _plan!.gross, links = _tritt.isEven, lage = ((o.ort.dx - _plan!.frei.center.dx) / _plan!.frei.width).clamp(-0.5, 0.5);
    Klang.instanz.spiele('gang_${g.gang}', laut: 0.75, lage: lage, spuerbar: false);
    final fuss = o.ort + Offset(links ? -3 : 3, -1.5);
    final wo = switch (g.wo) {
      'links' => links ? fuss : null,
      'rechts' => links ? null : fuss,
      'beide' => fuss,
      'hand' => links ? null : o.ort + Offset(9 * k, -26 * k),
      _ => links ? o.ort + Offset(6 * k, -30 * k) : null,
    };
    if (wo == null) return;
    if (g.klang.isNotEmpty) Klang.instanz.spiele(g.klang, laut: g.hat ? 0.85 : 0.6, tonhoehe: g.hat ? 1.25 : 1, lage: lage, spuerbar: g.hat);
    _laute.add(_Laut(g.wort, wo + Offset(0, g.wo == 'guertel' || g.wo == 'hand' ? 0 : 5.4), metall: g.hat));
  }

  void _zeigeSohle() {
    final g = _spiel.geht!, richtig = _spiel.zeigeSohle();
    ruheTasten();
    _gezeigt = _ab = 0;
    _zug = _griff = _federt = Offset.zero;
    _zieht = false;
    _zeiger = _plan!.klebestelle;
    Haptics.medium();
    Klang.instanz.spiele('stufe', laut: 0.4);
    melde(richtig ? widget.szene.text('klebt', L.of(context).handgriff_kasse_klebt) : g.text.isEmpty ? L.of(context).handgriff_kasse_sauber : g.text);
    setState(() {});
    lebe();
  }

  /// Ab hier reißt das Kaugummi.
  double get _reisst => 13 * _plan!.sohleMass;

  void _loese() {
    _zieht = false;
    _spiel.loese();
    ruheTasten();
    Haptics.heavy();
    Klang.instanz
      ..spiele('faden_reisst', laut: 0.6)
      ..spiele('muenze', laut: 0.9, nach: const Duration(milliseconds: 180))
      ..spiele('glocke', laut: 0.35, tonhoehe: 1.4, nach: const Duration(milliseconds: 420));
    zeigeEffekt(_plan!.klebestelle + _zug, funkeln: true);
    if (_spiel.geht!.text.isNotEmpty) melde(_spiel.geht!.text);
    setState(() {});
  }

  // --- Hand ----------------------------------------------------------------------------------

  @override
  void druecke(Offset p) {
    if (!_begonnen) setState(() => _begonnen = true);
    _zeiger = p;
    lebe();
    switch (_spiel.phase) {
      case Kassenphase.waehlen:
        if (_plan!.topfBei(p) case final i? when _raeumt == null) _oeffne(i);
      case Kassenphase.zaehlen:
        if (_raeumt != null) return;
        if (_spiel.offen!.sortiert) {
          if (_plan!.rinneBei(p) case final i?) _urteile(i);
        } else {
          // Wer weitermacht, hat gelesen, und die Meldung gibt das Tuch wieder frei.
          if (meldung != null) melde(null);
          _wischt = true;
          _wische(p, p);
        }
      case Kassenphase.gehen:
        if (_plan!.personBei(p) case final i?) _lassGehen(i);
      case Kassenphase.sohle:
        if (_spiel.geht!.hat && (p - _plan!.klebestelle - _zug).distance < 5.5 * _plan!.sohleMass + 2) {
          _zieht = true;
          _griff = p;
          Haptics.selection();
        }
      case Kassenphase.fertig:
    }
  }

  @override
  void bewege(Offset p) {
    if (_wischt && _spiel.phase == Kassenphase.zaehlen) _wische(_zeiger, p);
    _zeiger = p;
    if (!_zieht) return;
    lebe();
    final v = p - _griff, weit = v.distance;
    // Es gibt nur widerwillig nach.
    _zug = weit == 0 ? Offset.zero : v / weit * _reisst * 0.95 * (1 - math.exp(-weit / (_reisst * 0.7)));
    if (weit > _reisst * 1.15) _loese();
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    _wischt = false;
    if (_zieht) {
      _zieht = false;
      Klang.instanz.spiele('faden_ab', laut: 0.3);
    }
  }

  @override
  void verwerfe() => _wischt = _zieht = false;

  @override
  bool schritt(double dt) {
    if (_plan == null) return true;
    _scheppert = math.max(0, _scheppert - dt);
    for (final f in _fluege) {
      if (f.t >= 1) continue;
      if (f.warte > 0) {
        f.warte -= dt;
        continue;
      }
      f.t = math.min(1, f.t + dt / f.dauer);
      final u = Curves.easeOutQuad.transform(f.t);
      f
        ..ort = Offset.lerp(f.von, f.nach, u)!
        ..gross = 1 + 0.28 * math.sin(f.t * math.pi);
      if (f.t >= 1 && f.klirrt && _raeumt == null) {
        f.klirrt = false;
        // Große klingen tiefer, und nie mehr als ein paar zugleich.
        if (_scheppert == 0) {
          final r = f.stueck.rinne;
          Klang.instanz.spiele(r < 0 ? 'knopf' : 'muenze', laut: f.stueck.weg ? 0.5 : 0.25, tonhoehe: r < 0 ? 1 : 0.86 + 0.05 * r, spuerbar: false);
          _scheppert = 0.05;
        }
      }
    }
    if (_raeumt case final r?) {
      final wartet = _spiel.offen?.falsch == null ? 1.5 : 2.4;
      if (r < wartet && r + dt >= wartet) _raeume();
      _raeumt = r + dt;
      if (r > wartet + 0.7) {
        _raeumt = null;
        _fluege = [];
        _spiel.raeume();
        if (_spiel.phase == Kassenphase.gehen) {
          _zeiger = _plan!.steht(0) - Offset(0, 30 * _plan!.gross);
          melde(widget.szene.text('gang', L.of(context).handgriff_kasse_gang));
        } else if (_spiel.geschafft) {
          ruheTasten();
          Klang.instanz.spiele('glocke', laut: 0.4, tonhoehe: 1.4);
        }
        setState(() {});
      }
    }
    if (_spiel.phase == Kassenphase.gehen && _spiel.geht != null) {
      final vor = _lauf;
      _lauf += dt;
      if ((_lauf / _schrittdauer).floor() > (vor / _schrittdauer).floor()) {
        _tritt++;
        _tritt_();
      }
      if (vor < 1.4 && _lauf >= 1.4) setState(() {});
    }
    for (final l in _laute) {
      l.alter += dt / 0.8;
    }
    _laute.removeWhere((l) => l.alter > 1);
    if (_spiel.phase == Kassenphase.sohle) {
      _gezeigt += dt;
      if (!_spiel.geht!.hat && _gezeigt > 3.6) {
        _spiel.zurueckZumGehen();
        setState(() {});
      }
      if (!_zieht && _zug != Offset.zero) {
        _federt += (-_zug * 190 - _federt * 9) * dt;
        _zug += _federt * dt;
        if (_zug.distance < 0.05 && _federt.distance < 0.5) _zug = _federt = Offset.zero;
      }
    }
    if (_spiel.geschafft) {
      final fertig = _spiel.fertig;
      _spiel.vorbei += dt;
      _ab = math.min(1, _ab + dt / 0.8);
      if (_spiel.fertig && !fertig) setState(() {});
    }
    return true;
  }

  void _tipp() {
    if (!_begonnen) setState(() => _begonnen = true);
    if (_raeumt != null || _spiel.phase == Kassenphase.sohle && !_spiel.geht!.hat) return;
    final l = L.of(context), was = _spiel.tipp();
    if (was == 'wische') {
      for (final f in _fluege.where((f) => !f.stueck.weg && f.t >= 1).take(6).toList()) {
        _nimm(f);
      }
    }
    melde(switch (was) {
      'haufen' => l.handgriff_kasse_tipp_haufen,
      'wische' => l.handgriff_kasse_tipp_wische,
      'vergleiche' => l.handgriff_kasse_tipp_vergleiche,
      'rinne' => l.handgriff_kasse_tipp_rinne,
      'stimmt' => l.handgriff_kasse_tipp_stimmt,
      'hoer' => l.handgriff_kasse_tipp_hoer,
      'person' => l.handgriff_kasse_tipp_person,
      _ => l.handgriff_kasse_tipp_zieh,
    });
    lebe();
  }

  void _fertig() => widget.szene.text('ende').isEmpty ? widget.onFertig(_spiel.ergebnis) : setState(() => _ende = true);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = _spiel;
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: widget.szene.text('auftrag', l.handgriff_kasse_auftrag),
      stand: s.phase.index > 1 ? null : l.handgriff_kasse_stand(s.haufen.where((h) => h.geprueft).length, s.haufen.length),
      onZurueck: widget.onZurueck,
      onTipp: s.geschafft ? null : _tipp,
      onTaste: verarbeiteTaste,
      meldung: meldung ?? (_begonnen ? null : widget.szene.text('anfang', l.handgriff_kasse_hilfe)),
      fertig: s.fertig
          ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('kasse-fertig'))
          : s.phase == Kassenphase.zaehlen && s.offen!.sortiert && _raeumt == null
          ? HandgriffFertig(l.handgriff_kasse_stimmt, () => _urteile(null), schluessel: const Key('kasse-stimmt'))
          : s.phase == Kassenphase.gehen && s.geht != null && _lauf >= 1.4
          ? HandgriffFertig(l.handgriff_kasse_schuh, _zeigeSohle, schluessel: const Key('kasse-schuh'))
          : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(_spiel.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('kasse-flaeche'), maler: () => _Maler(this, l, MediaQuery.disableAnimationsOf(context))),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z, this.l, this.ruhig) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _KasseState z;
  final L l;
  final bool ruhig;

  static final _fein = Paint()..filterQuality = FilterQuality.medium;

  static Rect _voll(ui.Image b) => Rect.fromLTWH(0, 0, b.width.toDouble(), b.height.toDouble());

  @override
  void paint(Canvas c, Size size) {
    final p = z._plan!, ganz = Offset.zero & (size / z.einheit);
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit);
    if (z._amTisch) {
      c.drawImageRect(z._tisch!, _voll(z._tisch!), ganz, _fein);
      _malTisch(c, p);
    } else if (z._spiel.phase == Kassenphase.gehen) {
      c.drawImageRect(z._gang!, _voll(z._gang!), ganz, _fein);
      _malGang(c, p);
    } else {
      c
        ..drawImageRect(z._gang!, _voll(z._gang!), ganz, _fein)
        ..drawRect(ganz, Paint()..color = const Color(0x99120C0A));
      _malSohle(c, p);
    }
    if (z.zeigerSichtbar) maleZeiger(c, z._zeiger);
    maleEffekte(c, z.effekte, z.zeit.value);
    c.restore();
  }

  void _malTisch(Canvas c, Kassenplan p) {
    final spiel = z._spiel, t = ruhig ? 0.3 : z.zeit.value, waehlt = spiel.phase == Kassenphase.waehlen;
    for (final (i, h) in spiel.haufen.indexed) {
      final o = p.topfOrt(i), b = z._topf(i, spiel.offen == h && (z._raeumt ?? 0) < 2.9);
      final winkt = waehlt && !h.geprueft ? 0.5 + 0.5 * math.sin(t * 3 + i * 1.4) : 0.0;
      if (spiel.gezeigterHaufen == i) maleTippRing(c, o, z.zeit.value, r: 9);
      c
        ..save()
        ..translate(o.dx, o.dy)
        ..scale(p.topf * (1 + 0.025 * winkt));
      if (z.zeigerSichtbar && waehlt && p.topfBei(z._zeiger) == i) {
        c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(-7, -5.8, 7, 8.8), const Radius.circular(1.2)), _rahmen);
      }
      c.drawImageRect(b, _voll(b), const Rect.fromLTRB(-8, -10, 8, 10), h.geprueft ? _blass : _fein);
      Zaehltisch.schild(c, h.name, geprueft: h.geprueft, stimmt: h.falsch == null, cent: l.handgriff_kasse_cent('${h.abweichung > 0 ? '+' : '−'}${h.abweichung.abs()}'), leuchtet: winkt);
      c.restore();
    }
    final offen = spiel.offen;
    c
      ..save()
      ..translate(p.brett.dx, p.brett.dy)
      ..scale(p.m)
      ..drawImageRect(z._brett!, _voll(z._brett!), const Rect.fromLTRB(-30, -22, 30, 22).translate(0, p.holz), _fein);
    if (offen != null) {
      c.translate(0, p.zettel);
      Zaehltisch.zettel(c, offen, marke: spiel.gezeigteRinne ?? (offen.geprueft ? offen.falsch : null), t: t, passt: offen.geprueft && offen.falsch == null);
      c.translate(0, p.holz - p.zettel);
      if (offen.sortiert && !offen.geprueft && z.zeigerSichtbar) {
        if (p.rinneBei(z._zeiger) case final i?) {
          c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset((i - 3.5) * Kassenplan.rinne, 2.6), width: 6.4, height: 34.6), const Radius.circular(1.4)), _rahmen);
        }
      }
    }
    c.restore();
    if (offen == null) return;
    if (offen.schein > 0 && (z._raeumt ?? 0) < 2.6) {
      c
        ..save()
        ..translate(p.tuch.left + 9.4 * p.topf, p.tuch.bottom - 5 * p.topf)
        ..rotate(-0.1)
        ..scale(p.topf * 0.9);
      Zaehltisch.schein(c, offen.schein);
      c.restore();
    }
    // Was in einer Rinne liegt, von unten nach oben; was fliegt, über allem.
    final liegt = z._fluege.where((f) => f.stueck.weg && f.t >= 1).toList()..sort((a, b) => a.lage - b.lage);
    for (final f in [...liegt, ...z._fluege.where((f) => !f.stueck.weg || f.t < 1)]) {
      _stueck(c, p, f);
    }
    if (offen.sortiert && (spiel.zaehltMit(offen) || offen.geprueft) && z._raeumt == null) {
      c
        ..save()
        ..translate(p.brett.dx, p.brett.dy + p.holz * p.m)
        ..scale(p.m);
      for (final (i, n) in offen.ist.indexed) {
        Zaehltisch.stand(c, i, n, hell: spiel.gezeigteRinne == i);
      }
      c.restore();
    }
  }

  static final _rahmen = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 0.5
    ..color = const Color(0xFFFFD682);
  static final _blass = Paint()
    ..filterQuality = FilterQuality.medium
    ..color = const Color(0x99FFFFFF);

  void _stueck(Canvas c, Kassenplan p, _Flug f) {
    if (f.warte > 0 && f.von == f.ort && !f.stueck.weg) return;
    c
      ..save()
      ..translate(f.ort.dx, f.ort.dy)
      ..rotate(f.stueck.weg ? f.dreh * (1 - f.t) : f.dreh)
      ..scale(p.m * f.gross);
    if (f.stueck.rinne < 0) {
      Zaehltisch.fund(c, f.stueck.fremd, 3, 4.6);
    } else {
      final b = z._muenzen[f.stueck.rinne];
      c.drawImageRect(b, _voll(b), const Rect.fromLTRB(-_KasseState._luft, -_KasseState._luft, _KasseState._luft, _KasseState._luft), _fein);
    }
    c.restore();
  }

  void _malGang(Canvas c, Kassenplan p) {
    final spiel = z._spiel, t = ruhig ? 0.0 : z.zeit.value, breite = p.frei.width / p.personen - 1;
    for (final (i, g) in spiel.gaenger.indexed) {
      final o = p.steht(i), s = z.widget.leute?.call(g.wer);
      if (spiel.gezeigterGaenger == i) maleTippRing(c, o - Offset(0, 28 * p.gross), z.zeit.value, r: 13);
      if (z.zeigerSichtbar && p.personBei(z._zeiger) == i) {
        c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTRB(o.dx - breite / 2, o.dy - 64 * p.gross, o.dx + breite / 2, o.dy + 6.4), const Radius.circular(1.6)), _rahmen);
      }
      if (spiel.geht != g && s != null) Zaehltisch.person(c, s.look, o, p.gross, t: t + i * 1.7);
      if (s != null) Zaehltisch.name(c, s.name, o + const Offset(0, 4.2), breite, hell: spiel.geht == g);
      if (spiel.gehoert.contains(g.wer) && spiel.geht != g) Zaehltisch.gehoert(c, o + Offset(math.min(breite, 13) / 2 - 0.6, 2.8));
    }
    if (spiel.geht case final g?) {
      if (z.widget.leute?.call(g.wer)?.look case final look?) {
        final w = z._gang_();
        Zaehltisch.person(c, look, w.ort, p.gross, t: t, schritt: z._lauf / _KasseState._schrittdauer * math.pi, geht: w.geht, blick: w.blick);
      }
    }
    for (final w in z._laute) {
      Zaehltisch.laut(c, w.wort, w.ort, w.alter, metall: w.metall);
    }
  }

  void _malSohle(Canvas c, Kassenplan p) {
    final g = z._spiel.geht!, b = z._sohleVon(g.sohle), k = p.sohleMass, ab = z._ab, auf = Curves.easeOutBack.transform(math.min(1, z._gezeigt / 0.35));
    c
      ..save()
      ..translate(p.sohle.dx, p.sohle.dy)
      ..scale(auf)
      ..translate(-p.sohle.dx, -p.sohle.dy)
      ..save()
      ..translate(p.sohle.dx, p.sohle.dy)
      ..rotate(p.sohleDreh)
      ..scale(k)
      ..drawImageRect(b, _voll(b), const Rect.fromLTRB(-13, -29, 13, 29), _fein)
      ..restore();
    if (!g.hat) {
      c
        ..save()
        ..translate(p.klebestelle.dx, p.klebestelle.dy);
      Zaehltisch.fund(c, g.klebt, 5, 7 * k);
      c
        ..restore()
        ..restore();
      return;
    }
    Zaehltisch.kaugummi(c, p.klebestelle, z._spiel.geschafft ? Offset.zero : z._zug, k);
    final frei = Curves.easeOutBack.transform(ab), o = Offset.lerp(p.klebestelle + z._zug, p.sohle - Offset(0, p.hoch ? 4 : 1), z._spiel.geschafft ? frei : 0)!;
    final muenze = z._muenzen[z._fehlt], gross = k * (1.5 + 2.1 * (z._spiel.geschafft ? frei : 0)), dreh = z._spiel.geschafft ? math.cos(ab * math.pi * 4).abs() : 1.0;
    if (z._spiel.phase == Kassenphase.sohle && !z._zieht && z._zug == Offset.zero) maleTippRing(c, p.klebestelle, z.zeit.value, r: 7 * k);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(gross * math.max(0.12, dreh), gross)
      ..drawImageRect(muenze, _voll(muenze), const Rect.fromLTRB(-_KasseState._luft, -_KasseState._luft, _KasseState._luft, _KasseState._luft), _fein)
      ..restore()
      ..restore();
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
