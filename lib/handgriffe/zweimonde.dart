import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../ermittlung/bausteine.dart' show Sprecher;
import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import '../ui/widgets/portrait.dart';
import 'bild/stift.dart' show rastere;
import 'bild/zweimonde.dart';
import 'handgriff.dart';
import 'rahmen.dart';
import 'zustand.dart';
import 'zweimonde_spiel.dart';

/// Eine Pappfigur durch ein aufgeschnittenes Theater stellen, bis man merkt, dass es zwei sind ([MondSpiel]).
class ZweiMonde extends StatefulWidget {
  const ZweiMonde({super.key, required this.szene, this.leute, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final Sprecher? Function(String id)? leute;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<ZweiMonde> createState() => _ZweiMondeState();
}

class _ZweiMondeState extends HandgriffZustand<ZweiMonde> {
  late final _spiel = MondSpiel(widget.szene);

  /// Für Tests.
  MondSpiel get spiel => _spiel;
  Mondplan get plan => _plan!;

  Mondplan? _plan;
  Size? _groesse;
  ui.Image? _haus;
  final _koepfe = <String, ui.Image>{};

  Offset _zeiger = Offset.zero;
  bool _begonnen = false, _ende = false;

  /// Was man gerade in der Hand hat: die Figur, und wo ihre Füße sind.
  bool _hand = false;
  Offset _griff = Offset.zero, _ort = Offset.zero, _ort2 = Offset.zero;
  bool _reisst = false;

  // Sanfte Übergänge.
  late double _seite = _spiel.links ? 1 : -1, _minute = _spiel.sichtungen.first.minute.toDouble();
  double _hebt = 0, _klebt = 0, _teilt = 0, _wackelt = 0;
  late final _auf = List<double>.filled(_spiel.sichtungen.length, 0), _spur = List<double>.filled(_spiel.sichtungen.length, 0);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? lebe() : null);
  }

  @override
  void dispose() {
    _haus?.dispose();
    for (final b in _koepfe.values) {
      b.dispose();
    }
    _spiel.dispose();
    super.dispose();
  }

