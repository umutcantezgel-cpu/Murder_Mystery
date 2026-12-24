import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../ermittlung/bausteine.dart' show Sprecher;
import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/laufwaage.dart';
import 'bild/stift.dart' show rastere;
import 'handgriff.dart';
import 'rahmen.dart';
import 'waage_spiel.dart';
import 'zustand.dart';

/// Rollen wiegen, bis eine nicht zum Buch passt ([WaageSpiel]).
class Teppichwaage extends StatefulWidget {
  const Teppichwaage({super.key, required this.szene, required this.onFertig, required this.onZurueck, this.leute});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;
  final Sprecher? Function(String id)? leute;

  @override
  State<Teppichwaage> createState() => _TeppichwaageState();
}

/// Wo eine Rolle gerade ist, in den Maßen des Plans, und wie weit sie schon liegt.
class _Lage {
  Offset ort = Offset.zero;
  double liegt = 0;
}

class _TeppichwaageState extends HandgriffZustand<Teppichwaage> {
  late final _spiel = WaageSpiel(widget.szene);

  /// Für Tests.
  WaageSpiel get spiel => _spiel;
  Waageplan get plan => _plan!;
  Waageplan? _plan;
  LookDef? _wer;
  ui.Image? _raum, _balken;
  List<ui.Image> _rollen = [];
  late final _lagen = [for (final _ in _spiel.rollen) _Lage()];
  Size? _groesse;
  Offset _zeiger = Offset.zero;

  /// Was in der Hand ist: eine Rolle, `zehner` oder `einer`.
  int? _rolle;
  String _gewicht = '';
  bool _begonnen = false, _ende = false;
  double _winkt = 0;
  int _falsch = 0;

  static const _balkenRaum = Size(64, 18);

