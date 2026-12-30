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
import 'bild/torte.dart';
import 'handgriff.dart';
import 'rahmen.dart';
import 'tragen_spiel.dart';
import 'zustand.dart';

/// Zu zweit eine Torte durch die Burg tragen ([TragenSpiel]). Man hat das eine Ende des Bretts in
/// den Händen, der andere geht rückwärts und sagt an, was kommt.
class TorteTragen extends StatefulWidget {
  const TorteTragen({super.key, required this.szene, this.leute, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final Sprecher? Function(String id)? leute;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<TorteTragen> createState() => _TorteTragenState();
}

enum _Gesicht { gespannt, erschrocken, froh }

class _TorteTragenState extends HandgriffZustand<TorteTragen> {
  late final _spiel = TragenSpiel(widget.szene);

  /// Für Tests.
  TragenSpiel get spiel => _spiel;
  late final _rutscht = [for (final f in widget.szene['rutscht'] as List? ?? const []) '$f'];
  late final _look = widget.leute?.call(widget.szene.text('mit'))?.look ?? const LookDef();

  /// Statt der Torte ein Block Eis, und statt der Burg der Flur einer Fabrik (`was: eis`).
  late final _eis = widget.szene.text('was') == 'eis';
  late Tragplan _plan;
  final _blaetter = <String, ui.Image>{}, _koepfe = <_Gesicht, ui.Image>{};
  Size? _groesse;
  double _dichte = 1, _griff = 0, _zielVorher = 0, _schritt = 0;
  bool _begonnen = false, _ende = false, _tastet = false;

  void _raeumeAuf() {
    for (final b in [..._blaetter.values, ..._koepfe.values]) {
      b.dispose();
    }
    _blaetter.clear();
    _koepfe.clear();
  }

  @override
  void dispose() {
    _raeumeAuf();
    _spiel.dispose();
    super.dispose();
  }

  /// So weit muss man ziehen, bis das Brett ganz schief ist.
  double get _weit => 11 * _plan.m;

  @override
  Offset get zeiger => Offset(_plan.brett.dx + _spiel.ziel * _weit, _plan.brett.dy);
  @override
  double get tastenTempo => _weit * 5;

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel) return;
    _groesse = pixel;
    _plan = Tragplan(frei, flaeche);
    _dichte = math.min(dichte, 2);
    _raeumeAuf();
  }

  /// Ein Blatt mit den Maßen [r], so scharf wie nötig: [k] ist, wie groß eine Einheit höchstens wird.
  ui.Image _blatt(String name, Rect r, double k, void Function(Canvas c) male) => _blaetter[name] ??= () {
    final s = k * _plan.m * einheit * _dichte;
    return rastere(r.size * s, (c) {
      c
        ..scale(s)
        ..translate(-r.left, -r.top);
      male(c);
    });
  }();

