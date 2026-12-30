import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/stift.dart' show rastere;
import 'bild/zwerge.dart';
import 'handgriff.dart';
import 'rahmen.dart';
import 'zustand.dart';
import 'zwerge_spiel.dart';

/// Zwölf Gartenzwergen ihre Schilder wieder umhängen ([ZwergeSpiel]). Man liest,
/// was auf dem Schild steht, und sieht nach, wer das wohl war.
class Zwergenregal extends StatefulWidget {
  const Zwergenregal({super.key, required this.szene, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Zwergenregal> createState() => _ZwergenregalState();
}

class _ZwergenregalState extends HandgriffZustand<Zwergenregal> {
  late final _spiel = ZwergeSpiel(widget.szene);

  /// Für Tests.
  ZwergeSpiel get spiel => _spiel;
  late final _falsch = [for (final f in widget.szene['falsch'] as List? ?? const []) '$f'];
  ui.Image? _wand;
  final _figuren = <ui.Image>[];

  /// Schilder, wie sie am Hals hängen, und Schilder, wie man sie in der Hand hält. Minus eins ist die leere Rückseite.
  final _umgehaengt = <int, ui.Image>{}, _schilder = <int, ui.Image>{};
  Size? _groesse;
  double _k = 1, _dichte = 1;
  bool _begonnen = false, _ende = false;

  /// Das Schild hängt am Finger.
  bool _hand = false;
  Offset _zeiger = Offset.zero;

  /// So groß ist das Bild eines Zwergs, die Füße stehen auf [_fuss].
  static const _blatt = Size(22, 22), _fuss = Offset(11, 20);

  void _raeumeAuf() {
    _wand?.dispose();
    for (final f in [..._figuren, ..._umgehaengt.values, ..._schilder.values]) {
      f.dispose();
    }
    _figuren.clear();
    _umgehaengt.clear();
    _schilder.clear();
  }

  @override
  void dispose() {
    _raeumeAuf();
    _spiel.dispose();
    super.dispose();
  }

  @override
  Offset get zeiger => _zeiger;

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel) return;
    _groesse = pixel;
    _spiel.stelleAuf(frei);
    _zeiger = _spiel.brett.center;
    final d = _dichte = math.min(dichte, 2.0), o = _spiel.zwerge.first.ort;
    _k = math.min(o.width / 14.4, (o.height - 1.4) / 19.4);
    _raeumeAuf();
    _wand = rastere(pixel * d, (c) {
      c.scale(einheit * d);
      Zwergenbild.schuppen(c, flaeche, _spiel.regal, _spiel.reihen, _spiel.brett);
    });
    for (final (i, z) in _spiel.zwerge.indexed) {
      _figuren.add(_blattbild((c) => Zwergenbild.zwerg(c, z.art, z.nummer, i)));
    }
  }

  ui.Image _blattbild(void Function(Canvas c) male) {
    final s = _k * einheit * _dichte;
    return rastere(_blatt * s, (c) {
      c
        ..scale(s)
        ..translate(_fuss.dx, _fuss.dy);
      male(c);
    });
  }

  ui.Image _amHals(int i) => _umgehaengt[i] ??= _blattbild((c) => Zwergenbild.umgehaengt(c, _spiel.zwerge[i].art, i));

  /// Etwas Luft um das Schild, für Schnur und Schatten.
  static const _luft = 3.0;
  ui.Image _inDerHand(int i) => _schilder[i] ??= () {
    final r = Offset.zero & _spiel.brett.size, s = einheit * _dichte;
    return rastere(r.inflate(_luft).size * s, (c) {
      c
        ..scale(s)
        ..translate(_luft, _luft);
      Zwergenbild.schild(c, r, i < 0 ? '' : _spiel.zwerge[i].schild, i + 1);
    });
  }();

  @override
  void druecke(Offset p) {
    _zeiger = p;
    if (!_begonnen) setState(() => _begonnen = true);
    _hand = !_spiel.geschafft && _spiel.brett.inflate(1).contains(p);
    lebe();
  }

  @override
  void bewege(Offset p) {
    _zeiger = p;
    lebe();
  }

  @override
  void verwerfe() => _hand = false;

  @override
  void lasse(Offset p, {required bool kurz}) {
    final trug = _hand;
    _hand = false;
    if (_spiel.geschafft) return;
    if (trug && kurz) {
      if (_spiel.stapel.length > 1) Klang.instanz.spiele('karte', laut: 0.6);
      _spiel.weiter();
      return;
    }
    if (!trug && !kurz) return;
    final i = _spiel.bei(p);
    if (i != null) _haenge(i);
    lebe();
  }

  void _haenge(int i) {
    final z = _spiel.zwerge[i];
    if (z.haengt) return melde(z.schild);
    if (_spiel.haenge(i)) {
      Haptics.medium();
      Klang.instanz.spiele('hand_zwerg', laut: 0.9);
      melde(z.gut.isEmpty ? null : z.gut);
      if (_spiel.geschafft) {
        ruheTasten();
        zeigeEffekt(z.ort.center, funkeln: true);
      }
    } else {
      Haptics.light();
      Klang.instanz.spiele('hand_zwerg', laut: 0.6, tonhoehe: 0.78);
      melde(_falsch.isEmpty ? L.of(context).handgriff_zwerge_falsch : _falsch[(_spiel.daneben - 1) % _falsch.length]);
    }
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
    lebe();
  }