  @override
  void initState() {
    super.initState();
    if (widget.szene.text('mit') case final w when w.isNotEmpty) _wer = widget.leute?.call(w)?.look;
    WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? lebe() : null);
  }

  @override
  void dispose() {
    _wegDamit();
    _spiel.dispose();
    super.dispose();
  }

  void _wegDamit() {
    for (final b in [?_raum, ?_balken, ..._rollen]) {
      b.dispose();
    }
  }

  @override
  Offset get zeiger => _zeiger;

  @override
  double get tastenTempo => 34;

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel) return;
    _groesse = pixel;
    final p = _plan = Waageplan(frei, flaeche, _spiel.rollen.length), d = math.min(dichte, 2.0), k = einheit * d * p.m;
    _zeiger = p.her(p.wartet(0));
    _wegDamit();
    _raum = rastere(pixel * d, (c) {
      c
        ..scale(einheit * d)
        ..translate(p.o.dx, p.o.dy)
        ..scale(p.m);
      Waagebild.raum(c, Rect.fromPoints(p.zu(Offset.zero), p.zu(Offset(flaeche.width, flaeche.height))), p);
    });
    _balken = rastere(_balkenRaum * k, (c) {
      c
        ..scale(k)
        ..translate(4, 9);
      Waagebild.balken(c, p);
    });
    final raum = Size(p.rolle.width + 6, p.rolle.height + 4);
    _rollen = [
      for (final (i, r) in _spiel.rollen.indexed)
        rastere(raum * k, (c) {
          c
            ..scale(k)
            ..translate(raum.width / 2, raum.height / 2);
          Waagebild.teppich(c, p.rolle, Color(int.parse(r.farbe, radix: 16) | 0xFF000000), i);
        }),
    ];
    for (final (i, l) in _lagen.indexed) {
      l
        ..ort = _spiel.auf == i ? p.platz : p.wartet(i)
        ..liegt = _spiel.auf == i ? 1 : 0;
    }
  }

  /// Der Punkt [q] vom Balken aus, wenn der sich mitdreht.
  Offset _amBalken(Offset q) {
    final w = -_neigung, d = q - _plan!.angel;
    return Offset(d.dx * math.cos(w) - d.dy * math.sin(w), d.dx * math.sin(w) + d.dy * math.cos(w));
  }

  /// Zu schwer heißt: Der Balken geht vorn hoch.
  double get _neigung => -_spiel.neigung * Waagebild.neigung;

  @override
  void druecke(Offset p) {
    if (!_begonnen) setState(() => _begonnen = true);
    _zeiger = p;
    lebe();
    if (_spiel.geschafft) return;
    final q = _plan!.zu(p), b = _amBalken(q);
    if (b.dx > 2 && b.dx < _plan!.balken + 2 && b.dy > -13 && b.dy < 8.5) {
      _gewicht = b.dy < -1.4 ? 'zehner' : 'einer';
      return _schiebe(b.dx);
    }
    if (_spiel.auf case final i? when (q - _plan!.platz).distance < 13 && (q.dy - _plan!.platz.dy).abs() < 5.5) {
      _rolle = i;
      return;
    }
    if (_plan!.bei(q) case final i? when i != _spiel.auf) {
      _rolle = i;
      Haptics.selection();
      return;
    }
    if (Rect.fromLTRB(_plan!.brett.left, _plan!.brett.top - 20, _plan!.brett.right, _plan!.brett.bottom).contains(q)) _oskar();
  }

  /// Wer da sitzt, hat auch eine Meinung.
  void _oskar() {
    _winkt = 2.2;
    if (widget.szene.text('ruf') case final t when t.isNotEmpty) melde(t);
  }

  void _schiebe(double x) {
    final p = _plan!, zehner = _gewicht == 'zehner', null_ = p.zehner(0).dx;
    if (zehner ? _spiel.stelleZehner(((x - null_) / p.zehnerSchritt).round()) : _spiel.stelleEiner(((x - null_) / p.einerSchritt).round())) {
      Haptics.selection();
      Klang.instanz.spiele('rasten', laut: 0.35, tonhoehe: zehner ? 0.9 : 1.3, spuerbar: false);
      setState(() {});
    }
  }

  @override
  void bewege(Offset p) {
    _zeiger = p;
    if (_gewicht.isNotEmpty) _schiebe(_amBalken(_plan!.zu(p)).dx);
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    _gewicht = '';
    final i = _rolle;
    _rolle = null;
    if (i == null) return;
    final drauf = (_plan!.zu(p) - _plan!.platz).distance < 15;
    if (kurz ? _spiel.auf != i : drauf) {
      if (_spiel.auf == i) return;
      _spiel.lege(i);
      final schwer = _spiel.rollen[i].wiegt;
      schwer > 40 ? Haptics.heavy() : Haptics.medium();
      Klang.instanz.spiele('stufe', laut: math.min(1, 0.35 + schwer / 90), tonhoehe: (1.25 - schwer / 110).clamp(0.6, 1.3));
    } else if (_spiel.auf == i) {
      _spiel.nimm();
      Klang.instanz.spiele('stufe', laut: 0.3, tonhoehe: 1.2);
    }
    setState(() {});
  }

  @override
  void verwerfe() {
    _rolle = null;
    _gewicht = '';
  }

  @override
  bool schritt(double dt) {
    final fertig = _spiel.fertig, p = _plan;
    for (final was in _spiel.schritt(dt)) {
      if (was == Waagereignis.gewogen) {
        Haptics.medium();
        Klang.instanz
          ..spiele('glocke', laut: 0.3, tonhoehe: 1.5)
          ..spiele('stift', laut: 0.5);
        final i = _spiel.auf, t = i == null ? widget.szene.text('allein') : _spiel.rollen[i].text;
        if (t.isNotEmpty) melde(t);
        setState(() {});
      }
    }
    if (p != null) {
      for (final (i, l) in _lagen.indexed) {
        final hand = _rolle == i && gezogen, ziel = hand ? p.zu(_zeiger) : _spiel.auf == i ? p.platz : p.wartet(i);
        // Schwere Rollen kommen schwerer hinterher.
        final k = 1 - math.exp(-dt * (hand ? 26 / (1 + _spiel.rollen[i].wiegt / 16) : 12));
        l.ort += (ziel - l.ort) * k;
        final liegt = hand ? (1 - ((l.ort - p.platz).distance - 8) / 14).clamp(0.0, 1.0) : _spiel.auf == i ? 1.0 : 0.0;
        l.liegt += (liegt - l.liegt) * (1 - math.exp(-dt * 12));
      }
    }
    _winkt = math.max(0, _winkt - dt);
    if (_spiel.fertig && !fertig) setState(() {});
    return true;
  }

  void _urteil() {
    if (_spiel.beschuldige()) {
      ruheTasten();
      Haptics.heavy();
      Klang.instanz.spiele('stempel', laut: 0.7);
      _winkt = 3;
      zeigeEffekt(_plan!.her(_plan!.platz), funkeln: true);
      melde(null);
    } else {
      Haptics.light();
      Klang.instanz.spiele('ruettel', laut: 0.4);
      final f = widget.szene.worte('falsch');
      melde(f.isEmpty ? L.of(context).handgriff_waage_falsch : f[_falsch++ % f.length]);
    }
    setState(() {});
    lebe();
  }

  void _tipp() {
    if (!_begonnen) setState(() => _begonnen = true);
    final l = L.of(context);
    melde(switch (_spiel.tipp()) { 'gewicht' => l.handgriff_waage_tipp_gewicht, 'luegt' => l.handgriff_waage_tipp_luegt, _ => l.handgriff_waage_tipp_rolle });
    lebe();
  }

  void _fertig() => widget.szene.text('ende').isEmpty ? widget.onFertig(_spiel.ergebnis) : setState(() => _ende = true);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: widget.szene.text('auftrag'),
      onZurueck: widget.onZurueck,
      onTipp: _spiel.geschafft ? null : _tipp,
      onTaste: verarbeiteTaste,
      meldung: meldung ?? (_begonnen ? null : widget.szene.text('anfang', l.handgriff_waage_hilfe)),
      fertig: _spiel.fertig
          ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('waage-fertig'))
          : _spiel.spruchreif
          ? HandgriffFertig(l.handgriff_waage_urteil, _urteil, schluessel: const Key('waage-urteil'))
          : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(_spiel.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('waage-flaeche'), maler: () => _Maler(this, buch: l.handgriff_waage_buch, waage: l.handgriff_waage_waage, ruhig: MediaQuery.disableAnimationsOf(context))),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z, {required this.buch, required this.waage, required this.ruhig}) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _TeppichwaageState z;
  final String buch, waage;
  final bool ruhig;

  @override
  void paint(Canvas c, Size size) {
    final spiel = z._spiel, p = z._plan!, t = z.zeit.value, fein = Paint()..filterQuality = FilterQuality.medium;
    Rect voll(ui.Image b) => Rect.fromLTWH(0, 0, b.width.toDouble(), b.height.toDouble());
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..drawImageRect(z._raum!, voll(z._raum!), Offset.zero & size, fein)
      ..scale(z.einheit)
      ..translate(p.o.dx, p.o.dy)
      ..scale(p.m);
    for (final (i, r) in spiel.rollen.indexed) {
      Waagebild.schild(c, p.schild(i), r, buch: buch, waage: waage, gewogen: spiel.gewogen.contains(i) ? spiel.mit + r.wiegt : null, marke: spiel.gezeigt == i || spiel.geschafft && spiel.luegt == i, t: t);
    }
    void rolle(int i) {
      final l = z._lagen[i], b = z._rollen[i], k = p.klein + (1 - p.klein) * l.liegt, g = Size(p.rolle.width + 6, p.rolle.height + 4);
      c
        ..save()
        ..translate(l.ort.dx, l.ort.dy)
        ..rotate(-math.pi / 2 * (1 - l.liegt))
        ..scale(k)
        ..drawImageRect(b, voll(b), Rect.fromCenter(center: Offset.zero, width: g.width, height: g.height), fein)
        ..restore();
    }

    for (var i = 0; i < spiel.rollen.length; i++) {
      if (i != spiel.auf && i != z._rolle) rolle(i);
    }
    // Wer mitfährt, steht hinter der Rolle, bis sie liegt. Dann ist sie seine Bank.
    final wer = z._wer, i = spiel.auf, liegt = i != null && z._rolle != i && (z._lagen[i].ort - p.platz).distance < 1.2;
    final boden = Offset(p.brett.center.dx + (liegt ? 1 : -2), p.brett.top + (liegt ? 1.6 : 0.4)), winkt = z._winkt > 0 || spiel.geschafft || !z._begonnen;
    void mit() => wer == null ? null : Waagebild.mitfahrer(c, wer, boden, sitzt: liegt, hoch: p.rolle.height * 0.92, t: ruhig ? 0 : t, winkt: winkt);
    if (!liegt) mit();
    if (i != null && z._rolle != i) rolle(i);
    if (liegt) mit();
    _balken(c, p, fein, voll);
    if (z._rolle case final r?) rolle(r);
    c.restore();
    c
      ..save()
      ..scale(z.einheit);
    if (z.zeigerSichtbar) maleZeiger(c, z._zeiger);
    maleEffekte(c, z.effekte, t);
    c.restore();
  }

  void _balken(Canvas c, Waageplan p, Paint fein, Rect Function(ui.Image) voll) {
    final spiel = z._spiel, wink = !z._begonnen && !ruhig ? 0.5 + 0.5 * math.sin(z.zeit.value * 3) : 0.0;
    c
      ..save()
      ..translate(p.angel.dx, p.angel.dy)
      ..rotate(z._neigung)
      ..drawImageRect(z._balken!, voll(z._balken!), const Offset(-4, -9) & _TeppichwaageState._balkenRaum, fein);
    Waagebild.gewicht(c, p.zehner(spiel.zehner) + Offset(wink * 0.6, 0), gross: true, fasst: z._gewicht == 'zehner' || wink > 0.6);
    Waagebild.gewicht(c, p.einer(spiel.einer), gross: false, fasst: z._gewicht == 'einer');
    c.restore();
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
