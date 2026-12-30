import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/stricken.dart';
import 'handgriff.dart';
import 'rahmen.dart';
import 'stricken_spiel.dart';
import 'vorleser.dart';
import 'zustand.dart';

/// Einen Schal lesen, indem man ihn nachstrickt ([StrickenSpiel]).
class Stricken extends StatefulWidget {
  const Stricken({super.key, required this.szene, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Stricken> createState() => _StrickenState();
}

class _StrickenState extends HandgriffZustand<Stricken> {
  late final _spiel = StrickenSpiel(widget.szene);

  /// Für Tests.
  StrickenSpiel get spiel => _spiel;
  Strickplan get plan => _plan!;

  Strickplan? _plan;
  Strickmaler? _maler;
  Size? _groesse;
  Offset _zeiger = Offset.zero, _hand = Offset.zero;
  bool _ende = false, _erklaert = false;

  double _klick = 0, _karte = 0, _ruck = 1, _gezeigt = 0, _huepft = 0, _letzterKlick = 0;
  late final _dreh = List.filled(math.max(1, _spiel.garne.length), 0.0);
  late final _zettel = List.filled(_spiel.stuecke.length, 0.0);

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
    final erst = _groesse == null;
    _groesse = pixel;
    final p = _plan = Strickplan(frei, flaeche, _spiel.stuecke, _spiel.garne.length);
    _maler?.dispose();
    _maler = Strickmaler(p, _spiel, dichte: math.min(einheit * math.min(dichte, 2.2), 2400 / flaeche.longestSide));
    if (erst) _zeiger = p.knaeuel.first;
  }

  int? get _ball => _spiel.probe == null ? null : _spiel.garne.indexWhere((g) => g.id == _spiel.probe!.garn);

  // ------------------------------------------------------------------- Finger

  @override
  void druecke(Offset p) {
    _zeiger = p;
    lebe();
    if (_spiel.geschafft) return;
    final plan = _plan!, wartet = _spiel.lage == Stricklage.wartet, i = plan.knaeuel.indexWhere((k) => (k - p).distance < plan.radius + 1.2);
    // Wo der Faden liegt, nimmt man ihn wieder auf, auch wenn er gerade über dem anderen Knäuel hängt.
    final garn = i >= 0 && !(wartet && (p - _hand).distance < 6) ? _spiel.garne[i].id : null;
    // Wer weiterstrickt, darf irgendwo rechts vom Schal zugreifen.
    if (garn == null && !(wartet && p.dx > plan.schal.right + 1 && !plan.karte.contains(p))) return;
    _hand = p;
    _spiel.zug = plan.zug(p);
    if (_spiel.greif(garn, _hoere)) {
      Haptics.selection();
      _klinge('hand_tuch', 0.4);
      if (_spiel.probe!.maschen.isEmpty) melde(null);
    }
    setState(() {});
  }

  @override
  void bewege(Offset p) {
    _zeiger = p;
    lebe();
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    _zeiger = p;
    lebe();
    final plan = _plan!;
    if (_spiel.lage == Stricklage.strickt && !_spiel.vonSelbst) {
      _spiel.los(_hoere);
    } else if (kurz && plan.karte.inflate(1).contains(p)) {
      if (_spiel.blaettere(_hoere)) _klinge('blatt', 0.5);
    } else if (kurz && !_spiel.geschafft) {
      for (final s in _spiel.stuecke) {
        if (!plan.feld(s.nr).inflate(0.4).contains(p)) continue;
        _gezeigt = 1;
        _gezeigtes = s.nr;
        _klinge('regung_stoff', 0.5);
        melde(s.name);
        break;
      }
    }
    setState(() {});
  }

  int? _gezeigtes;

  @override
  void verwerfe() => _spiel.los(_hoere);

  bool _tastatur(KeyEvent e) {
    if (e is KeyDownEvent && !zeigerSichtbar && handgriffDruck.contains(e.logicalKey)) {
      setState(() => zeigerSichtbar = true);
      _zeiger = _plan!.knaeuel.first;
    }
    return verarbeiteTaste(e);
  }

  // -------------------------------------------------------------------- Klang

  void _klinge(String n, double laut, [double hoehe = 1, int nach = 0]) => Klang.instanz.spiele(n, laut: laut, tonhoehe: hoehe, nach: Duration(milliseconds: nach), spuerbar: false);

  void _hoere(Stricksagt was, Strickstueck? stueck) {
    final l = L.of(context), s = _spiel;
    switch (was) {
      case Stricksagt.karte:
        _karte = 0;
        _klinge('karte', 0.4);
        Vorleser.lies(context, stueck!.stunde);
      case Stricksagt.masche:
        _nadel();
      case Stricksagt.reihe:
        _nadel();
        _ruck = 0;
        Haptics.selection();
        _klinge('rasten', 0.3, 1.2);
      case Stricksagt.faellt:
        Haptics.medium();
        _klinge('regung_seide', 0.5, 1.4);
        _klinge('knopf', 0.4, 0.7, 60);
        melde(l.handgriff_stricken_faellt);
      case Stricksagt.losgelassen:
        // Beim ersten Mal steht da, was Loslassen heißt.
        if (!_erklaert) melde(l.handgriff_stricken_los);
        _erklaert = true;
      case Stricksagt.passt:
        ruheTasten();
        Haptics.medium();
        for (final (i, t) in const [0, 4, 7, 12].indexed) {
          Klang.instanz.taste(58 + s.geschaffte * 2 + t, art: 'spieluhr', laut: 0.24, nach: Duration(milliseconds: 90 * i));
        }
        melde(stueck!.danach.isEmpty ? stueck.name : stueck.danach);
      case Stricksagt.anders:
        _daneben(l.handgriff_stricken_anders);
      case Stricksagt.farbe:
        _daneben(l.handgriff_stricken_farbe);
      case Stricksagt.wellig:
        _daneben(l.handgriff_stricken_wellig);
      case Stricksagt.kurz:
        _daneben(l.handgriff_stricken_kurz);
      case Stricksagt.nichts:
        _daneben(l.handgriff_stricken_nichts);
      case Stricksagt.geschafft:
        melde(null);
        _klinge('eigen_seufzt', 0.35);
    }
  }

  void _daneben(String text) {
    ruheTasten();
    Haptics.light();
    _klinge('hand_tuch', 0.5, 0.8);
    melde(text);
  }

  /// Das Klappern. Fest gestrickt klingt es höher, und bei hundert Maschen nicht jede einzeln.
  void _nadel() {
    if (zeit.value - _letzterKlick < 0.09) return;
    _letzterKlick = zeit.value;
    _klinge('stiftsitz', 0.22, 0.95 + 0.5 * _spiel.zug + 0.08 * math.sin(zeit.value * 17));
  }

  void _tipp() {
    _spiel.tipp(_hoere);
    if (_spiel.glimmt != null) melde(L.of(context).handgriff_stricken_tipp);
    setState(() {});
    lebe();
  }

  // ---------------------------------------------------------------------- Uhr

  @override
  bool schritt(double dt) {
    final s = _spiel, p = _plan;
    if (p == null) return true;
    final vorher = (s.fertig, s.lage, s.geschaffte);
    final strickt = s.lage == Stricklage.strickt;
    if (strickt) {
      final w = 1 - math.exp(-dt * 16);
      if (s.vonSelbst) {
        // Beim Vormachen führt eine unsichtbare Hand den Faden.
        final weit = (p.knaeuel.first.dy - p.nadel.dy) * 0.96;
        _hand = p.nadel + Offset(math.sin(zeit.value * 3), weit * (0.3 + 0.7 * s.zug));
      } else {
        _hand = Offset.lerp(_hand, _zeiger, w)!;
        s.zug = p.zug(_hand);
      }
      final tempo = s.vonSelbst ? 9.0 : 2.4 + 0.5 * (s.probe?.voll ?? 0);
      _klick = (_klick + dt * tempo) % 1;
      if (_ball case final b? when b >= 0) _dreh[b] += dt * (1.2 + 0.25 * (s.probe?.voll ?? 0));
      _huepft = math.sin(zeit.value * 13).abs() * 0.35;
    } else {
      _huepft *= math.exp(-dt * 9);
      if (s.lage == Stricklage.ribbelt) {
        if (_ball case final b? when b >= 0) _dreh[b] -= dt * 9;
      }
    }
    s.schritt(dt, _hoere);
    _karte = math.min(1, _karte + dt * 3.4);
    _ruck = math.min(1, _ruck + dt * 7);
    _gezeigt = math.max(0, _gezeigt - dt * 0.5);
    for (final x in s.stuecke) {
      if (x.da && (s.lage != Stricklage.passt || x.nr != s.jetzt.nr || s.seit > 1)) _zettel[x.nr] = math.min(1, _zettel[x.nr] + dt * 3.6);
    }
    if (vorher != (s.fertig, s.lage, s.geschaffte)) setState(() {});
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
      auftrag: widget.szene.text('auftrag', l.handgriff_stricken_auftrag),
      onZurueck: widget.onZurueck,
      onTipp: s.geschafft ? null : _tipp,
      onTaste: _tastatur,
      stand: '${s.geschaffte}/${s.stuecke.length}',
      meldungUnten: g.height > g.width * 0.9 ? null : Strickplan.teil,
      meldung: meldung ?? (s.geschafft || s.geschaffte > 0 || s.probe != null ? null : l.handgriff_stricken_anfang),
      fertig: s.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('stricken-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(s.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('stricken-flaeche'), maler: () => _Maler(this)),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _StrickenState z;

  @override
  void paint(Canvas c, Size size) {
    final s = z._spiel, p = z._plan!, m = z._maler!, t = z.zeit.value, puls = 0.65 + 0.35 * math.sin(t * 5);
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit)
      ..drawImageRect(m.grund, Offset.zero & Size(m.grund.width.toDouble(), m.grund.height.toDouble()), Offset.zero & p.g, Paint()..filterQuality = FilterQuality.medium);
    for (final x in s.stuecke) {
      final glanz = s.glimmt == x.nr
          ? puls
          : s.gleicht == x.nr
          ? (s.lage == Stricklage.passt ? math.min(1.0, s.seit * 1.4) : puls)
          : (z._gezeigtes == x.nr ? z._gezeigt.clamp(0.0, 0.8) : 0.0);
      m.stueck(c, x.nr, glanz: glanz, zettel: Curves.easeOutBack.transform(z._zettel[x.nr]), farbe: s.gleicht == x.nr && s.lage == Stricklage.daneben ? const Color(0xFFFF9A5A) : const Color(0xFFFFD36A));
    }
    m.karten(c, Curves.easeOut.transform(z._karte));
    final ball = z._ball;
    for (var i = 0; i < p.knaeuel.length; i++) {
      final lockt = s.lage == Stricklage.still && s.geschaffte == 0 && s.irrtum == 0 && !s.geschafft;
      m.knaeuel(c, i, z._dreh[i], huepft: i == ball ? z._huepft : 0, leuchtet: lockt ? 0.45 * puls : 0);
    }
    final passt = s.lage == Stricklage.passt, weg = passt ? Curves.easeInOut.transform(((s.seit - 0.35) / 0.9).clamp(0.0, 1.0)) : 0.0;
    final ziel = passt ? Offset(p.feld(s.jetzt.nr).center.dx, p.feld(s.jetzt.nr).top) : Offset.zero;
    if (!(passt && s.seit > 1.35)) {
      m.arbeit(c, s.lage == Stricklage.strickt ? z._hand : null, z._klick, t, ball: ball == null || ball < 0 || weg > 0 ? null : ball, weg: weg, ziel: ziel);
    }
    if (!s.geschafft && weg == 0) m.zaehler(c, s.probe?.voll ?? 0, z._ruck);
    if (s.lage == Stricklage.strickt && !z.zeigerSichtbar && !s.vonSelbst) {
      c.drawCircle(z._hand, z.finger ? 3.4 : 1.6, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.35..color = const Color(0x99FFE9B8));
    }
    maleEffekte(c, z.effekte, t);
    if (z.zeigerSichtbar) maleZeiger(c, z._zeiger);
    c.restore();
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
