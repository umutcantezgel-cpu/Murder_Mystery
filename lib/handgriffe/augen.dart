import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'augen_spiel.dart';
import 'bild/augen.dart';
import 'bild/stift.dart' show rastere;
import 'handgriff.dart';
import 'rahmen.dart';
import 'zustand.dart';

/// Augen zu: So war der Raum. Augen auf: So ist er jetzt ([AugenSpiel]).
class Augen extends StatefulWidget {
  const Augen({super.key, required this.szene, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Augen> createState() => _AugenState();
}

class _AugenState extends HandgriffZustand<Augen> {
  late final _spiel = AugenSpiel(widget.szene);

  /// Für Tests.
  AugenSpiel get spiel => _spiel;
  Augenplan get plan => _plan!;

  /// Null: Augen offen. Eins: Lider zu. Zwei: Die Erinnerung ist da.
  double get tiefe => _tiefe;

  Augenplan? _plan;
  Size? _groesse;
  ui.Image? _damals, _jetzt, _nebel;
  Offset _zeiger = Offset.zero, _blick = Offset.zero;
  bool _begonnen = false, _ende = false, _amAuge = false;

  /// Mit dem Knopf bleiben die Augen zu, ohne dass jemand gedrückt hält.
  bool _fest = false;
  double _haelt = 0, _tiefe = 0, _fuenkchen = 0;
  bool _warZu = false;
  final _ringe = <Augending, double>{};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? lebe() : null);
  }

  @override
  void dispose() {
    Klang.instanz.dauertoene();
    _wegDamit();
    _spiel.dispose();
    super.dispose();
  }

  void _wegDamit() {
    _damals?.dispose();
    _jetzt?.dispose();
    _nebel?.dispose();
  }