  @override
  Offset get zeiger => _zeiger;

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel) return;
    _groesse = pixel;
    _haus?.dispose();
    final p = _plan = Mondplan(frei, flaeche), k = einheit * math.min(dichte, 2.0);
    _haus = rastere(flaeche * k, (c) {
      c.scale(k);
      Mondmaler.haus(c, p);
    });
    final px = Size.square(math.max(48, p.zettel.height * k * 1.2));
    for (final s in _spiel.sichtungen) {
      if (_koepfe.containsKey(s.id)) continue;
      _koepfe[s.id] = rastere(px, (c) => PortraitPainter(look: widget.leute?.call(s.id)?.look ?? const LookDef(), background: false).paint(c, px));
    }
    _ort = _fuss;
    _ort2 = p.stand(_spiel.sichtungen.last.ort);
    if (!_begonnen) _zeiger = _mitte;
  }

  /// Wo die Figur gerade hingehört.
  Offset get _fuss => _spiel.ort == null ? _plan!.anfang : _plan!.stand(_spiel.ort!);
  Offset get _mitte => _ort - Offset(0, _plan!.puppe * 0.5);
  bool _aufFigur(Offset p) => (p.dx - _ort.dx).abs() < _plan!.puppe * 0.4 && p.dy < _ort.dy + 1.4 && p.dy > _ort.dy - _plan!.puppe * 1.06;

  @override
  void druecke(Offset p) {
    _zeiger = p;
    if (!_begonnen) setState(() => _begonnen = true);
    lebe();
    if (_spiel.zwei || !_aufFigur(p)) return;
    _hand = true;
    _griff = _ort - p;
    Haptics.selection();
    Klang.instanz.spiele('karte', laut: 0.3, spuerbar: false);
  }

  @override
  void bewege(Offset p) {
    _zeiger = p;
    if (!_hand) return;
    lebe();
    final o = p + _griff;
    // Beim zweiten Mal gibt etwas nach: Eine bleibt stehen, die andere kommt mit.
    if (_spiel.klebt && !_reisst && (o - _fuss).distance > 5) {
      _reisst = true;
      Haptics.heavy();
      Klang.instanz
        ..spiele('hand_blatt', laut: 0.7, spuerbar: false)
        ..spiele('karte', laut: 0.5, tonhoehe: 0.8, spuerbar: false);
    }
    _reisst ? _ort2 = o : _ort = o;
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    _zeiger = p;
    lebe();
    final hielt = _hand;
    _hand = false;
    if (_spiel.zwei) {
      if (kurz) {
        final o = _plan!.bei(p);
        if (o != null) _hoere(_spiel.waehle(o));
      }
      return;
    }
    if (hielt && kurz) {
      _hoere(_spiel.drehe());
      return;
    }
    final o = _plan!.bei(hielt ? (_reisst ? _ort2 : _ort) - Offset(0, _plan!.puppe * 0.4) : p);
    if (o != null && (hielt || kurz)) _hoere(_spiel.stelle(o));
    if (!_spiel.zwei) _reisst = false;
  }

  @override
  void verwerfe() {
    _hand = false;
    if (!_spiel.zwei) _reisst = false;
  }

  void _hoere(Monding? was) {
    if (was == null) return;
    final k = Klang.instanz, w = widget.szene;
    void klinge(String n, double laut, [double hoehe = 1]) => k.spiele(n, laut: laut, tonhoehe: hoehe, spuerbar: false);
    void sage(String t) => t.isEmpty ? null : melde(t);
    switch (was) {
      case Monding.gestellt:
        Haptics.medium();
        klinge('stufe', 0.6);
        klinge('regung_uhr', 0.4);
        zeigeEffekt(_plan!.stand(_spiel.ort!) - Offset(0, _plan!.puppe * 0.7), funkeln: true);
        sage(_spiel.sichtungen[_spiel.n - 1].gut);
      case Monding.falsch:
        klinge('stufe', 0.4, 0.8);
        sage(w.text('falsch'));
      case Monding.seite:
        klinge('stufe', 0.5);
        sage(w.text('seite', L.of(context).handgriff_zweimonde_drehen));
      case Monding.gedreht:
        Haptics.light();
        klinge('karte', 0.5, 1.2);
      case Monding.zugleich:
        Haptics.heavy();
        klinge('karte', 0.6, 0.7);
        _wackelt = 1;
        sage(w.text('zugleich'));
      case Monding.doppelt:
        Haptics.heavy();
        klinge('stufe', 0.6);
        klinge('erfolg', 0.25);
        if (!_reisst) klinge('hand_blatt', 0.7);
        zeigeEffekt(_plan!.stand(_spiel.ort2!) - Offset(0, _plan!.puppe * 0.7), funkeln: true);
        sage(w.text('doppelt'));
      case Monding.nein:
        klinge('stufe', 0.4, 0.7);
        sage(w.text('nein'));
      case Monding.geschafft:
        Haptics.medium();
        klinge('erfolg', 0.35);
        sage(w.text('zwei'));
        ruheTasten();
      case Monding.fertig:
        break;
    }
    setState(() {});
    lebe();
  }

  void _tipp() {
    if (!_begonnen) setState(() => _begonnen = true);
    final was = _spiel.tipp();
    if (was == null && _spiel.glimmt != null) melde(_spiel.zwei ? widget.szene.text('welche') : L.of(context).handgriff_zweimonde_tipp);
    _hoere(was);
    setState(() {});
    lebe();
  }

  @override
  bool schritt(double dt) {
    if (_plan == null) return true;
    final s = _spiel, p = _plan!, zu = s.fertig;
    _hoere(s.schritt(dt));
    double hin(double von, double bis, double je) => von + (bis - von) * (1 - math.exp(-dt * je));
    if (!_hand || _reisst) _ort = Offset.lerp(_ort, _fuss, 1 - math.exp(-dt * 9))!;
    if (s.zwei) {
      _ort2 = Offset.lerp(_ort2, p.stand(s.ort2!), 1 - math.exp(-dt * 9))!;
    } else if (!_reisst) {
      _ort2 = _ort;
    }
    _seite = hin(_seite, s.links ? 1 : -1, 9);
    _minute = hin(_minute, s.minute.toDouble(), 3);
    _hebt = hin(_hebt, _hand ? 1 : 0, 10);
    _klebt = hin(_klebt, s.klebt && !_reisst && !s.zwei ? 1 : 0, 3);
    _teilt = hin(_teilt, s.geschafft ? 1 : 0, 1.6);
    _wackelt = math.max(0, _wackelt - dt * 0.8);
    for (var i = 0; i < _auf.length; i++) {
      _auf[i] = hin(_auf[i], i < s.n ? 1 : 0, 7);
      if (i < s.n) _spur[i] = math.min(1, _spur[i] + dt * 1.3);
    }
    if (zu != s.fertig) setState(() {});
    return true;
  }

  void _fertig() => widget.szene.text('ende').isEmpty ? widget.onFertig(_spiel.ergebnis) : setState(() => _ende = true);

  /// Was unten steht, solange niemand sonst etwas sagt: wer den Mond als Nächstes gesehen hat.
  String get _zeile => _spiel.geschafft ? '' : (_spiel.zwei ? widget.szene.text('welche') : _spiel.dran.text);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), g = MediaQuery.sizeOf(context), s = _spiel;
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: widget.szene.text('auftrag', l.handgriff_zweimonde_auftrag),
      stand: s.zwei ? null : '${s.n + 1} / ${s.sichtungen.length}',
      onZurueck: widget.onZurueck,
      onTipp: s.geschafft ? null : _tipp,
      onTaste: verarbeiteTaste,
      meldungUnten: g.height > g.width * 0.9 ? null : Mondplan.teil(g),
      meldung: meldung ?? (_begonnen ? (_zeile.isEmpty ? null : _zeile) : widget.szene.text('anfang', l.handgriff_zweimonde_hilfe)),
      fertig: s.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('zweimonde-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(s.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('zweimonde-flaeche'), maler: () => _Maler(this)),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _ZweiMondeState z;

  @override
  void paint(Canvas c, Size size) {
    final s = z._spiel, p = z._plan!, t = z.zeit.value, h = p.puppe;
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit)
      ..drawImageRect(z._haus!, Rect.fromLTWH(0, 0, z._haus!.width.toDouble(), z._haus!.height.toDouble()), Offset.zero & p.g, Paint()..filterQuality = FilterQuality.medium);
    Mondmaler.zeiger(c, p, z._minute);
    // Wohin die Figur gerade zeigt.
    final ueber = z._hand && z.gezogen ? p.bei((z._reisst ? z._ort2 : z._ort) - Offset(0, h * 0.4)) : null;
    if (ueber case final o?) {
      c.drawRect(p.raum[o]!.deflate(0.5), Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.7
        ..color = const Color(0xFFFFE3A0));
    }
    // Die Wege. Solange man an einen einzigen Mond glaubt, ist es auch nur einer.
    Offset fuss(int i) => p.stand(s.sichtungen[i].ort) + const Offset(0, 0.2);
    final letzter = s.sichtungen.length - 1, seite2 = s.sichtungen.last.links;
    for (var i = 1; i < letzter; i++) {
      Mondmaler.spur(c, fuss(i - 1), fuss(i), z._spur[i], Mondmaler.eins, deckt: 1 - z._teilt);
    }
    if (z._teilt > 0.01) {
      for (final (links, f) in [(!seite2, Mondmaler.eins), (seite2, Mondmaler.zwei)]) {
        final weg = [for (final (i, x) in s.sichtungen.indexed) if (x.links == links) i];
        for (var i = 1; i < weg.length; i++) {
          Mondmaler.spur(c, fuss(weg[i - 1]), fuss(weg[i]), z._teilt, f, deckt: z._teilt);
        }
      }
    }
    for (final (i, x) in s.sichtungen.indexed) {
      final f = s.geschafft ? (x.links == seite2 ? Mondmaler.zwei : Mondmaler.eins) : null;
      Mondmaler.zettel(c, p.hing(x.ort), p.zettel, z._koepfe[x.id], x.links, x.um, auf: z._auf[i], rand: f);
    }
    final erste = z._hand && !z._reisst ? z._hebt : 0.0;
    void eins() => Mondmaler.puppe(c, z._ort, h, z._seite, hebt: erste, doppelt: z._klebt, t: t, neigt: 0.12 * z._wackelt * math.sin(t * 16) + (s.geschafft ? 0.12 * math.max(0, math.sin(t * 2.4)) : 0));
    void zwei() => Mondmaler.puppe(c, z._ort2, h, seite2 ? 1 : -1, fliege: const Color(0xFF2F8A9A), hebt: z._hand ? z._hebt : 0, neigt: s.geschafft ? -0.12 * math.max(0, math.sin(t * 2.4)) : 0);
    // Zieht man das erste Mal, spannt sich ein Faden zurück.
    if (s.letzte && !s.klebt && z._hand) {
      Mondmaler.spur(c, z._fuss, z._ort, 1, Mondmaler.eins, deckt: 0.5);
    }
    eins();
    if (s.zwei || z._reisst) zwei();
    if (s.glimmt case final o?) maleTippRing(c, p.raum[o]!.center, t, r: p.stock * 0.42);
    if (!z._begonnen) maleTippRing(c, z._mitte, t, r: h * 0.56);
    if (z.zeigerSichtbar && !s.geschafft) maleZeiger(c, z._zeiger);
    maleEffekte(c, z.effekte, t);
    c.restore();
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
