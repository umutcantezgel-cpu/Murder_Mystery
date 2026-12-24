import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/bilderschrift.dart';
import 'bild/stift.dart' show rastere;
import 'bilderschrift_spiel.dart';
import 'handgriff.dart';
import 'rahmen.dart';
import 'zustand.dart';

/// Mit einer Laterne eine Wand voller Bilderschrift absuchen ([BilderschriftSpiel]).
class Bilderwand extends StatefulWidget {
  const Bilderwand({super.key, required this.szene, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Bilderwand> createState() => _BilderwandState();
}

class _BilderwandState extends HandgriffZustand<Bilderwand> {
  late final _spiel = BilderschriftSpiel(widget.szene);

  /// Für Tests.
  BilderschriftSpiel get spiel => _spiel;
  late final _worte = {for (final z in widget.szene.liste('zeichen')) z.text('id'): z.text('text')};
  late final _funde = [for (final f in widget.szene['funde'] as List? ?? const []) '$f'];
  ui.Image? _wand;
  Size? _groesse;
  bool _begonnen = false, _ende = false;

  @override
  void dispose() {
    _wand?.dispose();
    _spiel.dispose();
    super.dispose();
  }

  @override
  Offset get zeiger => _spiel.ziel;

  @override
  double get tastenTempo => _spiel.zelle * 5;

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel) return;
    _groesse = pixel;
    _spiel.stelleAuf(frei);
    final d = math.min(dichte, 2.0);
    _wand?.dispose();
    _wand = rastere(pixel * d, (c) {
      c.scale(einheit * d);
      Bilderschrift.wand(c, flaeche, [for (final z in _spiel.zeichen) z.ort], _spiel.zelle);
    });
  }

  @override
  void druecke(Offset p) {
    if (!_begonnen) setState(() => _begonnen = true);
    if (!_spiel.geschafft) _spiel.leuchte(p);
    lebe();
  }

  @override
  void bewege(Offset p) {
    if (_spiel.geschafft) return;
    final weg = (p - _spiel.ziel).distance;
    _spiel.leuchte(p);
    if (gedrueckt && _spiel.wische(p, weg)) streicht();
    lebe();
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    if (!kurz || _spiel.geschafft) return;
    final i = _spiel.bei(p);
    if (i == null) return;
    final l = L.of(context), z = _spiel.zeichen[i];
    if (_spiel.tippeAn(i)) {
      final n = _spiel.gefunden;
      Haptics.medium();
      Klang.instanz.spiele('feder', laut: 0.7);
      melde(n <= _funde.length ? _funde[n - 1] : null);
      if (_spiel.geschafft) {
        ruheTasten();
        zeigeEffekt(z.ort.center, funkeln: true);
      }
    } else if (z.gefunden) {
      return;
    } else if (z.staub > 0.35) {
      melde(l.handgriff_wandschrift_staub);
    } else {
      Haptics.light();
      melde(_worte[z.art] ?? l.handgriff_wandschrift_falsch);
    }
    lebe();
  }

  @override
  bool schritt(double dt) {
    final fertig = _spiel.fertig;
    _spiel.schritt(dt);
    if (_spiel.fertig && !fertig) setState(() {});
    return true;
  }

  void _tipp() {
    if (!_begonnen) setState(() => _begonnen = true);
    _spiel.tipp();
    melde(L.of(context).handgriff_wandschrift_tipp);
    lebe();
  }

  void _fertig() => widget.szene.text('ende').isEmpty ? widget.onFertig(_spiel.ergebnis) : setState(() => _ende = true);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: widget.szene.text('auftrag'),
      stand: _spiel.gefunden == 0 ? null : l.handgriff_wandschrift_stand(_spiel.gefunden, _spiel.gesamt),
      onZurueck: widget.onZurueck,
      onTipp: _spiel.geschafft ? null : _tipp,
      onTaste: verarbeiteTaste,
      meldung: meldung ?? (_begonnen ? null : l.handgriff_wandschrift_hilfe),
      fertig: _spiel.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('bilderschrift-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(_spiel.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('bilderschrift-flaeche'), cursor: SystemMouseCursors.click, maler: () => _Maler(this, ruhig: MediaQuery.disableAnimationsOf(context))),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z, {required this.ruhig}) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _BilderwandState z;
  final bool ruhig;

  @override
  void paint(Canvas c, Size size) {
    final spiel = z._spiel, w = z._wand!, t = z.zeit.value, zelle = spiel.zelle, g = z.flaeche;
    final flackern = ruhig ? 0.0 : math.sin(t * 9) * 0.5 + math.sin(t * 14.3) * 0.5;
    // Die Laterne hängt schräg unter dem Lichtkreis, das Licht streift also von dort über die Wand.
    final flamme = spiel.lampe + Offset(zelle * 0.95, zelle * 1.05);
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit)
      ..drawImageRect(w, Rect.fromLTWH(0, 0, w.width.toDouble(), w.height.toDouble()), Offset.zero & g, Paint()..filterQuality = FilterQuality.medium);
    for (final (i, q) in spiel.zeichen.indexed) {
      final art = Bilderschrift.arten[q.art];
      if (spiel.licht(q) > 0 || q.gefunden) {
        if (art != null) {
          final zur = flamme - q.ort.center, d = zur.distance;
          Bilderschrift.zeichen(c, art, q.ort, d < 0.01 ? const Offset(0.4, 0.5) : zur / d * (0.055 * zelle));
        }
        Bilderschrift.staub(c, q.ort, q.staub, i);
      }
    }
    Bilderschrift.dunkel(c, g, spiel.lampe, zelle, flackern, hell: spiel.hell);
    for (final (i, q) in spiel.zeichen.indexed) {
      if (q.gefunden) Bilderschrift.kreide(c, q.ort, ruhig ? 1 : q.seit / 0.45, i);
    }
    if (spiel.hilft case final i? when spiel.zeigt > 0.5) {
      final k = (t * 0.8) % 1;
      c.drawCircle(spiel.zeichen[i].ort.center, zelle * (0.35 + 0.35 * k), Paint()..style = PaintingStyle.stroke..strokeWidth = 0.5..color = Color.fromRGBO(255, 240, 205, 0.95 * (1 - k)));
    }
    maleEffekte(c, z.effekte, t);
    if (!spiel.geschafft) Bilderschrift.laterne(c, flamme, zelle / 8.4, flackern);
    if (z.zeigerSichtbar && !spiel.geschafft) maleZeiger(c, spiel.lampe);
    c.restore();
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
