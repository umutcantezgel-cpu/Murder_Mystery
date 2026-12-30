import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/leitung.dart';
import 'handgriff.dart';
import 'leitung_spiel.dart';
import 'rahmen.dart';
import 'zustand.dart';

/// Im Nebel mit der Hand an einer Rohrleitung entlang ([LeitungSpiel]). Man zieht die Hand am Rohr weiter oder tippt dorthin,
/// wo sie hin soll. Sie bleibt immer auf dem Rohr.
class Leitung extends StatefulWidget {
  const Leitung({super.key, required this.szene, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Leitung> createState() => _LeitungState();
}

class _LeitungState extends HandgriffZustand<Leitung> {
  late final _spiel = LeitungSpiel(widget.szene);

  /// Für Tests.
  LeitungSpiel get spiel => _spiel;
  Leitungsplan get plan => _plan!;

  Leitungsplan? _plan;
  Leitungsmaler? _maler;
  Size? _groesse;
  bool _begonnen = false, _ende = false, _fertig = false;

  /// Wohin die Hand soll, und wo sie gerade gezeichnet wird: Nach einem Schreck kommt sie erst nach.
  Offset? _hin;
  Offset _zeigt = LeitungSpiel.start;
  double _klar = 0, _zittert = 0, _geklopft = 0;
  int _hilfe = 0;

  static const _tempo = 30.0;

  bool get _ruhig => MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  @override
  void dispose() {
    _maler?.dispose();
    super.dispose();
  }

  @override
  Offset get zeiger => _plan == null ? Offset.zero : _plan!.ort(_spiel.ort);

  /// Mit den Pfeilen geht es so schnell wie mit dem Finger.
  @override
  double get tastenTempo => 60;

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel) return;
    _groesse = pixel;
    _maler?.dispose();
    // Hochkant steht das Rad am Ziel ganz unten, wo sonst die Sätze stehen.
    final hoch = frei.height > frei.width;
    _plan = Leitungsplan(hoch ? Rect.fromLTRB(frei.left, frei.top, frei.right, math.max(frei.center.dy, frei.bottom - 92 / einheit)) : frei, flaeche);
    _maler = Leitungsmaler(_plan!, einheit * math.min(dichte, 2));
    WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? lebe() : null);
  }

  void _beginne() {
    if (_begonnen) return;
    setState(() => _begonnen = true);
    final t = widget.szene.text('anfang');
    if (t.isNotEmpty) melde(t);
  }

  @override
  void druecke(Offset p) {
    _beginne();
    _hin = _plan!.zurueck(p);
    lebe();
  }

  @override
  void bewege(Offset p) {
    if (!gedrueckt && !zeigerSichtbar) return;
    if (zeigerSichtbar && !gedrueckt) {
      // Die Pfeile schieben sie ein Stück, auch um die Ecke.
      _beginne();
      final o = _plan!.zurueck(p), d = o - _spiel.ort;
      _hin = _spiel.ort + (d.distance < 0.001 ? d : d / d.distance * 1.4);
    } else {
      _hin = _plan!.zurueck(p);
    }
    lebe();
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    // Angetippt läuft sie von selbst bis dorthin, sonst bleibt sie liegen, wo man losgelassen hat.
    if (!kurz) _hin = null;
    lebe();
  }

  @override
  void verwerfe() => _hin = null;

  String _text(String id, String sonst) => widget.szene.text(id, sonst);

  void _melde(Leitungsereignis e) {
    final l = L.of(context);
    switch (e) {
      case Leitungsereignis.nichts:
        break;
      case Leitungsereignis.knoten:
        Haptics.light();
        Klang.instanz.spiele('stufe', laut: 0.35, tonhoehe: 0.8, spuerbar: false);
      case Leitungsereignis.abdruck:
        Haptics.medium();
        Klang.instanz.spiele('hand_streichen', laut: 0.7);
        zeigeEffekt(_plan!.ort(_spiel.ort), funkeln: true);
        final t = widget.szene.worte('abdruecke'), n = _spiel.gefunden.length - 1;
        melde(n < t.length ? t[n] : l.handgriff_leitung_abdruck);
      case Leitungsereignis.falsch:
        Haptics.medium();
        Klang.instanz.spiele('hand_rad', laut: 0.4, tonhoehe: 0.8);
        final r = [for (final r in widget.szene.liste('rohre')) if (r.text('id') == _spiel.rohr.id) r.text('text')];
        melde(r.isEmpty ? l.handgriff_leitung_falsch : r.first);
      case Leitungsereignis.heiss:
        _hin = null;
        _zittert = 1;
        Haptics.heavy();
        Klang.instanz.spiele('hand_zisch', laut: 0.8);
        melde(_text('heiss', l.handgriff_leitung_heiss));
      case Leitungsereignis.da:
        _hin = null;
        Haptics.heavy();
        Klang.instanz.spiele('tisch_glocke', laut: 0.8);
        zeigeEffekt(_plan!.ort(LeitungSpiel.ziel), funkeln: true);
        melde(_text('da', l.handgriff_leitung_da));
    }
  }

  @override
  bool schritt(double dt) {
    final s = _spiel;
    if (_hin case final h?) {
      final (bewegt, was) = s.zieh(h, dt * _tempo);
      if (bewegt) {
        // Bei jedem Stück klopft es leise im Rohr.
        if ((_geklopft += dt * _tempo) > 6.5) {
          _geklopft = 0;
          Klang.instanz.spiele('hand_eisen', laut: 0.16, tonhoehe: 1.1, spuerbar: false);
        }
      } else if (!gedrueckt) {
        _hin = null;
      }
      _melde(was);
    }
    _melde(s.schritt(dt));
    final d = s.ort - _zeigt;
    _zeigt = _ruhig || d.distance < 0.05 ? s.ort : _zeigt + d * math.min(1, dt * 14);
    _zittert = math.max(0, _zittert - dt * 2);
    if (s.geschafft) {
      _klar = _ruhig ? 1 : math.min(1, _klar + dt * 0.6);
      if (_klar == 1 && !_fertig) setState(() => _fertig = true);
    }
    return true;
  }

  void _tipp() {
    _beginne();
    final hilfen = widget.szene.worte('hilfen'), l = L.of(context);
    _spiel.tipps++;
    if (_hilfe < hilfen.length) return melde(hilfen[_hilfe++]);
    // Danach nimmt einen der Tipp selbst bei der Hand, immer bis zur nächsten Biegung.
    if (_spiel.rohr.id != 'weg') _spiel.zurueck();
    _hin = _spiel.weiter;
    melde(l.handgriff_leitung_tipp);
    lebe();
  }

  void _zu() => widget.szene.text('ende').isEmpty ? widget.onFertig(_spiel.ergebnis) : setState(() => _ende = true);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = _spiel;
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: widget.szene.text('auftrag', l.handgriff_leitung_auftrag),
      stand: '${s.gefunden.length} / ${LeitungSpiel.abdruecke.length}',
      onZurueck: widget.onZurueck,
      onTipp: s.geschafft ? null : _tipp,
      onTaste: verarbeiteTaste,
      meldung: meldung ?? (_begonnen ? null : l.handgriff_leitung_hilfe),
      fertig: _fertig ? HandgriffFertig(l.handgriff_weiter, _zu, schluessel: const Key('leitung-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(s.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('leitung-flaeche'), cursor: SystemMouseCursors.grab, maler: () => _Maler(this)),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z) : super(repaint: z.zeit);

  final _LeitungState z;

  @override
  void paint(Canvas c, Size size) {
    final t = z.zeit.value;
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit);
    z._maler!.male(c, z._spiel, hand: z._zeigt, t: t, fuehlt: z._hin == null, klar: z._klar, zittert: z._zittert, ruhig: z._ruhig);
    if (!z._begonnen) maleTippRing(c, z._plan!.ort(z._spiel.ort), t, r: 9 * z._plan!.m);
    maleEffekte(c, z.effekte, t);
    c.restore();
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