  @override
  Offset get zeiger => _zeiger;

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel) return;
    _groesse = pixel;
    final p = _plan = Augenplan.fuer(widget.szene.text('ort'), frei, flaeche, _spiel.dinge, felder: widget.szene.zahl('felder', 9).round()), m = einheit * math.min(dichte, 2.0);
    if (!_begonnen) _zeiger = _blick = Offset(flaeche.width / 2, flaeche.height * 0.6);
    _wegDamit();
    _damals = rastere(flaeche * m, (c) {
      c.scale(m);
      p.male(c, damals: true);
    });
    _jetzt = rastere(flaeche * m, (c) {
      c.scale(m);
      p.male(c, damals: false);
    });
    // Was man nicht ansieht, ist in der Erinnerung nur ungefähr da.
    final d = _damals!, klein = flaeche * 3;
    _nebel = rastere(klein, (c) => c.drawImageRect(
      d,
      Rect.fromLTWH(0, 0, d.width.toDouble(), d.height.toDouble()),
      Offset.zero & klein,
      Paint()
        ..filterQuality = FilterQuality.medium
        ..imageFilter = ui.ImageFilter.blur(sigmaX: 5.4, sigmaY: 5.4, tileMode: TileMode.clamp),
    ));
  }

  // ------------------------------------------------------------------- Finger

  bool get _zu => !_spiel.geschafft && (_fest || gedrueckt && !_amAuge && _haelt > 0.2);

  /// Unter dem Finger sieht man nichts, darum schaut man etwas darüber.
  Offset get _hin => _zeiger - Offset(0, finger ? 5 : 0);

  @override
  void druecke(Offset p) {
    _zeiger = p;
    _haelt = 0;
    if (!_begonnen) setState(() => _begonnen = true);
    _amAuge = (p - _plan!.auge).distance < 5.4;
    if (_tiefe < 0.4) _blick = _hin;
    lebe();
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
    if (_amAuge) {
      _amAuge = false;
      if ((p - _plan!.auge).distance < 6.4 && !_spiel.geschafft) {
        Haptics.selection();
        setState(() => _fest = !_fest);
      }
      return;
    }
    // Wer schon mit geschlossenen Augen dastand, wollte schauen und nicht zeigen.
    if (_fest ? kurz : !gezogen && _tiefe < 0.4) _hoere(_spiel.tippe(_plan!.bei(p)), p);
  }

  @override
  void verwerfe() => _amAuge = false;

  void _hoere(Augenfund? was, [Offset? p]) {
    if (was == null) return;
    final l = L.of(context), k = Klang.instanz, wer = widget.szene.text('wer').isEmpty ? null : widget.szene.text('wer');
    void klinge(String n, double laut, [double hoehe = 1]) => k.spiele(n, laut: laut, tonhoehe: hoehe, spuerbar: false);
    switch (was) {
      case Augenfund.gefunden || Augenfund.fertig:
        final d = _spiel.gefunden.last;
        _ringe[d] = 0;
        klinge('stift', 0.8);
        klinge('aufhorchen', 0.5);
        zeigeEffekt(_plan!.stellen[d.id]?.center ?? p ?? Offset.zero, funkeln: true);
        melde(d.text.isNotEmpty ? d.text : (d.wann == Augenwann.damals ? l.handgriff_augen_weg : l.handgriff_augen_neu), wer: wer);
        if (was == Augenfund.fertig) {
          Haptics.heavy();
          _fest = false;
          ruheTasten();
        } else {
          Haptics.medium();
        }
      case Augenfund.da:
        Haptics.light();
        klinge('regung_taste', 0.3);
        if (p != null) zeigeEffekt(p);
        final d = _plan!.bei(p ?? Offset.zero);
        melde(d != null && d.text.isNotEmpty ? d.text : l.handgriff_augen_da, wer: wer);
      case Augenfund.leer:
        if (p != null) zeigeEffekt(p);
        melde(l.handgriff_augen_leer);
    }
    setState(() {});
    lebe();
  }

  void _tipp() {
    if (!_begonnen) setState(() => _begonnen = true);
    _hoere(_spiel.tipp());
    setState(() {});
    lebe();
  }

  // ---------------------------------------------------------------------- Uhr

  /// Mit geschlossenen Augen hört man, wie es war: Das Feuer brennt, und jemand schreibt.
  void _klinge() {
    if (widget.szene.text('ort') != 'arbeitszimmer') return;
    Klang.instanz.dauertoene({'quelle_kamin': (laut: _zu ? 0.75 : 0.08, tonhoehe: 1)});
  }

  @override
  bool schritt(double dt) {
    if (_plan == null) return true;
    final fertig = _spiel.fertig;
    if (gedrueckt) _haelt += dt;
    final zu = _zu;
    if (zu != _warZu) {
      _warZu = zu;
      _klinge();
      if (zu) {
        Haptics.light();
        if (meldung != null) melde(null);
      }
      setState(() {});
    }
    _tiefe = zu ? math.min(2, _tiefe + dt * 5.6) : math.max(0, _tiefe - dt * 7);
    if (_tiefe >= 2) _fuenkchen += dt;
    if (!_fest || gedrueckt || zeigerSichtbar) _blick += (_hin - _blick) * (1 - math.exp(-dt * 13));
    _spiel.schritt(dt);
    for (final d in [..._ringe.keys]) {
      _ringe[d] = math.min(1, _ringe[d]! + dt / 0.7);
    }
    if (fertig != _spiel.fertig) setState(() {});
    return true;
  }

  void _fertig() => widget.szene.text('ende').isEmpty ? widget.onFertig(_spiel.ergebnis) : setState(() => _ende = true);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = _spiel;
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: s.geschafft ? '' : widget.szene.text('auftrag', l.handgriff_augen_auftrag),
      stand: '${s.gefunden.length} / ${s.gesucht.length}',
      onZurueck: widget.onZurueck,
      onTipp: s.geschafft ? null : _tipp,
      onTaste: verarbeiteTaste,
      meldungUnten: MediaQuery.sizeOf(context).height > MediaQuery.sizeOf(context).width * 0.9 ? null : 0.46,
      meldung: meldung ?? (_begonnen ? null : widget.szene.text('anfang', l.handgriff_augen_hilfe)),
      fertig: s.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('augen-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(s.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('augen-flaeche'), maler: () => _Maler(this)),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _AugenState z;

  @override
  void paint(Canvas c, Size size) {
    final s = z._spiel, p = z._plan!, t = z.zeit.value, f = z.flaeche, fein = Paint()..filterQuality = FilterQuality.medium;
    void bild(ui.Image b, [Paint? womit]) => c.drawImageRect(b, Rect.fromLTWH(0, 0, b.width.toDouble(), b.height.toDouble()), Offset.zero & f, womit ?? fein);
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit);
    final lid = z._tiefe.clamp(0.0, 1.0), tief = (z._tiefe - 1).clamp(0.0, 1.0);

    if (lid < 1) {
      bild(z._jetzt!);
      // Was fehlt, schimmert dort, wo es war.
      for (final MapEntry(key: d, value: a) in z._ringe.entries) {
        final r = p.ring(d);
        if (r == null) continue;
        if (d.wann == Augenwann.damals) Augenmaler.blick(c, z._damals!, f, r.center, math.max(r.longestSide * 0.62, 4), 0.72 * a, weich: 0.72);
        Augenmaler.ring(c, r, a, neu: d.wann == Augenwann.jetzt);
      }
      if (p.tropfen case (final o, final tiefe)?) _tropfen(c, o, tiefe, t);
    }

    if (tief > 0) {
      c.drawRect(Offset.zero & f, Paint()..color = const Color(0xFF120C0A));
      // Der ganze Raum als warmer Nebel, scharf nur dort, wohin man denkt.
      bild(z._nebel!, Paint()
        ..filterQuality = FilterQuality.medium
        ..color = Color.fromRGBO(0, 0, 0, 0.72 * tief));
      final r = (p.hoch ? 17 : 15) * (0.92 + 0.02 * math.sin(t * 1.7)) * Curves.easeOutBack.transform(tief);
      Augenmaler.blick(c, z._damals!, f, z._blick, r, tief);
      for (var i = 0; i < 3; i++) {
        final w = z._fuenkchen * (0.21 + i * 0.07) + i * 2.1, o = f.center(Offset.zero) + Offset(math.cos(w) * f.width * 0.32, math.sin(w * 1.3) * f.height * 0.3);
        c.drawCircle(o, 9, Paint()
          ..blendMode = BlendMode.plus
          ..shader = ui.Gradient.radial(o, 9, [Color.fromRGBO(255, 190, 110, 0.07 * tief), const Color(0x00FFBE6E)]));
      }
      for (final MapEntry(key: d, value: a) in z._ringe.entries) {
        if (p.ring(d) case final r? when d.wann == Augenwann.damals) Augenmaler.ring(c, r, a * tief);
      }
      // Rundherum bleibt es dunkel.
      c.drawRect(Offset.zero & f, Paint()..shader = ui.Gradient.radial(f.center(Offset.zero), f.longestSide * 0.62, const [Color(0x00120C0A), Color(0x33120C0A), Color(0xEE120C0A)], const [0, 0.55, 1]));
    }
    // Hinter den geschlossenen Lidern wird es langsam hell.
    if (tief <= 0) Augenmaler.lider(c, f, lid);

    if (s.gezeigt case final d?) {
      if (p.stellen[d.id] case final r?) maleTippRing(c, r.center, t, r: math.max(8, r.longestSide * 0.7));
    }
    if (!s.geschafft) Augenmaler.auge(c, p.auge, lid, z._amAuge || z._fest, z._begonnen ? 0 : (t * 0.7) % 1);
    if (z.zeigerSichtbar && !s.geschafft) maleZeiger(c, z._zeiger);
    maleEffekte(c, z.effekte, t);
    c.restore();
  }

  /// Alle paar Sekunden fällt ein Tropfen Tinte auf den Teppich.
  void _tropfen(Canvas c, Offset o, double tiefe, double t) {
    final u = (t / 2.6) % 1, farbe = Paint()..color = const Color(0xFF16214A);
    if (u < 0.7) {
      c.drawOval(Rect.fromCenter(center: o + Offset(0, 0.5 * u), width: 0.5 + 0.7 * u, height: 0.6 + 1.3 * u), farbe);
    } else {
      final v = (u - 0.7) / 0.3;
      c.drawOval(Rect.fromCenter(center: o + Offset(0, 0.4 + tiefe * v * v), width: 0.9, height: 1.5), farbe..color = Color.fromRGBO(22, 33, 74, 1 - v * v * v));
    }
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
