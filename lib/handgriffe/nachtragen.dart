import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../ermittlung/bausteine.dart' show Sprecher;
import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import '../ui/widgets/portrait.dart';
import 'bild/geraet.dart' show maleText;
import 'bild/nachtragen.dart';
import 'bild/stift.dart' show rastere;
import 'handgriff.dart';
import 'nachtragen_spiel.dart';
import 'rahmen.dart';
import 'zustand.dart';

/// Halbe Sätze zu Ende schreiben: den Strich wegradieren und abschreiben, was auf den Fundstücken steht ([NachtragenSpiel]).
class Nachtragen extends StatefulWidget {
  const Nachtragen({super.key, required this.szene, required this.onFertig, required this.onZurueck, this.leute});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;
  final Sprecher? Function(String id)? leute;

  @override
  State<Nachtragen> createState() => _NachtragenState();
}

class _NachtragenState extends HandgriffZustand<Nachtragen> {
  late final _spiel = NachtragenSpiel(widget.szene)..addListener(lebe);

  /// Für Tests.
  NachtragenSpiel get spiel => _spiel;
  Nachtragplan get plan => _plan!;

  Nachtragplan? _plan;
  Nachtragmaler? _maler;
  Size? _groesse;
  final _koepfe = <int, ui.Image>{};
  final _namen = <int, String>{};

  Offset _zeiger = Offset.zero;
  bool _begonnen = false, _ende = false, _sauber = false;

  /// Was man ausgesucht hat, was man zieht, und woran man reibt.
  Beleg? _gewaehlt, _zieht;
  Offset _griff = Offset.zero;
  Halbsatz? _reibt;
  double _ruck = 0;
  int _punkt = 0;

  /// Wo jedes Ding gerade liegt und wie groß es ist, wo der Gummi ist, und wie sichtbar der Stift.
  final _orte = <Offset>[], _mass = <double>[];
  Offset _gummi = Offset.zero, _stift = Offset.zero;
  double _gummiDa = 1, _stiftDa = 0;

  /// Krümel vom Radieren.
  final _kruemel = <({Offset o, Offset v, double seit, double r})>[];
  final _z = math.Random(4);

  @override
  void dispose() {
    _raeume();
    _spiel.dispose();
    super.dispose();
  }

  void _raeume() {
    _maler?.dispose();
    _plan?.dispose();
    for (final b in _koepfe.values) {
      b.dispose();
    }
    _koepfe.clear();
  }

  @override
  Object? dingBei(Offset p) => _satzBei(p) ?? _belegBei(p);

  @override
  Offset get zeiger => _zeiger;