  ui.Image _kopf(_Gesicht g) => _koepfe[g] ??= () {
    final px = 25 * _plan.m * einheit * _dichte, r = Offset.zero & Size.square(px);
    final m = switch (g) {
      _Gesicht.gespannt => const Miene(hoch: 0.5, weite: 1.1, winkel: -0.1, schmal: 0.4, blick: Offset(0, 1)),
      _Gesicht.erschrocken => const Miene(hoch: 1.2, weite: 1.35, winkel: -0.5, offen: 0.6, blick: Offset(0, 0.9)),
      _Gesicht.froh => const Miene(hoch: 0.8, aussen: 0.3, weite: 0.75, unterlid: 0.6, winkel: 1.2, breite: 1.15, offen: 0.4, roete: 0.6),
    };
    return rastere(r.size, (c) {
      PortraitPainter(look: _look, background: false, fein: true, miene: m).paint(c, r.size);
      c.drawRect(r, Paint()..blendMode = BlendMode.dstIn..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFFFFFFF), Color(0xFFFFFFFF), Color(0x00FFFFFF)], stops: [0, 0.86, 1]).createShader(r));
    });
  }();

  @override
  void druecke(Offset p) {
    if (!_begonnen) setState(() => _begonnen = true);
    _griff = p.dx;
    _zielVorher = _spiel.ziel;
    lebe();
  }

  @override
  void bewege(Offset p) {
    if (gedrueckt) {
      _spiel.kippe(_zielVorher + (p.dx - _griff) / _weit);
    } else if (zeigerSichtbar) {
      if (!_begonnen) setState(() => _begonnen = true);
      _tastet = true;
      _spiel.kippe((p.dx - _plan.brett.dx) / _weit);
    }
  }

  @override
  void lasse(Offset p, {required bool kurz}) {}

  @override
  bool schritt(double dt) {
    if (!_begonnen) return false;
    final fertig = _spiel.fertig;
    // Wer loslässt, hält das Brett von selbst wieder gerade.
    if (!gedrueckt && !_tastet) _spiel.kippe(_spiel.ziel * math.exp(-dt * 7));
    _tastet = false;
    switch (_spiel.schritt(dt)) {
      case Trageereignis.neu:
        final t = _spiel.jetzt!.text;
        if (t.isNotEmpty) melde(t);
      case Trageereignis.rutscht:
        Haptics.heavy();
        Klang.instanz.spiele('regung_geschirr', laut: 0.8);
        melde(_rutscht.isEmpty ? L.of(context).handgriff_tragen_rutscht : _rutscht[(_spiel.gerutscht - 1) % _rutscht.length]);
      case Trageereignis.geschafft:
        ruheTasten();
        Haptics.medium();
        Klang.instanz.spiele('stock', laut: 0.7);
        zeigeEffekt(_plan.brett - Offset(0, 18 * _plan.m), funkeln: true);
        setState(() => meldung = null);
      case Trageereignis.nichts:
    }
    if (!_spiel.geschafft && _spiel.halt == 0) {
      _schritt += dt;
      if (_schritt > 0.62) {
        _schritt = 0;
        Klang.instanz.spiele('schritt_stein', laut: 0.3);
      }
    }
    if (_spiel.fertig && !fertig) setState(() {});
    return true;
  }

  void _tipp() {
    if (!_begonnen) setState(() => _begonnen = true);
    _spiel.tipp();
    melde(L.of(context).handgriff_tragen_tipp);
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
      meldung: meldung ?? (_begonnen ? null : widget.szene.text('anfang').isEmpty ? l.handgriff_tragen_hilfe : widget.szene.text('anfang')),
      fertig: _spiel.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('tragen-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(_spiel.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('tragen-flaeche'), cursor: SystemMouseCursors.grab, maler: () => _Maler(this, ruhig: MediaQuery.disableAnimationsOf(context))),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z, {required this.ruhig}) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _TorteTragenState z;
  final bool ruhig;

  /// So viele Schritte weit stehen die Bögen auseinander, und so schnell geht es voran.
  static const _abstand = 1.5, _gang = 0.62;

  static Color _farbe(String h) => Color(0xFF000000 | int.parse(h.substring(1), radix: 16));

  static void _blatt(Canvas c, ui.Image b, Rect r, [Paint? p]) => c.drawImageRect(b, Rect.fromLTWH(0, 0, b.width.toDouble(), b.height.toDouble()), r, (p ?? Paint())..filterQuality = FilterQuality.medium);

  @override
  void paint(Canvas c, Size size) {
    final spiel = z._spiel, p = z._plan, m = p.m, g = z.flaeche, t = z.zeit.value;
    final e = spiel.jetzt, druck = spiel.druck, geht = z._begonnen && !spiel.geschafft && spiel.halt == 0 && !ruhig;
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit);
    // Schritte wippen, Stufen erst recht.
    final wippt = geht ? (math.sin(spiel.weg * 5).abs() * 0.5 + (e?.art == Wegstueck.stufe ? math.sin(spiel.lauf * math.pi * 6).abs() * 2.2 : 0)) * m : 0.0;
    final biegung = switch (e?.art) { Wegstueck.links => -1, Wegstueck.rechts => 1, _ => 0 } * druck * 17 * m;
    c
      ..save()
      ..translate(0, wippt - 1);
    Tortenbild.ferne(c, g, p, spiel.anteil, biegung);
    _gangbild(c, spiel, p, biegung);
    _hindernis(c, spiel, p, biegung, vorn: false);
    c.restore();
    _anderer(c, spiel, p, t, wippt);
    _tisch(c, spiel, p);
    _torte(c, spiel, p, t, wippt);
    c
      ..save()
      ..translate(0, wippt - 1);
    _hindernis(c, spiel, p, biegung, vorn: true);
    c.restore();
    maleEffekte(c, z.effekte, t);
    c.restore();
  }

  void _gangbild(Canvas c, TragenSpiel spiel, Tragplan p, double biegung) {
    final m = p.m, f = p.flucht, weg = spiel.weg * _gang, nr = (weg / _abstand).floor(), rest = weg - nr * _abstand;
    double boden(double d) => f.dy + 40 * m / d;
    double mitte(double d) => f.dx + biegung * (1 - 1 / d);
    // Fugen im Boden, quer und auf die Ferne zu.
    final linie = Paint()..color = const Color(0x33281C10);
    for (var i = 0; i < 26; i++) {
      final d = 0.75 + i * 0.3 - (weg % 0.3);
      if (d < 0.6) continue;
      c.drawLine(Offset(-2, boden(d)), Offset(z.flaeche.width + 2, boden(d)), linie..strokeWidth = 0.55 * m / d);
    }
    for (var i = -7; i <= 7; i++) {
      final x = i * 11.0 * m;
      c.drawLine(Offset(mitte(8) + x / 8, boden(8)), Offset(mitte(0.6) + x / 0.6, boden(0.6)), linie..strokeWidth = 0.3 * m);
    }
    for (var i = 7; i >= 0; i--) {
      final d = 0.62 + (i + 1) * _abstand - rest;
      if (d < 0.62) continue;
      final licht = (nr + i).isEven ? 1 : 0, s = 1.75 * m / d, k = Tortenbild.bogenblatt, dunst = (d / 13).clamp(0.0, 0.5), nah = ((d - 0.62) / 0.35).clamp(0.0, 1.0);
      // Gegen das Licht am Ende wird alles heller, dicht vor den Augen verschwimmt es.
      final farbe = Paint()
        ..colorFilter = ColorFilter.mode(Color.fromRGBO(255, 222, 165, dunst), BlendMode.srcATop)
        ..color = Color.fromRGBO(0, 0, 0, nah);
      _blatt(c, z._blatt('bogen$licht', k, 0.62, (c) => Tortenbild.bogen(c, licht, fabrik: z._eis)), Rect.fromLTRB(mitte(d) + k.left * s, boden(d) + k.top * s, mitte(d) + k.right * s, boden(d) + k.bottom * s), farbe);
    }
  }

  /// Was gerade im Weg ist: die Tür oder die Beine. Erst kommt es näher, dann ist man mittendrin.
  void _hindernis(Canvas c, TragenSpiel spiel, Tragplan p, double biegung, {required bool vorn}) {
    final e = spiel.jetzt;
    if (e == null || (e.art != Wegstueck.tuer && e.art != Wegstueck.beine)) return;
    final m = p.m, d = 1 + (0.5 - spiel.lauf) * e.sek * _gang, tuer = e.art == Wegstueck.tuer;
    if ((d < 1) != vorn || d < 0.6) return;
    final s = (tuer ? 1.05 : 1.2) * m / d, k = tuer ? Tortenbild.tuerblatt : Tortenbild.beineblatt, x = p.flucht.dx + biegung * (1 - 1 / d), y = p.flucht.dy + 40 * m / d;
    if (!tuer && d < 0.85) return;
    final bild = tuer ? z._blatt('tuer', k, 1.2, Tortenbild.tuer) : z._blatt('beine', k, 1.1, Tortenbild.beine);
    _blatt(c, bild, Rect.fromLTRB(x + k.left * s, y + k.top * s, x + k.right * s, y + k.bottom * s), Paint()..color = Color.fromRGBO(0, 0, 0, ((d - 0.6) / 0.25).clamp(0.0, 1.0)));
  }

  /// Er geht rückwärts und sieht nur auf die Torte.
  void _anderer(Canvas c, TragenSpiel spiel, Tragplan p, double t, double wippt) {
    final m = p.m, gesicht = spiel.geschafft ? _Gesicht.froh : (spiel.halt > 0 || spiel.x.abs() > 0.62 * spiel.rand ? _Gesicht.erschrocken : _Gesicht.gespannt);
    final o = p.kopf + Offset(spiel.x * 2.4 * m, -wippt * 0.6 + (ruhig ? 0 : math.sin(t * 1.9) * 0.25 * m)), w = 25 * m;
    final schuerze = _farbe(z._look.coat), haut = _farbe(z._look.skin), schulter = o + Offset(0, 9.4 * m);
    const hemd = Color(0xFFC9C1B3), rumpf = Tortenbild.rumpfblatt, arm = Tortenbild.armblatt;
    _blatt(c, z._blatt('rumpf', rumpf, 1, (c) => Tortenbild.rumpf(c, hemd, schuerze)), Rect.fromLTRB(schulter.dx + rumpf.left * m, schulter.dy + rumpf.top * m, schulter.dx + rumpf.right * m, schulter.dy + rumpf.bottom * m));
    _blatt(c, z._kopf(gesicht), Rect.fromCenter(center: o, width: w, height: w));
    final bild = z._blatt('arm', arm, 1, (c) => Tortenbild.arm(c, hemd, haut));
    for (final x in const [-1.0, 1.0]) {
      // Die Schulter bleibt am Körper, die Hand am Brett. Dazwischen gibt der Arm nach.
      final s = schulter + Offset(x * 8 * m, 0), h = p.brett + Offset(x * 19.6, -5.8 + x * spiel.schief * 1.7) * m - s;
      final k = Tortenbild.hand, breit = x * h.dx / k.dx, hoch = h.dy / k.dy;
      c
        ..save()
        ..translate(s.dx, s.dy)
        ..scale(x * breit, hoch);
      _blatt(c, bild, arm);
      c.restore();
    }
  }

  void _torte(Canvas c, TragenSpiel spiel, Tragplan p, double t, double wippt) {
    final m = p.m, b = p.brett + Offset(0, spiel.halt > 0 ? 0 : wippt * 0.35);
    c
      ..save()
      ..translate(b.dx, b.dy)
      ..scale(m)
      ..rotate(spiel.schief * 0.085);
    _blatt(c, z._blatt('brett', Tortenbild.brettblatt, 1, Tortenbild.brett), Tortenbild.brettblatt);
    c
      ..translate(spiel.x * 10, 0)
      ..drawOval(Rect.fromCenter(center: const Offset(0.6, 0.9), width: 28, height: 7.6), Paint()..color = const Color(0x66301C08)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.9));
    final lehnt = ruhig ? 0.0 : spiel.lehnt.clamp(-0.5, 0.5);
    if (z._eis) {
      _blatt(c, z._blatt('eis', Tortenbild.eisblatt, 1.1, Tortenbild.eisblock), Tortenbild.eisblatt);
      c.restore();
      return;
    }
    void stock(int i) {
      if (i == 3) return Tortenbild.spitze(c, ruhig ? 0 : t, lehnt);
      final r = Tortenbild.stockblatt(i);
      c.rotate(lehnt * 0.12 * (i + 1));
      _blatt(c, z._blatt('stock$i', r, 1.05, (c) => Tortenbild.stockwerk(c, i)), r);
      c
        ..save()
        ..translate(lehnt * (i + 1) * 0.8, -Tortenbild.stockwerke[i].$2);
      stock(i + 1);
      c.restore();
      _blatt(c, z._blatt('zinnen$i', r, 1.05, (c) => Tortenbild.zinnen(c, i)), r);
    }

    stock(0);
    c.restore();
  }

  /// Am Ziel kommt der gedeckte Tisch unter das Brett.
  void _tisch(Canvas c, TragenSpiel spiel, Tragplan p) {
    if (!spiel.geschafft || z._eis) return;
    const r = Tortenbild.tischblatt;
    final m = p.m, o = p.brett + Offset(0, 60 * m * math.pow(1 - (spiel.vorbei / 0.7).clamp(0.0, 1.0), 3)), breit = math.max(1.0, z.flaeche.width / (r.width * m));
    _blatt(c, z._blatt('tisch', r, 0.8, Tortenbild.tisch), Rect.fromLTRB(o.dx + r.left * m * breit, o.dy + r.top * m, o.dx + r.right * m * breit, o.dy + r.bottom * m));
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
