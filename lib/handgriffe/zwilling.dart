import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../ermittlung/bausteine.dart' show Sprecher;
import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/zwilling.dart';
import 'handgriff.dart';
import 'rahmen.dart';
import 'zustand.dart';
import 'zwilling_spiel.dart';

/// Die Leiste eines Bildschirmfotos nachbauen, bis keine Naht mehr zu sehen ist, und sagen, wessen Handy so aussieht ([ZwillingSpiel]).
class Zwillingsbild extends StatefulWidget {
  const Zwillingsbild({super.key, required this.szene, required this.onFertig, required this.onZurueck, this.leute});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;
  final Sprecher? Function(String id)? leute;

  @override
  State<Zwillingsbild> createState() => _ZwillingsbildState();
}

class _ZwillingsbildState extends HandgriffZustand<Zwillingsbild> {
  late final _spiel = ZwillingSpiel(widget.szene);

  /// Für Tests.
  ZwillingSpiel get spiel => _spiel;
  Zwillingsplan get plan => _plan!;

  Zwillingsplan? _plan;
  Zwillingsmaler? _maler;
  Size? _groesse;
  Locale? _sprache;
  Offset _zeiger = Offset.zero, _abstand = Offset.zero;

  /// Was man hält: -2 nichts, -1 die Farbscheibe, 0 die Helligkeit, ab 1 die Regler.
  int _griff = -2;
  int? _gesicht;
  bool _begonnen = false, _ende = false;
  int _raste = 0, _ton = 0;
  double _wackelt = 0;
  final _wach = <Zwillingsgast, double>{};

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
  Object? dingBei(Offset p) {
    if (_gesichtBei(p) case final i?) return i;
    final g = _griffBei(p);
    return g != -2 && _frei(g) && (_knopf(g) - p).distance < 3.4 ? 10 + g : null;
  }

  @override
  Offset get zeiger => _zeiger;