  LookDef _look(int i) {
    final j = widget.szene.liste('saetze')[i];
    return j['look'] == null ? widget.leute?.call('${j['wer']}')?.look ?? const LookDef() : LookDef.fromJson((j['look']! as Map).cast<String, dynamic>());
  }

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel) return;
    _groesse = pixel;
    _raeume();
    final p = _plan = Nachtragplan(frei, flaeche, _spiel);
    _maler = Nachtragmaler(p, dichte: math.min(einheit * math.min(dichte, 2.4), 2600 / flaeche.longestSide));
    for (final s in _spiel.saetze) {
      if (s.wer.isEmpty) continue;
      final px = Size.square(p.kopf * einheit * math.min(dichte, 2.4));
      _koepfe[s.nr] = rastere(px, (c) {
        c.clipPath(Path()..addOval((Offset.zero & px).deflate(px.width * 0.03)));
        PortraitPainter(look: _look(s.nr)).paint(c, px);
      });
      _namen[s.nr] = widget.leute?.call(s.wer)?.name.split(' ').first ?? '';
    }
    _orte
      ..clear()
      ..addAll([for (final b in _spiel.belege) _ruheort(b).$1]);
    _mass
      ..clear()
      ..addAll([for (final b in _spiel.belege) _ruheort(b).$2]);
    final gummi = _gummiOrt();
    _gummi = gummi ?? p.papier.center;
    if (gummi == null) _gummiDa = 0;
    if (!_begonnen) _zeiger = _weiter;
  }

  /// Wo ein Ding hingehört, solange es niemand zieht.
  (Offset, double) _ruheort(Beleg b) {
    final p = _plan!, m = p.plaetze[b.nr].center;
    if (b.an case final s? when s.fest && p.bildchen > 0) {
      final a = _maler!.dinge[b.nr].aussen;
      return (p.bildOrt(s.nr), math.min(1, math.min((p.bildchen - 0.6) / a.width, math.min(p.felder[s.nr].height, 9) / a.height)));
    }
    return (m, b.an?.fest ?? false ? 0.8 : 1);
  }

  Offset? _gummiOrt() {
    final s = _spiel.saetze.where((s) => s.stolpert).firstOrNull ?? _spiel.saetze.where(_spiel.radierbar).firstOrNull;
    if (s == null) return null;
    final r = _plan!.spur(s.nr);
    final (_, e) = _plan!.strich(s.nr);
    final zug = s.steht == Steht.falsches ? _plan!.alt[s.nr] : s.steht == Steht.eigenes ? _plan!.rest[s.beleg!.nr] : null;
    return zug == null ? e + const Offset(1.4, 0.2) : Offset(math.min(r.right - 1.6, r.left + zug.breite + 2.4), r.top + _plan!.zeile * (zug.reihen - 0.4));
  }

  /// Wo es für jemanden mit Tasten weitergeht.
  Offset get _weiter {
    final (s, b) = _spiel.glimmt;
    if (b != null && b != _gewaehlt) return _plan!.plaetze[b.nr].center;
    return s == null ? _plan!.papier.center : _plan!.spur(s.nr).centerLeft + const Offset(4, 0);
  }

  // -------------------------------------------------------------------- Finger

  Halbsatz? _satzBei(Offset p) {
    for (final (i, f) in _plan!.felder.indexed) {
      if (f.inflate(_plan!.karten ? 0.5 : _plan!.zeile * 0.24).contains(p)) return _spiel.saetze[i];
    }
    return null;
  }

  Beleg? _belegBei(Offset p) {
    Beleg? wer;
    var am = 1.0;
    for (final b in _spiel.belege) {
      if (b.an != null) continue;
      final r = _plan!.plaetze[b.nr], d = p - r.center, m = math.max(d.dx.abs() / (r.width / 2 + 0.4), d.dy.abs() / (r.height / 2 + 0.6));
      if (m < am) (am, wer) = (m, b);
    }
    return wer;
  }

  @override
  void druecke(Offset p) {
    _zeiger = p;
    lebe();
    if (_spiel.geschafft) return;
    if (_belegBei(p) case final b?) {
      _zieht = b;
      _griff = p - _orte[b.nr];
      Haptics.selection();
      _klinge('hand_blatt', 0.4, 1 + 0.05 * b.nr);
      return;
    }
    if (_satzBei(p) case final s? when _spiel.radierbar(s)) _reibt = s;
  }

  @override
  void bewege(Offset p) {
    final d = (p - _zeiger).distance;
    _zeiger = p;
    if (!gedrueckt) return;
    lebe();
    if (_reibt case final s? when gezogen && _plan!.spur(s.nr).inflate(1.6).contains(p)) _reibe(s, d / 34);
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    _zeiger = p;
    lebe();
    final b = _zieht, r = _reibt;
    _zieht = null;
    _reibt = null;
    if (_spiel.geschafft) return;
    if (!_begonnen) setState(() => _begonnen = true);
    if (b != null) {
      if (!kurz) {
        // Losgelassen, wo der Finger ist oder wo das Ding liegt.
        final s = _satzBei(p) ?? _satzBei(p - _griff);
        if (s != null) _schreibe(b, s);
        return;
      }
      setState(() => _gewaehlt = _gewaehlt == b ? null : b);
      melde(_gewaehlt == null ? null : b.text);
      return;
    }
    if (!kurz) return;
    final s = _satzBei(p);
    if (s == null) return;
    if (r == s && _spiel.radierbar(s)) {
      _reibe(s, 0.34);
      _ruck = 0.32;
    } else if (_gewaehlt case final g?) {
      _schreibe(g, s);
    } else if (!s.fest) {
      _lies(s);
    }
  }

  @override
  void verwerfe() {
    _zieht = null;
    _reibt = null;
  }

  void _lies(Halbsatz s) {
    Haptics.selection();
    melde(s.halb, wer: s.wer.isEmpty ? null : s.wer);
  }

  void _reibe(Halbsatz s, double wieviel) {
    if (_kruemel.length < 60 && wieviel > 0.004) {
      for (var i = 0; i < (wieviel > 0.2 ? 9 : 1); i++) {
        final r = _plan!.spur(s.nr), o = Offset(_zeiger.dx.clamp(r.left, r.right), _zeiger.dy.clamp(r.top, r.bottom));
        _kruemel.add((o: o + Offset(_z.nextDouble() * 3 - 1.5, _z.nextDouble() - 0.5), v: Offset(_z.nextDouble() * 9 - 4.5, _z.nextDouble() * 5 - 1), seit: zeit.value, r: 0.14 + _z.nextDouble() * 0.2));
      }
    }
    if (!_streicht.isRunning || _streicht.elapsedMilliseconds > 190) {
      _streicht
        ..reset()
        ..start();
      _klinge('hand_streichen', 0.5, 1.25 + _z.nextDouble() * 0.2);
    }
    _hoere(_spiel.reibe(s, wieviel), s);
  }

  final _streicht = Stopwatch();

  void _schreibe(Beleg b, Halbsatz s) {
    setState(() => _gewaehlt = null);
    _hoere(_spiel.schreibe(b, s), s);
  }

  // -------------------------------------------------------------------- Klang

  void _klinge(String n, double laut, [double hoehe = 1, int nach = 0]) => Klang.instanz.spiele(n, laut: laut, tonhoehe: hoehe, nach: Duration(milliseconds: nach), spuerbar: false);

  void _hoere(Nachtrag? was, Halbsatz? s) {
    if (was == null) return;
    final l = L.of(context);
    _begonnen = true;
    switch (was) {
      case Nachtrag.sauber:
        Haptics.light();
        _punkt = 0;
        _reibt = null;
        if (!_sauber && s!.offenes) {
          _sauber = true;
          final t = widget.szene.text('sauber');
          if (t.isNotEmpty) melde(t);
        } else {
          melde(null);
        }
      case Nachtrag.erst:
        Haptics.light();
        _klinge('regung_taste', 0.4, 0.7);
        _ruck = 0.4;
        melde(l.handgriff_nachtragen_erst);
      case Nachtrag.schreibt:
        Haptics.selection();
        Klang.instanz.einmal('szene_bleistift', laut: 0.7);
        melde(null);
      case Nachtrag.stimmt:
        Klang.instanz.einmalStopp();
        Haptics.medium();
        final n = _spiel.saetze.where((s) => s.fest).length;
        Klang.instanz.taste(const [60, 64, 67, 69, 72, 76, 79, 84][math.min(n - 1, 7)], art: 'klavier', laut: 0.34);
        zeigeEffekt(_plan!.spur(s!.nr).centerLeft + const Offset(10, 0), funkeln: true);
        if (_spiel.geschafft) ruheTasten();
        melde(s.dazu.isEmpty ? null : s.dazu, wer: s.dazu.isEmpty || s.wer.isEmpty ? null : s.wer);
      case Nachtrag.stolpert:
        Klang.instanz.einmalStopp();
        Haptics.heavy();
        _klinge('stiftfall', 0.6);
        melde(widget.szene.text('falsch', l.handgriff_nachtragen_falsch));
      case Nachtrag.alles:
        _klinge('erfolg', 0.45);
        final t = widget.szene.text('ganz');
        if (t.isNotEmpty) melde(t);
    }
    setState(() {});
    lebe();
  }

  void _tipp() {
    final (s, _) = _spiel.glimmt;
    if (s == null) return;
    _gewaehlt = null;
    final r = _plan!.spur(s.nr);
    _zeiger = Offset(r.left + 8, r.top + 1);
    _hoere(_spiel.tipp(), s);
  }

  bool _tastatur(KeyEvent e) {
    if (e is KeyDownEvent && !zeigerSichtbar && handgriffDruck.contains(e.logicalKey)) {
      setState(() => zeigerSichtbar = true);
      _zeiger = _weiter;
    }
    return verarbeiteTaste(e);
  }

  // ---------------------------------------------------------------------- Uhr

  @override
  bool schritt(double dt) {
    final s = _spiel, p = _plan, m = _maler;
    if (p == null || m == null) return false;
    double weich(double v) => 1 - math.exp(-dt * v);
    var lebt = s.schritt(dt, _hoere, eile: gedrueckt ? 1.6 : 1);
    for (final x in s.saetze) {
      if (x.steht == Steht.nichts && x.punkte < 3 && x.punkte.ceil() > _punkt) {
        _punkt = x.punkte.ceil();
        if (x.offenes) _klinge('ticken', 0.8, 0.9);
      }
    }
    for (final b in s.belege) {
      final i = b.nr;
      final (o, k) = _zieht == b && gezogen ? (_zeiger - _griff + Offset(0, finger ? -3 : 0), 1.12) : _ruheort(b);
      if ((_orte[i] - o).distance > 0.02 || (_mass[i] - k).abs() > 0.005) lebt = true;
      _orte[i] = Offset.lerp(_orte[i], o, weich(_zieht == b ? 30 : 9))!;
      _mass[i] += (k - _mass[i]) * weich(10);
    }
    _ruck = math.max(0, _ruck - dt);
    final reibt = _reibt != null && gezogen, ziel = reibt ? _zeiger + const Offset(0.6, 0.4) : _gummiOrt();
    if (ziel != null) {
      if ((_gummi - ziel).distance > 0.03) lebt = true;
      _gummi = Offset.lerp(_gummi, ziel, weich(reibt ? 34 : 7))!;
    }
    final gd = ziel == null ? 0.0 : 1.0, schreibt = s.saetze.where((x) => x.steht == Steht.eigenes && !x.fest && !x.stolpert).firstOrNull, sd = schreibt == null ? 0.0 : 1.0;
    if ((_gummiDa - gd).abs() > 0.01 || (_stiftDa - sd).abs() > 0.01 || _ruck > 0) lebt = true;
    _gummiDa += (gd - _gummiDa) * weich(8);
    _stiftDa += (sd - _stiftDa) * weich(12);
    if (schreibt != null) _stift = p.rest[schreibt.beleg!.nr].spitze(p.weiter(schreibt.nr), schreibt.lauf);
    _kruemel.removeWhere((k) => zeit.value - k.seit > 1.1);
    return lebt || _kruemel.isNotEmpty || gedrueckt || _gewaehlt != null;
  }

  void _fertig() => widget.szene.text('ende').isEmpty ? widget.onFertig(_spiel.ergebnis) : setState(() => _ende = true);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), g = MediaQuery.sizeOf(context), s = _spiel;
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: widget.szene.text('auftrag', l.handgriff_nachtragen_auftrag),
      onZurueck: widget.onZurueck,
      onTipp: s.geschafft ? null : _tipp,
      onTaste: _tastatur,
      meldungUnten: g.height > g.width * 0.9 ? null : Nachtragplan.teil,
      meldung: meldung ?? (_begonnen ? null : widget.szene.text('anfang', l.handgriff_nachtragen_hilfe)),
      fertig: s.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('nachtragen-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(s.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('nachtragen-flaeche'), maler: () => _Maler(this)),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z) : super(repaint: z.zeit);

  final _NachtragenState z;

  @override
  void paint(Canvas c, Size size) {
    final p = z._plan, m = z._maler;
    if (p == null || m == null) return;
    final s = z._spiel, t = z.zeit.value;
    c
      ..save()
      ..scale(z.einheit);
    c.drawImageRect(m.grund, Rect.fromLTWH(0, 0, m.grund.width.toDouble(), m.grund.height.toDouble()), Offset.zero & p.g, Paint()..filterQuality = FilterQuality.medium);
    final (glimmtSatz, glimmtBeleg) = s.glimmt;
    final ziel = z._zieht != null && z.gezogen ? z._satzBei(z._zeiger) ?? z._satzBei(z._zeiger - z._griff) : null;
    for (final x in s.saetze) {
      final i = x.nr, o = p.anfang(i), w = p.weiter(i), r = p.spur(i);
      if (z._koepfe[i] case final b?) {
        final k = p.kopfOrt(i), d = p.kopf * 0.92;
        c.drawCircle(k + const Offset(0.2, 0.3), d / 2, Paint()..color = const Color(0x44000000));
        c.drawImageRect(b, Rect.fromLTWH(0, 0, b.width.toDouble(), b.height.toDouble()), Rect.fromCenter(center: k, width: d, height: d), Paint()..filterQuality = FilterQuality.medium);
        c.drawCircle(k, d / 2, Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.3
          ..color = x.fest ? const Color(0xFFD9A441) : const Color(0xFF6A5A48));
        if (z._namen[i] case final n? when n.isNotEmpty) {
          final g = Rect.fromCenter(center: k + Offset(0, d * 0.43), width: math.min(p.kopf + 0.4, n.length * 0.86 + 1.1), height: 1.8);
          c.drawRRect(RRect.fromRectAndRadius(g, const Radius.circular(0.5)), Paint()..color = const Color(0xF2F3E9D0));
          maleText(c, n, g.center, 1.35, const Color(0xFF2C2118), breite: g.width, zeilen: 1);
        }
      }
      // Wo man gleich schreiben könnte, wird es heller.
      if (!x.fest && x.steht == Steht.nichts && (ziel == x || z._gewaehlt != null)) {
        c.drawRRect(RRect.fromRectAndRadius(r.inflate(0.3), const Radius.circular(0.8)), Paint()..color = Color.fromRGBO(255, 214, 110, ziel == x ? 0.5 : 0.24 + 0.1 * math.sin(t * 4)));
      }
      p.halb[i].male(c, o);
      if (x.offenes && x.steht != Steht.strich) {
        for (final (k, q) in p.halb[i].puenktchen(o).indexed) {
          final da = x.steht == Steht.falsches ? 1.0 : (x.punkte - k).clamp(0.0, 1.0);
          if (da > 0) c.drawCircle(q, p.groesse * 0.075 * (0.4 + 0.6 * da) * (x.steht == Steht.nichts && x.punkte < 3 ? 1.5 : 1), Paint()..color = Nachtragplan.blei);
        }
      }
      switch (x.steht) {
        case Steht.strich:
          m
            ..wolke(c, r, x.weg)
            ..strich(c, i, x.weg);
        case Steht.falsches:
          m.wolke(c, r, x.weg);
          p.alt[i]?.male(c, w, alpha: (1 - x.weg * 1.05).clamp(0, 1));
        case Steht.eigenes:
          final zug = p.rest[x.beleg!.nr], wackelt = x.stolpert ? math.sin(t * 34) * 0.12 * math.max(0, 1 - x.weg * 3) : 0.0;
          m.wolke(c, r, x.weg);
          if (x.stolpert) {
            // Unterkringelt, wie in der Schule, nur blasser.
            final y = w.dy + p.zeile * 1.02, bis = w.dx + math.min(r.width, zug.breite), k = Path()..moveTo(w.dx, y);
            for (var q = w.dx, a = 1; q < bis; q += 1, a = -a) {
              k.quadraticBezierTo(q + 0.5, y + 0.5 * a, q + 1, y);
            }
            c.drawPath(k, Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 0.24
              ..color = Color.fromRGBO(196, 96, 48, 0.9 * (1 - x.weg)));
          }
          zug.male(c, w + Offset(wackelt, 0), bis: x.lauf, alpha: (1 - x.weg * 1.05).clamp(0, 1));
        case Steht.nichts:
          break;
      }
      // Steht alles, läuft ein Schein über die Zeilen.
      if (s.geschafft) {
        final q = (s.seit * 1.5 - i * 0.32).clamp(0.0, 1.0);
        if (q > 0 && q < 1) {
          final a = Rect.fromLTRB(o.dx, o.dy, r.right, r.bottom), g = a.left + (a.width + 16) * q - 8;
          c
            ..save()
            ..clipRect(a.inflate(0.4))
            ..drawRect(Rect.fromLTRB(g - 8, a.top, g + 8, a.bottom), Paint()..shader = ui.Gradient.linear(Offset(g - 8, 0), Offset(g + 8, 0), const [Color(0x00FFD27A), Color(0x88FFD27A), Color(0x00FFD27A)], const [0, 0.5, 1]))
            ..restore();
        }
      }
    }
    // Was gefunden wurde. Was man hält, liegt obenauf.
    for (final b in [...s.belege.where((b) => b != z._zieht), ?z._zieht]) {
      final d = m.dinge[b.nr], o = z._orte[b.nr], gewaehlt = z._gewaehlt == b, hebt = z._zieht == b && z.gezogen;
      if (gewaehlt || hebt) {
        final r = d.aussen.longestSide * 0.62;
        c.drawCircle(o, r, Paint()..shader = ui.Gradient.radial(o, r, [Color.fromRGBO(255, 214, 120, 0.7 + 0.15 * math.sin(t * 5)), const Color(0x00FFD678)]));
      }
      final weg = b.an != null && !(b.an!.fest && p.bildchen > 0);
      Nachtragmaler.bild(c, d.bild, o + Offset(0, gewaehlt ? -0.7 : 0), d.aussen, k: z._mass[b.nr] * (gewaehlt ? 1.06 : 1), alpha: weg ? 0.35 : 1);
    }
    for (final k in z._kruemel) {
      final a = t - k.seit, o = k.o + k.v * (1 - math.exp(-a * 5)) / 5 + Offset(0, a * a * 1.5);
      c.drawCircle(o, k.r, Paint()..color = Color.fromRGBO(190, 120, 116, (1 - a / 1.1).clamp(0, 1) * 0.9));
    }
    if (z._gummiDa > 0.02) {
      final ruck = z._ruck > 0 ? math.sin(t * 42) * 2.4 * math.min(1, z._ruck * 4) : (z._begonnen || glimmtSatz == null ? 0.0 : math.sin(t * 2.6) * 0.25);
      Nachtragmaler.bild(c, m.gummi.bild, z._gummi + Offset(ruck, 0), m.gummi.aussen, dreh: -0.5 + ruck * 0.05, alpha: z._gummiDa);
    }
    if (z._stiftDa > 0.02) {
      const w = 2.2;
      final a = m.stift.aussen, tanzt = Offset(math.sin(t * 31) * 0.12, math.sin(t * 23) * 0.34), l = (a.width - 3) / 2;
      Nachtragmaler.bild(c, m.stift.bild, z._stift + tanzt - Offset(math.cos(w), math.sin(w)) * l, a, dreh: w, alpha: z._stiftDa);
    }
    maleEffekte(c, z.effekte, t);
    if (!z._begonnen && glimmtSatz != null) maleTippRing(c, glimmtBeleg == null ? z._gummi : p.plaetze[glimmtBeleg.nr].center, t, r: 5);
    if (z.zeigerSichtbar) maleZeiger(c, z._zeiger, an: z.dingBei(z._zeiger) != null);
    c.restore();
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
