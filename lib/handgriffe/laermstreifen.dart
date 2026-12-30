import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/laermstreifen.dart';
import 'handgriff.dart';
import 'laermstreifen_spiel.dart';
import 'rahmen.dart';
import 'vorleser.dart';
import 'zustand.dart';

enum _Zug { streifen, ding, stempel, rotstift }

/// Geräusche noch einmal machen und ihre Zacken auf einem alten Messstreifen suchen ([LaermSpiel]).
class Laermstreifen extends StatefulWidget {
  const Laermstreifen({super.key, required this.szene, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Laermstreifen> createState() => _LaermstreifenState();
}

class _LaermstreifenState extends HandgriffZustand<Laermstreifen> {
  late final _spiel = LaermSpiel(widget.szene);

  /// Für Tests.
  LaermSpiel get spiel => _spiel;
  Laermplan get plan => _plan!;
  Offset ort(Laut l) => _plan!.ding(l.nr);

  Laermplan? _plan;
  Laermmaler? _maler;
  Size? _groesse;

  Offset _zeiger = Offset.zero, _letzt = Offset.zero;
  _Zug? _zug;
  Laut? _ding;
  bool _begonnen = false, _ende = false, _geschrieben = false, _verglichen = false;

  /// So weit ist das Ding in der Hand von seinem Platz entfernt, und so schräg wird es gehalten.
  Offset _weg = Offset.zero;
  double _schraeg = 0, _faellt = -1, _schwung = 0, _winkel = 0.6, _huepft = 9;
  double _tempo = 0, _gezogenUm = 0, _richtung = 0, _zoom = 1, _glatt = 0;
  final _klangUhr = Stopwatch();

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
    _maler?.dispose();
    final p = _plan = Laermplan(frei, flaeche, _spiel), l = L.of(context);
    _maler = Laermmaler(p, _spiel, dichte: math.min(einheit * math.min(dichte, 2.4), 2600 / flaeche.longestSide), uhr: widget.szene.ganz('uhr', 22), da: l.handgriff_laermstreifen_da, fehlt: l.handgriff_laermstreifen_fehlt);
    if (!_begonnen) _zeiger = p.ding(0);
  }

  void _beginne() {
    if (!_begonnen) setState(() => _begonnen = true);
  }

  @override
  void druecke(Offset p) {
    _zeiger = _letzt = p;
    _beginne();
    lebe();
    final plan = _plan!, s = _spiel;
    if (s.geschafft) return;
    _tempo = 0;
    _gezogenUm = zeit.value;
    if (plan.streifen.inflate(1.6).contains(p) || (s.aktiv != null && plan.schild.contains(p))) {
      _zug = _Zug.streifen;
      s.ziehe(0);
    } else if ((p - plan.stempel).distance < 5.6 * plan.m) {
      _zug = _Zug.stempel;
    } else if ((p - plan.rotstift).distance < 5.6 * plan.m) {
      _zug = _Zug.rotstift;
    } else {
      final i = plan.felder.indexWhere((f) => f.contains(p));
      if (i < 0 || _faellt >= 0) return;
      final l = s.laute[i];
      if (l.erledigt) return;
      if (l.geschrieben) {
        _hoere(s.nimm(l));
        return;
      }
      if (s.klingt != null && s.klingt != l) {
        // Erst das eine Geräusch, dann das andere: Der angefangene Zettel beginnt von vorn.
        s.klingt!
          ..fort = 0
          ..ziel = 0;
        s.klingt = null;
      }
      _zug = _Zug.ding;
      _ding = l;
      _weg = Offset.zero;
      _richtung = 0;
      if (l.geste == Lautgeste.halten) _klinge(l);
      if (l.geste == Lautgeste.klopfen) {
        _huepft = 0;
        _klinge(l);
        s.toene(l, 1 / 3 + 0.001);
      }
    }
  }

  void _klinge(Laut l, [double hoehe = 1]) {
    _klangUhr
      ..reset()
      ..start();
    Haptics.light();
    l.klang.startsWith('szene_') ? Klang.instanz.einmal(l.klang, laut: 0.8, tonhoehe: hoehe) : Klang.instanz.spiele(l.klang, laut: 0.8, tonhoehe: hoehe, spuerbar: false);
  }

  bool _still(int ms) => !_klangUhr.isRunning || _klangUhr.elapsedMilliseconds > ms;

  @override
  void bewege(Offset p) {
    _zeiger = p;
    if (!gedrueckt) return;
    final d = p - _letzt, plan = _plan!, s = _spiel;
    _letzt = p;
    if (_zug == _Zug.streifen) {
      final dt = math.max(zeit.value - _gezogenUm, 1 / 120), min = -d.dx / plan.minute;
      _gezogenUm = zeit.value;
      _tempo += (min / dt - _tempo) * 0.5;
      s.ziehe(min);
      lebe();
      return;
    }
    final l = _ding;
    if (_zug != _Zug.ding || l == null) return;
    lebe();
    final o = plan.ding(l.nr);
    switch (l.geste) {
      case Lautgeste.schuetteln:
        _weg = _kurz(p - o, plan.gross * 0.42);
        _schraeg = (_weg.dx / plan.gross).clamp(-0.6, 0.6);
        final r = d.dx.abs() > d.dy.abs() ? d.dx.sign : d.dy.sign;
        if (r != 0 && r != _richtung && d.distance > 0.05) {
          _richtung = r;
          if (_still(170)) _klinge(l, 0.97 + 0.03 * r);
        }
        s.toene(l, d.distance / (62 * plan.m));
      case Lautgeste.ruehren:
        final v = p - o;
        if (v.distance > 0.8) _winkel = v.direction;
        if (_still(1500)) _klinge(l);
        s.toene(l, d.distance / (66 * plan.m));
      case Lautgeste.fallen:
        _weg = Offset((p - o).dx.clamp(-plan.gross * 0.4, plan.gross * 0.4), (p - o).dy.clamp(-12 * plan.m, 1.0));
        _schraeg = 0.12 * math.sin(zeit.value * 5);
      case Lautgeste.halten || Lautgeste.klopfen:
    }
  }

  static Offset _kurz(Offset v, double r) => v.distance <= r ? v : v / v.distance * r;

  @override
  void lasse(Offset p, {required bool kurz}) {
    _zeiger = p;
    lebe();
    final s = _spiel, z = _zug, l = _ding;
    _zug = null;
    _ding = null;
    switch (z) {
      case null:
        break;
      case _Zug.streifen:
        if (kurz && s.aktiv != null || kurz && s.suchtAnfang) {
          // Ein Tippen neben den Zettel holt diese Minute unter ihn.
          s.rolleZu(s.rolle + (p.dx - _plan!.mitte.dx) / _plan!.minute);
        } else {
          s.lasse(zeit.value - _gezogenUm < 0.09 ? _tempo : 0);
        }
      case _Zug.stempel:
        if ((p - _plan!.stempel).distance < 9 * _plan!.m) _hoere(s.stempel());
      case _Zug.rotstift:
        if ((p - _plan!.rotstift).distance < 9 * _plan!.m) _hoere(s.rotstift());
      case _Zug.ding:
        if (l!.geste == Lautgeste.fallen && _weg.dy < -2.6 * _plan!.m) {
          _faellt = 0;
          _schwung = 0;
          _ding = l;
          return;
        }
        _weg = Offset.zero;
        _schraeg = 0;
        if (l.ziel < 0.98 && (kurz || l.geste == Lautgeste.fallen)) {
          if (l.geste != Lautgeste.klopfen) melde(_anleitung(l.geste));
        }
    }
    setState(() {});
  }

  String _anleitung(Lautgeste g) {
    final l = L.of(context);
    return switch (g) {
      Lautgeste.schuetteln => l.handgriff_laermstreifen_schuetteln,
      Lautgeste.ruehren => l.handgriff_laermstreifen_ruehren,
      Lautgeste.fallen => l.handgriff_laermstreifen_fallen,
      Lautgeste.halten => l.handgriff_laermstreifen_halten,
      Lautgeste.klopfen => l.handgriff_laermstreifen_klopfen,
    };
  }

  @override
  void verwerfe() {
    if (_zug == _Zug.streifen) _spiel.lasse(0);
    _zug = null;
    if (_faellt < 0) _ding = null;
    _weg = Offset.zero;
    _schraeg = 0;
    lebe();
  }

  void _rad(double d) {
    if (_spiel.geschafft) return;
    _beginne();
    _spiel
      ..ziehe(d / 150)
      ..lasse(0);
    lebe();
  }

  @override
  bool taste(KeyEvent e) {
    final d = switch (e.logicalKey) {
      LogicalKeyboardKey.pageUp => -1.0,
      LogicalKeyboardKey.pageDown => 1.0,
      _ => null,
    };
    if (d == null) return false;
    if (e is! KeyUpEvent && !_spiel.geschafft) {
      _beginne();
      _spiel.rolleZu((_spiel.rolle + d).roundToDouble());
      lebe();
    }
    return true;
  }

  void _hoere(Laermding? was) {
    if (was == null) return;
    final k = Klang.instanz, l = L.of(context), s = _spiel;
    void klinge(String n, double laut, [double hoehe = 1, int nach = 0]) => k.spiele(n, laut: laut, tonhoehe: hoehe, nach: Duration(milliseconds: nach), spuerbar: false);
    void nein(String text) {
      Haptics.light();
      klinge('hand_blatt', 0.4, 0.9, 200);
      melde(text);
    }

    switch (was) {
      case Laermding.klingt || Laermding.fertig:
        break;
      case Laermding.raste:
        klinge('rasten', 0.16, 1.25);
        return;
      case Laermding.geschrieben:
        klinge('hand_blatt', 0.6, 1.2);
        if (!_geschrieben) {
          _geschrieben = true;
          melde(l.handgriff_laermstreifen_zettel);
        }
        Vorleser.lies(context, s.aktiv!.zettel);
      case Laermding.genommen:
        Haptics.selection();
        klinge('hand_blatt', 0.5, 1.3);
        Vorleser.lies(context, s.aktiv!.zettel);
      case Laermding.passt || Laermding.fehlt || Laermding.alle:
        final m = s.zuletzt!;
        Haptics.medium();
        klinge(m.da ? 'stempel' : 'buntstift', 0.7, 1, m.da ? 220 : 120);
        k.taste(const [67, 71, 74, 76, 79, 83, 86][math.min(6, s.erledigt - 1)], art: 'klavier', laut: 0.35, nach: const Duration(milliseconds: 620));
        _verglichen = true;
        if (was == Laermding.alle && s.geschafft) {
          _schluss(m.text.isEmpty ? null : m.text);
        } else {
          melde(m.text.isNotEmpty ? m.text : (m.da ? l.handgriff_laermstreifen_passt : l.handgriff_laermstreifen_glatt));
        }
      case Laermding.taub:
        Haptics.medium();
        klinge('buntstift', 0.7, 0.9, 120);
        _schluss(null);
      case Laermding.andereZeit:
        nein(l.handgriff_laermstreifen_zeit);
      case Laermding.echo:
        nein(l.handgriff_laermstreifen_echo);
      case Laermding.nurLinie:
        nein(l.handgriff_laermstreifen_nurlinie);
      case Laermding.dochDa:
        nein(l.handgriff_laermstreifen_dochda);
      case Laermding.ohneZettel:
        nein(l.handgriff_laermstreifen_ohne);
      case Laermding.schonGlatt:
        nein(l.handgriff_laermstreifen_schonglatt);
      case Laermding.nochNicht:
        nein(l.handgriff_laermstreifen_nochnicht);
    }
    setState(() {});
    lebe();
  }

  void _schluss(String? text) {
    Klang.instanz.spiele('erfolg', laut: 0.35, nach: const Duration(milliseconds: 1500), spuerbar: false);
    ruheTasten();
    melde(text ?? widget.szene.text('ganz', L.of(context).handgriff_laermstreifen_ganz));
  }

  void _tipp() {
    _beginne();
    final s = _spiel, l = L.of(context);
    if (s.klingt != null && s.klingt!.ziel >= 1) return;
    final naechster = s.naechster, was = s.tipp();
    if (was != null && was != Laermding.klingt) {
      _hoere(was);
    } else if (naechster != null && s.klingt == naechster) {
      _klinge(naechster);
    } else if (s.suchtAnfang) {
      melde(l.handgriff_laermstreifen_tippanfang);
    } else if (s.aktiv == null) {
      melde(_anleitung(naechster!.geste));
    } else {
      melde(l.handgriff_laermstreifen_tipphier);
    }
    setState(() {});
    lebe();
  }

  @override
  bool schritt(double dt) {
    final s = _spiel, p = _plan;
    if (p == null) return true;
    final zu = s.fertig;
    _huepft += dt;
    if (_zug == _Zug.ding && _ding?.geste == Lautgeste.halten) {
      s.toene(_ding!, dt * 1.05);
      if (_ding!.geschrieben) _zug = null;
    }
    if (_faellt >= 0) {
      _faellt += dt;
      _schwung += dt * 150 * p.m;
      _weg = Offset(_weg.dx * math.exp(-dt * 5), _weg.dy + _schwung * dt);
      if (_weg.dy >= 0) {
        final l = _ding!;
        _weg = Offset.zero;
        _schraeg = 0;
        _faellt = -1;
        _ding = null;
        _huepft = 0;
        _klinge(l);
        s.toene(l, 1);
        Haptics.medium();
      }
    }
    final lebt = s.schritt(dt, _hoere);
    if (s.geschafft && s.taubVon != null && s.seitGanz > 0) {
      final von = s.taubVon! - 1.6, bis = math.min(s.taubBis! + 1, s.bis), breit = (flaeche.width * 0.94 / ((bis - von) * p.minute)).clamp(0.2, 1.0);
      _zoom += (breit - _zoom) * math.min(1, dt * 3);
      s.rolle += ((von + bis) / 2 - s.rolle) * math.min(1, dt * 3);
      if (s.seitGanz > 0.7) _glatt = math.min(1, _glatt + dt / 1.1);
    }
    if (zu != s.fertig) setState(() {});
    return lebt || gedrueckt || _faellt >= 0 || _huepft < 0.5 || _begonnen && !s.fertig || !_begonnen;
  }

  void _fertig() => widget.szene.text('ende').isEmpty ? widget.onFertig(_spiel.ergebnis) : setState(() => _ende = true);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), g = MediaQuery.sizeOf(context), s = _spiel;
    final zeile = s.geschafft
        ? ''
        : !_begonnen
        ? widget.szene.text('anfang', l.handgriff_laermstreifen_los)
        : s.suchtAnfang
        ? widget.szene.text('frage', l.handgriff_laermstreifen_frage)
        : s.aktiv != null && !_verglichen
        ? l.handgriff_laermstreifen_zettel
        : (!_geschrieben && s.klingt == null ? l.handgriff_laermstreifen_los : '');
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: widget.szene.text('auftrag', l.handgriff_laermstreifen_auftrag),
      stand: s.geschafft || s.suchtAnfang ? null : '${s.erledigt} / ${s.laute.length}',
      onZurueck: widget.onZurueck,
      onTipp: s.geschafft ? null : _tipp,
      onTaste: verarbeiteTaste,
      meldungUnten: g.height > g.width * 0.9 ? null : Laermplan.teil,
      meldung: meldung ?? (zeile.isEmpty ? null : zeile),
      fertig: s.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('laermstreifen-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(s.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('laermstreifen-flaeche'), onRad: _rad, maler: () => _Maler(this)),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _LaermstreifenState z;

  @override
  void paint(Canvas c, Size size) {
    final s = z._spiel, m = z._maler!, p = z._plan!, t = z.zeit.value;
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit)
      ..drawImageRect(m.grund, Rect.fromLTWH(0, 0, m.grund.width.toDouble(), m.grund.height.toDouble()), Offset.zero & p.g, Paint()..filterQuality = FilterQuality.medium);
    m
      ..streifen(c, z._zoom, glatt: z._glatt)
      ..geraet(c, t);
    final klingt = s.klingt != null && s.klingt!.fort < s.klingt!.ziel ? s.klingt : null;
    if (klingt != null) m.wellen(c, p.ding(klingt.nr), t);
    for (final l in s.laute) {
      final o = p.ding(l.nr), an = z._ding == l, weg = an ? z._weg : Offset.zero;
      if (l.geste == Lautgeste.ruehren) {
        m.ding(c, l, o);
        final dreht = klingt == l && !z.gedrueckt ? z._winkel + t * 7 : z._winkel;
        m.loeffel(c, l, o, dreht, t);
      } else {
        final bebt = klingt == l ? math.sin(t * 46) * 0.05 : 0.0, huepft = z._huepft < 0.4 && (klingt == l) ? -math.sin(z._huepft / 0.4 * math.pi).abs() * 1.4 * p.m : 0.0;
        final drueckt = an && l.geste == Lautgeste.halten || klingt == l && l.geste == Lautgeste.halten ? 1.05 + 0.04 * math.sin(t * 9) : 1.0;
        m.ding(c, l, o + weg + Offset(0, huepft), w: (an ? z._schraeg : 0) + bebt, k: drueckt, hoch: an ? math.max(0, -weg.dy) : 0);
      }
      if (l.erledigt) m.erledigt(c, l);
    }
    if (s.aktiv case final l?) m.zettel(c, l, l.geschrieben && z._huepft > 0 ? p.fenster.center : p.ding(l.nr));
    if (s.suchtAnfang && !s.laeuft) m.anleger(c, t);
    m.werkzeuge(c, bereit: (s.aktiv != null && s.seitZettel > 0.6) || s.suchtAnfang && !s.laeuft, t: t);
    if (!s.geschafft) {
      final n = s.naechster;
      if (!z._begonnen && s.laute.isNotEmpty) maleTippRing(c, p.ding(0), t, r: p.gross * 0.6);
      if (s.hilfe == 1) {
        if (s.suchtAnfang) {
          maleTippRing(c, p.rotstift, t, r: 6 * p.m);
        } else if (s.aktiv != null) {
          maleTippRing(c, s.aktiv!.da ? p.stempel : p.rotstift, t, r: 6 * p.m);
        } else if (n != null) {
          maleTippRing(c, p.ding(n.nr), t, r: p.gross * 0.6);
        }
      }
    }
    if (z.zeigerSichtbar && !s.geschafft) maleZeiger(c, z._zeiger);
    maleEffekte(c, z.effekte, t);
    c.restore();
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