  void _fertig() => widget.szene.text('ende').isEmpty ? widget.onFertig(_spiel.ergebnis) : setState(() => _ende = true);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: widget.szene.text('auftrag'),
      stand: _spiel.gehaengt == 0 ? null : l.handgriff_wandschrift_stand(_spiel.gehaengt, _spiel.gesamt),
      onZurueck: widget.onZurueck,
      onTipp: _spiel.geschafft ? null : _tipp,
      onTaste: verarbeiteTaste,
      meldung: meldung ?? (_begonnen ? null : l.handgriff_zwerge_hilfe),
      fertig: _spiel.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('zwerge-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(_spiel.ergebnis)) : null,
      szene: Semantics(
        label: _spiel.dran?.schild,
        child: spielflaeche(flaechenKey: const Key('zwerge-flaeche'), cursor: SystemMouseCursors.click, maler: () => _Maler(this, ruhig: MediaQuery.disableAnimationsOf(context))),
      ),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z, {required this.ruhig}) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _ZwergenregalState z;
  final bool ruhig;

  @override
  void paint(Canvas c, Size size) {
    final spiel = z._spiel, w = z._wand!, t = z.zeit.value, k = z._k;
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit)
      ..drawImageRect(w, Rect.fromLTWH(0, 0, w.width.toDouble(), w.height.toDouble()), Offset.zero & z.flaeche, Paint()..filterQuality = FilterQuality.medium);
    final ziel = z._hand && z.gezogen ? spiel.bei(z._zeiger) : null;
    for (final (i, q) in spiel.zwerge.indexed) {
      final bild = z._figuren[i], hebt = ziel == i && !q.haengt ? 1.05 : 1.0;
      c
        ..save()
        ..translate(q.ort.center.dx + Zwergenbild.ruecke(q.art) * k, q.ort.bottom - 1.6)
        ..rotate(ruhig ? 0 : math.sin(q.wackelt * 26) * 0.12 * q.wackelt)
        ..scale(k * hebt)
        ..drawImageRect(bild, Rect.fromLTWH(0, 0, bild.width.toDouble(), bild.height.toDouble()), -_ZwergenregalState._fuss & _ZwergenregalState._blatt, Paint()..filterQuality = FilterQuality.medium);
      if (q.haengt) {
        final h = Zwergenbild.hals(q.art), s = q.seit, bild = z._amHals(i);
        c
          ..translate(0, h)
          ..rotate((ruhig ? 0 : math.sin(s * 11) * 0.34 * math.exp(-s * 2.6)) + (i.isEven ? 0.03 : -0.035))
          ..translate(0, -h)
          ..drawImageRect(bild, Rect.fromLTWH(0, 0, bild.width.toDouble(), bild.height.toDouble()), -_ZwergenregalState._fuss & _ZwergenregalState._blatt, Paint()..filterQuality = FilterQuality.medium);
      }
      c.restore();
    }
    if (spiel.hilft case final i?) maleTippRing(c, spiel.zwerge[i].ort.center, t, r: spiel.zwerge[i].ort.width * 0.55);
    maleEffekte(c, z.effekte, t);
    _schilder(c, spiel);
    if (z.zeigerSichtbar && !spiel.geschafft) maleZeiger(c, z._zeiger);
    c.restore();
  }

  void _schilder(Canvas c, ZwergeSpiel spiel) {
    final r = spiel.brett, n = spiel.stapel.length, blatt = Rect.fromCenter(center: Offset.zero, width: r.width, height: r.height).inflate(_ZwergenregalState._luft);
    void schild(int i) {
      final bild = z._inDerHand(i);
      c.drawImageRect(bild, Rect.fromLTWH(0, 0, bild.width.toDouble(), bild.height.toDouble()), blatt, Paint()..filterQuality = FilterQuality.medium);
    }

    // Was noch darunter liegt, schaut nur an den Ecken hervor.
    for (var i = math.min(n - 1, 3); i >= 1; i--) {
      c
        ..save()
        ..translate(r.center.dx, r.center.dy + 0.3 * i)
        ..rotate((i.isEven ? 1 : -1) * 0.022 * i);
      schild(-1);
      c.restore();
    }
    if (n == 0) return;
    final zieht = z._hand && z.gezogen, auf = ruhig ? 1.0 : Curves.easeOutCubic.transform(spiel.blaettert);
    final o = zieht ? z._zeiger - Offset(0, r.height * 0.4) : r.center + Offset((1 - auf) * r.width * 0.5, (1 - auf) * 3);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate((1 - auf) * 0.16 + (zieht ? -0.05 : 0))
      ..scale(zieht ? 0.45 : 1);
    schild(spiel.stapel.first);
    c.restore();
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