  @override
  double get tastenTempo => 17;

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    final l = L.of(context), sprache = Localizations.localeOf(context);
    if (_groesse == pixel && _sprache == sprache) return;
    _groesse = pixel;
    _sprache = sprache;
    final p = _plan = Zwillingsplan(frei, flaeche, _spiel);
    _maler?.dispose();
    _maler = Zwillingsmaler(
      p,
      _spiel,
      dichte: math.min(einheit * math.min(dichte, 2.4), 2600 / flaeche.longestSide),
      vorlage: l.handgriff_zwilling_vorlage,
      bau: l.handgriff_zwilling_bau,
      look: (i) {
        final q = _spiel.leute[i];
        return widget.leute?.call(q.wer)?.look ?? (q.look == null ? const LookDef() : LookDef.fromJson(q.look!));
      },
    );
    if (!_begonnen) _zeiger = _weiter;
  }

  // ------------------------------------------------------------------- Finger

  int? _gesichtBei(Offset p) {
    for (final (i, o) in _plan!.gesichter.indexed) {
      if ((p - o - Offset(0, _plan!.gesicht * 0.3)).distance < _plan!.gesicht * 1.4) return i;
    }
    return null;
  }

  int _griffBei(Offset p) {
    final q = _plan!;
    if ((p - q.scheibe.center).distance < q.scheibe.width / 2 + 0.8) return -1;
    for (final (i, b) in q.bahnen.indexed) {
      if (Rect.fromLTRB(b.left - 4.6, b.top, b.right + 4.6, b.bottom).contains(p)) return i;
    }
    return -2;
  }

  bool _frei(int griff) => griff == 0 || (griff == -1 ? !_spiel.farbeSitzt : griff > 0 && !_spiel.regler[griff - 1].sitzt);

  Offset _knopf(int griff) => griff == -1 ? _plan!.vonScheibe(_spiel.farbe) : _plan!.knopf(griff, griff == 0 ? _spiel.hell : _spiel.regler[griff - 1].wert / 100);

  @override
  void druecke(Offset p) {
    _zeiger = p;
    if (!_begonnen) setState(() => _begonnen = true);
    lebe();
    _griff = -2;
    _gesicht = null;
    if (_spiel.geschafft || _spiel.faehrt != null) return;
    _gesicht = _gesichtBei(p);
    if (_gesicht != null) return;
    final g = _griffBei(p);
    if (g == -2 || !_frei(g)) return;
    _griff = g;
    // Wer den Knopf selbst anfasst, bewegt ihn ohne Sprung.
    final k = _knopf(g);
    _abstand = (k - p).distance < 3.4 ? k - p : Offset.zero;
    Haptics.selection();
    _klinge('tippen', 0.3, 1.3);
    _ziehe(p);
  }

  @override
  void bewege(Offset p) {
    _zeiger = p;
    if (!gedrueckt || _griff == -2) return;
    lebe();
    _ziehe(p);
  }

  void _ziehe(Offset p) {
    final s = _spiel, q = _plan!, o = p + _abstand;
    if (!_frei(_griff)) return;
    if (_griff == -1) {
      s.mische(q.inScheibe(o));
      _singe();
      return;
    }
    final t = q.teilBei(_griff, o), r = (t * 24).round();
    if (r != _raste) {
      _raste = r;
      Haptics.selection();
      _klinge('ticken', 0.16, 0.9 + 0.5 * t);
    }
    _hoere(_griff == 0 ? s.stelleHell(t) : s.schiebe(s.regler[_griff - 1], t * 100));
  }

  /// Je näher die Farbe kommt, desto höher klingt es. So findet man sie auch, wenn man Farben schlecht sieht.
  void _singe() {
    if (_spiel.zuDunkel) return;
    final n = const [0, 2, 4, 7, 9, 12, 14, 16][((1 - _spiel.farbabstand * 1.7).clamp(0.0, 1.0) * 7).round()];
    if (n == _ton) return;
    _ton = n;
    Klang.instanz.taste(60 + n, art: 'klavier', laut: 0.2);
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    _zeiger = p;
    lebe();
    final s = _spiel, war = _griff;
    _griff = -2;
    if (_gesicht case final i? when _gesichtBei(p) == i) {
      _hoere(s.waehle(s.leute[i]));
    } else if (war == -1) {
      _hoere(s.lassFarbe());
    } else if (war > 0) {
      _hoere(s.lass(s.regler[war - 1]));
    }
    _gesicht = null;
  }

  @override
  void verwerfe() {
    _griff = -2;
    _gesicht = null;
  }

  /// Wer nur mit der Tastatur spielt, hat den Zeiger gleich dort, wo es weitergeht.
  bool _tastatur(KeyEvent e) {
    if (e is KeyDownEvent && !zeigerSichtbar && handgriffDruck.contains(e.logicalKey)) {
      setState(() => zeigerSichtbar = true);
      _zeiger = _weiter;
    }
    return verarbeiteTaste(e);
  }

  Offset get _weiter {
    final s = _spiel;
    if (!s.farbeSitzt) return _knopf(s.zuDunkel ? 0 : -1);
    final i = s.regler.indexWhere((r) => !r.sitzt);
    return i >= 0 ? _knopf(i + 1) : (_plan!.gesichter.firstOrNull ?? _plan!.bau.center);
  }

  // -------------------------------------------------------------------- Klang

  void _klinge(String n, double laut, [double hoehe = 1, int nach = 0]) => Klang.instanz.spiele(n, laut: laut, tonhoehe: hoehe, nach: Duration(milliseconds: nach), spuerbar: false);

  void _sag(String t) => melde(t.isEmpty ? null : t, wer: t.isEmpty ? null : widget.szene.text('wer'));

  void _hoere(Zwillingsding? was) {
    if (was == null) return;
    final l = L.of(context), s = _spiel, z = s.zuletzt;
    switch (was) {
      case Zwillingsding.hell:
        Haptics.light();
        _klinge('feder', 0.35, 1.3);
        _sag(widget.szene.text('helltext'));
      case Zwillingsding.erkannt:
        Haptics.light();
        _wach[z!] = zeit.value;
        _klinge('feder', 0.4, 1.1);
        _sag(z.text);
      case Zwillingsding.sitzt || Zwillingsding.alles:
        Haptics.medium();
        _klinge('rasten', 0.55);
        final n = s.regler.where((r) => r.sitzt).length + (s.farbeSitzt ? 1 : 0);
        Klang.instanz.taste(const [60, 64, 67, 72, 76, 79][math.min(n, 6) - 1], art: 'klavier', laut: 0.3, nach: const Duration(milliseconds: 90));
        if (was == Zwillingsding.alles) _klinge('regung_glas', 0.35, 1.2, 260);
        if (s.zuletztFest == 'farbe' && widget.szene.text('farbtext').isNotEmpty) {
          _sag(widget.szene.text('farbtext'));
        } else if (was == Zwillingsding.alles) {
          _sag(widget.szene.text('frage'));
        } else {
          melde(null);
        }
        if (zeigerSichtbar) _zeiger = _weiter;
      case Zwillingsding.dunkel:
        melde(l.handgriff_zwilling_dunkel);
      case Zwillingsding.erst:
        Haptics.selection();
        z!.erkannt ? _sag(z.text) : melde(l.handgriff_zwilling_erst);
      case Zwillingsding.falsch:
        Haptics.light();
        _wackelt = 0.4;
        _klinge('regung_taste', 0.5, 0.7);
        z!.falsch.isEmpty ? melde(l.handgriff_zwilling_falsch) : _sag(z.falsch);
      case Zwillingsding.geschafft:
        ruheTasten();
        Haptics.heavy();
        if (s.leute.isEmpty) _klinge('rasten', 0.55);
        _klinge('regung_glas', 0.4, 1.3, 120);
        _klinge('erfolg', 0.45, 1, 420);
        melde(null);
      case Zwillingsding.fertig:
        break;
    }
    setState(() {});
    lebe();
  }

  void _tipp() {
    _begonnen = true;
    _griff = -2;
    final war = _spiel.glimmt;
    _hoere(_spiel.tipp());
    if (_spiel.glimmt && !war) _sag(widget.szene.text('frage'));
    setState(() {});
    lebe();
  }

  // ---------------------------------------------------------------------- Uhr

  @override
  bool schritt(double dt) {
    if (_plan == null) return true;
    _wackelt = math.max(0, _wackelt - dt);
    _spiel.schritt(dt, _hoere);
    return true;
  }

  void _fertig() => widget.szene.text('ende').isEmpty ? widget.onFertig(_spiel.ergebnis) : setState(() => _ende = true);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), g = MediaQuery.sizeOf(context), s = _spiel;
    final zeile = s.geschafft
        ? ''
        : !_begonnen
        ? widget.szene.text('anfang', l.handgriff_zwilling_hilfe)
        : s.alleSitzen
        ? widget.szene.text('frage', l.handgriff_zwilling_frage)
        : '';
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: widget.szene.text('auftrag', l.handgriff_zwilling_auftrag),
      onZurueck: widget.onZurueck,
      onTipp: s.geschafft ? null : _tipp,
      onTaste: _tastatur,
      meldungUnten: g.height > g.width * 0.9 ? null : Zwillingsplan.teil,
      meldung: meldung ?? (zeile.isEmpty ? null : zeile),
      fertig: s.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('zwilling-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(s.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('zwilling-flaeche'), maler: () => _Maler(this)),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _ZwillingsbildState z;

  @override
  void paint(Canvas c, Size size) {
    final s = z._spiel, p = z._plan!, m = z._maler!, t = z.zeit.value, puls = 0.5 + 0.5 * math.sin(t * 4);
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit);
    Zwillingsmaler.bild(c, m.grund, Offset.zero & p.g);
    m.leisten(c, s.nahtlos / 0.7);
    // Bevor man anfängt, leuchtet, was als Erstes dran ist.
    final erst = z._begonnen ? null : (s.zuDunkel ? 0 : -1);
    m.farbscheibe(c, haelt: z._griff == -1, puls: s.faehrt == 'farbe' || erst == -1 ? puls : 0);
    for (var i = 0; i < p.bahnen.length; i++) {
      final was = i == 0 ? 'hell' : s.regler[i - 1].was;
      m.bahn(c, i, haelt: z._griff == i, puls: s.faehrt == was || erst == i ? puls : 0);
    }
    for (final (i, q) in s.leute.indexed) {
      m.gesicht(
        c,
        i,
        wach: z._wach[q] == null ? null : t - z._wach[q]!,
        puls: s.geschafft || !s.alleSitzen ? 0 : (s.glimmt ? (q.richtig ? puls : 0) : 0.35 + 0.3 * puls),
        aus: s.geschafft && !q.richtig,
        wackelt: z._wackelt > 0 && s.zuletzt == q ? math.sin(z._wackelt * 42) * z._wackelt * 1.6 : 0,
      );
    }
    maleEffekte(c, z.effekte, t);
    if (z.zeigerSichtbar) maleZeiger(c, z._zeiger, an: z.dingBei(z._zeiger) != null);
    c.restore();
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
